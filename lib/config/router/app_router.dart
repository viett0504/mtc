import 'package:base_getx/common/widget/common_base64_viewer.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/models/work_management/detail_task_model.dart';
import 'package:base_getx/core/models/work_management/task_work/task_model_request.dart';
import 'package:base_getx/presentation/account/account.dart';
import 'package:base_getx/presentation/ai_chat/view.dart';
import 'package:base_getx/presentation/approve/view.dart';
import 'package:base_getx/presentation/asset_management/add_new_assets/add_new_assets_page.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/screnns/asset_dashboard_detail_page.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/screnns/asset_dashboard_page.dart';
import 'package:base_getx/presentation/asset_management/asset_dashboard/screnns/asset_detail_dashboard.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/detail_pages/asset_detail_page.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory/inventory_management.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/inventory_detail.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_detail/inventory_detail_list.dart';
import 'package:base_getx/presentation/asset_management/asset_inventory_list_line/asset_inventory_list_line_screen.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/asset_management_page.dart';
import 'package:base_getx/presentation/asset_management/asset_managerment_page/widgets/filter_asset_page.dart';
import 'package:base_getx/presentation/asset_management/asset_page.dart';
import 'package:base_getx/presentation/asset_management/asset_status_update/asset_status_update_screen.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/assets.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/detail_assets_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/detail_work_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/expense_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/inspect_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/maintenance_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/regular_maintenance_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/request_rp.dart';
import 'package:base_getx/presentation/asset_management/assets_statistic/screens/rpAsset.dart';
import 'package:base_getx/presentation/asset_management/assets_uptime_page/asset_uptime_detail/asset_uptime_detail_page.dart';
import 'package:base_getx/presentation/asset_management/assets_uptime_page/asset_uptime_page.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/add_maintenance_page/add_maintenance_page.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/assign_work/assign_work_page.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_request_page.dart';
import 'package:base_getx/presentation/asset_management/maintenance_request/maintenance_detail/work_detail_page.dart';
import 'package:base_getx/presentation/asset_management/qr_scan/scan_qr_page.dart';
import 'package:base_getx/presentation/attendance_history/attendance_history_page.dart';
import 'package:base_getx/presentation/auth/forgot_password/view.dart';
import 'package:base_getx/presentation/auth/reset_password/view.dart';
import 'package:base_getx/presentation/business/create/create_job_page.dart';
import 'package:base_getx/presentation/business/detail/detail_business_page.dart';
import 'package:base_getx/presentation/business/job_registration_page.dart';
import 'package:base_getx/presentation/change_password/change_password_view.dart';
import 'package:base_getx/presentation/change_shifts/change_shifts_view.dart';
import 'package:base_getx/presentation/change_shifts/layouts/change_shifts_add.dart';
import 'package:base_getx/presentation/change_shifts/layouts/change_shifts_detail.dart';
import 'package:base_getx/presentation/culture/view.dart';
import 'package:base_getx/presentation/culture/widgets/content_culture.dart';
import 'package:base_getx/presentation/employee_profile/screens/commendation_process.dart';
import 'package:base_getx/presentation/employee_profile/screens/violation_reward_detail.dart';
import 'package:base_getx/presentation/employee_profile/screens/work_efficiency_detail.dart';
import 'package:base_getx/presentation/exam/result/view.dart';
import 'package:base_getx/presentation/exam/view.dart';
import 'package:base_getx/presentation/face/legacy_face/face_checkin_page_legacy.dart';
import 'package:base_getx/presentation/face/face_checkin_page.dart';
import 'package:base_getx/presentation/home/view.dart';
import 'package:base_getx/presentation/human_resources/view.dart';
import 'package:base_getx/presentation/in_out/hour_edit/edit_in_out_page.dart';
import 'package:base_getx/presentation/in_out/hour_edit/in_out_page.dart';
import 'package:base_getx/presentation/in_out/view.dart';
import 'package:base_getx/presentation/in_out_manager/my_request/my_request_view.dart';
import 'package:base_getx/presentation/in_out_manager/view.dart';
import 'package:base_getx/presentation/leave_request/create/create_leave_page.dart';
import 'package:base_getx/presentation/leave_request/detail/detail_leave_request_page.dart';
import 'package:base_getx/presentation/leave_request/leave_request_page.dart';
import 'package:base_getx/presentation/list_info/list_info.dart';
import 'package:base_getx/presentation/auth/view.dart';
import 'package:base_getx/presentation/main/view.dart';
import 'package:base_getx/presentation/news_detail/view.dart';
import 'package:base_getx/presentation/notification/notification_page.dart';
import 'package:base_getx/presentation/employee_profile/employee_profile.dart';
import 'package:base_getx/presentation/employee_profile/screens/daily_salary.dart';
import 'package:base_getx/presentation/employee_profile/screens/extraction_profile.dart';
import 'package:base_getx/presentation/employee_profile/screens/job_description.dart';
import 'package:base_getx/presentation/employee_profile/screens/summary_information.dart';
import 'package:base_getx/presentation/employee_profile/screens/violation_process.dart';
import 'package:base_getx/presentation/employee_profile/screens/work_efficiency.dart';
import 'package:base_getx/presentation/employee_profile/screens/work_history.dart';
import 'package:base_getx/presentation/parent_organization/view.dart';
import 'package:base_getx/presentation/organization/view.dart';
import 'package:base_getx/presentation/overtime/layouts/ot_add.dart';
import 'package:base_getx/presentation/overtime/layouts/ot_detail.dart';
import 'package:base_getx/presentation/overtime/view.dart';
import 'package:base_getx/presentation/payment_request/detail_request/detail_request_page.dart';
import 'package:base_getx/presentation/payment_request/list_request/list_request_page.dart';
import 'package:base_getx/presentation/payslip/view.dart';
import 'package:base_getx/presentation/payslip_detail/pay_ship_detail_page.dart';
import 'package:base_getx/presentation/pdf_view_trainning/pdf_viewer_page.dart';
import 'package:base_getx/presentation/product_purchase_request/purchase_create_page.dart';
import 'package:base_getx/presentation/product_purchase_request/purchase_detail_page.dart';
import 'package:base_getx/presentation/product_purchase_request/purchase_request_page.dart';
import 'package:base_getx/presentation/profile/view.dart';
import 'package:base_getx/presentation/purchase_request/purchase_create_page.dart';
import 'package:base_getx/presentation/purchase_request/purchase_detail_page.dart';
import 'package:base_getx/presentation/purchase_request/purchase_request_page.dart';
import 'package:base_getx/presentation/report/an_taxi/management_report.dart';
import 'package:base_getx/presentation/report/an_taxi/report_view.dart';
import 'package:base_getx/presentation/report/tap_doan/group_overview_report.dart';
import 'package:base_getx/presentation/report/tap_doan/group_report_view.dart';
import 'package:base_getx/presentation/report/thinh_cuong/report_thinh_cuong.dart';
import 'package:base_getx/presentation/splash/view.dart';
import 'package:base_getx/presentation/time_keeping/timesheet_page.dart';
import 'package:base_getx/presentation/training/course/course_page.dart';
import 'package:base_getx/presentation/training/training_page.dart';
import 'package:base_getx/presentation/video/video_view_page.dart';
import 'package:base_getx/presentation/work_management/crud_work_management/create_my_work.dart';
import 'package:base_getx/presentation/work_management/detail_work_management/view_detail_my_work.dart';
import 'package:base_getx/presentation/work_management/my_work/view_my_work_management.dart';
import 'package:base_getx/presentation/work_management/project_work/project_view.dart';
import 'package:base_getx/presentation/work_report/work_report_page.dart';
import 'package:get/get.dart';

