import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NavbatTicket {
  final String id;
  final int number;
  final String reason; // consultation, document, application, complaint, other
  final String citizenName;
  final String citizenPhone;
  final String date; // ISO date (yyyy-MM-dd)
  final String timeSlot; // 'morning' or 'afternoon'
  String status; // waiting, serving, done, cancelled
  final String createdAt;

  NavbatTicket({
    required this.id,
    required this.number,
    required this.reason,
    required this.citizenName,
    required this.citizenPhone,
    required this.date,
    required this.timeSlot,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'number': number, 'reason': reason,
    'citizenName': citizenName, 'citizenPhone': citizenPhone,
    'date': date, 'timeSlot': timeSlot, 'status': status, 'createdAt': createdAt,
  };

  factory NavbatTicket.fromJson(Map<String, dynamic> j) => NavbatTicket(
    id: j['id'] ?? '', number: j['number'] ?? 0, reason: j['reason'] ?? '',
    citizenName: j['citizenName'] ?? '', citizenPhone: j['citizenPhone'] ?? '',
    date: j['date'] ?? '', timeSlot: j['timeSlot'] ?? 'morning',
    status: j['status'] ?? 'waiting', createdAt: j['createdAt'] ?? '',
  );
}

class NavbatStore extends ChangeNotifier {
  List<NavbatTicket> _tickets = [];
  int _nextNumber = 1;
  int _currentServing = 0;

  List<NavbatTicket> get tickets => _tickets;
  int get currentServing => _currentServing;

  String get todayStr {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  List<NavbatTicket> get todayTickets =>
      _tickets.where((t) => t.date == todayStr && t.status != 'cancelled').toList();

  int get todayWaiting =>
      todayTickets.where((t) => t.status == 'waiting').length;

  NavbatTicket? getMyTicket(String phone) {
    final today = todayTickets.where((t) => t.citizenPhone == phone && t.status == 'waiting').toList();
    return today.isEmpty ? null : today.first;
  }

  int getPosition(NavbatTicket ticket) {
    final waiting = todayTickets.where((t) => t.status == 'waiting' && t.number <= ticket.number).toList();
    return waiting.length;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('mymahalla_navbat');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _tickets = list.map((j) => NavbatTicket.fromJson(j)).toList();
      _nextNumber = prefs.getInt('mymahalla_navbat_next') ?? _tickets.length + 1;
      _currentServing = prefs.getInt('mymahalla_navbat_serving') ?? 0;
    } else {
      // Seed with some demo tickets for today
      _tickets = _getSeedTickets();
      _nextNumber = _tickets.length + 1;
      _currentServing = 3;
      await _save();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mymahalla_navbat', jsonEncode(_tickets.map((t) => t.toJson()).toList()));
    await prefs.setInt('mymahalla_navbat_next', _nextNumber);
    await prefs.setInt('mymahalla_navbat_serving', _currentServing);
  }

  Future<NavbatTicket> takeTicket({
    required String reason,
    required String citizenName,
    required String citizenPhone,
    required String timeSlot,
  }) async {
    final now = DateTime.now();
    final ticket = NavbatTicket(
      id: 'nv${_nextNumber.toString().padLeft(3, '0')}',
      number: _nextNumber,
      reason: reason,
      citizenName: citizenName,
      citizenPhone: citizenPhone,
      date: todayStr,
      timeSlot: timeSlot,
      status: 'waiting',
      createdAt: now.toIso8601String(),
    );
    _nextNumber++;
    _tickets.add(ticket);
    await _save();
    notifyListeners();
    return ticket;
  }

  Future<void> cancelTicket(String id) async {
    final ticket = _tickets.firstWhere((t) => t.id == id);
    ticket.status = 'cancelled';
    await _save();
    notifyListeners();
  }

  List<NavbatTicket> getHistory(String phone) {
    return _tickets.where((t) => t.citizenPhone == phone).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<NavbatTicket> _getSeedTickets() {
    final today = todayStr;
    return [
      NavbatTicket(id: 'nv001', number: 1, reason: 'document', citizenName: 'Aliyev Sardor', citizenPhone: '+998911111111', date: today, timeSlot: 'morning', status: 'done', createdAt: '${today}T08:30:00.000'),
      NavbatTicket(id: 'nv002', number: 2, reason: 'consultation', citizenName: 'Rahimova Dilnoza', citizenPhone: '+998922222222', date: today, timeSlot: 'morning', status: 'done', createdAt: '${today}T08:45:00.000'),
      NavbatTicket(id: 'nv003', number: 3, reason: 'application', citizenName: 'Tursunov Jasur', citizenPhone: '+998933333333', date: today, timeSlot: 'morning', status: 'serving', createdAt: '${today}T09:00:00.000'),
      NavbatTicket(id: 'nv004', number: 4, reason: 'document', citizenName: 'Karimova Nodira', citizenPhone: '+998944444444', date: today, timeSlot: 'morning', status: 'waiting', createdAt: '${today}T09:15:00.000'),
      NavbatTicket(id: 'nv005', number: 5, reason: 'consultation', citizenName: 'Umarov Bekzod', citizenPhone: '+998955555555', date: today, timeSlot: 'afternoon', status: 'waiting', createdAt: '${today}T09:30:00.000'),
      NavbatTicket(id: 'nv006', number: 6, reason: 'complaint', citizenName: 'Holmatova Nargiza', citizenPhone: '+998966666666', date: today, timeSlot: 'afternoon', status: 'waiting', createdAt: '${today}T09:45:00.000'),
    ];
  }
}
