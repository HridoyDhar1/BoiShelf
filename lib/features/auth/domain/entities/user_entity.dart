import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? imageUrl;
  final String? phoneNumber;
  final String? location;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.imageUrl,
    this.phoneNumber,
    this.location,
  });

  @override
  List<Object?> get props => [id, email, name, imageUrl, phoneNumber, location];
}
