import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─── Models ───

class PointEntry {
  final String actionType;
  final int points;
  final String date;

  PointEntry({required this.actionType, required this.points, required this.date});

  Map<String, dynamic> toJson() => {'actionType': actionType, 'points': points, 'date': date};
  factory PointEntry.fromJson(Map<String, dynamic> j) => PointEntry(
    actionType: j['actionType'] ?? '', points: j['points'] ?? 0, date: j['date'] ?? '',
  );
}

class ShopPurchase {
  final String prizeId;
  final int cost;
  final String date;

  ShopPurchase({required this.prizeId, required this.cost, required this.date});

  Map<String, dynamic> toJson() => {'prizeId': prizeId, 'cost': cost, 'date': date};
  factory ShopPurchase.fromJson(Map<String, dynamic> j) => ShopPurchase(
    prizeId: j['prizeId'] ?? '', cost: j['cost'] ?? 0, date: j['date'] ?? '',
  );
}

class LeaderboardEntry {
  final String name;
  final String phone;
  int totalPoints;

  LeaderboardEntry({required this.name, required this.phone, required this.totalPoints});

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone, 'totalPoints': totalPoints};
  factory LeaderboardEntry.fromJson(Map<String, dynamic> j) => LeaderboardEntry(
    name: j['name'] ?? '', phone: j['phone'] ?? '', totalPoints: j['totalPoints'] ?? 0,
  );

  int get level => (totalPoints / 200).floor() + 1;
}

// ─── Task definitions ───

class GamTask {
  final String id;
  final String titleKey;
  final String descKey;
  final String icon;
  final String actionType;
  final int target;
  final int reward;
  final bool isDaily;

  const GamTask({required this.id, required this.titleKey, required this.descKey, required this.icon,
    required this.actionType, required this.target, required this.reward, this.isDaily = false});
}

const gamTasks = [
  GamTask(id: 't_first', titleKey: 'task_first', descKey: 'task_first_d', icon: '🎯', actionType: 'submit_complaint', target: 1, reward: 30),
  GamTask(id: 't_active', titleKey: 'task_active', descKey: 'task_active_d', icon: '⭐', actionType: 'submit_complaint', target: 5, reward: 100),
  GamTask(id: 't_social', titleKey: 'task_social', descKey: 'task_social_d', icon: '📱', actionType: 'feed_post', target: 3, reward: 50),
  GamTask(id: 't_comment', titleKey: 'task_comment', descKey: 'task_comment_d', icon: '💬', actionType: 'feed_comment', target: 10, reward: 60),
  GamTask(id: 't_hashar', titleKey: 'task_hashar', descKey: 'task_hashar_d', icon: '🌳', actionType: 'hashar_join', target: 3, reward: 100),
  GamTask(id: 't_daily', titleKey: 'task_daily', descKey: 'task_daily_d', icon: '📅', actionType: 'daily_login', target: 1, reward: 5, isDaily: true),
  GamTask(id: 't_like5', titleKey: 'task_like5', descKey: 'task_like5_d', icon: '❤️', actionType: 'feed_like', target: 5, reward: 15, isDaily: true),
  GamTask(id: 't_queue', titleKey: 'task_queue', descKey: 'task_queue_d', icon: '🎫', actionType: 'navbat_take', target: 3, reward: 40),
  GamTask(id: 't_feedback', titleKey: 'task_feedback', descKey: 'task_feedback_d', icon: '📝', actionType: 'submit_feedback', target: 3, reward: 50),
  GamTask(id: 't_star500', titleKey: 'task_star500', descKey: 'task_star500_d', icon: '🏆', actionType: 'total_points', target: 500, reward: 75),
];

// ─── Prize definitions ───

class GamPrize {
  final String id;
  final String titleKey;
  final String descKey;
  final String emoji;
  final int cost;

  const GamPrize({required this.id, required this.titleKey, required this.descKey, required this.emoji, required this.cost});
}

const gamPrizes = [
  GamPrize(id: 's_vip', titleKey: 'prize_vip', descKey: 'prize_vip_d', emoji: '💎', cost: 50),
  GamPrize(id: 's_cert', titleKey: 'prize_cert', descKey: 'prize_cert_d', emoji: '🏅', cost: 100),
  GamPrize(id: 's_book', titleKey: 'prize_book', descKey: 'prize_book_d', emoji: '📚', cost: 120),
  GamPrize(id: 's_queue', titleKey: 'prize_queue', descKey: 'prize_queue_d', emoji: '⚡', cost: 150),
  GamPrize(id: 's_tree', titleKey: 'prize_tree', descKey: 'prize_tree_d', emoji: '🌳', cost: 200),
  GamPrize(id: 's_tea', titleKey: 'prize_tea', descKey: 'prize_tea_d', emoji: '🍵', cost: 250),
  GamPrize(id: 's_shirt', titleKey: 'prize_shirt', descKey: 'prize_shirt_d', emoji: '👕', cost: 300),
  GamPrize(id: 's_bench', titleKey: 'prize_bench', descKey: 'prize_bench_d', emoji: '🪑', cost: 500),
];

// ─── Point values ───

const pointValues = <String, int>{
  'submit_complaint': 20,
  'feed_post': 15,
  'feed_like': 2,
  'feed_comment': 5,
  'hashar_join': 25,
  'navbat_take': 10,
  'submit_feedback': 10,
  'daily_login': 3,
};

// ─── Store ───

class GamificationStore extends ChangeNotifier {
  List<PointEntry> _history = [];
  List<ShopPurchase> _purchases = [];
  List<LeaderboardEntry> _leaderboard = [];
  Set<String> _claimedTasks = {};
  String? _lastDailyReset;

