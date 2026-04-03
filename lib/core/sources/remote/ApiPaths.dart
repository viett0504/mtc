/// API endpoint paths constants
abstract class ApiPaths {
  // Authentication
  static const String authen = '/api/jwt/oauth/token';
  static const String forgotPassword = '/api/create_forgot_password_req';
  static const String resetPassword = '/api/tc_reset_password';
  static const String changePassword = '/api/res.users/change_password';

  // User & Employee
  static const String employee = '/api/hr.employee';
  static String employeeById(int id) => '/api/hr.employee/$id';
  static const String internalUsers = '/hrm/api/internal_users';
  static const String partners = '/hrm/api/partners';
  static const String users = '/api/res.users';
  static const String jobDescription = '/hrm/api/employee/job_description';
  static const String currentWage = '/hrm/api/current_wage';

  // Notification
  static const String notification = '/api/partner.notify.history';
  static String notificationById(int id) => '/api/partner.notify.history/$id';

  // Attendance & Time Keeping
  static const String inOutHistories = '/hrm/attendance/get_list';
  static const String approvalRequest = '/api/approval.request';
  static const String timeKeeping = '/hrm/api/hr.attendance.calendar/get_calendar';
  static const String timeKeepingDetail = '/hrm/api/hr.attendance.calendar/get_calendar_day';
  static const String timeWork = '/object/hr.attendance/get_attendance_status_by_planning_slot_multi_days';
  static const String listTimeKeepingDetail = '/hrm/api/hr.attendance.calendar/get_range_date_details';
  static const String userAttendance = '/api/user.attendance';

  // Attendance Request (InOut)
  static const String adjustmentTime = '/api/hr.adjustment.time';
  static String adjustmentTimeById(int id) => '/api/hr.adjustment.time/$id';
  static String adjustmentTimeApprove(int id) => '/object/hr.adjustment.time/$id/action_approve';
  static String adjustmentTimeRefuse(int id) => '/object/hr.adjustment.time/$id/action_refuse';
  static String adjustmentTimeCancel(int id) => '/object/hr.adjustment.time/$id/action_cancel';
  static String adjustmentTimeSend(int id) => '/object/hr.adjustment.time/$id/action_send';
  static const String managerApproveHistoryAttendance = '/hrm/api/manager_approve_history_attendance_request';

  // Overtime
  static const String createOvertimeRequest = '/hrm/api/create_request_ot';
  static const String myOvertime = '/hrm/api/my_request_ot';
  static const String managerApproveOT = '/hrm/api/manager_approve_ot_request';
  static const String managerHistoryApprovedOT = '/hrm/api/manager_approve_history_ot_request';
  static String overtimeDetail(int id) => '/hrm/api/detail_ot_request/$id';
  static const String overtimeTypes = 'object/hr.overtime.type/get_overtime_type';

  // Leave
  static const String leave = '/api/hr.leave';
  static String leaveById(int id) => '/api/hr.leave/$id';
  static String leaveDetailed(int id) => '/v1/hrm/api/hr.leave/$id/detailed';
  static const String leaveSpecify = '/hrm/api/hr.leave/specify_time';
  static const String leaveApprover = '/hrm/api/hr.leave/get_approver';
  static const String leaveTypes = '/object/hr.leave.type/get_leave_type';
  static const String leaveV1Types = '/v1/hrm/api/leave_types';
  static const String needApprovedLeave = '/hrm/api/hr.leave/need_approved';
  static const String managerHistoryLeave = '/hrm/api/hr.leave/manager_history';
  static String leaveCancelAndRemove(int id) => '/object/hr.leave/$id/action_cancel_and_remove';
  static String deleteLeave(int id) => '/v1/hrm/api/hr.leave/$id/delete';
  static String leaveApprove(int id) => '/hrm/object/hr.leave/$id/approve';
  static String leaveRefuse(int id) => '/hrm/object/hr.leave/$id/refuse';
  static String leaveCancel(int id) => '/object/hr.leave/$id/action_cancel';
  static const String leaveBalance = '/api/leave_balance';

  // Business Trip
  static const String myBusinessTrip = '/hrm/api/my_request_biztrip';
  static const String managerApproveBusinessTrip = '/hrm/api/manager_approve_biztrip_request';
  static const String managerHistoryBusinessTrip = '/hrm/api/manager_approve_history_biztrip_request';
  static const String createBusinessTrip = '/hrm/api/create_request_biztrip';

