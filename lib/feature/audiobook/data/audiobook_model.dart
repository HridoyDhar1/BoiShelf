class AudioBook {
  final String id;
  final String title;
  final String author;
  final String uploaderId;
  final String uploaderName;
  final String uploaderImage;
  final String audioUrl;
  final String? pdfUrl;
  final String description;
  final String coverImageUrl;
  final bool isPremium;
  final double price;
  final int duration;
  final int views;
  final double rating;
  final int reviews;
  final DateTime createdAt;
  final List<String> genres;
  final String language;
  final String narratorVoice;
  final String extractedText;

  AudioBook({
    required this.id,
    required this.title,
    required this.author,
    required this.uploaderId,
    required this.uploaderName,
    required this.uploaderImage,
    required this.audioUrl,
    this.pdfUrl,
    required this.description,
    required this.coverImageUrl,
    required this.isPremium,
    required this.price,
    required this.duration,
    required this.views,
    required this.rating,
    required this.reviews,
    required this.createdAt,
    required this.genres,
    required this.language,
    required this.narratorVoice,
    required this.extractedText,
  });

  factory AudioBook.fromJson(Map<String, dynamic> json) {
    return AudioBook(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      uploaderId: json['uploaderId'] ?? '',
      uploaderName: json['uploaderName'] ?? '',
      uploaderImage: json['uploaderImage'] ?? '',
      audioUrl: json['audioUrl'] ?? '',
      pdfUrl: json['pdfUrl'],
      description: json['description'] ?? '',
      coverImageUrl: json['coverImageUrl'] ?? '',
      isPremium: json['isPremium'] ?? false,
      price: (json['price'] ?? 0).toDouble(),
      duration: json['duration'] ?? 0,
      views: json['views'] ?? 0,
      rating: (json['rating'] ?? 0).toDouble(),
      reviews: json['reviews'] ?? 0,
      createdAt: _parseDateTime(json['createdAt']) ?? DateTime.now(),
      genres: List<String>.from(json['genres'] ?? []),
      language: json['language'] ?? 'English',
      narratorVoice: json['narratorVoice'] ?? 'AI James',
      extractedText: json['extractedText'] ?? '',
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'uploaderId': uploaderId,
      'uploaderName': uploaderName,
      'uploaderImage': uploaderImage,
      'audioUrl': audioUrl,
      'pdfUrl': pdfUrl,
      'description': description,
      'coverImageUrl': coverImageUrl,
      'isPremium': isPremium,
      'price': price,
      'duration': duration,
      'views': views,
      'rating': rating,
      'reviews': reviews,
      'createdAt': createdAt,
      'genres': genres,
      'language': language,
      'narratorVoice': narratorVoice,
      'extractedText': extractedText,
    };
  }

  String get priceDisplay {
    return isPremium ? '\$${price.toStringAsFixed(2)}' : 'Free';
  }

  String get durationDisplay {
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}

class NarratorVoice {
  final String id;
  final String name;
  final String imageUrl;
  final String description;

  NarratorVoice({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.description,
  });
}
