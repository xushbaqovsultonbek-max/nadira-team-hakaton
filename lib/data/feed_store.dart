import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post.dart';
import 'feed_seed.dart';
import 'complaint_store.dart';
import 'constants.dart';

class FeedStore extends ChangeNotifier {
  List<Post> _posts = [];
  int _nextId = 1;
  ComplaintStore? _complaintStore;

  List<Post> get posts => _posts;

  void setComplaintStore(ComplaintStore store) {
    _complaintStore = store;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('mymahalla_feed_posts');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _posts = list.map((j) => Post.fromJson(j)).toList();
      _nextId = prefs.getInt('mymahalla_feed_next_id') ?? _posts.length + 1;
    } else {
      _posts = getSeedPosts();
      _nextId = _posts.length + 1;
      await _save();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mymahalla_feed_posts', jsonEncode(_posts.map((p) => p.toJson()).toList()));
    await prefs.setInt('mymahalla_feed_next_id', _nextId);
  }

  Future<Post> addPost({
    required String type,
    String? category,
    required String title,
    required String description,
    required String authorName,
    required String authorPhone,
    required String mahallId,
    List<String> photos = const [],
  }) async {
    final now = DateTime.now().toIso8601String();
    final id = 'p${_nextId.toString().padLeft(3, '0')}';
    _nextId++;

    final post = Post(
      id: id,
      type: type,
      category: category,
      title: title,
      description: description,
      authorName: authorName,
      authorPhone: authorPhone,
      mahallId: mahallId,
      createdAt: now,
      photos: photos,
      likes: 0,
      likedBy: [],
      comments: [],
    );

    // Auto-create complaint for complaints and suggestions
    if ((type == 'complaint' || type == 'suggestion') && _complaintStore != null && category != null) {
      final mahalla = getMahallaById(mahallId);
      final complaint = await _complaintStore!.addComplaint(
        type: 'public',
        category: category,
        title: title,
        description: description,
        address: mahalla?.name ?? '',
        mahallId: mahallId,
        tumanId: mahalla?.tumanId ?? 't1',
        citizenName: authorName,
        citizenPhone: authorPhone,
        photos: photos,
      );
      post.complaintId = complaint.ticketId;
    }

    _posts.insert(0, post);
    await _save();
    notifyListeners();
    return post;
  }

  Future<void> toggleLike(String postId, String phone) async {
    final post = _posts.firstWhere((p) => p.id == postId);
    final liked = List<String>.from(post.likedBy);
    if (liked.contains(phone)) {
      liked.remove(phone);
      post.likes--;
    } else {
      liked.add(phone);
      post.likes++;
    }
    post.likedBy = liked;
    await _save();
    notifyListeners();
  }

  Future<void> addComment(String postId, {
    required String authorName,
    required String authorPhone,
    required String text,
  }) async {
    final post = _posts.firstWhere((p) => p.id == postId);
    final now = DateTime.now().toIso8601String();
    final commentId = 'pc${DateTime.now().millisecondsSinceEpoch}';
    final comments = List<PostComment>.from(post.comments);
    comments.add(PostComment(
      id: commentId,
      authorName: authorName,
      authorPhone: authorPhone,
      text: text,
      createdAt: now,
    ));
    post.comments = comments;
    await _save();
    notifyListeners();
  }

  List<Post> getPostsByType(String? type) {
    if (type == null) return List.from(_posts);
    return _posts.where((p) => p.type == type).toList();
  }

  List<Post> getPostsByMahalla(String mahallId) {
    return _posts.where((p) => p.mahallId == mahallId).toList();
  }
}
