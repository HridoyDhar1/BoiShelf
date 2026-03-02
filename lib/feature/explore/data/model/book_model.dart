class Book {
  final String id;
  final String bookName;
  final String location;
  final double price;
  final String description;
  final List<String> imageUrls;
  final String condition;
  final String category;
  final String? sellerId;
  final String? sellerName;
  final String? sellerImage;
  final bool isSold;

  Book({
    required this.id,
    required this.bookName,
    required this.location,
    required this.price,
    required this.description,
    required this.imageUrls,
    required this.condition,
    required this.category,
    this.sellerId,
    this.sellerName,
    this.sellerImage,
    this.isSold = false,
  });

  // Convert to Map for Supabase insertion
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_name': bookName,
      'location': location,
      'price': price,
      'description': description,
      'image_urls': imageUrls,
      'condition': condition,
      'category': category,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerImage': sellerImage,
      'isSold': isSold,
    };
  }

  // Create a Book from Firestore document
  factory Book.fromMap(
    Map<String, dynamic> data,
    String docId, {
    String? sellerId,
    String? sellerName,
    String? sellerImage,
  }) {
    return Book(
      bookName: data['book_name'] ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      condition: data['condition'] ?? '',
      category: data['category'] ?? '',
      description: data['description'] ?? '',
      imageUrls: List<String>.from(data['images'] ?? data['image_urls'] ?? []),
      id: docId,
      location: data['location'] ?? '',
      sellerId: sellerId ?? data['uid'],
      sellerName: sellerName,
      sellerImage: sellerImage,
      isSold: data['isSold'] ?? false,
    );
  }
}
