class MediaAttachment {
  final String path;      // file path or base64 data URI (web)
  final String type;      // 'photo' or 'video'
  final String addedAt;

  MediaAttachment({required this.path, required this.type, required this.addedAt});

  Map<String, dynamic> toJson() => {'path': path, 'type': type, 'addedAt': addedAt};

  factory MediaAttachment.fromJson(Map<String, dynamic> j) => MediaAttachment(
    path: j['path'] ?? '', type: j['type'] ?? 'photo', addedAt: j['addedAt'] ?? '',
  );

  bool get isPhoto => type == 'photo';
  bool get isVideo => type == 'video';
}

class TimelineEntry {
  final String? status;
  final String comment;
  final String date;
  final String by;

  TimelineEntry({this.status, required this.comment, required this.date, required this.by});

  Map<String, dynamic> toJson() => {'status': status, 'comment': comment, 'date': date, 'by': by};

  factory TimelineEntry.fromJson(Map<String, dynamic> j) =>
      TimelineEntry(status: j['status'], comment: j['comment'] ?? '', date: j['date'] ?? '', by: j['by'] ?? '');
}

class Feedback {
  final int stars;
  final bool solved;
  final String comment;
  final String date;

  Feedback({required this.stars, required this.solved, required this.comment, required this.date});

  Map<String, dynamic> toJson() => {'stars': stars, 'solved': solved, 'comment': comment, 'date': date};

  factory Feedback.fromJson(Map<String, dynamic> j) =>
      Feedback(stars: j['stars'] ?? 0, solved: j['solved'] ?? false, comment: j['comment'] ?? '', date: j['date'] ?? '');
}

class Appeal {
  final String reason;
  String status; // pending, approved, rejected
  final String date;
  String tumanComment;
  String resolvedDate;

  Appeal({required this.reason, required this.status, required this.date, this.tumanComment = '', this.resolvedDate = ''});

  Map<String, dynamic> toJson() => {
    'reason': reason, 'status': status, 'date': date,
    'tumanComment': tumanComment, 'resolvedDate': resolvedDate,
  };

  factory Appeal.fromJson(Map<String, dynamic> j) => Appeal(
    reason: j['reason'] ?? '', status: j['status'] ?? 'pending', date: j['date'] ?? '',
    tumanComment: j['tumanComment'] ?? '', resolvedDate: j['resolvedDate'] ?? '',
  );
}

class Complaint {
  final String id;
  final String ticketId;
  final String type; // public, personal
  final String category;
  String title;
  String description;
  String address;
  final String mahallId;
  final String tumanId;
  final String citizenName;
  final String citizenPhone;
  List<String> photos;
  List<MediaAttachment> media;
  String status;
  String? assignedTo;
  final String createdAt;
  String updatedAt;
  List<TimelineEntry> timeline;
  Feedback? feedback;
  Appeal? appeal;

  Complaint({
    required this.id, required this.ticketId, required this.type, required this.category,
    required this.title, required this.description, required this.address,
    required this.mahallId, required this.tumanId, required this.citizenName, required this.citizenPhone,
    this.photos = const [], this.media = const [], required this.status, this.assignedTo,
    required this.createdAt, required this.updatedAt,
    required this.timeline, this.feedback, this.appeal,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'ticketId': ticketId, 'type': type, 'category': category,
    'title': title, 'description': description, 'address': address,
    'mahallId': mahallId, 'tumanId': tumanId,
    'citizenName': citizenName, 'citizenPhone': citizenPhone,
    'photos': photos, 'media': media.map((m) => m.toJson()).toList(),
    'status': status, 'assignedTo': assignedTo,
    'createdAt': createdAt, 'updatedAt': updatedAt,
    'timeline': timeline.map((t) => t.toJson()).toList(),
    'feedback': feedback?.toJson(),
    'appeal': appeal?.toJson(),
  };

  factory Complaint.fromJson(Map<String, dynamic> j) => Complaint(
    id: j['id'] ?? '', ticketId: j['ticketId'] ?? '', type: j['type'] ?? 'public',
    category: j['category'] ?? '', title: j['title'] ?? '', description: j['description'] ?? '',
    address: j['address'] ?? '', mahallId: j['mahallId'] ?? '', tumanId: j['tumanId'] ?? '',
    citizenName: j['citizenName'] ?? '', citizenPhone: j['citizenPhone'] ?? '',
    photos: List<String>.from(j['photos'] ?? []),
    media: (j['media'] as List?)?.map((m) => MediaAttachment.fromJson(m)).toList() ?? [],
    status: j['status'] ?? 'new', assignedTo: j['assignedTo'],
    createdAt: j['createdAt'] ?? '', updatedAt: j['updatedAt'] ?? '',
    timeline: (j['timeline'] as List?)?.map((t) => TimelineEntry.fromJson(t)).toList() ?? [],
    feedback: j['feedback'] != null ? Feedback.fromJson(j['feedback']) : null,
    appeal: j['appeal'] != null ? Appeal.fromJson(j['appeal']) : null,
  );
}
