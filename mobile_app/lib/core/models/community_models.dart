class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.gradeId,
    required this.postType,
    required this.title,
    required this.body,
    required this.moderationStatus,
    required this.createdAt,
    this.likesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
  });

  final String id;
  final String authorId;
  final String authorName;
  final int gradeId;
  final String postType; // 'note' | 'quiz' | 'flashcard' | 'article'
  final String title;
  final String body;
  final String moderationStatus; // 'pending' | 'approved' | 'rejected'
  final DateTime createdAt;
  final int likesCount;
  final bool isLiked;
  final bool isSaved;

  CommunityPost copyWith({
    int? likesCount,
    bool? isLiked,
    bool? isSaved,
    String? moderationStatus,
  }) {
    return CommunityPost(
      id: id,
      authorId: authorId,
      authorName: authorName,
      gradeId: gradeId,
      postType: postType,
      title: title,
      body: body,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      createdAt: createdAt,
      likesCount: likesCount ?? this.likesCount,
      isLiked: isLiked ?? this.isLiked,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'author_id': authorId,
        'author_name': authorName,
        'grade_id': gradeId,
        'post_type': postType,
        'title': title,
        'body': body,
        'moderation_status': moderationStatus,
        'likes_count': likesCount,
        'created_at': createdAt.toIso8601String(),
      };

  factory CommunityPost.fromJson(Map<String, dynamic> j) => CommunityPost(
        id: j['id'].toString(),
        authorId: (j['author_id'] ?? '').toString(),
        authorName: (j['author_name'] ?? 'دانش‌آموز علوم‌آموز').toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        postType: (j['post_type'] ?? 'article').toString(),
        title: (j['title'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        moderationStatus: (j['moderation_status'] ?? 'pending').toString(),
        likesCount: ((j['likes_count'] ?? 0) as num).toInt(),
        createdAt: DateTime.tryParse((j['created_at'] ?? '').toString()) ??
            DateTime.now(),
      );
}
