import 'package:json_annotation/json_annotation.dart';

part 'asset_detail_model.g.dart';

/// =======================
/// LIST WRAPPER
/// =======================
@JsonSerializable(createToJson: false)
class ListAssetDetail {
  ListAssetDetail({
    this.status,
    this.data,
  });

  final String? status;
  final AssetDetails? data;

  factory ListAssetDetail.fromJson(Map<String, dynamic> json) => _$ListAssetDetailFromJson(json);
}

/// =======================
/// ASSET DETAILS
/// =======================
@JsonSerializable()
class AssetDetails {
  AssetDetails({
    this.id,
    this.categoryId,
    this.assetCode,
    this.viTriDetail,
    this.xMataisancu,
    this.name,
    this.donViSoHuuId,
    this.nuocSanXuat,
    this.model,
    this.serialNo,
    this.namSanXuat,
    this.nhanVienSd,
    this.ngayMua,
    this.trangThai,
    this.insurance,
    this.registration,
    this.value,
    this.operatingHistory,
    this.maintenanceHistory,
    this.avatar,
    this.qr,
    this.loaiTaiSanId,
    this.donViId,
    this.taiSanChaId,
    this.donViHachToanId,
    this.phongBanId,
    this.nhanVienId,
    this.doiBaoTriId,
    this.kyThuatVienId,
    this.batDauBaoHiem,
    this.ketThucBaoHiem,
    this.batDauDangKiem,
    this.ketThucDangKiem,
    this.batDauBaoHanh,
    this.ketThucBaoHanh,
    this.ngaySuDung,
    this.ngayThanhLi,
    this.projectId,
    this.state,
    this.isActive,
    this.currencyId,
    this.nguyenGia,
    this.lastMaintenance,
    this.bienKiemSoat,
    this.bienKiemSoatCu,
    this.soLoai,
    this.mauSonChuan,
    this.choNgoi,
    this.dongCo,
    this.congSuatKw,
    this.tongTrongLuong,
    this.kichThuocBaoDrcMm,
    this.kichThuocThungXeLuoiDrcMm,
    this.vanTocDiChuyenKmh,
    this.duongKinhLoKhoanMm,
    this.chieuSauLoKhoanMm,
    this.kieuGau,
    this.theTichThungXeGauMayM3,
    this.chieuCaoDoLonNhatMm,
    this.taiTrongLamViec,
    this.chieuCaoNang,
    this.vanTocNangHaTai,
    this.vanTocDiChuyen,
    this.banThan,
    this.congSuat,
    this.dungTichLamViec,
    this.hangCho,
    this.hangChoLuongKeoTheo,
    this.kichThuocBao,
    this.kichThuocThungXe,
    this.soKhung,
    this.soMay,
    this.operatingIndex,
    this.projectHost,
  });

  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'category_id')
  final int? categoryId;

  @JsonKey(name: 'asset_code')
  final String? assetCode;

  @JsonKey(name: 'vi_tri_detail')
  final String? viTriDetail;

  @JsonKey(name: 'x_mataisancu')
  final String? xMataisancu;

  final String? name;

  @JsonKey(name: 'don_vi_so_huu_id')
  final String? donViSoHuuId;

  @JsonKey(name: 'nuoc_san_xuat')
  final String? nuocSanXuat;

  final String? model;

  @JsonKey(name: 'serial_no')
  final String? serialNo;

  @JsonKey(name: 'nam_san_xuat')
  final String? namSanXuat;

  @JsonKey(name: 'nhan_vien_sd')
  final String? nhanVienSd;

  @JsonKey(name: 'ngay_mua')
  final String? ngayMua;

  @JsonKey(name: 'trang_thai')
  final String? trangThai;

  @JsonKey(name: 'insurance')
  final List<Insurance>? insurance;

  @JsonKey(name: 'registration')
  final List<Registration>? registration;

  @JsonKey(name: 'value')
  final double? value;

  @JsonKey(name: 'operating_history')
  final List<OperatingHistory>? operatingHistory;

  @JsonKey(name: 'maintenance_history')
  final List<MaintenanceHistory>? maintenanceHistory;

  @JsonKey(name: 'avatar')
  final String? avatar;

  @JsonKey(name: 'qr')
  final String? qr;

  @JsonKey(name: 'loai_tai_san_id')
  final String? loaiTaiSanId;

  @JsonKey(name: 'don_vi_id')
  final String? donViId;

  @JsonKey(name: 'tai_san_cha_id')
  final String? taiSanChaId;

  @JsonKey(name: 'don_vi_hach_toan_id')
  final String? donViHachToanId;

  @JsonKey(name: 'phong_ban_id')
  final String? phongBanId;

  @JsonKey(name: 'nhan_vien_id')
  final String? nhanVienId;

  @JsonKey(name: 'doi_bao_tri_id')
  final String? doiBaoTriId;

  @JsonKey(name: 'ky_thuat_vien_id')
  final String? kyThuatVienId;

  @JsonKey(name: 'bat_dau_bao_hiem')
  final String? batDauBaoHiem;

  @JsonKey(name: 'ket_thuc_bao_hiem')
  final String? ketThucBaoHiem;

  @JsonKey(name: 'bat_dau_dang_kiem')
  final String? batDauDangKiem;

  @JsonKey(name: 'ket_thuc_dang_kiem')
  final String? ketThucDangKiem;

  @JsonKey(name: 'bat_dau_bao_hanh')
  final String? batDauBaoHanh;

  @JsonKey(name: 'ket_thuc_bao_hanh')
  final String? ketThucBaoHanh;

  @JsonKey(name: 'ngay_su_dung')
  final String? ngaySuDung;

  @JsonKey(name: 'ngay_thanh_li')
  final String? ngayThanhLi;

  @JsonKey(name: 'project_id')
  final String? projectId;

  @JsonKey(name: 'state')
  final String? state;

  @JsonKey(name: 'is_active')
  final bool? isActive;

  @JsonKey(name: 'currency_id')
  final String? currencyId;

  @JsonKey(name: 'nguyen_gia')
  final double? nguyenGia;

  @JsonKey(name: 'last_maintenance')
  final double? lastMaintenance;

  @JsonKey(name: 'bien_kiem_soat')
  final String? bienKiemSoat;

  @JsonKey(name: 'bien_kiem_soat_cu')
  final String? bienKiemSoatCu;

  @JsonKey(name: 'so_loai')
  final String? soLoai;

  @JsonKey(name: 'mau_son_chuan')
  final String? mauSonChuan;

  @JsonKey(name: 'cho_ngoi')
  final String? choNgoi;

  @JsonKey(name: 'dong_co')
  final String? dongCo;

  @JsonKey(name: 'cong_suat_kw')
  final String? congSuatKw;

  @JsonKey(name: 'tong_trong_luong')
  final String? tongTrongLuong;

  @JsonKey(name: 'kich_thuoc_bao_drc_mm')
  final String? kichThuocBaoDrcMm;

  @JsonKey(name: 'kich_thuoc_thung_xe_luoi_drc_mm')
  final String? kichThuocThungXeLuoiDrcMm;

  @JsonKey(name: 'van_toc_di_chuyen_kmh')
  final String? vanTocDiChuyenKmh;

  @JsonKey(name: 'duong_kinh_lo_khoan_mm')
  final String? duongKinhLoKhoanMm;

  @JsonKey(name: 'chieu_sau_lo_khoan_mm')
  final String? chieuSauLoKhoanMm;

  @JsonKey(name: 'kieu_gau')
  final String? kieuGau;

  @JsonKey(name: 'the_tich_thung_xe_gau_may_m3')
  final String? theTichThungXeGauMayM3;

  @JsonKey(name: 'chieu_cao_do_lon_nhat_mm')
  final String? chieuCaoDoLonNhatMm;

  @JsonKey(name: 'tai_trong_lam_viec')
  final String? taiTrongLamViec;

  @JsonKey(name: 'chieu_cao_nang')
  final String? chieuCaoNang;

  @JsonKey(name: 'van_toc_nang_ha_tai')
  final String? vanTocNangHaTai;

  @JsonKey(name: 'van_toc_di_chuyen')
  final String? vanTocDiChuyen;

  @JsonKey(name: 'ban_than')
  final String? banThan;

  @JsonKey(name: 'cong_suat')
  final String? congSuat;

  @JsonKey(name: 'dung_tich_lam_viec')
  final String? dungTichLamViec;

  @JsonKey(name: 'hang_cho')
  final String? hangCho;

  @JsonKey(name: 'hang_cho_luong_keo_theo')
  final String? hangChoLuongKeoTheo;

  @JsonKey(name: 'kich_thuoc_bao')
  final String? kichThuocBao;

  @JsonKey(name: 'kich_thuoc_thung_xe')
  final String? kichThuocThungXe;

  @JsonKey(name: 'so_khung')
  final String? soKhung;

  @JsonKey(name: 'so_may')
  final String? soMay;

  @JsonKey(name: 'operating_index')
  final OperatingIndex? operatingIndex;

  @JsonKey(name: 'project_host')
  final String? projectHost;

  factory AssetDetails.fromJson(Map<String, dynamic> json) => _$AssetDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$AssetDetailsToJson(this);
}

