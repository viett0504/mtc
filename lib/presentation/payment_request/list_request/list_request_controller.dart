import 'dart:async';

import 'package:base_getx/core/models/payment_request/payment_request_model.dart';
import 'package:base_getx/core/repository/payment_request_repo.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class PaymentRequestController extends GetxController {
  static PaymentRequestController get call => Get.find();

  final PaymentRequestRepository _repository = PaymentRequestRepository.call;

  // Data models
  final RxList<PaymentRequestElement> models = <PaymentRequestElement>[].obs;
  final RxList<PaymentRequestElement> filteredModels = <PaymentRequestElement>[].obs;
  final payment = Rxn<PaymentRequestModel>();

  // Filter state (static để persist khi navigate)
  static final _FilterState _filterState = _FilterState();

  // Getters cho filter state
  RxString get paymentStatus => _filterState.paymentStatus;
  RxString get paymentCompany => _filterState.paymentCompany;
  DateTime? get selectedStartDate => _filterState.startDate.value;
  DateTime? get selectedEndDate => _filterState.endDate.value;

  // Cache data
  static final _CacheData _cache = _CacheData();
  RxList<Map<String, dynamic>> get companyRaw => _cache.companyRaw;
  RxList<Map<String, dynamic>> get statusRaw => _cache.statusRaw;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxBool isInitialLoading = true.obs;
  final RxBool isLoadingFilters = true.obs;

  // Pagination
  final RefreshController _listController = RefreshController();
  RefreshController get listController => _listController;
  late bool isMyRequest;
  int currentPage = 1;
  static const int _pageSize = 10;
  bool isLastPage = false;

  // Search debounce
  Timer? _debounce;
  static const _debounceDelay = Duration(milliseconds: 400);

  // Multi-select mode
  final isMultiSelectMode = false.obs;
  final selectedIds = <String>{}.obs;
  final totalMoneyOfManyRequest = 0.obs;

  // Constants
  static const String _approvingStateKey = 'approving';
  static const int _defaultMonthsBack = 6;

  Future<void> init(bool isMyRequestValue) async {
    isMyRequest = isMyRequestValue;
    _resetPagination();
    _initializeDateRangeIfNeeded();

    isInitialLoading.value = true;

    await _loadFiltersIfNeeded();
    await _fetchPaymentRequests();

    isInitialLoading.value = false;
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void onDispose() {
    _debounce?.cancel();
  }

  void setSelectedStartDate(DateTime date) {
    _filterState.startDate.value = date;
  }

  void setSelectedEndDate(DateTime date) {
    _filterState.endDate.value = date;
  }

  void selectCompanyRaw(Map<String, dynamic>? item) {
    _exitMultiMode();
    _filterState.paymentCompany.value = item?['code']?.toString() ?? '';
    _applyFilters();
  }

  void selectStatusRaw(Map<String, dynamic>? item) {
    _filterState.paymentStatus.value = item?['key']?.toString() ?? '';
    if (_filterState.paymentStatus.value.isEmpty) {
      _exitMultiMode();
    }
    _applyFilters();
  }

  void onSearchChanged(String keyword) {
    // debugPrint('🔍 Search: "$keyword"');
    _filterState.keyword = keyword;

    _exitMultiMode();

    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, () {
      _applyFilters();
    });
  }

  void clearAllFilters() {
    _filterState.clear();
    _applyFilters();
  }

  bool get hasActiveFilters => _filterState.hasActiveFilters;

  void _exitMultiMode() {
    if (isMultiSelectMode.value) {
      isMultiSelectMode.value = false;
      selectedIds.clear();
      totalMoneyOfManyRequest.value = 0;
    }
  }

  Future<void> _loadFiltersIfNeeded() async {
    if (_cache.isFullyCached) {
      isLoadingFilters.value = false;
      return;
    }

    isLoadingFilters.value = true;
    await Future.wait([
      _loadCompaniesIfNeeded(),
      _loadStatusesIfNeeded(),
    ]);
    isLoadingFilters.value = false;
  }

  Future<void> _loadCompaniesIfNeeded() async {
    if (_cache.companyCached) return;

    try {
      final list = await _repository.fetchCompanyRaw();
      _cache.companyRaw.assignAll(list);
      _cache.companyCached = true;
    } catch (e) {
      _cache.companyRaw.clear();
    //   debugPrint('Error loading companies: $e');
    }
  }

  Future<void> _loadStatusesIfNeeded() async {
    if (_cache.statusCached) return;

    try {
      final statusList = [
        {"key": _approvingStateKey, "name": "Chờ phê duyệt"},
      ];
      _cache.statusRaw.assignAll(statusList);
      _cache.statusCached = true;
    } catch (e) {
      _cache.statusRaw.clear();
    //   debugPrint('Error loading statuses: $e');
    }
  }

  Future<void> getListRequest({
    bool? isMyRequest,
    String? company,
    String? state,
    int page = 1,
    int pageSize = _pageSize,
    dynamic searchFilters, // dynamic: String or List<Map<String,String>>
    String? from,
    String? to,
  }) async {
    try {
      if (page == 1) {
        isLoading.value = true;
        models.clear();
        isLastPage = false;
      }

      final effectiveIsMyRequest = isMyRequest ?? this.isMyRequest;
      final stateKey = state ?? _filterState.paymentStatus.value;

      final response = await _repository.listPayment(
        isMyRequest: effectiveIsMyRequest,
        searchFilters: searchFilters,
        page: page,
        size: pageSize,
        company: company,
        state: stateKey.isEmpty ? '' : stateKey,
        fromDate: from ?? _formatDate(selectedStartDate),
        toDate: to ?? _formatDate(selectedEndDate),
      );

      final newData = response?.paymentRequests ?? [];
      _handlePaginationResponse(newData, pageSize, page);

      filteredModels.value = models;
      listController.refreshCompleted();
    } catch (e) {
    //   debugPrint('Error loading payment requests: $e');
      _handleLoadError(page);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshList() async {
    await _fetchPaymentRequests(page: 1);
  }

  Future<void> loadMore() async {
    if (isLastPage) {
      listController.loadNoData();
      return;
    }
    currentPage++;
    await _fetchPaymentRequests(page: currentPage);
  }

  void startMultiSelect(PaymentRequestElement payment) {
    if (!_isApproving(payment)) {
    //   debugPrint('Payment not in approving state');
      return;
    }
    isMultiSelectMode.value = true;
    toggleSelect(payment);
  }

  void toggleSelect(PaymentRequestElement payment) {
    if (!_isApproving(payment)) {
    //   debugPrint('Payment not in approving state');
      return;
    }

    final id = payment.id?.toString();
    if (id == null) return;

    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
      if (selectedIds.isEmpty) {
        isMultiSelectMode.value = false;
      }
    } else {
      selectedIds.add(id);
    }
    _calculateTotalMoney();
  }

  void selectAll(List<PaymentRequestElement> payments) {
    selectedIds.clear();

    for (final payment in payments) {
      if (_isApproving(payment)) {
        final id = payment.id?.toString();
        if (id != null) {
          selectedIds.add(id);
        }
      }
    }

    isMultiSelectMode.value = selectedIds.isNotEmpty;
    _calculateTotalMoney();
  }

  int get selectedCount => selectedIds.length;
  bool get isApprovingStatus => _filterState.paymentStatus.value.toLowerCase() == _approvingStateKey;

  Future<void> multiplePaymentApproved() async {
    _showLoading();

    try {
      final selected = filteredModels.where((e) => selectedIds.contains(e.id.toString())).toList();

      if (selected.isEmpty) {
        _showToast("Không có phiếu nào được chọn");
        return;
      }

      final listRequest = selected
          .map(
            (payment) => {
              "payment_request_id": payment.id ?? 0,
              "system_registry_id": payment.systemRegistryId ?? 0,
            },
          )
          .toList();

      final success = await _repository.multipleApproved(paymentRequests: listRequest);

      if (success) {
        _showToast("Duyệt thành công!");
        selectedIds.clear();
        isMultiSelectMode.value = false;
        await init(isMyRequest);
      } else {
        _showToast("Duyệt thất bại");
      }
    } catch (e) {
      _showToast(e.toString());
    } finally {
      _dismissLoading();
    }
  }

  void _showLoading({bool mask = false}) {
    if (!Get.testMode) {
      EasyLoading.show(
        maskType: mask ? EasyLoadingMaskType.black : EasyLoadingMaskType.none,
        dismissOnTap: !mask,
      );
    }
  }

  void _dismissLoading() {
    if (!Get.testMode) EasyLoading.dismiss();
  }

  void _showToast(String message) {
    if (!Get.testMode) {
      EasyLoading.showToast(message, toastPosition: EasyLoadingToastPosition.center);
    }
  }

  void _initializeDateRangeIfNeeded() {
    if (_filterState.endDate.value == null) {
      final today = DateTime.now();
      _filterState.endDate.value = DateTime(today.year, today.month, today.day);
      _filterState.startDate.value = _subtractMonths(_filterState.endDate.value!, _defaultMonthsBack);
    }
  }

  void _resetPagination() {
    currentPage = 1;
    isLastPage = false;
  }

  void _applyFilters() {
    _resetPagination();
    _fetchPaymentRequests();
  }

  Future<void> _fetchPaymentRequests({int? page}) async {
    // Chuyển _filterState.keyword (String) thành dynamic param phù hợp cho repository:
    // - Nếu chứa ":" => parse thành List<Map<String,String>>
    // - Nếu không chứa ":" và không rỗng => gửi trực tiếp String
    // - Nếu rỗng => null
    dynamic keywordParam;
    final kw = (_filterState.keyword ?? '').trim();
    if (kw.isNotEmpty) {
      if (kw.contains(':')) {
        final parsed = _parseSearchKeyword(kw);
        keywordParam = parsed.isNotEmpty ? parsed : null;
      } else {
        keywordParam = kw;
      }
    } else {
      keywordParam = null;
    }

    await getListRequest(
      page: page ?? currentPage,
      pageSize: _pageSize,
      searchFilters: keywordParam,
      company: _filterState.paymentCompany.value.isNotEmpty ? _filterState.paymentCompany.value : null,
      state: _filterState.paymentStatus.value.isNotEmpty ? _filterState.paymentStatus.value : null,
    );
  }

  List<Map<String, String>> _parseSearchKeyword(String keyword) {
    final result = <Map<String, String>>[];
    final filters = keyword.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);

    for (final filter in filters) {
      final parts = filter.split(':');
      if (parts.length >= 2) {
        final key = parts[0].trim();
        final value = parts.sublist(1).join(':').trim();

        if (key.isNotEmpty && value.isNotEmpty) {
          result.add({'field': key, 'value': value});
        }
      }
    }

    return result;
  }

  void resetAllFiltersInController() {
    // Reset trạng thái, công ty, keyword
    paymentStatus.value = 'approving';
    paymentCompany.value = '';
    _filterState.keyword = '';

    // Tắt multi-select nếu có
    isMultiSelectMode.value = false;
    selectedIds.clear();
    totalMoneyOfManyRequest.value = 0;
  }

  void _handlePaginationResponse(List<PaymentRequestElement> newData, int pageSize, int page) {
    if (newData.isEmpty || newData.length < pageSize) {
      isLastPage = true;
      listController.loadNoData();
    } else {
      listController.loadComplete();
    }

    if (page == 1) {
      models.assignAll(newData);
    } else {
      models.addAll(newData);
    }
  }

  void _handleLoadError(int page) {
    if (page == 1) {
      listController.refreshFailed();
    } else {
      listController.loadFailed();
    }
  }

  void _calculateTotalMoney() {
    int sum = 0;
    for (var payment in filteredModels) {
      final id = payment.id?.toString();
      if (id != null && selectedIds.contains(id)) {
        sum += payment.totalPaymentProposed ?? 0;
      }
    }
    totalMoneyOfManyRequest.value = sum;
  }

  bool _isApproving(PaymentRequestElement payment) {
    final key = payment.state?.key?.toString().toLowerCase();
    return key == _approvingStateKey;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return date.toIso8601String().split('T').first;
  }

  DateTime _subtractMonths(DateTime date, int months) {
    int newYear = date.year;
    int newMonth = date.month - months;

    while (newMonth < 1) {
      newMonth += 12;
      newYear--;
    }

    final lastDayOfNewMonth = DateTime(newYear, newMonth + 1, 0).day;
    final newDay = date.day > lastDayOfNewMonth ? lastDayOfNewMonth : date.day;

    return DateTime(newYear, newMonth, newDay);
  }
}

class _FilterState {
  final paymentStatus = 'approving'.obs;
  final paymentCompany = ''.obs;
  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();
  String keyword = '';

  void clear() {
    paymentStatus.value = 'approving';
    paymentCompany.value = '';
    keyword = '';
  }

  bool get hasActiveFilters {
    return paymentStatus.value.isNotEmpty || paymentCompany.value.isNotEmpty || keyword.isNotEmpty;
  }
}

class _CacheData {
  final companyRaw = <Map<String, dynamic>>[].obs;
  final statusRaw = <Map<String, dynamic>>[].obs;
  bool companyCached = false;
  bool statusCached = false;

  bool get isFullyCached => companyCached && statusCached;
}
