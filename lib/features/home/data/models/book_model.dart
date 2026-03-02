import 'package:book/features/home/domain/entities/book_entity.dart';
import 'package:json_annotation/json_annotation.dart';

part 'book_model.g.dart';

@JsonSerializable()
class BookModel {
  final String id;
  @JsonKey(name: 'book_name')
  final String bookName;
  final double price;
  final String description;
  @JsonKey(name: 'image_urls')
  final List<String> imageUrls;
  final String condition;
  final String category;
  final String location;
  @JsonKey(name: 'seller_id')
  final String sellerId;
  @JsonKey(name: 'seller_name')
  final String sellerName;
  @JsonKey(name: 'seller_image')
  final String? sellerImage;

  BookModel({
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

  factory BookModel.fromJson(Map<String, dynamic> json) =>
      _$BookModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookModelToJson(this);

  BookEntity toEntity() => BookEntity(
    id: id,
    bookName: bookName,
    price: price,
    description: description,
    imageUrls: imageUrls,
    condition: condition,
    category: category,
    location: location,
    sellerId: sellerId,
    sellerName: sellerName,
    sellerImage: sellerImage,
  );

  factory BookModel.fromEntity(BookEntity entity) => BookModel(
    id: entity.id,
    bookName: entity.bookName,
    price: entity.price,
    description: entity.description,
    imageUrls: entity.imageUrls,
    condition: entity.condition,
    category: entity.category,
    location: entity.location,
    sellerId: entity.sellerId,
    sellerName: entity.sellerName,
    sellerImage: entity.sellerImage,
  );
}

@JsonSerializable()
class SellerModel {
  @JsonKey(name: 'uid')
  final String uid;
  final String name;
  @JsonKey(name: 'avatar_path')
  final String avatarPath;
  final double earning;
  @JsonKey(name: 'books_count')
  final int booksCount;

  SellerModel({
    required this.uid,
    required this.name,
    required this.avatarPath,
    required this.earning,
    required this.booksCount,
  });

  factory SellerModel.fromJson(Map<String, dynamic> json) =>
      _$SellerModelFromJson(json);

  Map<String, dynamic> toJson() => _$SellerModelToJson(this);

  SellerEntity toEntity() => SellerEntity(
    uid: uid,
    name: name,
    avatarPath: avatarPath,
    earning: earning,
    booksCount: booksCount,
  );
}
