class UserProfileModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String birth;
  final String imageUrl;
  final String location;

  UserProfileModel({
    required this.location,
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.birth,
    required this.imageUrl,
  });

  // Convert model to Supabase map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'gender': gender,
      'birth': birth,
      'image_url': imageUrl,
      'location': location,
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  // Convert Supabase map to model
  factory UserProfileModel.fromMap(Map<String, dynamic> map) {
    return UserProfileModel(
      location: map['location'],
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      gender: map['gender'] ?? '',
      birth: map['birth'] ?? '',
      imageUrl: map['image_url'] ?? '',
    );
  }
}
