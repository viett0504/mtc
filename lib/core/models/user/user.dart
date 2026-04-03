import 'dart:convert';

import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:flutter/material.dart';

class User {
  int? id;
  String name;
  String? mobilePhone;
  IdName addressId;
  String? privateEmail;
  String? image1920;
  String? birthday;
  String? corpJoiningDate; //corp_joining_date
  String? firstContractDate;
  dynamic addressHomeId;
  String? identificationId;
  String? employeeType;
  String? placeOfBirth;
  String? gender;
  String? passportId;
  IdName? countryId;
  String? code;
  String? insuranceId;
  String? ethnicity;
  String? religion;
  String? regularAddress;
  String? dateIdentification;
  final int? userId;

  String? placeIdentification;
  IdName? jobId;
  IdName? departmentId;

  User({
    this.id = 0,
    this.name = '',
    this.mobilePhone = '',
    this.addressId = const IdName(),
    this.privateEmail = '',
    this.image1920 = '',
    this.birthday = '',
    this.firstContractDate = '',
    this.addressHomeId,
    this.identificationId = '',
    this.employeeType = '',
    this.placeOfBirth = '',
    this.gender = '',
    this.passportId = '',
    this.corpJoiningDate = '',
    this.countryId = const IdName(),
    this.code = '',
    this.userId = 0,
    this.insuranceId = '',
    this.ethnicity = '',
    this.religion = '',
    this.regularAddress = '',
    this.dateIdentification = '',
    this.placeIdentification = '',
    this.jobId = const IdName(),
    this.departmentId = const IdName(),
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      mobilePhone: json['mobile_phone'],
      addressId: json['address_id'] != null ? IdName.fromJson(json['address_id']) : const IdName(),
      privateEmail: json['work_email'],
      image1920: json['image_1920'],
      birthday: json['birthday'],
      firstContractDate: json['first_contract_date'],
      corpJoiningDate: json['corp_joining_date'],
      addressHomeId: json['address_home_id'],
      identificationId: json['identification_id'],
      employeeType: json['employee_type'],
      placeOfBirth: json['place_of_birth'],
      gender: json['gender'],
      userId: json['user_id'],
      passportId: json['passport_id'],
      countryId: json['country_id'] != null ? IdName.fromJson(json['country_id']) : const IdName(),
      code: json['code']?.toString(),
      insuranceId: json['insurance_id'],
      ethnicity: json['ethnicity'],
      religion: json['religion'],
      regularAddress: json['regular_address'],
      dateIdentification: json['date_identification'],
      placeIdentification: json['place_identification'],
      jobId: json['job_id'] != null ? IdName.fromJson(json['job_id']) : const IdName(),
      departmentId: json['department_id'] != null ? IdName.fromJson(json['department_id']) : const IdName(),
    );
  }
  User copyWith({
    int? id,
    String? name,
    String? mobilePhone,
    IdName? addressId,
    String? privateEmail,
    String? image1920,
    String? birthday,
    String? firstContractDate,
    dynamic addressHomeId,
    String? identificationId,
    String? employeeType,
    String? placeOfBirth,
    String? gender,
    String? passportId,
    String? corpJoiningDate,
    IdName? countryId,
    String? code,
    int? userId,
    String? insuranceId,
    String? ethnicity,
    String? religion,
    String? regularAddress,
    String? dateIdentification,
    String? placeIdentification,
    IdName? jobId,
    IdName? departmentId,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      mobilePhone: mobilePhone ?? this.mobilePhone,
      addressId: addressId ?? this.addressId,
      privateEmail: privateEmail ?? this.privateEmail,
      image1920: image1920 ?? this.image1920,
      birthday: birthday ?? this.birthday,
      firstContractDate: firstContractDate ?? this.firstContractDate,
      addressHomeId: addressHomeId ?? this.addressHomeId,
      corpJoiningDate: corpJoiningDate ?? this.corpJoiningDate,
      identificationId: identificationId ?? this.identificationId,
      employeeType: employeeType ?? this.employeeType,
      placeOfBirth: placeOfBirth ?? this.placeOfBirth,
      gender: gender ?? this.gender,
      passportId: passportId ?? this.passportId,
      countryId: countryId ?? this.countryId,
      userId: userId ?? this.userId,
      code: code ?? this.code,
      insuranceId: insuranceId ?? this.insuranceId,
      ethnicity: ethnicity ?? this.ethnicity,
      religion: religion ?? this.religion,
      regularAddress: regularAddress ?? this.regularAddress,
      dateIdentification: dateIdentification ?? this.dateIdentification,
      placeIdentification: placeIdentification ?? this.placeIdentification,
      jobId: jobId ?? this.jobId,
      departmentId: departmentId ?? this.departmentId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mobile_phone': mobilePhone,
        'address_id': addressId.toJson(),
        'work_email': privateEmail,
        'image_1920': image1920,
        'birthday': birthday,
        'first_contract_date': firstContractDate,
        'address_home_id': addressHomeId,
        'identification_id': identificationId,
        'employee_type': employeeType,
        'place_of_birth': placeOfBirth,
        'gender': gender,
        'passport_id': passportId,
        'country_id': countryId?.toJson(),
        'code': code,
        'insurance_id': insuranceId,
        'corp_joining_date': corpJoiningDate,
        'ethnicity': ethnicity,
        'religion': religion,
        'regular_address': regularAddress,
        'date_identification': dateIdentification,
        'place_identification': placeIdentification,
        'job_id': jobId?.toJson(),
        'department_id': departmentId?.toJson(),
      };

  EmployeeType get employee => switch (employeeType) {
        'employee' => EmployeeType.employee,
        'contractor' => EmployeeType.contractor,
        'freelance' => EmployeeType.freelance,
        'student' => EmployeeType.student,
        'trainee' => EmployeeType.trainee,
        _ => EmployeeType.employee,
      };

  String get address {
    try {
      return addressHomeId?['street'] ?? '';
    } catch (_) {
      return '';
    }
  }
}

class UserLogin {
  final int? uid;
  final int employeeId;
  final int partnerId;
  final String? name;
  final bool? registerFace;
  final String? jobId;
  final String? applyAllocationShift; //apply_allocation_shift