class AppPages {
  static const initial = Routes.splash;

  static final routes = [
    GetPage(name: Routes.splash, page: () => const SplashPage()),
    GetPage(
      name: Routes.login,
      page: () => const LoginPage(),
      //   binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.changePassword,
      page: () => const ChangePasswordPage(),
    ),
    GetPage(name: Routes.notifications, page: () => const NotificationPage()),
    GetPage(name: Routes.news, page: () => NewsPage(news: Get.arguments)),
    GetPage(
      name: Routes.humanResources,
      page: () => const HumanResourcesPage(),
    ),
    GetPage(
      name: Routes.organization,
      page: () {
        final args = Get.arguments as Map<String, dynamic>? ?? {};
        return OrganizationPage(
          employeeId: args['employeeId'] ?? 0,
          totalChilds: args['totalChilds'] ?? 0,
          childName: args['childName'] ?? '',
        );
      },
    ),

    GetPage(
      name: Routes.parentOrganizationPage,
      page: () => const ParentOrganizationPage(),
    ),
    GetPage(name: Routes.profile, page: () => const ProfilePage()),
    GetPage(name: Routes.timeKeeping, page: () => const TimeKeepingPage()),
    GetPage(
      name: Routes.listInfo,
      page: () => const ListInfoPage(),
    ),
    GetPage(name: Routes.culture, page: () => const CulturePage()),
    GetPage(
      name: Routes.video,
      page: () => VideoPage(
        lesson: Get.arguments['lesson'],
        channelId: Get.arguments['channelId'],
      ),
    ),
    GetPage(name: Routes.training, page: () => const TrainingPage()),
    GetPage(name: Routes.course, page: () => CoursePage(course: Get.arguments)),
    GetPage(
      name: Routes.exam,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;

        final int? channelId = args['channelId'] as int?;
        final int? slideId = args['slideId'] as int?;
        final List<Quiz> listQuiz = args['quiz'] as List<Quiz>? ?? [];
        final int quizIndex = args['quizIndex'] as int? ?? -1;

        return ExamPage(
          channelId: channelId ?? -1,
          slideId: slideId ?? -1,
          listQuiz: listQuiz,
          quizIndex: quizIndex,
        );
      },
    ),
    GetPage(
      name: Routes.examResult,
      page: () => ResultExamPage(quizResult: Get.arguments),
    ),
    GetPage(name: Routes.inOutHistory, page: () => const InOutHistoryPage()),
    GetPage(name: Routes.editHistory, page: () => const InOutHistoryPage2()),
    GetPage(
      name: Routes.editInOutPage,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return EditInOutPage(
          inOut: args['inOut'],
          typeCheckInOut: args['typeCheckInOut'],
        );
      },
    ),
    GetPage(name: Routes.inoutManager, page: () => const InOutManagerPage()),
    GetPage(
      name: Routes.requestInOutPage,
      page: () => RequestInOutPage(
        isMyRequest: Get.arguments,
      ),
    ),
    GetPage(
      name: Routes.myWorkManagement,
      page: () =>
          ViewMyWorkManagementPage(projectTaskRequestModel: Get.arguments),
    ),
    GetPage(
      name: Routes.detailMyWorkManagement,
      page: () => DetailMyWorkManagement(model: Get.arguments),
    ),
    GetPage(name: Routes.projectPage, page: () => const ProjectPage()),
    GetPage(
      name: Routes.createMyWorkPage,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return CreateMyWorkPage(
          model: args['model'] as ProjectTaskRequestModel?,
          detailTask: args['detail'] as DetailTaskModel?,
        );
      },
    ),
    GetPage(name: Routes.assetPage, page: () => const AssetPage()),
    GetPage(
      name: Routes.assetMaintenancePage,
      page: () => const MaintenanceRequest(),
    ),
    GetPage(
      name: Routes.assetManagementPage,
      page: () => const AssetManagementPage(),
    ),
    GetPage(name: Routes.assetUptimePage, page: () => const AssetUptimePage()),
    GetPage(name: Routes.assetDetailPage, page: () => const AssetDetailPage()),
    GetPage(
      name: Routes.scanQr,
      page: () => const ScanQrPage(),
    ),
    GetPage(name: Routes.addNewAssets, page: () => const AddNewAssets()),
    GetPage(name: Routes.payslip, page: () => const PayslipPage()),
    GetPage(
      name: Routes.payslipDetail,
      page: () => PayslipDetailPage(id: Get.arguments),
    ),
    GetPage(
      name: Routes.overtime,
      page: () => OvertimePage(isMyRequest: Get.arguments),
    ),
    GetPage(
      name: Routes.changeShiftsPage,
      page: () => const ChangeShiftsPage(),
    ),
    GetPage(name: Routes.overtimeAdd, page: () => const OTAddPage()),
    GetPage(
      name: Routes.overTimeDetail,
      page: () => OTDetailPage(
        overTime: Get.arguments['overtime'],
        isMyRequest: Get.arguments['isMyRequest'],
      ),
    ),
    GetPage(
      name: Routes.leaveRequest,
      page: () => LeaveRequestPage(isMyRequest: Get.arguments),
    ),
    GetPage(
      name: Routes.createLeaveRequest,
      page: () => const CreateLeaveRequestPage(),
    ),
    GetPage(
      name: Routes.leaveRequestDetail,
      page: () => LeaveRequestDetailPage(
        leave: Get.arguments['leave'],
        isMyRequest: Get.arguments['isMyRequest'],
      ),
    ),
    GetPage(
      name: Routes.business,
      page: () => BusinessPage(
        isMyRequest: Get.arguments['isMyRequest'],
        isWorkFromHome: Get.arguments['isWorkFromHome'],
      ),
    ),
    GetPage(
      name: Routes.createBusiness,
      page: () => CreateBusinessPage(
        isMyRequest: Get.arguments['isMyRequest'],
        isWorkFromHome: Get.arguments['isWorkFromHome'],
      ),
    ),
    GetPage(
      name: Routes.businessDetail,
      page: () => BusinessDetailPage(
        business: Get.arguments['business'],
        isMyRequest: Get.arguments['isMyRequest'],
        isWorkFromHome: Get.arguments['isWorkFromHome'],
      ),
    ),
    GetPage(name: Routes.aiChat, page: () => const AIChatPage()),
    GetPage(
      name: Routes.checkInPage,
      page: () => FaceCheckInPage(
        strListCompany: Get.arguments['listCompany'],
      ),
    ),
    GetPage(
      name: Routes.faceCheckInLegacy,
      page: () => FaceCheckInPageLegacy(
        strListCompany: Get.arguments['listCompany'],
      ),
    ),

    GetPage(
      name: Routes.main,
      page: () => const MainPage(),
      children: [
        GetPage(name: Routes.home, page: () => const HomePage()),
        GetPage(name: Routes.account, page: () => const AccountPage()),
      ],
    ),
    GetPage(
      name: Routes.assetUptimeDetailPage,
      page: () => AssetUptimeDetailPage(
        assetId: Get.arguments as int,
      ),
    ),
    GetPage(
      name: Routes.addMaintenancePage,
      page: () => const AddMaintenancePage(),
    ),
    GetPage(
      name: Routes.assignWorkPage,
      page: () => const AssignWorkPage(),
    ),
    GetPage(
      name: Routes.workDetailPage,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return WorkDetailPage(
          work: args['work'],
          maintenanceType: args['maintenanceType'],
          assetName: args['assetName'],
          assetCode: args['assetCode'],
          requestDate: args['requestDate'],
          systemRegistryId: args['systemRegistryId'],
          maintenanceId: args['maintenanceId'],
        );
      },
    ),
    GetPage(
      name: Routes.paymentRequest,
      page: () => PaymentRequestPage(
        isMyRequest: Get.arguments['isMyRequest'] ?? false,
      ),
    ),
    GetPage(
      name: Routes.purchaseRequestPage,
      page: () => PurchaseRequestPage(
        isMyPurchaseRequest: Get.arguments,
      ),
    ),
    GetPage(
      name: Routes.purchaseCreatePage,
      page: () => const PurchaseCreatePage(),
    ),
    GetPage(
      name: Routes.purchaseDetailPage,
      page: () => RequestDetailPage(
        model: Get.arguments['item_purchase'],
        isMyRequest: Get.arguments['isMyRequest'] ?? false,
      ),
    ),

    /// màn này của thành hẹ hẹ
    GetPage(
      name: Routes.productPurchaseListPage,
      page: () => ProductPurchaseListPage(
        isMyPurchaseRequest: Get.arguments,
      ),
    ),
    GetPage(
      name: Routes.productPurchaseCreatePage,
      page: () => const ProductPurchaseCreatePage(),
    ),
    GetPage(
      name: Routes.productPurchaseDetailPage,
      page: () => ProductPurchaseDetailPage(
        purchaseId: Get.arguments['item_purchase'],
        isMyRequest: Get.arguments['isMyRequest'] ?? false,
      ),
    ),
    GetPage(
      name: Routes.detailRequestPage,
      page: () => const DetailRequestPage(),
    ),

    ///
    GetPage(
      name: Routes.rpAsset,
      page: () => RpAsset(),
    ),
    GetPage(name: Routes.dtAssetRp, page: () => const DetailAssetsRp()),
    GetPage(name: Routes.workRp, page: () => const DetailWorkRp()),
    GetPage(name: Routes.maintenanceRp, page: () => const MaintenanceRp()),
    GetPage(name: Routes.as, page: () => const AssetsRp()),
    GetPage(name: Routes.expense, page: () => const Expense()),
    GetPage(name: Routes.inspect, page: () => const Inspect()),
    GetPage(
      name: Routes.commonBase64Viewer,
      page: () => CommonBase64Viewer(
        filePath: Get.arguments['base64'],
        fileName: Get.arguments['fileName'],
      ),
    ),
    GetPage(name: Routes.dtAssetRp, page: () => const DetailAssetsRp()),
    GetPage(
      name: Routes.attendanceHistory,
      page: () => const AttendanceHistoryPage(),
    ),
    GetPage(name: Routes.report, page: () => const Report()),
    GetPage(name: Routes.workReport, page: () => const WorkReportPage()),
    GetPage(
      name: Routes.scheduledMaintenance,
      page: () => const RegularMaintenance(),
    ),
    GetPage(name: Routes.requestReport, page: () => const RequestReport()),
    GetPage(
      name: Routes.managementReport,
      page: () => const ManagementReport(),
    ),
    GetPage(
      name: Routes.groupReport,
      page: () => const Groupreport(),
    ),
    GetPage(
      name: Routes.groupOverViewReport,
      page: () => const Groupoverviewreport(),
    ),
    GetPage(
      name: Routes.reportThinhCuong,
      page: () => const ReportThinhCuong(),
    ),

    GetPage(
      name: Routes.changeShiftsAdd,
      page: () => ChangeShiftsAddPage(
        listOptionModel: Get.arguments,
      ),
    ),

    GetPage(
      name: Routes.changeShiftsDetail,
      page: () {
        final arguments = Get.arguments as Map<String, dynamic>;
        return ChangeShiftsDetailPage(shiftId: arguments['id'] as int);
      },
    ),
    GetPage(
      name: Routes.approvePage,
      page: () => const ApprovePage(),
    ),
    GetPage(
      name: Routes.filterAssetPage,
      page: () => const FilterAssetPage(),
    ),
    GetPage(
      name: Routes.pdfViewerPage,
      page: () => PDFViewerPage(
        lesson: Get.arguments['lesson'],
        channelId: Get.arguments['channelId'],
      ),
    ),
    //===============================Tài sản==========================================>
    GetPage(
        name: Routes.assetManagementPage, page: () => AssetManagementPage()),

    GetPage(
        name: Routes.assetDashboardPage,
        page: () => const AssetDashboardPage()),
    GetPage(
        name: Routes.assetDetailDashboardPage,
        page: () => const AssetDetailDashboardPage()),

    GetPage(
      name: Routes.assetDashboardDetailPage,
      page: () => AssetDashboardDetailPage(
        unitId: Get.arguments['unitId'],
      ),
    ),
    GetPage(
        name: Routes.inventoryManagement,
        page: () => const InventoryManagement()),
    GetPage(
      name: Routes.inventoryDetail,
      page: () => const InventoryDetail(),
    ),
    GetPage(
      name: Routes.assetInventoryDetailList,
      page: () => const AssetInventoryDetailList(),
    ),

    GetPage(
      name: Routes.contentCulture,
      page: () => ContentCulture(culture: Get.arguments),
    ),

    GetPage(
      name: Routes.forgotPassword,
      page: () => const ForgotPasswordPage(),
    ),
    GetPage(
      name: Routes.resetPassword,
      page: () => const ResetPasswordPage(),
    ),

    GetPage(
      name: Routes.assetInventoryListLineScreen,
      page: () => const AssetInventoryListLineScreen(),
    ),
    GetPage(
      name: Routes.assetStatusUpdateScreen,
      page: () => const AssetStatusUpdateScreen(),
    ),

    GetPage(
      name: Routes.employeeProfilePage,
      page: () => const EmployeeProfilePage(),
    ),
    GetPage(
      name: Routes.extractionProfile,
      page: () => ExtractionProfile(),
    ),
    GetPage(
      name: Routes.jobDescription,
      page: () => JobDescription(),
    ),
    GetPage(
      name: Routes.workEfficiency,
      page: () => WorkEfficiency(),
    ),
    GetPage(
      name: Routes.workEfficiencyDetail,
      page: () => const WorkEfficiencyDetail(),
    ),
    GetPage(
      name: Routes.dailySalary,
      page: () => DailySalary(),
    ),
    GetPage(
      name: Routes.summaryInformation,
      page: () => const SummaryInformation(),
    ),
    GetPage(
      name: Routes.workHistory,
      page: () => WorkHistory(),
    ),
    GetPage(
      name: Routes.violationProcess,
      page: () => ViolationProcess(),
    ),
    GetPage(
      name: Routes.commendationProcess,
      page: () => CommendationProcess(),
    ),
    GetPage(
      name: Routes.violationRewardDetail,
      page: () => const ViolationRewardDetail(),
    ),
  ];
}

