import 'package:json_annotation/json_annotation.dart';

part 'signup_request_model.g.dart';

/// Signup/Registration request model
@JsonSerializable()
class SignupRequestModel {
  final String email;
  final String password;
  final String name;
  final String? phone;

  SignupRequestModel({
    required this.email,
    required this.password,
    required this.name,
    this.phone,
  });

  factory SignupRequestModel.fromJson(Map<String, dynamic> json) =>
      _$SignupRequestModelFromJson(json);

  Map<String, dynamic> toJson() => _$SignupRequestModelToJson(this);
}