  // Business Trip V2
  static const String businessTripLocations = '/v1/hrm/api/locations';
  static const String businessTripTransports = '/v1/hrm/api/transports';
  static const String businessTripList = '/v1/hrm/api/hr.leave/list';
  static const String myBusinessTripRequests = '/v1/hrm/api/hr.leave/my_requests';
  static const String createBusinessTripV2 = '/v1/hrm/api/hr.leave/create';
  static String businessTripDetailV2(int id) => '/v1/hrm/api/hr.leave/$id/detailed';
  static String businessTripApprove(int id) => '/hrm/object/hr.leave/$id/approve';
  static String businessTripRefuse(int id) => '/hrm/object/hr.leave/$id/refuse';
  static String businessTripCancel(int id) => '/object/hr.leave/$id/action_cancel';

  // Organization Chart
  static const String orgChart = '/api/v1/org_chart';
  static const String orgChartParent = '/api/v1/org_chart/parent';

  // Payslip
  static const String payslipToday = 'payslip/today';
  static const String payslip = '/api/hr.payslip';
  static String payslipDetail(int id) => '/api/hr.payslip/$id';

  // AI Chat
  static const String aiGetMyBot = '/vigo_ai/api/chat/get_my_bot';
  static const String aiChatWithBot = '/vigo_ai/api/chat/chat_with_my_bot';

  // Blog & Slide
  static const String slideChannel = '/api/slide.channel';
  static const String blogList = '/api/blog.blog';
  static const String blogPost = '/api/blog.post';
  static String blogPostDetail(int id) => '/api/blog.post/$id';

  // Course & Learning
  static const String courses = '/hrm/api/courses';
  static String courseDetail(int id) => '/hrm/api/courses/$id';
  static String courseEnroll(int id) => '/hrm/api/courses/$id/enroll';
  static String courseVideoProgress(int id) => '/hrm/api/courses/lesson/$id/video_progress';
  static String lessonQuiz(int id) => '/hrm/api/courses/lesson_quiz/$id';
  static String courseQuizRandom(int id) => '/hrm/api/courses/$id/quiz';
  static String quizById(int id) => '/hrm/api/v1/quiz/$id';
  static String lessonDetail(int id) => '/hrm/api/lessons/$id';
  static const String quizSubmit = '/hrm/api/v1/quiz/submit';

  // Approval Request Actions
  static String approvalRequestValidate(int id) => '/object/approval.request/$id/action_validate';
  static String approvalRequestRefuse(int id) => '/object/approval.request/$id/api_action_refuse';
  static String approvalRequestCancel(int id) => '/object/approval.request/$id/action_cancel_reason';

  // Project & Task Management
  static const String projects = '/hrm/api/project_projects';
  static const String myTasks = '/hrm/api/my_tasks';
  static const String projectTasks = '/hrm/api/project_tasks';
  static const String employeeMyTasks = 'hrm/api/employee/my_tasks';
  static const String detailTask = '/hrm/api/detail_task';
  static const String projectTask = '/hrm/api/project_task';

  // Asset Management
  static const String assetCreate = '/odoo15/call_odoo16_asset_create';
  static const String assetSearch = '/odoo15/call_odoo16_asset_search';
  static String assetDetail(int id) => '/odoo15/call_odoo16_asset_detail/$id';
  static const String assetScanQr = '/odoo15/call_odoo16_asset_scan_qr';
  static const String assetListWithOperatingHours = '/odoo15/call_odoo16_list_with_operating_hours';
  static const String assetSearchWithOperatingHours = '/odoo15/call_odoo16_asset_search_with_operating_hours';
  static String assetUpdate(int id) => '/odoo15/call_odoo16_asset_update/$id';
  static const String assetsMaintenance = '/hrm/api/assets_maintenance';
  static const String assetsByKeyword = '/hrm/api/assets/report/assets';
  static const String assetLocations = '/odoo15/call_odoo16_vi_tri_id';
  static const String assetOwnerUnit = '/odoo15/call_odoo16_don_vi_so_huu_id';
  static const String assetGroupTypes = '/odoo15/call_odoo16_parent_id';
  static const String assetStatistic = '/odoo15/call_odoo16_total_asset';
  static const String assetInfoUnit = '/odoo15/call_odoo16_info_unit';

