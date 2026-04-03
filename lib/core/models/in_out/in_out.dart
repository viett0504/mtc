import 'dart:convert';

import 'package:base_getx/core/models/id_name/id_name.dart';
import 'package:base_getx/utils/resources/read_value_json.dart';
import 'package:collection/collection.dart';
import 'package:json_annotation/json_annotation.dart';

part 'in_out.g.dart';

dynamic readValueToString(Map map, String key) {
  final value = map[key];
  if (value == null) return '';
  if (value is String) return value;
  if (value is bool) return value.toString();
  if (value is num) return value.toString();
  return value.toString(); // fallback
}

@JsonSerializable(fieldRename: FieldRename.snake)
class InOut {
  final int id;
  final IdName employeeId;
  @JsonKey(readValue: readValueToString)
  final String date;
  @JsonKey(readValue: readValueToString)
  final String checkIn;
  @JsonKey(readValue: readValueToString)
  final String checkOut;
  @JsonKey(readValue: readValueToString)
  final String validCheckIn;
  @JsonKey(readValue: readValueToString)
  final String validCheckOut;

  InOut({
    this.id = -1,
    this.employeeId = const IdName.none(),
    this.checkIn = '',
    this.date = '',
    this.checkOut = '',
    this.validCheckIn = '',
    this.validCheckOut = '',
  });

  factory InOut.fromJson(Map<String, dynamic> json) => _$InOutFromJson(json);

