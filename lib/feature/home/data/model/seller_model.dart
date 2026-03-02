class SellerModel {
  final String name;
  final double earning;
  final String avatarPath;
  final int booksCount;
  final String uid;

  SellerModel({
    required this.name,
    required this.earning,
    required this.avatarPath,
    required this.booksCount,
    required this.uid,
  });
  // Convert model to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'image_url': avatarPath,
      'booksCount': booksCount,
      'uid': uid,
    };
  }

  // Convert Firestore map to model
  factory SellerModel.fromMap(Map<String, dynamic> map) {
    return SellerModel(
      name: map['name'] ?? '',
      earning: map['earning'] ?? 0.0,
      avatarPath: map['image_url'] ?? '',
      booksCount: map['booksCount'] ?? 0,
      uid: map['uid'] ?? '',
    );
  }
}
