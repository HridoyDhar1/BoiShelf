import 'package:equatable/equatable.dart';

class BookEntity extends Equatable {
  final String id;
  final String bookName;
  final double price;
  final String description;
  final List<String> imageUrls;
  final String condition;
  final String category;
  final String location;
  final String sellerId;
  final String sellerName;
  final String? sellerImage;

  const BookEntity({
    required this.id,
    required this.bookName,
    required this.price,
    required this.description,
    required this.imageUrls,
    required this.condition,
    required this.category,
    required this.location,
    required this.sellerId,
    required this.sellerName,
    this.sellerImage,
  });

  @override
  List<Object?> get props => [
    id,
    bookName,
    price,
    description,
    imageUrls,
    condition,
    category,
    location,
    sellerId,
    sellerName,
    sellerImage,
  ];
}

class SellerEntity extends Equatable {
  final String uid;
  final String name;
  final String avatarPath;
  final double earning;
  final int booksCount;

  const SellerEntity({
    required this.uid,
    required this.name,
    required this.avatarPath,
    required this.earning,
    required this.booksCount,
  });

  @override
  List<Object?> get props => [uid, name, avatarPath, earning, booksCount];
}
