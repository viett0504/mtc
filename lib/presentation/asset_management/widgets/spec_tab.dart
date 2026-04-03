import 'package:base_getx/core/models/list_asset_detail/asset_detail_model.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/card_information_asset.dart';
import 'package:base_getx/utils/extensions/num_extension.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter/material.dart';

class SpecTab extends StatelessWidget {
  final AssetDetails? assetDetails;

  const SpecTab({super.key, this.assetDetails});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Nguồn gốc hình thành - luôn hiển thị
        CardInformationAsset(
          title: "Nguồn gốc hình thành",
          children: _buildOriginInfo(),
        ),

        // Thông tin bổ sung - luôn hiển thị
        const SizedBox(height: 16),
        CardInformationAsset(
          title: "Thông tin bổ sung",
          children: _buildAdditionalInfo(),
        ),
      ],
    );
  }

  //  Nguồn gốc hình thành - luôn hiển thị đầy đủ
  List<Widget> _buildOriginInfo() {
    return [
      RowDataAsset(
        label: "Ngày mua",
        value: assetDetails?.ngayMua?.toString().fromDateString(),
      ),
      RowDataAsset(
        label: "Ngày nhập tài sản",
        value: assetDetails?.ngaySuDung?.toString().fromDateString(),
      ),
      RowDataAsset(
        label: "Nguyên giá (chưa VAT)",
        value: assetDetails?.nguyenGia != null ? (assetDetails!.nguyenGia!).toCurrencyStr() : null,
      ),
      RowDataAsset(
        label: "Nhà cung cấp",
        value: _getInsuranceProvider(),
      ),
      RowDataAsset(
        label: "Nước sản xuất",
        value: assetDetails?.nuocSanXuat,
      ),
      RowDataAsset(
        label: "Năm sản xuất",
        value: assetDetails?.namSanXuat?.toString(),
      ),
      RowDataAsset(
        label: "Model",
        value: assetDetails?.model,
      ),
      RowDataAsset(
        label: "Số sê-ri",
        value: assetDetails?.serialNo,
      ),
      RowDataAsset(
        label: "Người sử dụng",
        value: assetDetails?.nhanVienSd,
      ),
    ];
  }

  // Thông tin bổ sung - luôn hiển thị đầy đủ
  List<Widget> _buildAdditionalInfo() {
    return [
      // Biển kiểm soát
      RowDataAsset(
        label: "Biển kiểm soát",
        value: assetDetails?.bienKiemSoat,
      ),

      // Biển kiểm soát cũ
      RowDataAsset(
        label: "Biển kiểm soát cũ",
        value: assetDetails?.bienKiemSoatCu,
      ),

      // Số loại
      RowDataAsset(
        label: "Số loại",
        value: assetDetails?.soLoai,
      ),

      // Màu sơn chuẩn
      RowDataAsset(
        label: "Màu sơn chuẩn",
        value: assetDetails?.mauSonChuan,
      ),

      // Chỗ ngồi
      RowDataAsset(
        label: "Chỗ ngồi",
        value: assetDetails?.choNgoi,
      ),

      // Động cơ
      RowDataAsset(
        label: "Động cơ",
        value: assetDetails?.dongCo,
      ),

      // Công suất KW
      RowDataAsset(
        label: "Công suất (KW)",
        value: assetDetails?.congSuatKw?.toString(),
      ),

      // Tổng trọng lượng
      RowDataAsset(
        label: "Tổng trọng lượng",
        value: assetDetails?.tongTrongLuong,
      ),

      // Kích thước bao D*R*C (mm)
      RowDataAsset(
        label: "Kích thước bao D*R*C (mm)",
        value: assetDetails?.kichThuocBaoDrcMm,
      ),

      // Kích thước thùng xe/lưỡi ủi D*R*C (mm)
      RowDataAsset(
        label: "Kích thước thùng xe/lưỡi ủi D*R*C (mm)",
        value: assetDetails?.kichThuocThungXeLuoiDrcMm,
      ),

      // Vận tốc di chuyển km/h
      RowDataAsset(
        label: "Vận tốc di chuyển (km/h)",
        value: assetDetails?.vanTocDiChuyenKmh,
      ),

      // Đường kính lỗ khoan (mm)
      RowDataAsset(
        label: "Đường kính lỗ khoan (mm)",
        value: assetDetails?.duongKinhLoKhoanMm?.toString(),
      ),

      // Chiều sâu lỗ khoan (mm)
      RowDataAsset(
        label: "Chiều sâu lỗ khoan (mm)",
        value: assetDetails?.chieuSauLoKhoanMm?.toString(),
      ),

      // Kiểu gầu
      RowDataAsset(
        label: "Kiểu gầu",
        value: assetDetails?.kieuGau,
      ),

      // Thể tích gầu máy (m³)
      RowDataAsset(
        label: "Thể tích gầu máy (m³)",
        value: assetDetails?.theTichThungXeGauMayM3,
      ),

      // Chiều cao đổ lớn nhất (mm)
      RowDataAsset(
        label: "Chiều cao đổ lớn nhất (mm)",
        value: assetDetails?.chieuCaoDoLonNhatMm?.toString(),
      ),

      // Tải trọng làm việc
      RowDataAsset(
        label: "Tải trọng làm việc",
        value: assetDetails?.taiTrongLamViec,
      ),

      // Chiều cao nâng
      RowDataAsset(
        label: "Chiều cao nâng",
        value: assetDetails?.chieuCaoNang,
      ),

      // Vận tốc nâng hạ tải
      RowDataAsset(
        label: "Vận tốc nâng hạ tải",
        value: assetDetails?.vanTocNangHaTai,
      ),

      // Bản thân
      RowDataAsset(
        label: "Bản thân",
        value: assetDetails?.banThan,
      ),

      // Công suất
      RowDataAsset(
        label: "Công suất",
        value: assetDetails?.congSuat,
      ),

      // Dung tích làm việc
      RowDataAsset(
        label: "Dung tích làm việc",
        value: assetDetails?.dungTichLamViec,
      ),

      // Hàng chở
      RowDataAsset(
        label: "Hàng chở",
        value: assetDetails?.hangCho,
      ),

      // Hàng chở lượng kéo theo
      RowDataAsset(
        label: "Hàng chở lượng kéo theo",
        value: assetDetails?.hangChoLuongKeoTheo,
      ),

      // Kích thước bao
      RowDataAsset(
        label: "Kích thước bao",
        value: assetDetails?.kichThuocBao,
      ),

      // Kích thước thùng xe
      RowDataAsset(
        label: "Kích thước thùng xe",
        value: assetDetails?.kichThuocThungXe,
      ),

      // Số khung
      RowDataAsset(
        label: "Số khung",
        value: assetDetails?.soKhung,
      ),

      // Số máy
      RowDataAsset(
        label: "Số máy",
        value: assetDetails?.soMay,
      ),

      // Số hợp đồng bảo hiểm
      RowDataAsset(
        label: "Số hợp đồng bảo hiểm",
        value: _getInsuranceContractNumber(),
      ),

      // Ngày bắt đầu bảo hiểm
      RowDataAsset(
        label: "Ngày bắt đầu bảo hiểm",
        value: _getInsuranceStartDate(),
      ),

      // Ngày kết thúc bảo hiểm
      RowDataAsset(
        label: "Ngày kết thúc bảo hiểm",
        value: _getInsuranceEndDate(),
      ),

      // Số đăng kiểm
      RowDataAsset(
        label: "Số đăng kiểm",
        value: _getRegistrationNumber(),
      ),

      // Ngày cấp đăng kiểm
      RowDataAsset(
        label: "Ngày cấp đăng kiểm",
        value: _getRegistrationIssueDate(),
      ),

      // Ngày hết hạn đăng kiểm
      RowDataAsset(
        label: "Ngày hết hạn đăng kiểm",
        value: _getRegistrationExpiryDate(),
      ),

      // Cơ quan cấp
      RowDataAsset(
        label: "Cơ quan cấp",
        value: _getIssuingAuthority(),
      ),
    ];
  }

  // Helper methods
  String? _getInsuranceProvider() {
    if (assetDetails?.insurance != null && assetDetails!.insurance!.isNotEmpty) {
      final insurance = assetDetails!.insurance!.first;
      if (insurance.provider?.toString().isNotEmpty ?? false) {
        return insurance.provider.toString();
      }
    }
    return null;
  }

  String? _getInsuranceContractNumber() {
    if (assetDetails?.insurance != null && assetDetails!.insurance!.isNotEmpty) {
      final insurance = assetDetails!.insurance!.first;
      if (insurance.contractNumber?.toString().isNotEmpty ?? false) {
        return insurance.contractNumber.toString();
      }
    }
    return null;
  }

  String? _getInsuranceStartDate() {
    if (assetDetails?.insurance != null && assetDetails!.insurance!.isNotEmpty) {
      final insurance = assetDetails!.insurance!.first;
      if (insurance.startDate?.toString().isNotEmpty ?? false) {
        return insurance.startDate.toString().fromDateString();
      }
    }
    return null;
  }

  String? _getInsuranceEndDate() {
    if (assetDetails?.insurance != null && assetDetails!.insurance!.isNotEmpty) {
      final insurance = assetDetails!.insurance!.first;
      if (insurance.endDate?.toString().isNotEmpty ?? false) {
        return insurance.endDate.toString().fromDateString();
      }
    }
    return null;
  }

  String? _getRegistrationNumber() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final registration = assetDetails!.registration!.first;
      return registration.registrationNumber;
    }
    // Fallback
    if (assetDetails?.batDauDangKiem?.isNotEmpty ?? false) {
      return assetDetails?.batDauDangKiem;
    }
    return null;
  }

  String? _getRegistrationIssueDate() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final registration = assetDetails!.registration!.first;
      return registration.issueDate?.fromDateString();
    }
    return null;
  }

  String? _getRegistrationExpiryDate() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final registration = assetDetails!.registration!.first;
      return registration.expiryDate?.fromDateString();
    }
    if (assetDetails?.ketThucDangKiem?.isNotEmpty ?? false) {
      return assetDetails?.ketThucDangKiem?.fromDateString();
    }
    return null;
  }

  String? _getIssuingAuthority() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final registration = assetDetails!.registration!.first;
      return registration.provider;
    }
    return null;
  }
}
