class PostComment {
  final String id;
  final String authorName;
  final String authorPhone;
  final String text;
  final String createdAt;
  int likes;

  PostComment({
    required this.id,
    required this.authorName,
    required this.authorPhone,
    required this.text,
    required this.createdAt,
    this.likes = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'authorName': authorName, 'authorPhone': authorPhone,
    'text': text, 'createdAt': createdAt, 'likes': likes,
  };

  factory PostComment.fromJson(Map<String, dynamic> j) => PostComment(
    id: j['id'] ?? '',
    authorName: j['authorName'] ?? '',
    authorPhone: j['authorPhone'] ?? '',
    text: j['text'] ?? '',
    createdAt: j['createdAt'] ?? '',
    likes: j['likes'] ?? 0,
  );
}

class Post {
  final String id;
  final String type; // complaint, suggestion, question, news, thanks
  final String? category; // if complaint/suggestion — links to AppCategory
  final String title;
  final String description;
  final String authorName;
  final String authorPhone;
  final String mahallId;
  final String createdAt;
  List<String> photos;
  int likes;
  List<String> likedBy; // phone numbers
  List<PostComment> comments;
  String? complaintId; // if auto-created complaint

  Post({
    required this.id,
    required this.type,
    this.category,
    required this.title,
    required this.description,
    required this.authorName,
    required this.authorPhone,
    required this.mahallId,
    required this.createdAt,
    this.photos = const [],
    this.likes = 0,
    this.likedBy = const [],
    this.comments = const [],
    this.complaintId,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'type': type, 'category': category,
    'title': title, 'description': description,
    'authorName': authorName, 'authorPhone': authorPhone,
    'mahallId': mahallId, 'createdAt': createdAt,
    'photos': photos, 'likes': likes, 'likedBy': likedBy,
    'comments': comments.map((c) => c.toJson()).toList(),
    'complaintId': complaintId,
  };

  factory Post.fromJson(Map<String, dynamic> j) => Post(
    id: j['id'] ?? '',
    type: j['type'] ?? 'news',
    category: j['category'],
    title: j['title'] ?? '',
    description: j['description'] ?? '',
    authorName: j['authorName'] ?? '',
    authorPhone: j['authorPhone'] ?? '',
    mahallId: j['mahallId'] ?? '',
    createdAt: j['createdAt'] ?? '',
    photos: List<String>.from(j['photos'] ?? []),
    likes: j['likes'] ?? 0,
    likedBy: List<String>.from(j['likedBy'] ?? []),
    comments: (j['comments'] as List?)?.map((c) => PostComment.fromJson(c)).toList() ?? [],
    complaintId: j['complaintId'],
  );
}
