// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['user_id'] as String,
  email: json['email'] as String,
  name: json['name'] as String? ?? '',
  profilePicture: json['profile_picture'] as String?,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'user_id': instance.id,
  'email': instance.email,
  'name': instance.name,
  'profile_picture': instance.profilePicture,
  'phone': instance.phone,
};
