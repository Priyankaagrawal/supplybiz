//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

part 'banner_settings_input.g.dart';

@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BannerSettingsInput {
  /// Returns a new [BannerSettingsInput] instance.
  BannerSettingsInput({
    required this.active,
    required this.useDefault,
    required this.altText,
  });

  @JsonKey(
    name: r'active',
    required: true,
    includeIfNull: false,
  )
  final bool active;

  @JsonKey(
    name: r'useDefault',
    required: true,
    includeIfNull: false,
  )
  final bool useDefault;

  @JsonKey(
    name: r'altText',
    required: true,
    includeIfNull: false,
  )
  final String altText;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BannerSettingsInput &&
          other.active == active &&
          other.useDefault == useDefault &&
          other.altText == altText;

  @override
  int get hashCode => active.hashCode + useDefault.hashCode + altText.hashCode;

  factory BannerSettingsInput.fromJson(Map<String, dynamic> json) =>
      _$BannerSettingsInputFromJson(json);

  Map<String, dynamic> toJson() => _$BannerSettingsInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
