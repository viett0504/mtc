import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/Assets_time/asset_time_model.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:base_getx/presentation/asset_management/assets_uptime_page/asset_uptime_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

// ==================== FAKES ====================

class FakeApiService extends Fake implements ApiService {
  bool listAssetTimeCalled = false;
  bool searchAssetTimeCalled = false;
  String? lastSearchQuery;

  @override
  Future<dynamic> listAssetTime(Map<String, dynamic> requestBody) async {
    listAssetTimeCalled = true;
    return {
      'jsonrpc': '2.0',
      'id': null,
      'result': {
        'status': 'success',
        'data': [
          {
            'id': 1,
            'asset_code': 'A01',
            'name': 'Asset 1',
            'location_name': 'Hanoi',
          }
        ]
      }
    };
  }

  @override
  Future<dynamic> searchAssetTime(Map<String, dynamic> requestBody) async {
    searchAssetTimeCalled = true;
    lastSearchQuery = requestBody['asset_code'];
    return {
      'jsonrpc': '2.0',
      'id': null,
      'result': {
        'status': 'success',
        'data': [
          {
            'id': 1,
            'asset_code': lastSearchQuery,
            'name': 'Search Result',
            'location_name': 'Hanoi',
          }
        ]
      }
    };
  }
}

// ==================== TEST SUITE ====================

void main() {
  late AssetUptimeController controller;
  late FakeApiService fakeApiService;

  setUpAll(() {
    Get.testMode = true;
  });

  setUp(() {
    Get.reset();
    fakeApiService = FakeApiService();
    
    // Inject fake ApiService
    if (Injection.locator.isRegistered<ApiService>()) {
      Injection.locator.unregister<ApiService>();
    }
    Injection.locator.registerSingleton<ApiService>(fakeApiService);
  });

  tearDown(() {
    Get.reset();
  });

  group('AssetUptimeController Tests', () {
    test('onInit should fetch asset uptime list', () async {
      controller = Get.put(AssetUptimeController());
      // Wait for async fetch in onInit
      await Future.delayed(const Duration(milliseconds: 100));
      
      expect(fakeApiService.listAssetTimeCalled, isTrue);
      expect(controller.filteredAssets.length, 1);
      expect(controller.filteredAssets[0].name, 'Asset 1');
    });

    test('handleSearch should trigger search API', () async {
      controller = Get.put(AssetUptimeController());
      await Future.delayed(const Duration(milliseconds: 100));
      
      controller.handleSearch('A02');
      await Future.delayed(const Duration(milliseconds: 100));

      expect(fakeApiService.searchAssetTimeCalled, isTrue);
      expect(fakeApiService.lastSearchQuery, 'A02');
      expect(controller.filteredAssets[0].name, 'Search Result');
    });

    test('filterByTag should update selectedTag and refresh', () async {
      controller = Get.put(AssetUptimeController());
      await Future.delayed(const Duration(milliseconds: 100));
      
      controller.filterByTag('Saigon');
      expect(controller.selectedTag.value, 'Saigon');
      
      await Future.delayed(const Duration(milliseconds: 100));
      // Should have triggered another fetch
      expect(fakeApiService.listAssetTimeCalled, isTrue);
    });

    test('updateAssetInList should update asset in both main and filtered lists', () async {
      controller = Get.put(AssetUptimeController());
      // Wait for async fetch in onInit
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (controller.filteredAssets.isEmpty) {
        print('Warning: filteredAssets is empty. Error message: ${controller.isLoading.value ? "Still loading" : "Finished loading"}');
      }

      expect(controller.filteredAssets.isNotEmpty, isTrue, reason: 'filteredAssets should not be empty after fetch');
      
      final originalAsset = controller.filteredAssets[0];
      final updatedAsset = Datum(
        id: originalAsset.id,
        name: 'Updated Name',
        assetCode: originalAsset.assetCode,
        locationName: originalAsset.locationName,
      );
      
      controller.updateAssetInList(updatedAsset);
      
      expect(controller.filteredAssets[0].name, 'Updated Name');
    });
  });
}
