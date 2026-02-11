import 'package:json_annotation/json_annotation.dart';
import 'package:tomoboshi/features/auth/data/models/user_model.dart';

part 'auth_response_model.g.dart';

/// Authentication API response model - matches actual API format
@JsonSerializable()
class AuthResponseModel {
  @JsonKey(name: 'access_token')
  final String accessToken;

  @JsonKey(name: 'refresh_token')
  final String? refreshToken;

  @JsonKey(name: 'token_type')
  final String? tokenType;

  @JsonKey(name: 'expires_in')
  final int? expiresIn;

  final UserModel user;

  AuthResponseModel({
    required this.accessToken,
    this.refreshToken,
    this.tokenType,
    this.expiresIn,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseModelFromJson(json);

  Map<String, dynamic> toJson() => _$AuthResponseModelToJson(this);
}
