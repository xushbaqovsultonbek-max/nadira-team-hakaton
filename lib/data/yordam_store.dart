import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Models ─────────────────────────────────────────────

class YordamCategory {
  final String id, icon, uz, ru;
  const YordamCategory({required this.id, required this.icon, required this.uz, required this.ru});
}

class YordamDonation {
  final String donorName;
  final int amount;
  final String date;
  YordamDonation({required this.donorName, required this.amount, required this.date});

  Map<String, dynamic> toJson() => {'donorName': donorName, 'amount': amount, 'date': date};
  factory YordamDonation.fromJson(Map<String, dynamic> j) =>
      YordamDonation(donorName: j['donorName'], amount: j['amount'], date: j['date']);
}

class YordamRequest {
  final String id;
  final String mahallId;
  String status; // active | closed
  final String name;
  final int? age;
  final String photo;
  final String location;
  final String story;
  final String category;
  final String categoryLabel;
  final String urgency; // urgent | normal
  final String? diagnosis;
  final String? hospital;
  final int familySize;
  final String familyDetails;
  final bool isPovertyRegistry;
  final int goalAmount;
  int collectedAmount;
  int donorsCount;
  final String createdAt;
  String? closedAt;
  List<YordamDonation> donations;

  YordamRequest({
    required this.id,
    required this.mahallId,
    required this.status,
    required this.name,
    this.age,
    required this.photo,
    required this.location,
    required this.story,
    required this.category,
    required this.categoryLabel,
    required this.urgency,
    this.diagnosis,
    this.hospital,
    required this.familySize,
    required this.familyDetails,
    required this.isPovertyRegistry,
    required this.goalAmount,
    required this.collectedAmount,
    required this.donorsCount,
    required this.createdAt,
    this.closedAt,
    required this.donations,
  });

  double get progress => goalAmount > 0 ? (collectedAmount / goalAmount).clamp(0.0, 1.0) : 0;
  int get remaining => (goalAmount - collectedAmount).clamp(0, goalAmount);
  bool get isUrgent => urgency == 'urgent';
  bool get isClosed => status == 'closed';

  Map<String, dynamic> toJson() => {
    'id': id, 'mahallId': mahallId, 'status': status,
    'name': name, 'age': age, 'photo': photo, 'location': location,
    'story': story, 'category': category, 'categoryLabel': categoryLabel,
    'urgency': urgency, 'diagnosis': diagnosis, 'hospital': hospital,
    'familySize': familySize, 'familyDetails': familyDetails,
    'isPovertyRegistry': isPovertyRegistry,
    'goalAmount': goalAmount, 'collectedAmount': collectedAmount,
    'donorsCount': donorsCount, 'createdAt': createdAt, 'closedAt': closedAt,
    'donations': donations.map((d) => d.toJson()).toList(),
  };

  factory YordamRequest.fromJson(Map<String, dynamic> j) => YordamRequest(
    id: j['id'], mahallId: j['mahallId'], status: j['status'],
    name: j['name'], age: j['age'], photo: j['photo'], location: j['location'],
    story: j['story'], category: j['category'], categoryLabel: j['categoryLabel'],
    urgency: j['urgency'], diagnosis: j['diagnosis'], hospital: j['hospital'],
    familySize: j['familySize'] ?? 1, familyDetails: j['familyDetails'] ?? '',
    isPovertyRegistry: j['isPovertyRegistry'] ?? false,
    goalAmount: j['goalAmount'], collectedAmount: j['collectedAmount'],
    donorsCount: j['donorsCount'], createdAt: j['createdAt'], closedAt: j['closedAt'],
    donations: (j['donations'] as List?)?.map((d) => YordamDonation.fromJson(d)).toList() ?? [],
  );
}

class YordamSession {
  final String phone;
  final String mahallId;
  final String verifiedAt;
  YordamSession({required this.phone, required this.mahallId, required this.verifiedAt});
  Map<String, dynamic> toJson() => {'phone': phone, 'mahallId': mahallId, 'verifiedAt': verifiedAt};
  factory YordamSession.fromJson(Map<String, dynamic> j) =>
      YordamSession(phone: j['phone'], mahallId: j['mahallId'], verifiedAt: j['verifiedAt']);
}

// ─── Constants ──────────────────────────────────────────

