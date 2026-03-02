// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookModel _$BookModelFromJson(Map<String, dynamic> json) => BookModel(
  id: json['id'] as String,
  bookName: json['book_name'] as String,
  price: (json['price'] as num).toDouble(),
  description: json['description'] as String,
  imageUrls: (json['image_urls'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  condition: json['condition'] as String,
  category: json['category'] as String,
  location: json['location'] as String,
  sellerId: json['seller_id'] as String,
  sellerName: json['seller_name'] as String,
  sellerImage: json['seller_image'] as String?,
);

Map<String, dynamic> _$BookModelToJson(BookModel instance) => <String, dynamic>{
  'id': instance.id,
  'book_name': instance.bookName,
  'price': instance.price,
  'description': instance.description,
  'image_urls': instance.imageUrls,
  'condition': instance.condition,
  'category': instance.category,
  'location': instance.location,
  'seller_id': instance.sellerId,
  'seller_name': instance.sellerName,
  'seller_image': instance.sellerImage,
};

SellerModel _$SellerModelFromJson(Map<String, dynamic> json) => SellerModel(
  uid: json['uid'] as String,
  name: json['name'] as String,
  avatarPath: json['avatar_path'] as String,
  earning: (json['earning'] as num).toDouble(),
  booksCount: (json['books_count'] as num).toInt(),
);

Map<String, dynamic> _$SellerModelToJson(SellerModel instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'name': instance.name,
      'avatar_path': instance.avatarPath,
      'earning': instance.earning,
      'books_count': instance.booksCount,
    };