class Routes {
  static const splash = '/';
  static const login = '/login';

  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';

  static const changePassword = '/changePassword';
  static const notifications = '/notifications';
  static const news = '/news';
  static const humanResources = '/hr';
  static const organization = '/organization'; // sơ đồ tổ chức
  static const parentOrganizationPage =
      '/parentOrganizationPage'; // sơ đồ tổ chức cấp cha
  static const profile = '/profile';
  static const workReport = '/workReport';
  static const attendanceHistory = '/attendanceHistory';
  static const timeKeeping = '/timeKeeping';
  static const listInfo = '/list_info';
  static const culture = '/culture';
  static const report = '/report';
  static const reportThinhCuong = '/reportThinhCuong';
  static const video = '/video';
  static const training = '/training';
  static const course = '/course';
  static const exam = '/exam';
  static const examResult = '/exam_result';
  static const inOutHistory = '/in_out_history';
  static const editHistory = '/editHistory';
  static const editInOutPage = '/editInOutPage';
  static const inoutManager = '/inout_manager';
  static const requestInOutPage = '/requestInOutPage';
  static const myWorkManagement = '/myWorkManagement';
  static const detailMyWorkManagement = '/detailMyWorkManagement';
  static const projectPage = '/projectPage';
  static const createMyWorkPage = '/createMyWorkPage';

