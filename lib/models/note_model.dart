class Post {
  final int? id;
  final int? userId;
  final String title;
  final String body;

  const Post({this.id, this.userId, required this.title, required this.body});

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'],
      userId: json['userId'],
      title: json['title'] ?? '',
      body: json['body'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (userId != null) 'userId': userId,
      'title': title,
      'body': body,
    };
  }

  String get category {
    final lowerTitle = title.toLowerCase();
    final lowerBody = body.toLowerCase();
    if (lowerTitle.contains('flutter') || lowerBody.contains('provider') || lowerTitle.contains('dart')) return 'Flutter';
    if (lowerTitle.contains('python') || lowerBody.contains('django')) return 'Python';
    if (lowerTitle.contains('cyber') || lowerBody.contains('security') || lowerBody.contains('network')) return 'Security';
    return 'General Note';
  }

  Post copyWith({int? id, int? userId, String? title, String? body}) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
    );
  }
}