/// =======================
/// INSURANCE
/// =======================
@JsonSerializable()
class Insurance {
  Insurance({
    this.provider,
    this.contractNumber,
    this.startDate,
    this.endDate,
  });

  @JsonKey(name: 'provider')
  final int? provider;

  @JsonKey(name: 'contract_number')
  final String? contractNumber;

  @JsonKey(name: 'start_date')
  final String? startDate;

  @JsonKey(name: 'end_date')
  final String? endDate;

  factory Insurance.fromJson(Map<String, dynamic> json) => _$InsuranceFromJson(json);

  Map<String, dynamic> toJson() => _$InsuranceToJson(this);
}

/// =======================
/// REGISTRATION
/// =======================
@JsonSerializable()
class Registration {
  Registration({
    this.registrationNumber,
    this.issueDate,
    this.expiryDate,
    this.provider,
  });

  @JsonKey(name: 'registration_number')
  final String? registrationNumber;

  @JsonKey(name: 'issue_date')
  final String? issueDate;

  @JsonKey(name: 'expiry_date')
  final String? expiryDate;

  @JsonKey(name: 'provider')
  final String? provider;

  factory Registration.fromJson(Map<String, dynamic> json) => _$RegistrationFromJson(json);

  Map<String, dynamic> toJson() => _$RegistrationToJson(this);
}

