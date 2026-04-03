import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/payslip/payslip.dart';
import 'package:base_getx/core/models/payslip/payslip_detail/payslip.dart';
import 'package:base_getx/core/repository/user_repo.dart';
import 'package:base_getx/core/sources/remote/api_service.dart';
import 'package:flutter/material.dart';

class PayslipRepository {
  static PayslipRepository get call => Injection.locator<PayslipRepository>();

  Future<DailyWage> getCurrentWage() async {
    final result = await ApiService.call().getCurrentWage();
    if (result is Map<String, dynamic> && result['data'] != null) {
      try {
        final listDailyWage = (result['data'] as List<dynamic>).map((e) => DailyWage.fromJson(e)).toList();
        if (listDailyWage.isNotEmpty) {
          return listDailyWage.first;
        }
      } catch (e) {
        debugPrint(e.toString());
      }
    }
    return const DailyWage();
  }

  Future<DailyWage> getPayslipToday() async {
    final userId = UserRepository.call.userId;
    final result = await ApiService.call().getPayslipToDay(userId);
    if (result is Map<String, dynamic>) {
      try {
        final dailyWage = DailyWage.fromJson(result);
        return dailyWage;
      } catch (e) {
        debugPrint('Lỗi parse DailyWage: $e');
      }
    }
    return const DailyWage();
  }

  Future<ListData<Payslip>> getPayslips({int page = 1, int size = 20}) {
    final userId = UserRepository.call.userId.toString();
    const query = '{id,employee_id{id, name},name, number, date_from, date_to}';
    final filter = '[["employee_id","=",$userId]]';
    return ApiService.call().getPayslip(query, filter, page, size);
  }

  Future<PayslipDetail> getDetailPayslips(
    int idDetail, {
    int page = 1,
    int size = 20,
  }) {
    const query =
        '{id, name, date_from, date_to, worked_days,duty_working_days,duty_working_hours, worked_hours, line_ids{id, name, total}}';
    return ApiService.call().getDetailPayslip(idDetail, query);
  }
}