  final IdName? departmentId;
  final String? email;
  final String? joiningDate;
  final String? contractType;
  final int? companyId;
  final List<int>? companyIds;
  final String accessToken;
  final String? companyName;
  final String? country;
  final String? contactAddress;
  final String? parentJob;
  final String? externalCode;
  final int? userId;
  final String? parentDepartment;
  final IdName? parentId;
  final IdName? directorId;

  final bool? roleKeyAdminTs;
  final bool? roleKeyAdminDxvt;
  final bool? roleKeyAdminKt;
  final bool? roleKeyAdminTd;
  final bool? roleGroupViewPayroll;
  final bool? roleViewExtractProfile;

  UserLogin({
    this.uid,
    this.employeeId = -1,
    this.partnerId = -1,
    this.name,
    this.registerFace,
    this.applyAllocationShift,
    this.jobId,
    this.departmentId,
    this.email,
    this.joiningDate,
    this.contractType,
    this.companyId,
    this.userId,
    this.companyIds,
    this.accessToken = '',
    this.externalCode,
    this.companyName,
    this.country,
    this.contactAddress,
    this.parentId,
    this.directorId,
    this.parentJob,
    this.parentDepartment,
    this.roleKeyAdminTs,
    this.roleKeyAdminDxvt,
    this.roleKeyAdminKt,
    this.roleKeyAdminTd, this.roleGroupViewPayroll, this.roleViewExtractProfile,
  });

  UserLogin copyWith({
    int? uid,
    int? employeeId,
    int? partnerId,
    String? name,
    String? applyAllocationShift,
    bool? registerFace,
    String? jobId,
    IdName? departmentId,
    IdName? parentId,
    IdName? directorId,
    String? parentJob,
    String? parentDepartment,
    String? email,
    String? joiningDate,
    int? userId,
    String? contractType,
    int? companyId,
    List<int>? companyIds,
    String? accessToken,
    String? companyName,
    String? country,
    String? externalCode,
    String? contactAddress,
    //Quyền
    bool? roleKeyAdminTs,
    bool? roleKeyAdminDxvt,
    bool? roleKeyAdminKt,
    bool? roleKeyAdminTd,
    bool? roleGroupViewPayroll,
    bool? roleViewExtractProfile,
  }) {
    return UserLogin(
      uid: uid ?? this.uid,
      employeeId: employeeId ?? this.employeeId,
      partnerId: partnerId ?? this.partnerId,
      parentId: parentId ?? this.parentId,
      directorId: directorId ?? this.directorId,
      parentJob: parentJob ?? this.parentJob,
      applyAllocationShift: applyAllocationShift ?? this.applyAllocationShift,
      parentDepartment: parentDepartment ?? this.parentDepartment,
      name: name ?? this.name,
      registerFace: registerFace ?? this.registerFace,
      jobId: jobId ?? this.jobId,
      departmentId: departmentId ?? this.departmentId,
      email: email ?? this.email,
      joiningDate: joiningDate ?? this.joiningDate,
      contractType: contractType ?? this.contractType,
      companyId: companyId ?? this.companyId,
      externalCode: externalCode ?? this.externalCode,
      companyIds: companyIds ?? this.companyIds,
      userId: userId ?? this.userId,
      accessToken: accessToken ?? this.accessToken,
      companyName: companyName ?? this.companyName,
      country: country ?? this.country,
      contactAddress: contactAddress ?? this.contactAddress,
      roleKeyAdminTs: roleKeyAdminTs ?? this.roleKeyAdminTs,
      roleKeyAdminDxvt: roleKeyAdminDxvt ?? this.roleKeyAdminDxvt,
      roleKeyAdminKt: roleKeyAdminKt ?? this.roleKeyAdminKt,
      roleKeyAdminTd: roleKeyAdminTd ?? this.roleKeyAdminTd,
      roleGroupViewPayroll: roleGroupViewPayroll ?? this.roleGroupViewPayroll,
      roleViewExtractProfile: roleViewExtractProfile ?? this.roleViewExtractProfile,
    );
  }