  Map<String, dynamic> toJson() => _$InOutToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EditInOutRequest {
  final int approvalTypeId;
  final int attendanceId;
  final String requestCheckin;
  final String requestCheckout;
  final String description;
  final String deadline;
  final int employeeId;
  final int currencyId;

  EditInOutRequest({
    this.approvalTypeId = 1,
    this.attendanceId = 1,
    this.requestCheckin = '',
    this.requestCheckout = '',
    this.description = '',
    this.deadline = '',
    this.employeeId = -1,
    this.currencyId = -1,
  });

  factory EditInOutRequest.fromJson(Map<String, dynamic> json) => _$EditInOutRequestFromJson(json);

  Map<String, dynamic> toJson() => _$EditInOutRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class InOutRequest {
  final int id;
  final String title;
  final String? description;
  final String state;
  final IdName approvalTypeId;
  final IdName employeeId;
  final String requestCheckin;
  final String requestCheckout;
  final String actualCheckIn;
  final String actualCheckOut;
  final ValidCheckInOut attendanceId;
  @JsonKey(name: 'attachment_ids')
  final List<Attachment>? attachmentIds;

  InOutRequest({
    this.id = -1,
    this.title = '',
    this.description = '',
    this.state = '',
    this.approvalTypeId = const IdName.none(),
    this.employeeId = const IdName.none(),
    this.requestCheckin = '',
    this.requestCheckout = '',
    this.actualCheckIn = '',
    this.actualCheckOut = '',
    this.attachmentIds,
    this.attendanceId = const ValidCheckInOut(),
  });

  StateList get stateList {
    if (state == StateList.refused.state) {
      return StateList.refused;
    } else if (state == StateList.confirm.state) {
      return StateList.confirm;
    } else if (state == StateList.approved.state) {
      return StateList.approved;
    } else if (state == StateList.cancel.state) {
      return StateList.cancel;
    } else {
      return StateList.confirm;
    }
  }

  factory InOutRequest.fromJson(Map<String, dynamic> json) => _$InOutRequestFromJson(json);

  Map<String, dynamic> toJson() => _$InOutRequestToJson(this);
}

class Attachment {
  final int? id;
  final String? name;
  final String? type;
  final String? mimetype;
  final String? datas;

  Attachment({
    this.id,
    this.name,
    this.type,
    this.mimetype,
    this.datas,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] as int?,
      name: json['name'] as String?,
      type: json['type'] as String?,
      mimetype: json['mimetype'] as String?,
      datas: json['datas'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'mimetype': mimetype,
      'datas': datas,
    };
  }
}

class ImageUrl {
  final String? name;
  final String? url;
  ImageUrl({
    this.name,
    this.url,
  });

  factory ImageUrl.fromJson(Map<String, dynamic> json) {
    return ImageUrl(
      name: json['name'] as String?,
      url: json['url'] as String?,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'url': url,
    };
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ValidCheckInOut {
  final int id;
  final String validCheckIn;
  final String validCheckOut;

  const ValidCheckInOut({
    this.id = -1,
    this.validCheckIn = '',
    this.validCheckOut = '',
  });

  factory ValidCheckInOut.fromJson(Map<String, dynamic> json) => _$ValidCheckInOutFromJson(json);

  Map<String, dynamic> toJson() => _$ValidCheckInOutToJson(this);
}

enum StateList {
  confirm('Chờ phê duyệt', 'confirm'),
  approved('Đã phê duyệt', 'approved'),
  refused('Đã từ chối', 'refused'),
  cancel('Đã hủy', 'cancel');

  final String title;
  final String state;

  const StateList(this.title, this.state);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class MyInOutRequest {
  final int id;
  final String name;
  final String title;
  final EmployeeID employeeId;
  final String date;
  final String deadline;
  final String state;
  final String reason;
  final String requestCheckin;
  final String requestCheckout;
  @JsonKey(readValue: readAnyToString, name: 'actual_checkin')
  final String actualCheckIn;
  @JsonKey(readValue: readAnyToString, name: 'actual_checkout')
  final String actualCheckOut;
  @JsonKey(readValue: readAnyToString)
  final String validCheckin;
  final String time;
  final String type;
  final String validCheckout;
  final List<ApprovalUserLine> requestApprovalUserLineIds;

  @JsonKey(name: 'attachment_ids')
  final List<Attachment>? attachmentIds;

  @JsonKey(name: 'attachment_url', fromJson: _parseAttachmentUrl)
  final List<ImageUrl> attachmentUrl;

//   @JsonKey(name: 'attachment_ids')
//   final List<Attachment>? attachmentIds;

  const MyInOutRequest({
    this.id = -1,
    this.name = '',
    this.title = '',
    this.employeeId = const EmployeeID(),
    this.date = '',
    this.deadline = '',
    this.state = '',
    this.reason = '',
    this.type = '',
    this.time = '',
    this.requestCheckin = '',
    this.requestCheckout = '',
    this.actualCheckIn = '',
    this.actualCheckOut = '',
    this.validCheckin = '',
    this.validCheckout = '',
    this.attachmentIds,
    this.requestApprovalUserLineIds = const [],
    this.attachmentUrl = const [],
  });

  StateList get stateList {
    final findState = state;
    if (findState == StateList.refused.state) {
      return StateList.refused;
    } else if (findState == StateList.confirm.state) {
      return StateList.confirm;
    } else if (findState == StateList.approved.state) {
      return StateList.approved;
    } else if (findState == StateList.cancel.state) {
      return StateList.cancel;
    } else {
      return StateList.confirm;
    }
  }

  factory MyInOutRequest.fromJson(Map<String, dynamic> json) => _$MyInOutRequestFromJson(json);

  Map<String, dynamic> toJson() => _$MyInOutRequestToJson(this);

  static List<ImageUrl> _parseAttachmentUrl(dynamic value) {
    if (value == null || value == '' || value == '[]') return [];
    try {
      if (value is List) {
        return value.map((e) => ImageUrl.fromJson(Map<String, dynamic>.from(e))).toList();
      }

      final decoded = json.decode(value);
      if (decoded is List) {
        return decoded.map((e) => ImageUrl.fromJson(Map<String, dynamic>.from(e))).toList();
      }
    } catch (e) {
      //   print(' Error parsing attachment_url: $e');
    }

    return [];
  }
}

@JsonSerializable(fieldRename: FieldRename.snake)
class EmployeeID {
  final int id;
  final String name;
  @JsonKey(readValue: readAnyToString)
  final String code;
  @JsonKey(readValue: readAnyToString)
  final String jobTitle;

  const EmployeeID({
    this.id = -1,
    this.name = '',
    this.code = '',
    this.jobTitle = '',
  });

  factory EmployeeID.fromJson(Map<String, dynamic> json) => _$EmployeeIDFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeIDToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class ApprovalUserLine {
  final IdName userId;
  final String state;

  const ApprovalUserLine({this.userId = const IdName(), this.state = ''});

  factory ApprovalUserLine.fromJson(Map<String, dynamic> json) => _$ApprovalUserLineFromJson(json);

  Map<String, dynamic> toJson() => _$ApprovalUserLineToJson(this);
}
