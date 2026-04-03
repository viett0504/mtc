import 'package:base_getx/core/models/list_asset_detail/asset_detail_model.dart';
import 'package:base_getx/presentation/asset_management/asset_detail/widget/card_information_asset.dart';
import 'package:base_getx/utils/extensions/string_extension.dart';
import 'package:flutter/material.dart';

class DocumentTab extends StatelessWidget {
  final AssetDetails? assetDetails;

  const DocumentTab({super.key, this.assetDetails});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Bảo hiểm - luôn hiển thị
        CardInformationAsset(
          title: "Bảo hiểm",
          children: _buildInsuranceInfo(),
        ),

        // Đăng kiểm - luôn hiển thị
        const SizedBox(height: 16),
        CardInformationAsset(
          title: "Đăng kiểm",
          children: _buildRegistrationInfo(),
        ),

        // Kiểm định - luôn hiển thị
        const SizedBox(height: 16),
        CardInformationAsset(
          title: "Kiểm định",
          children: _buildVerificationInfo(),
        ),
      ],
    );
  }

  // Thông tin bảo hiểm - luôn hiển thị đầy đủ
  List<Widget> _buildInsuranceInfo() {
    return [
      RowDataAsset(
        label: "Nhà cung cấp",
        value: _getInsuranceProvider(),
      ),
      RowDataAsset(
        label: "Số hợp đồng",
        value: _getInsuranceContractNumber(),
      ),
      RowDataAsset(
        label: "Ngày bắt đầu",
        value: _getInsuranceStartDate(),
      ),
      RowDataAsset(
        label: "Ngày kết thúc",
        value: _getInsuranceEndDate(),
      ),
    ];
  }

  // Thông tin đăng kiểm - luôn hiển thị đầy đủ
  List<Widget> _buildRegistrationInfo() {
    return [
      RowDataAsset(
        label: "Đơn vị cấp",
        value: _getRegistrationIssuingAuthority(),
      ),
      RowDataAsset(
        label: "Số đăng kiểm",
        value: _getRegistrationNumber(),
      ),
      RowDataAsset(
        label: "Ngày cấp",
        value: _getRegistrationIssueDate(),
      ),
      RowDataAsset(
        label: "Ngày hết hạn",
        value: _getRegistrationExpiryDate(),
      ),
    ];
  }

  // Thông tin kiểm định - luôn hiển thị đầy đủ
  List<Widget> _buildVerificationInfo() {
    return [
      RowDataAsset(
        label: "Số kiểm định",
        value: _getVerificationNumber(),
      ),
      RowDataAsset(
        label: "Ngày bắt đầu",
        value: _getVerificationStartDate(),
      ),
      RowDataAsset(
        label: "Ngày kết thúc",
        value: _getVerificationEndDate(),
      ),
      RowDataAsset(
        label: "Đơn vị kiểm định",
        value: _getVerificationUnit(),
      ),
      //   RowDataAsset(
      //     label: "Hình thức kiểm định",
      //     value: _getVerificationType(),
      //   ),
    ];
  }

  // Helper methods - Bảo hiểm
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
    if (assetDetails?.batDauBaoHiem?.toString().isNotEmpty ?? false) {
      return assetDetails!.batDauBaoHiem!.fromDateString();
    }
    return null;
  }

  String? _getInsuranceEndDate() {
    if (assetDetails?.ketThucBaoHiem?.toString().isNotEmpty ?? false) {
      return assetDetails!.ketThucBaoHiem!.fromDateString();
    }
    return null;
  }

  // Helper methods - Đăng kiểm
  String? _getRegistrationIssuingAuthority() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final registration = assetDetails!.registration!.first;
      return registration.provider;
    }
    return null;
  }

  String? _getRegistrationNumber() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final registration = assetDetails!.registration!.first;
      return registration.registrationNumber;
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
    return null;
  }

  // Helper methods - Kiểm định
  String? _getVerificationNumber() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final registration = assetDetails!.registration!.first;
      return registration.registrationNumber;
    }
    return null;
  }

  String? _getVerificationStartDate() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final verification = assetDetails!.registration!.first;
      return verification.issueDate?.fromDateString();
    }
    return null;
  }

  String? _getVerificationEndDate() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final verification = assetDetails!.registration!.first;
      return verification.expiryDate?.fromDateString();
    }
    return null;
  }

  String? _getVerificationUnit() {
    if (assetDetails?.registration != null && assetDetails!.registration!.isNotEmpty) {
      final verification = assetDetails!.registration!.first;
      return verification.provider;
    }
    return null;
  }

//   String? _getVerificationType() {
//     if (assetDetails?.verification != null && assetDetails!.verification!.isNotEmpty) {
//       final verification = assetDetails!.verification!.first;
//       return verification.verificationType;
//     }
//     return null;
//   }
}