  factory UserLogin.fromJson(Map<String, dynamic> json) {
    return UserLogin(
      uid: json['uid'],
      employeeId: json['employee_id'] ?? -1,
      partnerId: json['partner_id'] ?? -1,
      name: json['name'],
      applyAllocationShift: json['apply_allocation_shift'],
      jobId: json['job_id'],
      parentJob: json['parent_job'],
      parentDepartment: json['parent_department'],
      departmentId: json['department_id'] != null ? IdName.fromJson(json['department_id']) : null,
      parentId: json['parent_id'] is Map<String, dynamic> ? IdName.fromJson(json['parent_id']) : null,
      directorId: json['director_id'] is Map<String, dynamic> ? IdName.fromJson(json['director_id']) : null,
      email: json['email'],
      joiningDate: json['joining_date'],
      registerFace: json['register_face'] ?? false,
      contractType: json['contract_type'],
      companyId: json['company_id'],
      companyIds: (json['company_ids'] as List<dynamic>?)?.map((e) => e as int).toList(),
      accessToken: json['access_token'] ?? '',
      externalCode: json['external_code'] ?? '',
      companyName: json['company_name'] is String ? json['company_name'] ?? '' : '',
      country: json['country'] is String ? json['country'] ?? '' : '',
      contactAddress: json['contact_address'],
      roleKeyAdminTs: json['role_key_admin_ts'],
      roleKeyAdminDxvt: json['role_key_admin_dxvt'],
      roleKeyAdminKt: json['role_key_admin_kt'],
      roleKeyAdminTd: json['role_key_admin_td'],
      roleGroupViewPayroll: json['group_view_payroll'],
      roleViewExtractProfile: json['group_hr_employee_extract_profile'],
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'employee_id': employeeId,
        'partner_id': partnerId,
        'name': name,
        'job_id': jobId,
        'register_face': registerFace,
        'department_id': departmentId?.toJson(),
        'email': email,
        'joining_date': joiningDate,
        'contract_type': contractType,
        'company_id': companyId,
        'apply_allocation_shift': applyAllocationShift,
        'company_ids': companyIds,
        'access_token': accessToken,
        'company_name': companyName,
        'country': country,
        'contact_address': contactAddress,
        'parent_id': parentId,
        'director_id': directorId,
        'parent_job': parentJob,
        'parent_department': parentDepartment,
        'external_code': externalCode,
        'role_key_admin_ts': roleKeyAdminTs,
        'role_key_admin_dxvt': roleKeyAdminDxvt,
        'role_key_admin_kt': roleKeyAdminKt,
        'role_key_admin_td': roleKeyAdminTd,
        'group_view_payroll': roleGroupViewPayroll,
        'group_hr_employee_view_all': roleViewExtractProfile,
      };

  static UserLogin userLoginFromJson(String str) => UserLogin.fromJson(json.decode(str));

  static String userLoginToJson(UserLogin data) => json.encode(data.toJson());
}

class GraphData {
  final int id;
  final String name;
  final String jobTitle;
  final int? departmentId;
  final String? departmentName;
  final double? totalChilds;
  final bool? isPeer;

  /// Node cha (thay vì chỉ lưu ID + name)
  final GraphData? parent;

  /// Danh sách con
  final List<GraphData> childs;

  final double? totalSubordinates;

  GraphData({
    required this.id,
    required this.name,
    this.jobTitle = '',
    this.departmentId,
    this.departmentName,
    this.parent,
    this.childs = const [],
    this.totalChilds,
    this.totalSubordinates,
    this.isPeer,
  });