/// =======================
/// OPERATING HISTORY
/// =======================
@JsonSerializable()
class OperatingHistory {
  OperatingHistory({
    this.date,
    this.value,
    this.user,
    this.purpose,
    this.note,
    // this.lastValue,
    this.headValue,
    this.hours,
  });

  @JsonKey(name: 'date')
  final String? date;

  @JsonKey(name: 'last_value')
  final double? value;

  @JsonKey(name: 'user')
  final String? user;

  @JsonKey(name: 'purpose')
  final dynamic purpose;

  @JsonKey(name: 'note')
  final dynamic note;

//   @JsonKey(name: 'head_value')
//   final double? lastValue;

  @JsonKey(name: 'head_value')
  final double? headValue;

  @JsonKey(name: 'hours')
  final double? hours;

  factory OperatingHistory.fromJson(Map<String, dynamic> json) => _$OperatingHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$OperatingHistoryToJson(this);
}

/// =======================
/// MAINTENANCE HISTORY
/// =======================
@JsonSerializable()
class MaintenanceHistory {
  MaintenanceHistory({
    this.name,
    this.maintenanceType,
    this.requestDate,
    this.stage,
    this.scheduleId,
    this.repairIds,
  });

  @JsonKey(name: 'name')
  final String? name;

  @JsonKey(name: 'maintenance_type')
  final String? maintenanceType;

  @JsonKey(name: 'request_date')
  final String? requestDate;

  @JsonKey(name: 'stage')
  final String? stage;

  @JsonKey(name: 'schedule_id')
  final dynamic scheduleId;

  @JsonKey(name: 'repair_ids')
  final List<dynamic>? repairIds;

  factory MaintenanceHistory.fromJson(Map<String, dynamic> json) => _$MaintenanceHistoryFromJson(json);

  Map<String, dynamic> toJson() => _$MaintenanceHistoryToJson(this);
}

@JsonSerializable()
class Verification {
  Verification({
    this.verificationNumber,
    this.startDate,
    this.endDate,
    this.verificationUnit,
    this.verificationType,
  });

  @JsonKey(name: 'verification_number')
  final int? verificationNumber;

  @JsonKey(name: 'start_date')
  final String? startDate;

  @JsonKey(name: 'end_date')
  final String? endDate;

  @JsonKey(name: 'verification_unit')
  final String? verificationUnit;

  @JsonKey(name: 'verification_type')
  final String? verificationType;

  factory Verification.fromJson(Map<String, dynamic> json) => _$VerificationFromJson(json);

  Map<String, dynamic> toJson() => _$VerificationToJson(this);
}

@JsonSerializable()
class OperatingIndex {
  OperatingIndex({
    this.id,
    this.type,
    this.uomUnit,
  });
  @JsonKey(name: 'id')
  final int? id;

  @JsonKey(name: 'type')
  final String? type;

  @JsonKey(name: 'uom_unit')
  final String? uomUnit;

  factory OperatingIndex.fromJson(Map<String, dynamic> json) => _$OperatingIndexFromJson(json);

  Map<String, dynamic> toJson() => _$OperatingIndexToJson(this);
}
