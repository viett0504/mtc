import 'package:base_getx/config/injection/injection.dart';
import 'package:base_getx/config/network/dio_manager.dart';
import 'package:base_getx/core/constants/app_constants.dart';
import 'package:base_getx/core/models/add_assets/add_assets_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_activity_chart_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_maintenance.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_statistic_model.dart';
import 'package:base_getx/core/models/asset_dashboard/asset_unit_model.dart';
import 'package:base_getx/core/models/asset_dashboard/dashboard_activity.dart';
import 'package:base_getx/core/models/blog/blog.dart';
import 'package:base_getx/core/models/business/business.dart';
import 'package:base_getx/core/models/business/business_v2/business_model.dart';
import 'package:base_getx/core/models/business/business_v2/business_trip_category.dart';
import 'package:base_getx/core/models/business/business_v2/detail_business_model.dart';
import 'package:base_getx/core/models/business/business_v2/list_data_common.dart';
import 'package:base_getx/core/models/business/business_v2/location_model.dart';
import 'package:base_getx/core/models/business/business_v2/transport_model.dart';
import 'package:base_getx/core/models/employee_profile/assessment_model.dart';
import 'package:base_getx/core/models/employee_profile/discipline_model.dart';
import 'package:base_getx/core/models/employee_profile/employee_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/extract_profile_model.dart';
import 'package:base_getx/core/models/employee_profile/job_description_model.dart';
import 'package:base_getx/core/models/employee_profile/reward_model.dart';
import 'package:base_getx/core/models/employee_profile/work_history_model.dart';
import 'package:base_getx/core/models/filter_asset/list_filter_asset_model.dart';
import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/core/models/image_face/face_response.dart';
import 'package:base_getx/core/models/leave/leave.dart';
import 'package:base_getx/core/models/leave_balance/leave_balance_model.dart';
import 'package:base_getx/core/models/leave_type/leave_type.dart';
import 'package:base_getx/core/models/list_data/list_data.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_detail_model.dart';
import 'package:base_getx/core/models/maintenance_request/maintenance_request_model.dart';
import 'package:base_getx/core/models/models.dart';
import 'package:base_getx/core/models/notification/notification_model.dart';
import 'package:base_getx/core/models/overtime/overtime.dart';
import 'package:base_getx/core/models/payslip/payslip.dart';
import 'package:base_getx/core/models/payslip/payslip_detail/payslip.dart';
import 'package:base_getx/core/models/proposed_shift/proposed_shift_detail_model.dart';
import 'package:base_getx/core/models/response_data/response_data.dart';
import 'package:base_getx/core/models/slide/slide.dart';
import 'package:base_getx/core/models/success/success.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping.dart';
import 'package:base_getx/core/models/time_keeping/time_keeping_v2/attendance_response.dart';
import 'package:base_getx/core/models/work_management/task_work/update_task_model_request.dart';
import 'package:base_getx/core/models/work_management/task_work/update_task_response_model.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/error_logger.dart';
import 'package:retrofit/http.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: '', parser: Parser.JsonSerializable)
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl, ParseErrorLogger? errorLogger}) =
      _ApiService;

  static ApiService call({
    bool showDefaultError = true,
    bool allowLog = true,
    bool dismissLoading = true,
  }) {
    if (Injection.locator.isRegistered<ApiService>()) {
      return Injection.locator<ApiService>();
    }
    return ApiService(
      DioManager.getDio(
        showDefaultError: showDefaultError,
        dismissLoading: dismissLoading,
      ),
    );
  }

  @POST(AppConstants.authenApi)
  @MultiPart()
  Future<UserLogin> login(
    @Part(name: 'login') String username,
    @Part(name: 'password') String password,
    @Part(name: 'db') String db, {
    @Part(name: 'device_token') String? deviceToken,
    @Part(name: 'device_info') String? deviceInfo,
    @Part(name: 'os') String? os,
    @Part(name: 'os_version') String? osVersion,
    @Part(name: 'device_name') String? deviceName,
    @Part(name: 'model') String? model,
  });

  @POST("/api/create_forgot_password_req")
  Future<dynamic> requestForgotPassword(
    @Body() Map<String, dynamic> json,
  );

  @POST("/api/tc_reset_password")
  Future<dynamic> resetPassword(
    @Body() Map<String, dynamic> json,
  );

  @POST('/api/res.users/change_password')
  @FormUrlEncoded()
  Future<dynamic> changePassword(
    @Field('c_pass') String currentPassword,
    @Field('n_pass') String newPassword,
    @Field('conf_pass') String confirmPassword,
    @Field('db') String db,
  );

  @GET('/api/hr.employee/{id}')
  Future<User> getUserInfo(
    @Path('id') int id,
    @Query('query') String query,
  );

  @GET('/api/hr.employee')
  Future<ListData<User>> getUserManager(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/api/partner.notify.history')
  Future<ListData<NotificationModel>> getNotification(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @PUT('/api/partner.notify.history/{id}')
  Future<void> markNotificationViewed(
    @Path("id") int id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/hrm/attendance/get_list')
  Future<ListData<InOut>> getInOutHistories(
    @Query('employee_id') int userId,
    @Query('start_date') String startDate,
    @Query('end_date') String endDate,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @POST('/api/approval.request')
  Future<dynamic> postRequestEditInOut(@Body() Map<String, dynamic> json);

  @GET('/api/approval.request')
  Future<ListData<InOutRequest>> getInOutRequest(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @POST('/hrm/api/create_request_ot')
  Future<ResponseData<dynamic>> postOTCreate(@Body() Map<String, dynamic> json);

  @POST('/hrm/api/hr.attendance.calendar/get_calendar')
  Future<ResponseData<List<TimeKeeping>>> getTimeKeeping(
    @Body() Map<String, dynamic> json,
  );

  @POST('/hrm/api/hr.attendance.calendar/get_calendar_day')
  Future<ResponseData<TimeKeepingDetail>> getTimeKeepingDetail(
    @Body() Map<String, dynamic> json,
  );

  @POST(
    '/object/hr.attendance/get_attendance_status_by_planning_slot_multi_days',
  )
  Future<AttendanceResponse> getTimeWork(
    @Body() Map<String, dynamic> json,
  );

  @POST('/hrm/api/hr.attendance.calendar/get_range_date_details')
  Future<ResponseData<List<TimeKeepingDetail>>> getListTimeKeepingDetail(
    @Body() Map<String, dynamic> json,
  );

  @GET('/hrm/api/my_request_ot')
  Future<ListData<OverTime>> getOverTime(
    @Query('filter') String? filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/hrm/api/manager_approve_ot_request')
  Future<ListData<OverTime>> getManagerApproveOT(
    @Query('filter') String? filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/hrm/api/manager_approve_history_ot_request')
  Future<ListData<OverTime>> getManagerHistoryApprovedOT(
    @Query('my_state') String? myState,
    @Query('filter') String? filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @POST('/hrm/api/hr.leave/specify_time')
  Future<ResponseData<dynamic>> createLeaveSpecify(
    @Body() Map<String, dynamic> json,
  );

  @POST('/api/hr.leave')
  Future<ResponseData<dynamic>> createLeaveRequest(
    @Body() Map<String, dynamic> json,
  );

  @POST('/hrm/api/hr.leave/get_approver')
  Future<ResponseData<dynamic>> getApprover(
    @Body() Map<String, dynamic> json,
  );

  @POST('/object/hr.leave.type/get_leave_type')
  Future<ListData<LeaveType>> getLeaveType(
    @Body() Map<String, dynamic> json,
  );

  @GET('/api/hr.leave')
  Future<ListData<Leave>> getLeaveList(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @POST('/object/hr.leave/{id}/action_cancel_and_remove')
  Future<ResponseData<dynamic>> actionCancelLeave(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @DELETE('/v1/hrm/api/hr.leave/{id}/delete')
  Future<ResponseData<dynamic>> deleteTrainingWorkFromHome(@Path('id') int id);

  @GET('/hrm/api/hr.leave/need_approved')
  Future<ListData<Leave>> getNeedApprovedLeave(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/hrm/api/hr.leave/manager_history')
  Future<ListData<Leave>> getHistoryApproved(
    @Query('my_state') String? myState,
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/hrm/api/my_request_biztrip')
  Future<ListData<Business>> getBusinessList(
    @Query('filter') String? filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/hrm/api/manager_approve_biztrip_request')
  Future<ListData<Business>> getManagerApproveBusiness(
    @Query('filter') String? filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/hrm/api/manager_approve_history_biztrip_request')
  Future<ListData<Business>> getManagerHistoryBusiness(
    @Query('my_state') String? myState,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @POST('/hrm/api/create_request_biztrip')
  Future<ResponseData<dynamic>> createBusiness(
    @Body() Map<String, dynamic> json,
  );

  @GET('/api/v1/org_chart')
  Future<GraphResponse> getGraphDataCustom({
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('offset') int? offset,
    @Query('employee_id') int? employeeId,
  });

  @GET('/api/v1/org_chart/parent')
  Future<GraphResponse> getGraphDataCustomParent({
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('offset') int? offset,
  });

  @GET('/hrm/api/employee/job_description')
  Future<dynamic> getJobDescription(
    @Query('employee_id') int? employeeId,
  );

  @GET('/hrm/api/hr.leave/{id}')
  Future<LeaveDetail> getLeaveDetail(
    @Path('id') int id,
  );

  @GET('payslip/today')
  Future<dynamic> getPayslipToDay(
    @Query('employee_id') int employeeId,
  );

  @GET('/hrm/api/current_wage')
  Future<dynamic> getCurrentWage();

  @GET('/api/hr.payslip')
  Future<ListData<Payslip>> getPayslip(
    @Query('query') String query,
    @Query('filter') String? filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/api/hr.payslip/{id}')
  Future<PayslipDetail> getDetailPayslip(
    @Path('id') int id,
    @Query('query') String query,
  );

  @GET('/v1/hrm/api/hr.leave/{id}/detailed')
  Future<LeaveDetailResponse> getBusinessDetail(
    @Path('id') int id,
  );

  @POST('/vigo_ai/api/chat/get_my_bot')
  Future<ResponseData<dynamic>> getAIMessages(
    @Body() Map<String, dynamic> json,
  );

  @POST('/vigo_ai/api/chat/chat_with_my_bot')
  Future<ResponseData<dynamic>> postMessage(@Body() Map<String, dynamic> json);

  @GET('/api/slide.channel')
  Future<ListData<SlideChannel>> getListSlide(
    @Query('query') String query,
    @Query('filter') String? filter,
  );

  @GET('/api/blog.blog')
  Future<ListData<IdName>> getListBlog(
    @Query('query') String query,
  );

  @GET('/api/blog.post/{id}')
  Future<Blog> getBlogDetail(
    @Path('id') int id,
    @Query('query') String query,
  );

  @GET('/api/blog.post')
  Future<ListData<Blog>> getBlogPost(
    @Query('query') String query,
    @Query('filter') String filter, {
    @Query('page') int? page,
    @Query('page_size') int? size,
  });

  @GET('/hrm/api/courses')
  Future<Success<List<CourseDetail>>> getListCourse();

  @GET('/hrm/api/courses/{id}')
  Future<Success<CourseDetail>> getCourseDetail(
    @Path('id') int id,
  );

  @POST('/hrm/api/courses/{id}/enroll')
  Future<Success<dynamic>> joinCourse(
    @Path('id') int id,
  );

  @POST('/hrm/api/courses/lesson/{id}/video_progress')
  Future<Success<dynamic>> updateTimeVideo(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @GET('/hrm/api/courses/lesson_quiz/{id}')
  Future<Success<ListQuiz>> getLessonQuiz(
    @Path('id') int id,
  );

  @GET('/hrm/api/courses/{id}/quiz')
  Future<Success<ListQuiz>> getLessonQuizRandom(
    @Path('id') int id,
  );

  @GET('/hrm/api/v1/quiz/{id}')
  Future<Success<ListQuiz>> getListQuiz(
    @Path('id') int id,
  );

  @GET('/hrm/api/lessons/{id}')
  Future<Success<LessonDetail>> getLessonDetail(
    @Path('id') int id,
  );

  @POST('/hrm/object/hr.leave/{id}/approve')
  Future<ResponseData<bool?>> approveLeave(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @POST('/hrm/object/hr.leave/{id}/refuse')
  Future<ResponseData<dynamic>> refuseLeave(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @POST('/object/hr.leave/{id}/action_cancel')
  Future<ResponseData<dynamic>> cancelLeave(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @POST('/object/hr.adjustment.time/{id}/action_approve')
  Future<ResponseData<dynamic>> approveRequestTime(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @POST('/object/approval.request/{id}/action_validate')
  Future<ResponseData<dynamic>> approveRequest(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @POST('/object/approval.request/{id}/api_action_refuse')
  Future<ResponseData<dynamic>> refuseRequest(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @POST('/object/approval.request/{id}/action_cancel_reason')
  Future<ResponseData<dynamic>> cancelRequest(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @POST('/object/hr.adjustment.time/{id}/action_cancel')
  Future<ResponseData<dynamic>> cancelRequestInOut(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @GET('/hrm/api/detail_ot_request/{id}')
  Future<ApprovalRequest> getOvertimeDetail(
    @Path('id') int id,
  );

  @GET('/api/hr.adjustment.time')
  Future<ListData<MyInOutRequest>> getMyInOutRequest(
    @Query('query') String? query,
    @Query('filter') String? filter,
    @Query('order') String? order,
    @Query('page') int page,
    @Query('page_size') int size,
    // @Query('attachment_url') String attachmentUrl,
  );

  @GET('/hrm/api/manager_approve_history_attendance_request')
  Future<ListData<MyInOutRequest>> getInOutManagerHistory(
    @Query('my_state') String state,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @POST('/object/hr.adjustment.time/{id}/action_refuse')
  Future<ResponseData<dynamic>> refuseInOutRequest(
    @Path('id') int id,
    @Body() Map<String, dynamic> json,
  );

  @POST('/hrm/api/v1/quiz/submit')
  Future<ResponseData<Success<dynamic>>> submitQuiz(
    @Body() Map<String, dynamic> json,
  );

  @GET('/hrm/api/internal_users')
  Future<dynamic> getUser(
    @Query('keyword') String keyword,
    @Query('system_registry_id') int systemRegisryId,
  );

  @GET('/hrm/api/partners')
  Future<dynamic> getPartner(
    @Query('keyword') String keyword,
    @Query('system_registry_id') int systemRegisryId,
  );

  @GET('/hrm/api/project_projects')
  Future<dynamic> getProject();

  @GET('/hrm/api/my_tasks')
  Future<dynamic> getMyTask(@Queries() Map<String, dynamic> query);

  @GET('/hrm/api/project_tasks')
  Future<dynamic> getTaskInProject(@Queries() Map<String, dynamic> query);

  @GET('hrm/api/employee/my_tasks')
  Future<dynamic> getTaskOtherUser(@Queries() Map<String, dynamic> query);

  @GET('/hrm/api/detail_task')
  Future<dynamic> getDetailTask(
    @Query('project_id') int projectId,
    @Query('task_id') int taskId,
    @Query('system_registry_id') int systemRegistryId,
  );

  @PUT('/hrm/api/project_task')
  Future<ResponseData<UpdateTaskResultModel>> updateTask(
    @Body() UpdateTaskRequestModel body,
  );

  @POST('/hrm/api/project_task')
  Future<dynamic> createTask(@Body() UpdateTaskRequestModel body);

  @POST('/odoo15/call_odoo16_asset_create')
  Future<dynamic> addAssets(@Body() AssetModel body);

  @GET('/hrm/api/assets/maintenance_request')
  Future<dynamic> maintenanceAssets({@Query('keyword') String? keyword});

  @GET('/hrm/api/assets/maintenance_request')
  Future<dynamic> maintenanceRequest();

  @POST('/hrm/api/assets/maintenance_request')
  Future creatMaintenanceRequest(
    @Query('system_registry_id') int systemRegistryId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/odoo15/call_odoo16_asset_search')
  Future<dynamic> listAssets(@Body() Map<String, dynamic> body);

  @POST('/odoo15/call_odoo16_asset_search')
  Future<dynamic> searchAssets(@Body() Map<String, dynamic> body);

  @GET('/odoo15/call_odoo16_asset_detail/{id}')
  Future<dynamic> getAssetDetailById(@Path('id') int id);

  @POST('/odoo15/call_odoo16_asset_scan_qr')
  Future<dynamic> findAssetByQr(@Body() Map<String, dynamic> requestBody);

  @POST('/odoo15/call_odoo16_list_with_operating_hours')
  Future<dynamic> listAssetTime(@Body() Map<String, dynamic> requestBody);

  @POST('/odoo15/call_odoo16_asset_search_with_operating_hours')
  Future<dynamic> searchAssetTime(@Body() Map<String, dynamic> requestBody);

  @POST('/odoo15/call_odoo16_asset_update/{id}')
  Future<dynamic> updateAssetTime(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/hrm/api/assets_maintenance')
  Future<dynamic> getAssetsMaintenance(
    @Query('keyword') String keyword,
    @Query('system_registry_id') int systemRegistryId,
  );

  @POST('/odoo15/call_odoo16_asset_maintenance_request_list')
  Future<dynamic> searchAssetsMaintenanceV2(@Body() Map<String, dynamic> body);

  @GET('/hrm/api/internal_users')
  Future<dynamic> searchUser(
    @Query('keyword') String keyword,
    @Query('system_registry_id') int systemRegistryId,
  );

  @POST('/odoo15/call_odoo16_user_id')
  Future<dynamic> searchUserV2(@Body() Map<String, dynamic> body);

  @GET('/hrm/api/payment_requests')
  Future<dynamic> listPaymentRequest(@Queries() Map<String, dynamic> query);

  @GET('/hrm/api/payment_requests/status')
  Future<dynamic> listStatus(@Queries() Map<String, dynamic> query);

  @GET('/hrm/api/payment_requests/companies')
  Future<dynamic> listCompanies(@Queries() Map<String, dynamic> query);

  // @GET('/hrm/api/assets/maintenance_request_detail')
  // Future<dynamic> maintenancesDetail({
  //   @Query('maintenance_request_id') required String maintenanceRequestId,
  // });

  @GET('/hrm/api/payment_requests_details')
  Future<dynamic> listPaymentDetailRequest(
      @Queries() Map<String, dynamic> query);

  @POST('/hrm/api/payment_approved_v2')
  Future<dynamic> updatePaymentApproved(
    @Body() Map<String, dynamic> body,
  );
  @POST('/hrm/api/payment_approved_multiple')
  Future<dynamic> multipleApproved(
    @Body() Map<String, dynamic> body,
  );

  @POST('/hrm/api/approval_request/action_refuse')
  Future<dynamic> actionPaymentRefuse(
    @Body() Map<String, dynamic> body,
  );

  // @PUT('/hrm/api/assets/maintenance_work_request')
  // Future<dynamic> updateMaintenanceWorkRequest(
  //   @Body() MaintenanceWorkRequest body,
  // );

  @PUT('/hrm/api/assets/maintenance_work_request')
  Future<dynamic> updateMaintenanceWorkRequest(
    @Body() Map<String, dynamic> body,
  );

  @POST('/odoo15/call_odoo16_update_maintenance_work_request/{id}')
  Future<dynamic> updateMaintenanceWorkRequestV2(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/ir.attachment')
  Future<dynamic> createAttachmentInOut(
    @Body() Map<String, dynamic> requestBody,
  );

  //tạo phiếu sửa công
  @POST('/api/hr.adjustment.time')
  Future<dynamic> createInOut(@Body() Map<String, dynamic> requestBody);

  //tạo phiếu sửa công
  @POST('/object/hr.adjustment.time/{id}/action_send')
  Future<dynamic> actionSend(
    @Path('id') int id,
    @Body() Map<String, dynamic> requestBody,
  );

  @GET('/api/user.attendance')
  Future<dynamic> listAttendance(@Queries() Map<String, dynamic> query);

  @POST('/api/leave_balance')
  Future<LeaveBalanceModel> leaveBalance(
    @Body() Map<String, dynamic> body,
  );

  //Đề xuất mua hàng
  @GET('/asset/api/my_approval_request')
  Future<dynamic> listMyApprovalRequest(
    @Query('query') int query,
    @Query('filter') int filter,
  );

  //Đề xuất mua hàng
  @GET('/asset/api/my_approval_request')
  Future<dynamic> listMyPurchaseRequest(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/asset/api/approval_request')
  Future<dynamic> listPurchaseRequest(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/public/api/hr.department')
  Future<dynamic> getDepartment(
    @Query('query') String query,
    @Query('filter') String filter,
  );

  @GET('/asset/api/approval.request/{id}')
  Future<dynamic> detailPurchaseRequest(
    @Path('id') int id,
    @Query('query') String query,
    @Query('filter') String filter,
  );

  @POST('/asset/object/approval.request/{id}/action_approve')
  Future<dynamic> actionApprovePurchase(
    @Path('id') int id,
    @Body() Map<String, dynamic> requestBody,
  );

  @POST('/asset/object/approval.request/{id}/action_refuse_reason')
  Future<dynamic> actionRejectPurchase(
    @Path('id') int id,
    @Body() Map<String, dynamic> requestBody,
  );

  @POST('/asset/object/approval.request/{id}/action_cancel_reason')
  Future<dynamic> actionCancelPurchase(
    @Path('id') int id,
    @Body() Map<String, dynamic> requestBody,
  );

  @GET('/product/api/my_approval_request')
  Future<dynamic> getMyPurchaseRequests(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/product/api/approval_request')
  Future<dynamic> getPurchaseApprovalList(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  @GET('/product/api/approval.request/{id}')
  Future<dynamic> getPurchaseRequestDetail(
    @Path('id') int id,
    @Query('query') String query,
    @Query('filter') String filter,
  );

  @POST('/product/object/approval.request/{id}/action_approve')
  Future<dynamic> approvePurchaseRequest(
    @Path('id') int id,
    @Body() Map<String, dynamic> requestBody,
  );

  @POST('/product/object/approval.request/{id}/action_refuse_reason')
  Future<dynamic> rejectPurchaseRequest(
    @Path('id') int id,
    @Body() Map<String, dynamic> requestBody,
  );

  @POST('/product/object/approval.request/{id}/action_cancel_reason')
  Future<dynamic> cancelPurchaseRequest(
    @Path('id') int id,
    @Body() Map<String, dynamic> requestBody,
  );

  @POST('/product/api/approval.request')
  Future<dynamic> createPurchaseRequest(
    @Body() Map<String, dynamic> requestBody,
  );

  @GET('/hrm/api/assets/report/assets')
  Future<dynamic> getAssetsByKeyword(@Query('keyword') String keyword);

  @GET('/hrm/api/assets/report/expense')
  Future<dynamic> getExpense(
    @Queries() Map<String, dynamic> query,
  );

  @GET('/hrm/api/assets/report/regular_maintenance')
  Future<dynamic> getRegularMaintenanceByLocation(
    // @Query('location') int? location,
    @Queries() Map<String, dynamic> query,
  );

  @GET('/hrm/api/assets/report/check')
  Future<dynamic> getInspect(
    // @Query('unit') int? unit,
    @Queries() Map<String, dynamic> query,
  );

  @GET('/hrm/api/assets/report/request')
  Future<dynamic> getRequest(
    @Queries() Map<String, dynamic> query,
    // @Query('unit') int? unit,
    // @Query('location') int? location
  );

  @GET('/hrm/api/assets/report/efficiency')
  Future<dynamic> getMaintenance(
    @Queries() Map<String, dynamic> query,
  );

  @GET('/antaxi/qt_report_mobile')
  Future<dynamic> getAntaxiMobileReport(
    @Query('from_date') String? fromDate,
    @Query('to_date') String? toDate,
    @Query('type_report') String typeReport,
  );

  @GET('/v1/hrm/api/locations')
  Future<ListDataCommon<LocationModel>> getBusinessTripLocations();

  @GET('/v1/hrm/api/transports')
  Future<ListDataCommon<TransportModel>> getBusinessTransports();

  @GET('/v1/hrm/api/leave_types')
  Future<ListDataCommon<BusinessTripCategory>> getBusinessTripTypes();

  @GET('/v1/hrm/api/hr.leave/list')
  Future<ListDataCommon<BusinessModel>> getManagerApproveBusinessTrip(
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int pageSize,
  );

  @GET('/v1/hrm/api/hr.leave/my_requests')
  Future<ListDataCommon<BusinessModel>> getMyBusinessTripRequests(
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int pageSize,
  );

  @POST('/hrm/object/hr.leave/{id}/approve')
  Future<ResponseData<dynamic>> approveBusinessTrip(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/hrm/object/hr.leave/{id}/refuse')
  Future<ResponseData<dynamic>> refuseBusinessTrip(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/object/hr.leave/{id}/action_cancel')
  Future<ResponseData<dynamic>> cancelBusinessTrip(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/v1/hrm/api/hr.leave/{id}/detailed')
  Future<dynamic> getBusinessTripDetail(
    @Path('id') int id,
  );

  @POST('/v1/hrm/api/hr.leave/create')
  Future<dynamic> createBusinessTrip(
    @Body() Map<String, dynamic> body,
  );

  //
  // @GET('/hrm/api/approval_request/proposed_shift')
  // Future<ListData<ProposedShift>> getProposedShifts(
  //     @Query('user_is') String userIs,
  //     @Query('from_date') String fromDate,
  //     @Query('to_date') String toDate,
  //     @Query('status') String status,
  //     // @Query('page') int page,
  //     // @Query('page_size') int size,
  //     );
  @GET('/hrm/api/approval_request/proposed_shift')
  Future<dynamic> getProposedShifts(
    @Query('user_is') String userIs,
    @Query('from_date') String fromDate,
    @Query('to_date') String toDate,
    @Query('status') String status,
  );

  @GET('/hrm/api/approval_request/proposed_shift_detail')
  Future<List<ProposedShiftDetail>> getProposedShiftDetail(
    @Query('approval_request_id') int approvalRequestId,
  );

  @GET('/hrm/api/approval_request/shift')
  Future<dynamic> getAvailableShifts(
    @Queries() Map<String, dynamic> queries,
  );

  @POST('/hrm/api/approval_request/proposed_shift')
  Future<dynamic> createChangeShiftRequest(
    @Body() Map<String, dynamic> body,
  );

  @POST('/hrm/api/approval_request/proposed_shift/refuse')
  Future<dynamic> refuseShift(@Body() Map<String, dynamic> body);

  @POST('/hrm/object/approval_request/action_refuse')
  Future<dynamic> refuseShiftRequest(@Body() Map<String, dynamic> body);

  //
  // @POST('/approval_request/object/approval.request/{id}/action_cancel')
  // Future<dynamic> deleteShift(@Body() Map<String, dynamic> body);
  //
  // @POST('/approval_request/object/approval.request/{id}/action_validate')
  // Future<dynamic> approveShift(@Body() Map<String, dynamic> body);

  @POST('/approval_request/object/approval.request/{id}/action_cancel')
  Future<dynamic> deleteShift(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @POST('/approval_request/object/approval.request/{id}/action_validate')
  Future<dynamic> approveShift(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  /// tìm kiếm người duyệt
  @GET('/api/res.users')
  Future<ListData<User>> searchApprovers(
    @Query('query') String query,
    @Query('filter') String filter,
    @Query('page') int page,
    @Query('page_size') int size,
  );

  ///lấy ds các filter của tài sả

  @GET('/odoo15/call_odoo16_vi_tri_id')
  Future<ListFilterAssetModel> getAssetLocations();

  @POST('/api/image_face')
  Future<FaceRegistrationResponse> faceImage();

  ///lấy ds các filter của tài sả
  @GET('/odoo15/call_odoo16_don_vi_so_huu_id')
  Future<ListFilterAssetModel> getAssetOwnerUnit();

  @GET('/odoo15/call_odoo16_parent_id')
  Future<ListFilterAssetModel> getAssetGroupTypes();

//   Lấy thông số số lượng tài sản
  @GET('/odoo15/call_odoo16_total_asset')
  Future<AssetStatisticResponse> getAssetStatistic();

  @GET('/odoo15/call_odoo16_info_unit')
  Future<dynamic> getInfoUnit();

//Bảo trì
  @GET('/odoo15/call_odoo16_total_maintenance_request')
  Future<AssetStatisticMaintenanceResponse> getMaintenanceStatistic();

  @GET('/odoo15/call_odoo16_info_maintenance_request')
  Future<dynamic> getMaintenanceUnitList();

  @POST('/odoo15/call_odoo16_asset_search')
  Future<dynamic> listAssetsByUnitId(@Body() Map<String, dynamic> body);

  @POST('object/hr.overtime.type/get_overtime_type')
  Future<dynamic> getLeaveTypes(
    @Body() Map<String, dynamic> body,
  );

  @POST('odoo15/call_odoo16_total_approval_request')
  Future<AssetActivityChartResponse> getApprovalRequestSummary(
    @Body() Map<String, dynamic> body,
  );

  @POST('odoo15/call_odoo16_info_approval_request')
  Future<JsonRpcResponse<AssetActivityDashboardResult>> getApprovalRequestList(
    @Body() Map<String, dynamic> body,
  );

  //Kiểm kê tài sản ======================================================================///
  @POST('odoo15/call_odoo16_search_asset_inventory_sheet')
  Future<dynamic> getAssetInventorySheets(
    @Body() Map<String, dynamic> body,
  );

  @POST('odoo15/call_odoo16_asset_inventory_sheet_get/{id}')
  Future<dynamic> getAssetInventorySheetDetail(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @POST('odoo15/call_odoo16_asset_inventory_sheet_lines/{id}')
  Future<dynamic> getAssetInventoryListLine(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @POST('odoo15/call_odoo16_asset_inventory_scan_qr/{id}')
  Future<dynamic> scanAssetQrCode(
    @Path('id') int inventoryId,
    @Body() Map<String, dynamic> body,
  );

  @POST('odoo15/call_odoo16_asset_inventory_update_status/{id}')
  Future<dynamic> updateAssetStatus(
    @Path('id') int inventoryLineId,
    @Body() Map<String, dynamic> body,
  );
  @POST('odoo15/call_odoo16_asset_inventory_sheet/action_approve/{id}')
  Future<dynamic> approveAssetInventory(
    @Path('id') int inventoryLineId,
    @Body() Map<String, dynamic> body,
  );
  @POST('odoo15/call_odoo16_asset_inventory_sheet/action_reject/{id}')
  Future<dynamic> rejectAssetInventory(
    @Path('id') int inventoryLineId,
    @Body() Map<String, dynamic> body,
  );
  @POST('odoo15/call_odoo16_asset_inventory_sheet/action_done_inventory/{id}')
  Future<dynamic> submitAssetInventory(
    @Path('id') int inventoryLineId,
    @Body() Map<String, dynamic> body,
  );

  // Thong tin nhan su
  @POST('/api/v1/employees/info')
  Future<EmployeeInforResponse> getEmployeeInfo(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/employees/report')
  Future<EmployeeReport> getEmployeeReport(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/employees/assessments')
  Future<AssessmentModel> getAssessments(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/assessments/detail')
  Future<AssessmentDetailModel> getAssessmentDetail(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/employees/discipline')
  Future<DisciplineModel> getDiscipline(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/discipline/detail')
  Future<DisciplineDetailModel> getDisciplineDetail(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/employees/rewards')
  Future<RewardModel> getRewards(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/rewards/detail')
  Future<RewardDetailModel> getRewardDetail(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/employees/work-history')
  Future<WorkHistory> getWorkHistoryList(
    @Body() Map<String, dynamic> body,
  );
  @POST('/api/v1/employees/resume')
  Future<ExtractProfileModel> getExtractProfile(
    @Body() Map<String, dynamic> body,
  );
  @POST('api/v1/employees/job-description')
  Future<JobDescriptionModel> getJobDescriptionEmployee(
    @Body() Map<String, dynamic> body,
  );

  // Yeu cau bao tri
  @POST('/odoo15/call_odoo16_maintenance_request')
  Future<MaintenanceRequestModel> getMaintenanceRequestList(
    @Body() Map<String, dynamic> body,
  );
  @POST('/odoo15/call_odoo16_maintenance_request_detail/{id}')
  Future<MaintenanceRequestDetailModel> getMaintenanceRequestDetail(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,

      );
  @POST('/odoo15/call_odoo16_create_maintenance_request')
  Future<dynamic> createMaintenanceRequest(
    @Body() Map<String, dynamic> body,
  );

  @POST('/odoo15/call_odoo16_create_maintenance_work_request/{id}')
  Future<dynamic> createMaintenanceWorkRequest(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @GET('/odoo15/call_odoo16_asset_maintenance_team')
  Future<dynamic> getMaintenanceTeams();
}