  static const filterAssetPage = '/filterAssetPage';
  static const payslip = '/payslip';
  static const payslipDetail = '/payslip_detail';
  static const overtime = '/overtime';
  static const overtimeAdd = '/overtime_add';
  static const overTimeDetail = '/overtime_detail';
  static const leaveRequest = '/leaveRequest';
  static const createLeaveRequest = '/createLeaveRequest';
  static const leaveRequestDetail = '/leaveRequestDetail';
  static const business = '/business';
  static const createBusiness = '/createBusiness';
  static const businessDetail = '/businessDetail';
  static const aiChat = '/ai_chat';
  static const checkInPage = '/checkInPage';
  static const faceCheckInLegacy = '/faceCheckInLegacy';
  static const home = '/home';
  static const account = '/account';
  static const paymentRequest = '/paymentRequest';
  static const main = '/main';
  static const rpAsset = '/rpAsset';
  static const dtAssetRp = '/dtAssetRp';
  static const workRp = '/workRp';
  static const maintenanceRp = '/maintenanceRp';
  static const as = '/as';
  static const expense = '/expense';
  static const inspect = '/inspect';
  static const scheduledMaintenance = '/scheduledMaintenance';
  static const requestReport = '/requestReport';
  static const detailRequestPage = '/detailRequestPage';
  static const approvePage = '/approvePage';

