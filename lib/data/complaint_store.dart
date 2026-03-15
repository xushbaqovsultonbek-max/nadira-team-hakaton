import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/complaint.dart';
import 'seed.dart';

class ComplaintStore extends ChangeNotifier {
  List<Complaint> _complaints = [];
  int _nextId = 1;

  List<Complaint> get complaints => _complaints;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('mymahalla_complaints');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _complaints = list.map((j) => Complaint.fromJson(j)).toList();
      _nextId = prefs.getInt('mymahalla_next_id') ?? _complaints.length + 1;
    } else {
      _complaints = getSeedComplaints();
      _nextId = _complaints.length + 1;
      await _save();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mymahalla_complaints', jsonEncode(_complaints.map((c) => c.toJson()).toList()));
    await prefs.setInt('mymahalla_next_id', _nextId);
  }

  String _genTicketId() {
    final tid = 'MM-2026-${_nextId.toString().padLeft(3, '0')}';
    _nextId++;
    return tid;
  }

  Future<Complaint> addComplaint({
    required String type, required String category, required String title,
    required String description, required String address, required String mahallId,
    required String tumanId, required String citizenName, required String citizenPhone,
    List<String> photos = const [],
    List<MediaAttachment> media = const [],
  }) async {
    final now = DateTime.now().toIso8601String();
    final id = 'c${_nextId.toString().padLeft(3, '0')}';
    final ticketId = _genTicketId();
    final c = Complaint(
      id: id, ticketId: ticketId, type: type, category: category,
      title: title, description: description, address: address,
      mahallId: mahallId, tumanId: tumanId,
      citizenName: citizenName, citizenPhone: citizenPhone,
      photos: photos, media: media, status: 'new', createdAt: now, updatedAt: now,
      timeline: [TimelineEntry(status: 'new', comment: 'Qabul qilindi', date: now, by: 'system')],
    );
    _complaints.add(c);
    await _save();
    notifyListeners();
    return c;
  }

  Future<void> updateComplaint(String id, {String? status, String? assignedTo, Appeal? appeal, List<String>? photos}) async {
    final c = _complaints.firstWhere((c) => c.id == id);
    if (status != null) c.status = status;
    if (assignedTo != null) c.assignedTo = assignedTo;
    if (appeal != null) c.appeal = appeal;
    if (photos != null) c.photos = photos;
    c.updatedAt = DateTime.now().toIso8601String();
    await _save();
    notifyListeners();
  }

  Future<void> addTimelineEntry(String id, {String? status, required String comment, required String by}) async {
    final c = _complaints.firstWhere((c) => c.id == id);
    final now = DateTime.now().toIso8601String();
    c.timeline.add(TimelineEntry(status: status, comment: comment, date: now, by: by));
    if (status != null) c.status = status;
    c.updatedAt = now;
    await _save();
    notifyListeners();
  }

  Future<void> delegateComplaint(String id, String workerId, String comment) async {
    final c = _complaints.firstWhere((c) => c.id == id);
    final now = DateTime.now().toIso8601String();
    c.assignedTo = workerId;
    c.status = 'delegated';
    c.updatedAt = now;
    c.timeline.add(TimelineEntry(status: 'delegated', comment: comment, date: now, by: 'raisi'));
    await _save();
    notifyListeners();
  }

  Future<void> submitFeedback(String id, {required int stars, required bool solved, required String comment}) async {
    final c = _complaints.firstWhere((c) => c.id == id);
    c.feedback = Feedback(stars: stars, solved: solved, comment: comment, date: DateTime.now().toIso8601String());
    c.updatedAt = DateTime.now().toIso8601String();
    await _save();
    notifyListeners();
  }

  Future<void> submitAppeal(String id, String reason) async {
    final c = _complaints.firstWhere((c) => c.id == id);
    c.appeal = Appeal(reason: reason, status: 'pending', date: DateTime.now().toIso8601String());
    c.updatedAt = DateTime.now().toIso8601String();
    await _save();
    notifyListeners();
  }

  List<Complaint> findByTicketOrPhone(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return _complaints.where((c) =>
      c.ticketId.toLowerCase().contains(q) || c.citizenPhone.contains(q)
    ).toList();
  }
}
