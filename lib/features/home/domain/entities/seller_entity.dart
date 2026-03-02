import 'package:equatable/equatable.dart';

class SellerEntity extends Equatable {
  final String id;
  final String name;
  final String? profileImage;
  final int totalSales;
  final double rating;

  const SellerEntity({
    required this.id,
    required this.name,
    this.profileImage,
    required this.totalSales,
    required this.rating,
  });

  @override
  List<Object?> get props => [id, name, profileImage, totalSales, rating];
}
