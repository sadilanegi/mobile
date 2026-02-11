import 'package:json_annotation/json_annotation.dart';
import 'dart:convert';

part 'user_model.g.dart';

/// User model
@JsonSerializable()
class UserModel {
  @JsonKey(name: 'user_id')
  final String id;

  final String email;

  @JsonKey(defaultValue: '')
  final String name;

  @JsonKey(name: 'profile_picture')
  final String? profilePicture;

  final String? phone;

  UserModel({
    required this.id,
    required this.email,
    this.name = '',
    this.profilePicture,
    this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  /// Convert to map for local storage
  Map<String, String> toLocalStorage() {
    return {
      'id': id,
      'email': email,
      'name': name,
      if (profilePicture != null) 'profilePicture': profilePicture!,
      if (phone != null) 'phone': phone!,
    };
  }

  /// Create from local storage
  static UserModel fromLocalStorage(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      email: map['email'] as String,
      name: map['name'] as String? ?? '',
      profilePicture: map['profilePicture'] as String?,
      phone: map['phone'] as String?,
    );
  }

  /// Convert to JSON string for storage
  String toJsonString() => json.encode(toJson());

  /// Create from JSON string
  static UserModel fromJsonString(String jsonString) {
    return UserModel.fromJson(json.decode(jsonString) as Map<String, dynamic>);
  }
}