  /// Số lượng con
  int get count => childs.length;
  factory GraphData.fromJson(Map<String, dynamic> json) {
    return GraphData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      jobTitle: json['job_title'] ?? '',
      departmentId: json['department_id'],
      departmentName: json['department_name'],
      parent: json['parent'] != null ? GraphData.fromJson(json['parent'] as Map<String, dynamic>) : null,
      childs:
          (json['childs'] as List<dynamic>?)?.map((e) => GraphData.fromJson(e as Map<String, dynamic>)).toList() ?? [],
      totalChilds: (json['total_childs'] is num) ? (json['total_childs'] as num).toDouble() : 0,
      totalSubordinates: (json['total_subordinates'] is num) ? (json['total_subordinates'] as num).toDouble() : 0,
      isPeer: (json['is_peer'] is bool) ? (json['is_peer'] as bool) : true,
    );
  }

  /// Convert ngược lại sang JSON
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'job_title': jobTitle,
        'department_id': departmentId,
        'department_name': departmentName,
        'parent': parent?.toJson(),
        'childs': childs.map((e) => e.toJson()).toList(),
        'total_childs': totalChilds ?? 0,
        'is_peer': isPeer ?? true,
      };

  /// Tạo màu avatar ngẫu nhiên
  Color getAvatarColor() {
    final colors = [
      const Color(0xFFE91E63),
      const Color(0xFFFF6B35),
      const Color(0xFF607D8B),
      const Color(0xFF1E3A8A),
      const Color(0xFF2196F3),
      const Color(0xFF059669),
      const Color(0xFFF59E0B),
      const Color(0xFF7C3AED),
      const Color(0xFFDC2626),
      const Color(0xFF0891B2),
    ];
    return colors[id % colors.length];
  }

  /// Lấy chữ cái đầu avatar
  String getInitial() {
    if (name.isEmpty) return '?';
    final words = name.trim().split(' ');
    return words.isNotEmpty ? words.last[0].toUpperCase() : name[0].toUpperCase();
  }
}

class GraphResponse {
  final GraphData? data;
  final Pagination? pagination;

  GraphResponse({required this.data, required this.pagination});

  factory GraphResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data']?['data'];
    final paginationMap = json['data']?['pagination'];

    return GraphResponse(
      data: dataMap != null ? GraphData.fromJson(dataMap) : null,
      pagination: paginationMap != null ? Pagination.fromJson(paginationMap) : null,
    );
  }
}

class Pagination {
  final int page;
  final int limit;
  final int offset;
  final int total;
  final int pages;

  Pagination({
    this.page = 1,
    this.limit = 0,
    this.offset = 0,
    this.total = 0,
    this.pages = 0,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
        page: json['page'] ?? 1,
        limit: json['limit'] ?? 0,
        offset: json['offset'] ?? 0,
        total: json['total'] ?? 0,
        pages: json['pages'] ?? 0,
      );
}

class UserCheckChangePassword {
  int? id;
  String name;
  final UserIdGraphData? userIdGraphData;

  UserCheckChangePassword({
    this.id = 0,
    this.name = '',
    this.userIdGraphData = const UserIdGraphData(),
  });

  factory UserCheckChangePassword.fromJson(Map<String, dynamic> json) {
    return UserCheckChangePassword(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      userIdGraphData: json['user_id'] != null ? UserIdGraphData.fromJson(json['user_id']) : const UserIdGraphData(),
    );
  }

  UserCheckChangePassword copyWith({
    int? id,
    String? name,
    UserIdGraphData? userIdGraphData,
  }) {
    return UserCheckChangePassword(
      id: id ?? this.id,
      name: name ?? this.name,
      userIdGraphData: userIdGraphData ?? this.userIdGraphData,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'user_id': userIdGraphData?.toJson(),
      };
}

class UserIdGraphData {
  final int id;
  final String changePassWordTime;
  //false thì mới show dialog đổi mật khẩu
  final bool mustChangePassword;
  final String lockChangePasswordTime;

  const UserIdGraphData({
    this.id = -1,
    this.changePassWordTime = "",
    this.mustChangePassword = true,
    this.lockChangePasswordTime = "",
  });

  factory UserIdGraphData.fromJson(Map<String, dynamic> json) {
    return UserIdGraphData(
      id: json['id'] ?? 0,
      changePassWordTime: json['change_password_time'] ?? '',
      mustChangePassword: json['must_change_password'] ?? true,
      lockChangePasswordTime: json['lock_change_password_time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'change_password_time': changePassWordTime,
        'must_change_password': mustChangePassword,
        'lock_change_password_time': lockChangePasswordTime,
      };
}

enum EmployeeType {
  employee('employee', 'Nhân viên'),
  student('student', 'Học sinh'),
  trainee('trainee', 'Thực tập sinh'),
  contractor('contractor', 'Hợp đồng'),
  freelance('freelance', 'Tự do');

  final String key;
  final String title;

  const EmployeeType(this.key, this.title);
}