const yordamCategories = [
  YordamCategory(id: 'medical', icon: '\u{1F48A}', uz: 'Tibbiy yordam', ru: 'Медицинская'),
  YordamCategory(id: 'poor', icon: '\u{1F3E0}', uz: "Kam ta'minlangan", ru: 'Малоимущие'),
  YordamCategory(id: 'fire', icon: '\u{1F525}', uz: "Ofat (yong'in)", ru: 'Чрезвычайная'),
  YordamCategory(id: 'child', icon: '\u{1F476}', uz: "Ko'p bolali oila", ru: 'Многодетные'),
  YordamCategory(id: 'elderly', icon: '\u{1F474}', uz: "Keksa yolg'iz", ru: 'Одинокие пожилые'),
  YordamCategory(id: 'other', icon: '\u{1F91D}', uz: 'Boshqa', ru: 'Другое'),
];

const yordamMahallas = [
  {'id': 'm1', 'name': 'Chilonzor-9 MFY', 'raisiName': 'Karimov Alisher'},
  {'id': 'm2', 'name': 'Yunusobod-12 MFY', 'raisiName': 'Toshmatov Bobur'},
];

final yordamResidents = {
  'm1': ['+998901234567', '+998907654321', '+998901111111', '+998902222222', '+998903333333', '+998904444444'],
  'm2': ['+998905555555', '+998906666666'],
};

YordamCategory? getYordamCategory(String id) =>
    yordamCategories.where((c) => c.id == id).firstOrNull;

// ─── Seed data ──────────────────────────────────────────

