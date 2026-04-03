import 'package:json_annotation/json_annotation.dart';

part 'remote_dialog_config.g.dart';

@JsonSerializable()
class RemoteDialogConfig {
  @JsonKey(name: 'is_show')
  final bool isShow;

  final String category;
  final String type;
  final List<String> platform;

  final String title;
  final String message;

  @JsonKey(name: 'button_text')
  final String? buttonText;

  @JsonKey(name: 'secondary_button_text')
  final String? secondaryButtonText;

  @JsonKey(name: 'can_close')
  final bool canClose;

  @JsonKey(name: 'start_time')
  final String? startTime;

  @JsonKey(name: 'end_time')
  final String? endTime;

  @JsonKey(name: 'image_url')
  final String? imageUrl;

  final DialogActions? actions;
  final DialogConditions? conditions;
  final DialogExtra? extra;

  RemoteDialogConfig({
    required this.isShow,
    required this.category,
    required this.type,
    required this.platform,
    required this.title,
    required this.message,
    this.buttonText,
    this.secondaryButtonText,
    required this.canClose,
    this.startTime,
    this.endTime,
    this.imageUrl,
    this.actions,
    this.conditions,
    this.extra,
  });

  factory RemoteDialogConfig.fromJson(Map<String, dynamic> json) => _$RemoteDialogConfigFromJson(json);

  Map<String, dynamic> toJson() => _$RemoteDialogConfigToJson(this);
}

@JsonSerializable()
class DialogActions {
  final DialogActionItem? primary;
  final DialogActionItem? secondary;

  DialogActions({
    this.primary,
    this.secondary,
  });

  factory DialogActions.fromJson(Map<String, dynamic> json) => _$DialogActionsFromJson(json);

  Map<String, dynamic> toJson() => _$DialogActionsToJson(this);
}

@JsonSerializable()
class DialogActionItem {
  final String type;
  final String? value;

  DialogActionItem({
    required this.type,
    this.value,
  });

  factory DialogActionItem.fromJson(Map<String, dynamic> json) => _$DialogActionItemFromJson(json);

  Map<String, dynamic> toJson() => _$DialogActionItemToJson(this);
}

@JsonSerializable()
class DialogConditions {
  @JsonKey(name: 'min_app_version')
  final String? minAppVersion;

  @JsonKey(name: 'max_app_version')
  final String? maxAppVersion;

  DialogConditions({
    this.minAppVersion,
    this.maxAppVersion,
  });

  factory DialogConditions.fromJson(Map<String, dynamic> json) => _$DialogConditionsFromJson(json);

  Map<String, dynamic> toJson() => _$DialogConditionsToJson(this);
}

@JsonSerializable()
class DialogExtra {
  @JsonKey(name: 'tracking_id')
  final String? trackingId;

  DialogExtra({
    this.trackingId,
  });

  factory DialogExtra.fromJson(Map<String, dynamic> json) => _$DialogExtraFromJson(json);

  Map<String, dynamic> toJson() => _$DialogExtraToJson(this);
}