  List<PointEntry> get history => _history;
  List<ShopPurchase> get purchases => _purchases;
  List<LeaderboardEntry> get leaderboard => List.from(_leaderboard)..sort((a, b) => b.totalPoints.compareTo(a.totalPoints));

  String get _today => DateTime.now().toIso8601String().substring(0, 10);

  int get totalEarned => _history.fold(0, (s, e) => s + e.points);
  int get totalSpent => _purchases.fold(0, (s, e) => s + e.cost);
  int get balance => totalEarned - totalSpent;
  int get level => (totalEarned / 200).floor() + 1;
  double get levelProgress => (totalEarned % 200) / 200;

  int getActionCount(String actionType) {
    if (actionType == 'total_points') return totalEarned;
    return _history.where((e) => e.actionType == actionType).length;
  }

  int getDailyActionCount(String actionType) {
    return _history.where((e) => e.actionType == actionType && e.date.startsWith(_today)).length;
  }

  bool isTaskCompleted(String taskId) => _claimedTasks.contains(taskId);

  int getTaskProgress(GamTask task) {
    if (task.isDaily) return getDailyActionCount(task.actionType);
    return getActionCount(task.actionType);
  }

  int? getRank() {
    final sorted = leaderboard;
    for (var i = 0; i < sorted.length; i++) {
      if (sorted[i].phone == '+998901234567') return i + 1;
    }
    return null;
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('mymahalla_gam');
    if (data != null) {
      final j = jsonDecode(data) as Map<String, dynamic>;
      _history = (j['history'] as List?)?.map((e) => PointEntry.fromJson(e)).toList() ?? [];
      _purchases = (j['purchases'] as List?)?.map((e) => ShopPurchase.fromJson(e)).toList() ?? [];
      _leaderboard = (j['leaderboard'] as List?)?.map((e) => LeaderboardEntry.fromJson(e)).toList() ?? [];
      _claimedTasks = Set<String>.from(j['claimed'] ?? []);
      _lastDailyReset = j['lastDaily'];
    } else {
      _leaderboard = _seedLeaderboard();
      await _save();
    }
    // Daily login bonus
    _checkDailyLogin();
    notifyListeners();
  }

  void _checkDailyLogin() {
    if (_lastDailyReset != _today) {
      _lastDailyReset = _today;
      // Reset daily tasks
      _claimedTasks.removeWhere((id) => gamTasks.any((t) => t.id == id && t.isDaily));
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mymahalla_gam', jsonEncode({
      'history': _history.map((e) => e.toJson()).toList(),
      'purchases': _purchases.map((e) => e.toJson()).toList(),
      'leaderboard': _leaderboard.map((e) => e.toJson()).toList(),
      'claimed': _claimedTasks.toList(),
      'lastDaily': _lastDailyReset,
    }));
  }

  Future<void> addPoints(String actionType) async {
    final pts = pointValues[actionType] ?? 0;
    if (pts == 0) return;
    _history.add(PointEntry(actionType: actionType, points: pts, date: DateTime.now().toIso8601String()));
    // Update leaderboard
    final existing = _leaderboard.where((e) => e.phone == '+998901234567').toList();
    if (existing.isNotEmpty) {
      existing.first.totalPoints += pts;
    } else {
      _leaderboard.add(LeaderboardEntry(name: 'Foydalanuvchi', phone: '+998901234567', totalPoints: pts));
    }
    await _save();
    notifyListeners();
  }

  Future<void> claimTask(String taskId, int reward) async {
    if (_claimedTasks.contains(taskId)) return;
    _claimedTasks.add(taskId);
    _history.add(PointEntry(actionType: 'task_reward', points: reward, date: DateTime.now().toIso8601String()));
    final existing = _leaderboard.where((e) => e.phone == '+998901234567').toList();
    if (existing.isNotEmpty) existing.first.totalPoints += reward;
    await _save();
    notifyListeners();
  }

  Future<bool> purchasePrize(String prizeId, int cost) async {
    if (balance < cost) return false;
    _purchases.add(ShopPurchase(prizeId: prizeId, cost: cost, date: DateTime.now().toIso8601String()));
    await _save();
    notifyListeners();
    return true;
  }

  List<LeaderboardEntry> _seedLeaderboard() {
    return [
      LeaderboardEntry(name: 'Abdullayev Jasur', phone: '+998901234567', totalPoints: 0),
      LeaderboardEntry(name: 'Karimova Dilnoza', phone: '+998912345678', totalPoints: 980),
      LeaderboardEntry(name: 'Toshmatov Sardor', phone: '+998933456789', totalPoints: 870),
      LeaderboardEntry(name: 'Rahimova Madina', phone: '+998944567890', totalPoints: 750),
      LeaderboardEntry(name: 'Umarov Bekzod', phone: '+998955678901', totalPoints: 620),
      LeaderboardEntry(name: 'Nazarova Gulnora', phone: '+998966789012', totalPoints: 510),
      LeaderboardEntry(name: 'Ismoilov Otabek', phone: '+998977890123', totalPoints: 430),
      LeaderboardEntry(name: 'Yusupova Shaxlo', phone: '+998988901234', totalPoints: 350),
      LeaderboardEntry(name: 'Khodjaev Alisher', phone: '+998991012345', totalPoints: 280),
      LeaderboardEntry(name: 'Mirzayeva Zulfiya', phone: '+998902123456', totalPoints: 210),
    ];
  }
}