final _seedRequests = [
  YordamRequest(
    id: 'h001', mahallId: 'm1', status: 'active',
    name: 'Madina', age: 0,
    photo: 'assets/yordam/madina_baby.jpg',
    location: 'Chilonzor-9 MFY, Toshkent',
    story: "Madina tug'ma yurak nuqsoni bilan tug'ilgan. Tug'ilganidan so'ng tekshiruvlar yurak nuqsoni borligini ko'rsatdi. Hozirda shifokorlar Madinaga imkon qadar tezroq yurakka operatsiya o'tkazishni tavsiya qilmoqda. Biroq oilaning og'ir moddiy va ijtimoiy ahvoli tufayli zarur jarrohlik davolanishni to'lash imkoniyati yo'q. Onasi — uy bekasi, otasi oddiy ishchi. Madina oiladagi eng kichik farzand, undan tashqari yana bitta bola bor. Hurmatli mahalla aholisi, Madinaga yordam qo'lingizni cho'zishingizni so'raymiz. Har qanday ko'mak, hatto eng kichigi ham, bu oila va bolakay uchun katta ahamiyatga ega.",
    category: 'medical', categoryLabel: 'Tibbiy yordam', urgency: 'urgent',
    diagnosis: "Tug'ma yurak nuqsoni / Врожденный порок сердца",
    hospital: "ToshPTI klinikasi (SAMPI) / Клиника ТашПМИ (САМПИ)",
    familySize: 4, familyDetails: 'Ona-ota + 2 farzand',
    isPovertyRegistry: true,
    goalAmount: 15000000, collectedAmount: 3800000, donorsCount: 34,
    createdAt: '2026-02-26T09:00:00', closedAt: null,
    donations: [
      YordamDonation(donorName: 'Anonim', amount: 500000, date: '2026-02-26T10:00:00'),
      YordamDonation(donorName: 'Akbar R.', amount: 200000, date: '2026-02-27T09:00:00'),
      YordamDonation(donorName: 'Anonim', amount: 100000, date: '2026-03-01T14:00:00'),
      YordamDonation(donorName: 'Nilufar K.', amount: 300000, date: '2026-03-05T08:00:00'),
      YordamDonation(donorName: 'Mehrli qo\'llar fondi', amount: 1000000, date: '2026-03-10T12:00:00'),
    ],
  ),
  YordamRequest(
    id: 'h002', mahallId: 'm1', status: 'active',
    name: "Aziz (5 oylik)", age: 0,
    photo: 'assets/yordam/aziz_baby.jpg',
    location: 'Chilonzor-9 MFY, Toshkent',
    story: "Aziz 5 oylik chaqaloq, yurak operatsiyasidan o'tdi. Operatsiya muvaffaqiyatli bo'ldi, lekin davolanish davom etmoqda. Oila tibbiy xarajatlarni ko'tarishga qiynalmoqda. Otasi kundalik ishchi, onasi bolasi yonida kasalxonada. Oilada yana 1 ta kichik bola bor. Azizning to'liq tiklanishi uchun qo'shimcha davolanish va dorilar kerak. Mahalla farzandimizga yordam bering!",
    category: 'medical', categoryLabel: 'Tibbiy yordam', urgency: 'urgent',
    diagnosis: "Yurak operatsiyasi (post-operativ davr)",
    hospital: "ToshPTI klinikasi (SAMPI)",
    familySize: 4, familyDetails: 'Ona-ota + 2 farzand',
    isPovertyRegistry: true,
    goalAmount: 10000000, collectedAmount: 4200000, donorsCount: 52,
    createdAt: '2026-03-01T11:00:00', closedAt: null,
    donations: [
      YordamDonation(donorName: 'Sardor M.', amount: 500000, date: '2026-03-01T14:00:00'),
      YordamDonation(donorName: 'Anonim', amount: 1000000, date: '2026-03-03T10:00:00'),
      YordamDonation(donorName: 'Bobur T.', amount: 200000, date: '2026-03-05T11:00:00'),
    ],
  ),
  YordamRequest(
    id: 'h003', mahallId: 'm1', status: 'active',
    name: "Nilufar (11 yosh)", age: 11,
    photo: 'assets/yordam/nilufar_girl.jpg',
    location: 'Chilonzor-9 MFY, Toshkent',
    story: "Nilufar — mahallaning iqtidorli qizi, maktabda a'lochi o'quvchi. Afsuski, oilaning moddiy ahvoli og'ir. Otasi vafot etgan, onasi kir yuvish bilan tirikchilik qilmoqda. Nilufarga maktab uchun zarur qurollar, kiyim-kechak va darsliklar kerak. Shuningdek, qiz tibbiy ko'rikdan o'tishi lozim. Mahallaning kelajagi bo'lgan bu bolaga yordam qo'lingizni cho'zing!",
    category: 'child', categoryLabel: "Ko'p bolali oila", urgency: 'normal',
    diagnosis: null, hospital: null,
    familySize: 3, familyDetails: 'Ona + 2 farzand (11, 7 yosh)',
    isPovertyRegistry: true,
    goalAmount: 3000000, collectedAmount: 890000, donorsCount: 18,
    createdAt: '2026-03-12T14:00:00', closedAt: null,
    donations: [
      YordamDonation(donorName: 'Anonim', amount: 200000, date: '2026-03-12T15:00:00'),
      YordamDonation(donorName: 'Dilnoza A.', amount: 150000, date: '2026-03-13T09:00:00'),
    ],
  ),
  YordamRequest(
    id: 'h004', mahallId: 'm1', status: 'closed',
    name: 'Karimova Malika (7 yosh)', age: 7,
    photo: 'https://picsum.photos/seed/yordam4/400/300',
    location: 'Chilonzor-9 MFY, Toshkent',
    story: "Malika operatsiyasi muvaffaqiyatli o'tdi! Mahalla aholisining birligi va yordami tufayli bu qizaloq sog'lom bo'ldi. Barcha yordamchilarga chin dildan rahmat!",
    category: 'medical', categoryLabel: 'Tibbiy yordam', urgency: 'normal',
    diagnosis: "Me'da kasalligi",
    hospital: 'Toshkent shahar bolalar kasalxonasi',
    familySize: 3, familyDetails: 'Ona-ota + qiz',
    isPovertyRegistry: false,
    goalAmount: 8000000, collectedAmount: 8000000, donorsCount: 87,
    createdAt: '2026-02-20T09:00:00', closedAt: '2026-03-05T16:00:00',
    donations: [],
  ),
  YordamRequest(
    id: 'h005', mahallId: 'm1', status: 'closed',
    name: "Yusupov Bahodir oilasi", age: null,
    photo: 'https://picsum.photos/seed/yordam5/400/300',
    location: 'Chilonzor-9 MFY, Toshkent',
    story: "Yong'in natijasida uy butunlay yonib ketdi. Mahalla aholisi yordami bilan oila yangi ijara topdi va birinchi oylik to'lovni amalga oshirdi. Rahmat hamqishloqlar!",
    category: 'fire', categoryLabel: "Ofat (yong'in)", urgency: 'normal',
    diagnosis: null, hospital: null,
    familySize: 4, familyDetails: 'Er-xotin + 2 bola',
    isPovertyRegistry: true,
    goalAmount: 5000000, collectedAmount: 5000000, donorsCount: 54,
    createdAt: '2026-02-10T09:00:00', closedAt: '2026-02-25T14:00:00',
    donations: [],
  ),
];

// ─── Store ──────────────────────────────────────────────

class YordamStore extends ChangeNotifier {
  List<YordamRequest> _requests = [];
  YordamSession? _session;
  bool _adminLoggedIn = false;
  Map<String, List<String>> _residents = {};
  late SharedPreferences _prefs;

  List<YordamRequest> get requests => _requests;
  YordamSession? get session => _session;
  bool get adminLoggedIn => _adminLoggedIn;
  bool get isVerified => _session != null;

