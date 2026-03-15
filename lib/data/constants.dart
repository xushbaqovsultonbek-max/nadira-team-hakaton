import 'package:flutter/material.dart';

class AppCategory {
  final String id, icon, uz, ru, uzCyrl;
  final Color color;
  const AppCategory({required this.id, required this.icon, required this.uz, required this.ru, required this.uzCyrl, required this.color});
}

class AppStatus {
  final String id, label, ru, uzCyrl;
  final Color color, bg;
  final IconData icon;
  const AppStatus({required this.id, required this.label, required this.ru, required this.uzCyrl, required this.color, required this.bg, required this.icon});
}

class Worker {
  final String id, emoji, uz, ru, uzCyrl;
  final bool canDelegate;
  const Worker({required this.id, required this.emoji, required this.uz, required this.ru, required this.uzCyrl, required this.canDelegate});
}

String categoryLabel(AppCategory cat, String locale) {
  switch (locale) {
    case 'ru': return cat.ru;
    case 'uz_cyrl': return cat.uzCyrl;
    default: return cat.uz;
  }
}

String statusLabel(AppStatus s, String locale) {
  switch (locale) {
    case 'ru': return s.ru;
    case 'uz_cyrl': return s.uzCyrl;
    default: return s.label;
  }
}

String workerLabel(Worker w, String locale) {
  switch (locale) {
    case 'ru': return w.ru;
    case 'uz_cyrl': return w.uzCyrl;
    default: return w.uz;
  }
}

class Mahalla {
  final String id, name, tumanId, raisiName;
  const Mahalla({required this.id, required this.name, required this.tumanId, required this.raisiName});
}

class Tuman {
  final String id, name, khokimName;
  const Tuman({required this.id, required this.name, required this.khokimName});
}

// Design tokens
const kPrimary = Color(0xFF6C5CE7);
const kPrimaryLight = Color(0xFFEEEBFF);
const kSuccess = Color(0xFF00B894);
const kWarning = Color(0xFFFDCB6E);
const kDanger = Color(0xFFE17055);
const kBg = Color(0xFFF8F9FD);
const kCard = Colors.white;
const kText = Color(0xFF2D3436);
const kTextSub = Color(0xFF636E72);
const kBorder = Color(0xFFE8ECF0);

const kRadius = 20.0;
const kRadiusSm = 14.0;
const kPad = 20.0;

const categories = [
  AppCategory(id: 'road',        icon: '🛣️', uz: "Yo'llar",    ru: 'Дороги',        uzCyrl: 'Йўллар',       color: Color(0xFFE17055)),
  AppCategory(id: 'water',       icon: '💧', uz: 'Suv',        ru: 'Вода',          uzCyrl: 'Сув',          color: Color(0xFF0984E3)),
  AppCategory(id: 'electricity', icon: '💡', uz: 'Elektr',     ru: 'Электричество', uzCyrl: 'Электр',       color: Color(0xFFFDCB6E)),
  AppCategory(id: 'garbage',     icon: '🗑️', uz: 'Chiqindi',   ru: 'Мусор',         uzCyrl: 'Чиқинди',      color: Color(0xFF00B894)),
  AppCategory(id: 'education',   icon: '🏫', uz: "Ta'lim",     ru: 'Образование',   uzCyrl: 'Таълим',       color: Color(0xFF6C5CE7)),
  AppCategory(id: 'health',      icon: '🏥', uz: "Sog'liq",    ru: 'Здоровье',      uzCyrl: 'Соғлиқ',       color: Color(0xFFE84393)),
  AppCategory(id: 'docs',        icon: '📄', uz: 'Hujjatlar',  ru: 'Документы',     uzCyrl: 'Ҳужжатлар',    color: Color(0xFF636E72)),
  AppCategory(id: 'social',      icon: '🤝', uz: 'Ijtimoiy',   ru: 'Соц. помощь',   uzCyrl: 'Ижтимоий',     color: Color(0xFFFF7675)),
  AppCategory(id: 'housing',     icon: '🏚️', uz: 'Uy-joy',     ru: 'Жильё',         uzCyrl: 'Уй-жой',       color: Color(0xFFA29BFE)),
  AppCategory(id: 'other',       icon: '⚠️', uz: 'Boshqa',     ru: 'Другое',        uzCyrl: 'Бошқа',        color: Color(0xFFB2BEC3)),
];

