import 'package:book/features/auth/domain/entities/user_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String name;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  @JsonKey(name: 'phone_number')
  final String? phoneNumber;
  final String? location;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.imageUrl,
    this.phoneNumber,
    this.location,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserEntity toEntity() => UserEntity(
    id: id,
    email: email,
    name: name,
    imageUrl: imageUrl,
    phoneNumber: phoneNumber,
    location: location,
  );

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
    id: entity.id,
    email: entity.email,
    name: entity.name,
    imageUrl: entity.imageUrl,
    phoneNumber: entity.phoneNumber,
    location: entity.location,
  );
}