  // Asset Maintenance
  static const String maintenanceRequest = '/hrm/api/assets/maintenance_request';
  static const String maintenanceRequestDetail = '/hrm/api/assets/maintenance_request_detail';
  static const String maintenanceWorkRequest = '/hrm/api/assets/maintenance_work_request';

  // Asset Inventory
  static const String assetInventorySheets = 'odoo15/call_odoo16_search_asset_inventory_sheet';
  static String assetInventorySheetDetail(int id) => 'odoo15/call_odoo16_asset_inventory_sheet_get/$id';
  static String assetInventoryListLine(int id) => 'odoo15/call_odoo16_asset_inventory_sheet_lines/$id';
  static String assetInventoryScanQr(int id) => 'odoo15/call_odoo16_asset_inventory_scan_qr/$id';
  static String assetInventoryUpdateStatus(int id) => 'odoo15/call_odoo16_asset_inventory_update_status/$id';

  // Asset Reports
  static const String assetReportExpense = '/hrm/api/assets/report/expense';
  static const String assetReportRegularMaintenance = '/hrm/api/assets/report/regular_maintenance';
  static const String assetReportCheck = '/hrm/api/assets/report/check';
  static const String assetReportRequest = '/hrm/api/assets/report/request';
  static const String assetReportEfficiency = '/hrm/api/assets/report/efficiency';

  // Payment Request
  static const String paymentRequests = '/hrm/api/payment_requests';
  static const String paymentRequestsStatus = '/hrm/api/payment_requests/status';
  static const String paymentRequestsCompanies = '/hrm/api/payment_requests/companies';
  static const String paymentRequestsDetails = '/hrm/api/payment_requests_details';
  static const String paymentApprovedV2 = '/hrm/api/payment_approved_v2';
  static const String paymentApprovedMultiple = '/hrm/api/payment_approved_multiple';
  static const String paymentApprovalRefuse = '/hrm/api/approval_request/action_refuse';

  // Attachment
  static const String attachment = '/api/ir.attachment';

  // Department
  static const String department = '/public/api/hr.department';

  // Purchase Request (Asset)
  static const String myApprovalRequest = '/asset/api/my_approval_request';
  static const String assetApprovalRequest = '/asset/api/approval_request';
  static String assetApprovalDetail(int id) => '/asset/api/approval.request/$id';
  static String assetApprovalApprove(int id) => '/asset/object/approval.request/$id/action_approve';
  static String assetApprovalReject(int id) => '/asset/object/approval.request/$id/action_refuse_reason';
  static String assetApprovalCancel(int id) => '/asset/object/approval.request/$id/action_cancel_reason';

  // Purchase Request (Product)
  static const String myPurchaseRequest = '/product/api/my_approval_request';
  static const String purchaseApprovalList = '/product/api/approval_request';
  static String purchaseRequestDetail(int id) => '/product/api/approval.request/$id';
  static String purchaseRequestApprove(int id) => '/product/object/approval.request/$id/action_approve';
  static String purchaseRequestReject(int id) => '/product/object/approval.request/$id/action_refuse_reason';
  static String purchaseRequestCancel(int id) => '/product/object/approval.request/$id/action_cancel_reason';
  static const String createPurchaseRequest = '/product/api/approval.request';

  // Antaxi Report
  static const String antaxiMobileReport = '/antaxi/qt_report_mobile';

  // Shift Management
  static const String proposedShifts = '/hrm/api/approval_request/proposed_shift';
  static const String proposedShiftDetail = '/hrm/api/approval_request/proposed_shift_detail';
  static const String availableShifts = '/hrm/api/approval_request/shift';
  static const String refuseShift = '/hrm/api/approval_request/proposed_shift/refuse';
  static const String refuseShiftRequest = '/hrm/object/approval_request/action_refuse';
  static String deleteShift(int id) => '/approval_request/object/approval.request/$id/action_cancel';
  static String approveShift(int id) => '/approval_request/object/approval.request/$id/action_validate';

  // Face Recognition
  static const String imageFace = '/api/image_face';
}
