class ReviewerModel {
  final String id;
  final String fullName;
  final String avatarUrl;

  ReviewerModel({
    required this.id,
    required this.fullName,
    required this.avatarUrl,
  });

  factory ReviewerModel.fromJson(Map<String, dynamic> json) {
    return ReviewerModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? 'Pengguna',
      avatarUrl: json['avatar_url'] ?? '',
    );
  }
}

class ReviewModel {
  final String id;
  final int rating;
  final String comment;
  final ReviewerModel reviewer;
  final String createdAt;
  final String updatedAt;

  ReviewModel({
    required this.id,
    required this.rating,
    required this.comment,
    required this.reviewer,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final reviewerJson = json['reviewer'] ?? {};
    
    return ReviewModel(
      id: json['id'] ?? '',
      rating: json['rating'] ?? 5,
      comment: json['comment'] ?? '',
      reviewer: ReviewerModel.fromJson(reviewerJson),
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }
}
