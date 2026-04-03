import 'package:base_getx/config/update_app/remote_config_service.dart';
import 'package:base_getx/core/repository/asset_inventory_sheet.dart';
import 'package:base_getx/core/repository/maintenance_request_repo.dart';
import 'package:base_getx/core/sources/services/network_controller.dart';
import 'package:base_getx/core/repository/asset_repo.dart';
import 'package:base_getx/core/repository/asset_report_repo.dart';
import 'package:base_getx/core/repository/attendance_history_repo.dart';
import 'package:base_getx/core/repository/business_repo.dart';
import 'package:base_getx/core/repository/face_image_repository.dart';
import 'package:base_getx/core/repository/face_repo.dart';
import 'package:base_getx/core/repository/notification_repo.dart';
import 'package:base_getx/core/repository/payment_request_repo.dart';
import 'package:base_getx/core/repository/product_parchase_repo.dart';
import 'package:base_getx/core/repository/purchase_repo.dart';
import 'package:base_getx/core/repository/repository.dart';
import 'package:get_it/get_it.dart';

class RepositoryModule {
  static Future<void> init(GetIt injector) async {
    injector.registerSingleton<UserRepository>(UserRepository());
    injector.registerSingleton<InoutRepo>(InoutRepo());
    injector.registerSingleton<TimeKeepingRepo>(TimeKeepingRepo());
    injector.registerSingleton<LeaveRequestRepo>(LeaveRequestRepo());
    injector.registerSingleton<BusinessRepository>(BusinessRepository());
    injector.registerSingleton<PayslipRepository>(PayslipRepository());
    injector.registerSingleton<AIChatRepository>(AIChatRepository());
    injector.registerSingleton<SlideRepository>(SlideRepository());
    injector.registerSingleton<BlogRepository>(BlogRepository());
    injector.registerSingleton<ProjectRepository>(ProjectRepository());
    injector.registerSingleton<FaceRepository>(FaceRepository());
    injector.registerLazySingleton<AttendanceHistoryRepo>(() => AttendanceHistoryRepo());
    injector.registerSingleton<NotificationRepository>(NotificationRepository());
    injector.registerSingleton<PaymentRequestRepository>(PaymentRequestRepository());
    injector.registerSingleton<AssetReportRepository>(AssetReportRepository());
    injector.registerSingleton<AssetRepository>(AssetRepository());
    injector.registerLazySingleton<PurchaseRepository>(() => PurchaseRepository());
    injector.registerLazySingleton<ProductPurchaseRepository>(() => ProductPurchaseRepository());
    injector.registerLazySingleton<NetworkController>(() => NetworkController());
    injector.registerLazySingleton<FaceImageRepository>(() => FaceImageRepository());
    injector.registerLazySingleton<AssetInventorySheetRepository>(() => AssetInventorySheetRepository());
    injector.registerLazySingleton<MaintenanceRequestRepository>(() => MaintenanceRequestRepository());

    injector.registerLazySingleton<RemoteConfigService>(() => RemoteConfigService());
    await injector<RemoteConfigService>().init();
  }
}