  static const purchaseRequestPage = '/PurchaseRequestPage';
  static const purchaseCreatePage = '/purchaseCreatePage';
  static const purchaseDetailPage = '/purchaseDetailPage';
  static const maintenanceDetailPage = '/maintenanceDetailPage';
  static const commonBase64Viewer = '/commonBase64Viewer';

  static const productPurchaseListPage = '/productPurchaseListPage';
  static const productPurchaseCreatePage = '/productPurchaseCreatePage';
  static const productPurchaseDetailPage = '/productPurchaseDetailPage';
  static const managementReport = '/managementReport';
  static const groupReport = '/groupReport';
  static const groupOverViewReport = '/groupOverViewReport';
  static const changeShiftsPage = '/changeShiftsPage';
  static const changeShiftsAdd = '/changeShiftsAdd';
  static const changeShiftsDetail = '/changeShiftsDetail';

  static const pdfViewerPage = '/pdfViewerPage';
  static const contentCulture = '/contentCulture';

  // Thong tin nhan vien
  static const employeeProfilePage = '/employeeProfilePage';
  static const extractionProfile = '/extractionProfile';
  static const workEfficiency = '/workEfficiency';
  static const workEfficiencyDetail = '/workEfficiencyDetail';
  static const dailySalary = '/dailySalary';
  static const summaryInformation = '/summaryInformation';
  static const jobDescription = '/jobDescription';
  static const workHistory = '/workHistory';
  static const violationProcess = '/violationProcess';
  static const violationRewardDetail = '/violationRewardDetail';
  static const commendationProcess = '/commendationProcess';
  //Tài sản
  static const assetDashboardPage = '/assetDashboardPage';
  static const assetDetailDashboardPage = '/assetDetailDashboardPage';
  static const assetDashboardDetailPage = '/assetDashboardDetailPage';
  static const assetPage = '/assetPage';
  static const assetManagementPage = '/assetManagementPage';
  static const assetDetailPage = '/assetDetailPage';
  static const addNewAssets = '/addNewAssets';
  static const assetUptimePage = '/assetUptimePage';
  static const assetUptimeDetailPage = '/assetUptimeDetailPage';
  static const assetMaintenancePage = '/assetMaintenancePage';
  static const scanQr = '/scanQr';
  static const addMaintenancePage = '/addMaintenancePage';
  static const assignWorkPage = '/assignWorkPage';
  static const workDetailPage = '/workDetailPage';
  static const inventoryManagement = '/inventoryManagement';
  static const inventoryDetail = '/inventoryDetail';
  static const assetInventoryDetailList = '/assetInventoryDetailList';
  static const assetInventoryListLineScreen = '/assetInventoryListLineScreen';
  static const assetStatusUpdateScreen = '/assetStatusUpdateScreen';
}