const statuses = [
  AppStatus(id: 'new',        label: 'Yangi',        ru: 'Новая',       uzCyrl: 'Янги',        color: Color(0xFF6C5CE7), bg: Color(0xFFEEEBFF), icon: Icons.fiber_new_rounded),
  AppStatus(id: 'reviewed',   label: "Ko'rildi",     ru: 'Рассмотрена', uzCyrl: 'Кўрилди',     color: Color(0xFFE17055), bg: Color(0xFFFFF0ED), icon: Icons.visibility_rounded),
  AppStatus(id: 'delegated',  label: 'Topshirildi',  ru: 'Делегировано',uzCyrl: 'Топширилди',  color: Color(0xFFA29BFE), bg: Color(0xFFF3F0FF), icon: Icons.person_add_rounded),
  AppStatus(id: 'inprogress', label: 'Jarayonda',    ru: 'В работе',    uzCyrl: 'Жараёнда',    color: Color(0xFF0984E3), bg: Color(0xFFE8F4FD), icon: Icons.autorenew_rounded),
  AppStatus(id: 'resolved',   label: 'Yechildi',     ru: 'Решено',      uzCyrl: 'Ечилди',      color: Color(0xFF00B894), bg: Color(0xFFE6FFF9), icon: Icons.check_circle_rounded),
  AppStatus(id: 'rejected',   label: 'Rad etildi',   ru: 'Отклонено',   uzCyrl: 'Рад этилди',  color: Color(0xFFE17055), bg: Color(0xFFFFF0ED), icon: Icons.cancel_rounded),
];

const workers = [
  Worker(id: 'raisi',    emoji: '👑', uz: 'Mahalla Raisi',        ru: 'Председатель',       uzCyrl: 'Маҳалла Раиси',       canDelegate: true),
  Worker(id: 'xokim',    emoji: '🏛️', uz: 'Yordamchi Xokim',      ru: 'Помощник хокима',    uzCyrl: 'Ёрдамчи Ҳоким',       canDelegate: false),
  Worker(id: 'yoshlar',  emoji: '👦', uz: 'Yoshlar Yetakchisi',   ru: 'Лидер молодёжи',     uzCyrl: 'Ёшлар Етакчиси',      canDelegate: false),
  Worker(id: 'ayollar',  emoji: '👩', uz: "Ayollar Faoli",        ru: 'Женский актив',      uzCyrl: 'Аёллар Фаоли',        canDelegate: false),
  Worker(id: 'profil',   emoji: '🚔', uz: 'Profilaktika Inspekt', ru: 'Инспектор МВД',      uzCyrl: 'Профилактика Инспект', canDelegate: false),
  Worker(id: 'soliq',    emoji: '💰', uz: 'Soliq Xodimi',         ru: 'Налоговый работник', uzCyrl: 'Солиқ Ходими',         canDelegate: false),
  Worker(id: 'ijtimoiy', emoji: '❤️', uz: 'Ijtimoiy Xodim',       ru: 'Соц. работник',      uzCyrl: 'Ижтимоий Ходим',       canDelegate: false),
];

const mahallas = [
  Mahalla(id: 'm1', name: 'Chilonzor-9 MFY',   tumanId: 't1', raisiName: 'Karimov A.'),
  Mahalla(id: 'm2', name: 'Yunusobod-12 MFY',   tumanId: 't1', raisiName: 'Toshmatov B.'),
  Mahalla(id: 'm3', name: 'Mirzo Ulugbek MFY',  tumanId: 't2', raisiName: 'Rahimov S.'),
];

const tumans = [
  Tuman(id: 't1', name: 'Chilonzor tumani',     khokimName: 'Umarov J.'),
  Tuman(id: 't2', name: 'Mirzo Ulugbek tumani', khokimName: 'Nazarov K.'),
];

AppCategory? getCategoryById(String id) => categories.where((c) => c.id == id).firstOrNull;
AppStatus? getStatusById(String id) => statuses.where((s) => s.id == id).firstOrNull;
Worker? getWorkerById(String id) => workers.where((w) => w.id == id).firstOrNull;
Mahalla? getMahallaById(String id) => mahallas.where((m) => m.id == id).firstOrNull;
