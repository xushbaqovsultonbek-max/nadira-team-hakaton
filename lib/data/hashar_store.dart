import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HasharEvent {
  final String id;
  final String title;
  final String description;
  final String date; // ISO date
  final String time; // e.g. "09:00"
  final String location;
  final String organizer;
  final String whatToBring; // e.g. "Supurgi, qo'lqop"
  final String mahallId;
  List<String> participants; // phone numbers
  String status; // upcoming, active, done

  HasharEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.location,
    required this.organizer,
    this.whatToBring = '',
    required this.mahallId,
    this.participants = const [],
    this.status = 'upcoming',
  });

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'description': description,
    'date': date, 'time': time, 'location': location,
    'organizer': organizer, 'whatToBring': whatToBring,
    'mahallId': mahallId, 'participants': participants, 'status': status,
  };

  factory HasharEvent.fromJson(Map<String, dynamic> j) => HasharEvent(
    id: j['id'] ?? '', title: j['title'] ?? '', description: j['description'] ?? '',
    date: j['date'] ?? '', time: j['time'] ?? '', location: j['location'] ?? '',
    organizer: j['organizer'] ?? '', whatToBring: j['whatToBring'] ?? '',
    mahallId: j['mahallId'] ?? '', participants: List<String>.from(j['participants'] ?? []),
    status: j['status'] ?? 'upcoming',
  );

  bool isJoined(String phone) => participants.contains(phone);
}

class HasharStore extends ChangeNotifier {
  List<HasharEvent> _events = [];
  int _nextId = 1;

  List<HasharEvent> get events => _events;

  List<HasharEvent> get upcomingEvents =>
      _events.where((e) => e.status == 'upcoming' || e.status == 'active').toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  HasharEvent? get nextEvent => upcomingEvents.isEmpty ? null : upcomingEvents.first;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('mymahalla_hashar');
    if (data != null) {
      final list = jsonDecode(data) as List;
      _events = list.map((j) => HasharEvent.fromJson(j)).toList();
      _nextId = prefs.getInt('mymahalla_hashar_next') ?? _events.length + 1;
    } else {
      _events = _getSeedEvents();
      _nextId = _events.length + 1;
      await _save();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mymahalla_hashar', jsonEncode(_events.map((e) => e.toJson()).toList()));
    await prefs.setInt('mymahalla_hashar_next', _nextId);
  }

  Future<void> toggleJoin(String eventId, String phone) async {
    final event = _events.firstWhere((e) => e.id == eventId);
    final list = List<String>.from(event.participants);
    if (list.contains(phone)) {
      list.remove(phone);
    } else {
      list.add(phone);
    }
    event.participants = list;
    await _save();
    notifyListeners();
  }

  Future<HasharEvent> createEvent({
    required String title,
    required String description,
    required String date,
    required String time,
    required String location,
    required String organizer,
    String whatToBring = '',
    required String mahallId,
  }) async {
    final event = HasharEvent(
      id: 'h${_nextId.toString().padLeft(3, '0')}',
      title: title,
      description: description,
      date: date,
      time: time,
      location: location,
      organizer: organizer,
      whatToBring: whatToBring,
      mahallId: mahallId,
      participants: [],
      status: 'upcoming',
    );
    _nextId++;
    _events.add(event);
    await _save();
    notifyListeners();
    return event;
  }

  List<HasharEvent> _getSeedEvents() {
    return [
      HasharEvent(
        id: 'h001',
        title: "Mahalla ko'chalarini tozalash",
        description: "Bahorgi umumiy hashar! Barcha ko'chalarni supuramiz, axlat yig'amiz, daraxtlarni oqlaymiz. Hammani kutamiz!",
        date: '2026-03-22',
        time: '09:00',
        location: '3-uy oldidagi maydon',
        organizer: 'Karimov A. (Rais)',
        whatToBring: "Supurgi, qo'lqop, vedrolar",
        mahallId: 'm1',
        participants: ['+998901111111', '+998902222222', '+998903333333', '+998904444444', '+998905555555',
          '+998906666666', '+998907777777', '+998908888888', '+998909999999', '+998910000000',
          '+998911111111', '+998912222222', '+998913333333', '+998914444444', '+998915555555',
          '+998916666666', '+998917777777', '+998918888888'],
        status: 'upcoming',
      ),
      HasharEvent(
        id: 'h002',
        title: "Bolalar maydonchasi qurilishi",
        description: "7-uy yonida yangi bolalar maydonchasini birga quramiz. Usta kerak emas — hammasi tayyor detallardan yig'iladi. Keling, bolalarimiz uchun!",
        date: '2026-03-29',
        time: '10:00',
        location: '7-uy yonidagi bo\'sh maydon',
        organizer: 'Yoshlar Yetakchisi',
        whatToBring: "Gayka kalit, molotok, qo'lqop",
        mahallId: 'm1',
        participants: ['+998901111111', '+998902222222', '+998903333333', '+998904444444',
          '+998905555555', '+998906666666', '+998907777777'],
        status: 'upcoming',
      ),
      HasharEvent(
        id: 'h003',
        title: "Ariq tozalash",
        description: "9-uy orqasidagi ariqni tozalaymiz. Yomg'ir mavsumi oldidan ariqlarni ochish kerak. Birga qilsak tez bo'ladi!",
        date: '2026-04-05',
        time: '08:00',
        location: '9-uy orqasi',
        organizer: 'Karimov A. (Rais)',
        whatToBring: "Belkurak, ketmon, rezina etik",
        mahallId: 'm1',
        participants: ['+998901111111', '+998902222222', '+998903333333', '+998904444444', '+998905555555'],
        status: 'upcoming',
      ),
      HasharEvent(
        id: 'h004',
        title: "Daraxt ekish aksiyasi",
        description: "Mahallaga 50 ta yangi daraxt ekamiz! Ko'kalamzorlashtirish — barcha uchun. Har bir oila kamida bitta daraxt eksin!",
        date: '2026-04-12',
        time: '09:00',
        location: 'Markaziy ko\'cha bo\'ylab',
        organizer: 'Ekologiya bo\'limi',
        whatToBring: "Belkurak (nihollar tayyor)",
        mahallId: 'm1',
        participants: ['+998901111111', '+998902222222', '+998903333333'],
        status: 'upcoming',
      ),
    ];
  }
}