  List<YordamRequest> get activeRequests {
    final list = _requests.where((r) => r.status == 'active').toList();
    list.sort((a, b) {
      if (a.isUrgent && !b.isUrgent) return -1;
      if (!a.isUrgent && b.isUrgent) return 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  List<YordamRequest> get closedRequests =>
      _requests.where((r) => r.status == 'closed').toList()
        ..sort((a, b) => (b.closedAt ?? b.createdAt).compareTo(a.closedAt ?? a.createdAt));

  int get totalCollected => _requests.fold(0, (sum, r) => sum + r.collectedAmount);
  int get totalDonors => _requests.fold(0, (sum, r) => sum + r.donorsCount);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    // Автоматическая сессия (верификация временно отключена)
    _session = YordamSession(phone: '+998901234567', mahallId: 'm1', verifiedAt: DateTime.now().toIso8601String());

    // Load admin
    _adminLoggedIn = _prefs.getBool('yordam_admin') ?? false;

    // Load residents
    final resJson = _prefs.getString('yordam_residents');
    if (resJson != null) {
      final map = jsonDecode(resJson) as Map<String, dynamic>;
      _residents = map.map((k, v) => MapEntry(k, List<String>.from(v)));
    } else {
      _residents = Map.from(yordamResidents);
      _prefs.setString('yordam_residents', jsonEncode(_residents));
    }

    // Load requests
    final reqJson = _prefs.getString('yordam_requests');
    if (reqJson != null) {
      final list = jsonDecode(reqJson) as List;
      _requests = list.map((j) => YordamRequest.fromJson(j)).toList();
    } else {
      _requests = _seedRequests.map((r) => YordamRequest.fromJson(r.toJson())).toList();
      _save();
    }
    notifyListeners();
  }

  void _save() {
    _prefs.setString('yordam_requests', jsonEncode(_requests.map((r) => r.toJson()).toList()));
  }

  // Verify phone
  bool verifyPhone(String phone, {String mahallId = 'm1'}) {
    final phones = _residents[mahallId] ?? [];
    if (phones.contains(phone)) {
      _session = YordamSession(phone: phone, mahallId: mahallId, verifiedAt: DateTime.now().toIso8601String());
      _prefs.setString('yordam_session', jsonEncode(_session!.toJson()));
      notifyListeners();
      return true;
    }
    return false;
  }

  void logout() {
    _session = null;
    _prefs.remove('yordam_session');
    notifyListeners();
  }

  // Donate
  void donate(String requestId, int amount, String donorName) {
    final req = _requests.firstWhere((r) => r.id == requestId);
    final name = donorName.trim().isEmpty ? 'Anonim' : donorName.trim();
    req.donations.insert(0, YordamDonation(
      donorName: name,
      amount: amount,
      date: DateTime.now().toIso8601String(),
    ));
    req.collectedAmount += amount;
    req.donorsCount += 1;
    if (req.collectedAmount >= req.goalAmount) {
      req.status = 'closed';
      req.closedAt = DateTime.now().toIso8601String();
    }
    _save();
    notifyListeners();
  }

  // Admin
  bool adminLogin(String login, String password) {
    if (login == 'raisi' && password == '1234') {
      _adminLoggedIn = true;
      _prefs.setBool('yordam_admin', true);
      notifyListeners();
      return true;
    }
    return false;
  }

  void adminLogout() {
    _adminLoggedIn = false;
    _prefs.setBool('yordam_admin', false);
    notifyListeners();
  }

  void closeRequest(String requestId) {
    final req = _requests.firstWhere((r) => r.id == requestId);
    req.status = 'closed';
    req.closedAt = DateTime.now().toIso8601String();
    _save();
    notifyListeners();
  }

  void addRequest(YordamRequest req) {
    _requests.insert(0, req);
    _save();
    notifyListeners();
  }

  void updateRequest(YordamRequest updated) {
    final idx = _requests.indexWhere((r) => r.id == updated.id);
    if (idx >= 0) {
      _requests[idx] = updated;
      _save();
      notifyListeners();
    }
  }

  void addResident(String mahallId, String phone) {
    _residents[mahallId] ??= [];
    if (!_residents[mahallId]!.contains(phone)) {
      _residents[mahallId]!.add(phone);
      _prefs.setString('yordam_residents', jsonEncode(_residents));
      notifyListeners();
    }
  }

  void removeResident(String mahallId, String phone) {
    _residents[mahallId]?.remove(phone);
    _prefs.setString('yordam_residents', jsonEncode(_residents));
    notifyListeners();
  }

  List<String> getResidents(String mahallId) => _residents[mahallId] ?? [];

  YordamRequest? getById(String id) => _requests.where((r) => r.id == id).firstOrNull;

  List<YordamRequest> search(String query) {
    final q = query.toLowerCase();
    return _requests.where((r) => r.name.toLowerCase().contains(q)).toList();
  }
}
