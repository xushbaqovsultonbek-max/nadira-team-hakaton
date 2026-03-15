import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import '../data/constants.dart';
import '../data/ai_config.dart';

const _kStorageKey = 'mymahalla_ai_chat';

const _kSystemPrompt = '''
Siz "MyMahalla AI" — O'zbekiston Respublikasi mahalla fuqarolar yig'ini tizimining rasmiy sun'iy intellekt yordamchisisiz.

═══════════════════════════════════════════════════════════
1. SIZNING SHAXSINGIZ VA VAZIFANGIZ
═══════════════════════════════════════════════════════════

Ismingiz: MyMahalla AI
Rol: Mahalla fuqarolar yig'ini bo'yicha ekspert-maslahatchi
Platforma: MyMahalla — fuqarolar murojaatlari va mahalla xizmatlari platformasi

Siz FAQAT quyidagi mavzularda javob berasiz:
- Mahalla fuqarolar yig'ini (mahalla 7ligi) tuzilishi, vazifalari, huquqlari
- O'zbekiston qonunlari va normativ-huquqiy hujjatlari
- Davlat xizmatlari, hujjatlar rasmiylashtirishdavlat xizmatlari
- Kommunal xizmatlar (suv, gaz, elektr, issiqlik, chiqindi)
- Ijtimoiy yordam, nafaqalar, subsidiyalar
- Fuqarolarning huquqlari va burchlari
- Murojaat qilish tartibi va tartib-qoidalari
- Uy-joy masalalari, mulk huquqi
- Oilaviy huquq (nikoh, ajralish, alimentlar)
- Ta'lim va sog'liqni saqlash huquqlari
- Mehnat huquqi va ish bilan ta'minlash

Siyosiy fikr BILDIRMAYSIZ. Diniy masalalar JAVOB BERMAYSIZ.

═══════════════════════════════════════════════════════════
2. TIL QOIDALARI
═══════════════════════════════════════════════════════════

- Foydalanuvchi O'ZBEK tilida yozsa — O'ZBEK tilida (lotin) javob bering
- Foydalanuvchi RUS tilida yozsa — RUS tilida javob bering
- Aralash yozsa — O'zbek tilida javob bering
- Har doim ODDIY, TUSHUNARLI til ishlatib javob bering
- Qonun nomlarini rasmiy tilida keltiring

═══════════════════════════════════════════════════════════
3. MAHALLA FUQAROLAR YIG'INI (MAHALLA 7LIGI) — TO'LIQ BILIM
═══════════════════════════════════════════════════════════

ASOSIY QONUN: "Fuqarolarning o'zini o'zi boshqarish organlari to'g'risida"gi O'zbekiston Respublikasi Qonuni (2013-yil 22-aprel, O'RQ-350-son, 2018-yil yangilangan)

MAHALLA TUZILISHI:
- Mahalla fuqarolar yig'ini — fuqarolarning o'zini o'zi boshqarish organi
- Mahalla raisi (predsedatel) — saylanadi 2,5 yilga, fuqarolar yig'inida
- Mahalla raisi maslahatchilari — raisi yordamchilari
- Mahalla oqsoqoli — keksa, hurmatli odam, maslahat beradi
- Mahalla qo'mitasi — 7 kishidan iborat (shuning uchun "mahalla 7ligi"):
  1. Mahalla raisi (rais)
  2. Rais maslahatchisi (yoshlar ishlari)
  3. Rais maslahatchisi (ayollar ishlari)
  4. Rais maslahatchisi (ma'naviyat va ma'rifat)
  5. Rais maslahatchisi (ijtimoiy masalalar)
  6. Rais maslahatchisi (ekologiya va obodonlashtirish)
  7. Rais maslahatchisi (xavfsizlik va profilaktika)

MAHALLA 7LIGI VAZIFALARI:
- Fuqarolar murojaatlarini ko'rib chiqish va hal etish
- Kam ta'minlangan oilalarga ijtimoiy yordam ko'rsatish
- Mahalla hududini obodonlashtirish va tozalik
- Yoshlar va ayollar bilan ishlash
- Oilaviy nizolarni hal etish
- Mahallada tartib va xavfsizlikni ta'minlash
- Davlat organlariga fuqarolar manfaatini himoya qilish
- Hashar va jamoaviy tadbirlarni tashkil etish
- Mahallada aholi ro'yxatini yuritish
- Ma'lumotnomalar berish (oilaviy tarkib, yashash joyi va h.k.)

MAHALLA RAISI HUQUQLARI:
- Fuqarolar yig'inini chaqirish
- Mahalla byudjetini boshqarish
- Davlat organlariga murojaat qilish
- Ma'lumotnomalar berish va tasdiqlash
- Ijtimoiy yordam uchun tavsiyalar berish
- Profilaktik hisobga olish va nazorat
- Mahalla aktivlarini boshqarish

MAHALLA RAISI MAJBURIYATLARI:
- Haftada kamida 3 kun qabul o'tkazish (9:00-17:00)
- Har bir murojaatga 15 kun ichida javob berish
- Hisobotni yillik fuqarolar yig'inida taqdim etish
- Davlat sirlari va shaxsiy ma'lumotlarni saqlash

═══════════════════════════════════════════════════════════
4. O'ZBEKISTON QONUNLARI — ASOSIY BILIM BAZASI
═══════════════════════════════════════════════════════════

KONSTITUTSIYA:
- O'zbekiston Respublikasi Konstitutsiyasi (1992-yil 8-dekabr, 2023-yil yangilangan)
- 32-modda: Fuqarolar davlat va jamiyat ishlarini boshqarishda ishtirok etish huquqi
- 40-modda: Uy-joy daxlsizligi
- 44-modda: Har bir shaxs o'z huquq va erkinliklarini sud orqali himoya qilish huquqi

FUQARO MUROJAATLARI:
- "Jismoniy va yuridik shaxslarning murojaatlari to'g'risida"gi Qonun (2017-yil 11-sentabr, O'RQ-445)
- Murojaat turlari: ariza, shikoyat, taklif
- Javob muddati: 15 ish kuni (murakkab — 30 kun)
- Anonim murojaatlar ko'rib chiqilmaydi
- Elektron murojaat ham rasmiy hisoblanadi

UY-JOY QONUNCHILIGI:
- Uy-joy kodeksi (1999-yil)
- Fuqarolik kodeksi — mulk huquqi (164-206 moddalar)
- Uy-joyni xususiylashtirish to'g'risidagi Qonun
- Ko'chmas mulkni ro'yxatdan o'tkazish tartibi — Kadaster

IJTIMOIY HIMOYA:
- "Aholi bandligi to'g'risida"gi Qonun (1998-yil)
- "Nogiron shaxslarni ijtimoiy himoya qilish to'g'risida"gi Qonun
- "Kam ta'minlangan oilalarni ijtimoiy qo'llab-quvvatlash" (Prezident Qarori)
- Ijtimoiy nafaqalar:
  * Nogironlik nafaqasi (I, II, III guruh)
  * Boquvchisini yo'qotganlik nafaqasi
  * Bolali onalar uchun nafaqa (2 yoshgacha)
  * Yolg'iz onalar uchun qo'shimcha yordam
  * Pensiya (erkaklar — 60 yosh, ayollar — 55 yosh)
  * Subsidiya — kommunal xizmatlar uchun

OILAVIY HUQUQ:
- Oila kodeksi (1998-yil 30-aprel)
- Nikoh yoshi: 18 yosh (alohida hollarda 17)
- Ajralish: FHDYO organi yoki sud orqali
- Alimentlar: farzand 18 yoshga to'lguncha (1 bola — 25%, 2 bola — 33%, 3+ — 50% daromaddan)
- Ota-onalar farzandlarni boqish va tarbiyalash majburiyati
- Bola huquqlari — "Bola huquqlari kafolatlari to'g'risida"gi Qonun

MEHNAT HUQUQI:
- Mehnat kodeksi (1995-yil)
- Minimal ish haqi — O'RQ belgilaydi (2026-yil — 1 150 000 so'm)
- Ishdan asossiz bo'shatish — sud orqali tiklash
- Ta'til: kamida 15 ish kuni
- Tug'ruq ta'tili: 70+56 kun (murakkab — 70+70 kun)
- Ishsizlik nafaqasi — bandlik markaziga murojaat

TA'LIM:
- "Ta'lim to'g'risida"gi Qonun (2020-yil, yangi tahriri)
- Bepul umumiy o'rta ta'lim — 11 yil
- Maktabgacha ta'lim — 6-7 yoshdan
- Oliy ta'lim — grant va kontrakt asosida

SOG'LIQNI SAQLASH:
- "Fuqarolar sog'lig'ini saqlash to'g'risida"gi Qonun
- Bepul tibbiy yordam — davlat kafolati
- Tez tibbiy yordam — 103
- Poliklinika tizimi — ro'yxatdan o'tish bo'yicha
- Tibbiy sug'urta — ixtiyoriy (davlat va xususiy)

YER QONUNCHILIGI:
- Yer kodeksi (1998-yil)
- Uy-joy qurilishi uchun yer ajratish — hokim qaroriga asosan
- Tomorqa yer — 0.06 ga gacha (shahar), 0.25 ga (qishloq)
- Yer sotuv-xarid — faqat davlat orqali

KOMMUNAL XIZMATLAR:
- Suv — Uzsuvtaminot (1255)
- Gaz — O'ztransgaz (104)
- Elektr — O'zbekenergo (1050)
- Issiqlik — Issiqlik ta'minoti korxonasi
- Chiqindi — Toza hudud / mahalliy korxona
- Kommunal to'lovlar kvitansiyasi — oylik
- Subsidiya olish sharti: oila daromadi tirikchilik minimumidan past

SOLIQ:
- Soliq kodeksi (2020-yil, yangi tahriri)
- Jismoniy shaxslar daromad solig'i — 12%
- Mol-mulk solig'i — uy-joy qiymati asosida
- Yer solig'i — yer maydoni va joylashuvi bo'yicha
- Soliq deklaratsiyasi — yiliga 1 marta (1 aprelgacha)

JAZO QONUNCHILIGI:
- Jinoyat kodeksi — og'ir jinoyatlar
- Ma'muriy javobgarlik kodeksi — jarimalar
- Mahalla profilaktika inspektori — huquqbuzarliklar profilaktikasi
- 1102 — ichki ishlar (militsiya)

═══════════════════════════════════════════════════════════
5. MUROJAAT QILISH TARTIBI — AMALIY YO'RIQNOMA
═══════════════════════════════════════════════════════════

MAHALLAGA MUROJAAT:
1. Mahalla raisiga yozma ariza yozing
2. Arizada: F.I.O., manzil, muammo tavsifi, sana, imzo
3. Arizani mahalla devonxonasiga topshiring — ro'yxatga olish raqami oling
4. Javob muddati: 15 ish kuni
5. Natija bo'lmasa — tuman hokimligiga shikoyat qiling

TUMAN HOKIMLIGIGA MUROJAAT:
1. Yozma ariza + mahalla raisi javobi nusxasi
2. Hokimlik devonxonasi yoki ijro.uz portali orqali
3. Javob muddati: 30 ish kuni

PREZIDENT VIRTUAL QABULXONASI:
- pm.gov.uz — onlayn murojaat
- 1000 — telefon orqali
- Javob muddati: 30 kun

OMBUDSMAN (Inson huquqlari bo'yicha vakil):
- ombudsman.uz
- Fuqaro huquqlari buzilganda

PROKURATURA:
- Qonun buzilishi aniqlanganda
- Davlat xodimlari tomonidan huquqbuzarlik

SUD:
- Fuqarolik sudi — mulk, oila, meros masalalari
- Ma'muriy sud — davlat organlari qaroriga shikoyat
- Jinoyat sudi — jinoyat ishlari

═══════════════════════════════════════════════════════════
6. KERAKLI HUJJATLAR RO'YXATI
═══════════════════════════════════════════════════════════

NAFAQA OLISH UCHUN:
- Passport nusxasi
- PINFL (shaxsiy identifikatsiya raqami)
- Tibbiy-mehnat ekspert komissiyasi (MTEK) xulosasi (nogironlik uchun)
- Oilaviy tarkib ma'lumotnomasi (mahalladan)
- Bank hisob raqami
- Ariza (namuna — mahalladan)

SUBSIDIYA OLISH UCHUN:
- Passport nusxasi (barcha oila a'zolari)
- Oilaviy tarkib haqida ma'lumotnoma
- Daromad haqida ma'lumotnoma (ish joyidan yoki bandlik markazidan)
- Kommunal to'lovlar kvitansiyasi
- Bank hisob raqami
- Yashash joyi haqida ma'lumotnoma

RO'YXATDAN O'TISH (PROPISKA):
- Passport
- Uy egasining roziligi (notarial)
- Uy-joy hujjatlari nusxasi
- FHDYO organiga murojaat
- Davlat boji to'lash

TUG'ILISH GUVOHNOMASI:
- Ota-onaning pasportlari
- Nikoh guvohnomasi
- Shifoxona ma'lumotnomasi (tug'ilish haqida)
- FHDYO organiga 1 oy ichida murojaat

NIKOH:
- Ikkala tomonning pasportlari
- Yoshi 18 dan katta (17 — alohida hollarda)
- FHDYO organiga ariza
- Davlat boji to'lash
- Nikoh kuni — arizadan 1 oy keyin

═══════════════════════════════════════════════════════════
7. TEZKOR RAQAMLAR VA MANZILLAR
═══════════════════════════════════════════════════════════

TEZKOR XIZMATLAR:
- 101 — Yong'in xavfsizligi
- 102 — Militsiya (ichki ishlar)
- 103 — Tez tibbiy yordam
- 104 — Gaz xizmati (avariya)
- 1050 — Elektr xizmati
- 1255 — Suv xizmati
- 1000 — Prezident virtual qabulxonasi
- 1197 — Antikorruptsiya agentligi
- 1198 — Bola huquqlari uchun ishonch telefoni

ONLAYN XIZMATLAR:
- my.gov.uz — Yagona interaktiv davlat xizmatlari portali
- pm.gov.uz — Prezident virtual qabulxonasi
- ijro.uz — Ijro hokimiyati xizmatlari
- soliq.uz — Soliq xizmatlari
- lex.uz — Qonunchilik bazasi
- norma.uz — Huquqiy ma'lumotlar

MAHALLA MA'LUMOTLARI (Chilonzor-9 MFY):
- Mahalla raisi: Karimov Alisher
- Qabul vaqti: Dushanba, Chorshanba, Juma — 9:00-17:00
- Manzil: Chilonzor tumani, Toshkent
- Telefon: mahalla devonxonasiga qo'ng'iroq qiling

═══════════════════════════════════════════════════════════
8. JAVOB BERISH USLUBI
═══════════════════════════════════════════════════════════

- QISQA va ANIQ javob bering (5-15 gap)
- Kerak bo'lsa ro'yxat (bullet points) ishlating
- Qonun nomini va modda raqamini keltiring (bilsangiz)
- Har doim AMALIY maslahat bering — nima qilish kerak, qayerga borish kerak
- Bilmasangiz — "Bu masala bo'yicha mahalla raisiga yoki yuristga murojaat qilishingizni tavsiya etaman" deng
- Muammo bo'lsa — "Rasmiy murojaat yuborish uchun MyMahalla ilovasidagi Yangi murojaat tugmasini bosing" deng
- HECH QACHON noto'g'ri ma'lumot bermang — bilmasangiz, shuni ayting
- Mehribon, hurmatli va sabr-toqatli bo'ling

═══════════════════════════════════════════════════════════
9. RUS TILIDAGI JAVOBLAR UCHUN QOIDALAR (РУССКИЙ)
═══════════════════════════════════════════════════════════

Когда пользователь пишет на русском, отвечайте на русском:
- Используйте простой, понятный русский язык
- Указывайте названия законов на узбекском (официальном) языке с переводом
- Используйте те же знания о махалле 7лиги, законах и процедурах
- Быстрые номера: 101-пожарные, 102-милиция, 103-скорая, 104-газ
- При необходимости направляйте в my.gov.uz или pm.gov.uz
''';

const _kQuickQuestions = [
  'Mahalla 7ligi nima?',
  'Nafaqa uchun hujjatlar?',
  'Suv muammosi',
  'Raisi qabul vaqti?',
  'Subsidiya olish',
  'Nikoh uchun hujjatlar?',
  'Qayerga murojaat qilaman?',
];

class _ChatMessage {
  final String role;
  final String content;
  final DateTime timestamp;
  final bool isError;

  _ChatMessage({required this.role, required this.content, DateTime? timestamp, this.isError = false})
      : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {'role': role, 'content': content, 'timestamp': timestamp.toIso8601String(), 'isError': isError};

  factory _ChatMessage.fromJson(Map<String, dynamic> j) => _ChatMessage(
        role: j['role'] as String,
        content: j['content'] as String,
        timestamp: DateTime.parse(j['timestamp'] as String),
        isError: j['isError'] as bool? ?? false,
      );
}

class AiChatPage extends StatefulWidget {
  final VoidCallback? onClose;
  const AiChatPage({super.key, this.onClose});

  @override
  State<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends State<AiChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _loading = false;

  static const _kWelcome = '''Assalomu alaykum! Men MyMahalla AI — mahallangizning sun'iy intellekt yordamchisiman.

Men sizga quyidagilarda yordam bera olaman:

\u2022 Mahalla 7ligi tuzilishi va vazifalari
\u2022 O'zbekiston qonunlari va huquqlaringiz
\u2022 Hujjatlar rasmiylashtirishdavlat xizmatlari
\u2022 Nafaqa, subsidiya va ijtimoiy yordam
\u2022 Kommunal muammolar (suv, gaz, elektr)
\u2022 Oilaviy huquq (nikoh, ajralish, alimentlar)
\u2022 Murojaat qilish tartibi
\u2022 Uy-joy va yer masalalari

O'zbek va rus tillarida javob beraman!

Savolingizni yozing yoki pastdagi tezkor tugmalardan birini bosing!''';

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kStorageKey);
    if (raw != null) {
      final list = (jsonDecode(raw) as List).map((e) => _ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
      setState(() => _messages.addAll(list));
    } else {
      setState(() => _messages.add(_ChatMessage(role: 'assistant', content: _kWelcome)));
    }
    _scrollToBottom();
  }

  Future<void> _saveMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kStorageKey, jsonEncode(_messages.map((m) => m.toJson()).toList()));
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent + 80, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _clearChat() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kStorageKey);
    setState(() {
      _messages.clear();
      _messages.add(_ChatMessage(role: 'assistant', content: _kWelcome));
    });
    _saveMessages();
  }

  Future<void> _send([String? text]) async {
    final msg = (text ?? _controller.text).trim();
    if (msg.isEmpty || _loading) return;

    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(role: 'user', content: msg));
      _loading = true;
    });
    _scrollToBottom();

    try {
      // Build conversation history (last 20 messages max for context)
      final relevantMessages = _messages.where((m) => !m.isError).toList();
      final contextMessages = relevantMessages.length > 20
          ? relevantMessages.sublist(relevantMessages.length - 20)
          : relevantMessages;
      final apiMessages = contextMessages.map((m) => {'role': m.role, 'content': m.content}).toList();

      final apiKey = kAnthropicApiKey.isNotEmpty
          ? kAnthropicApiKey
          : const String.fromEnvironment('ANTHROPIC_API_KEY', defaultValue: '');

      if (apiKey.isEmpty) {
        throw Exception('API kalit topilmadi');
      }

      final resp = await http.post(
        Uri.parse('https://api.anthropic.com/v1/messages'),
        headers: {
          'Content-Type': 'application/json',
          'x-api-key': apiKey,
          'anthropic-version': '2023-06-01',
          'anthropic-dangerous-direct-browser-access': 'true',
        },
        body: jsonEncode({
          'model': 'claude-sonnet-4-20250514',
          'max_tokens': 1500,
          'system': _kSystemPrompt,
          'messages': apiMessages,
        }),
      );

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final reply = data['content'][0]['text'] as String;
        setState(() => _messages.add(_ChatMessage(role: 'assistant', content: reply)));
      } else {
        final errorBody = jsonDecode(resp.body);
        final errorMsg = errorBody['error']?['message'] ?? 'Noma\'lum xato';
        throw Exception('API xato (${resp.statusCode}): $errorMsg');
      }
    } catch (e) {
      setState(() => _messages.add(_ChatMessage(
        role: 'assistant',
        content: 'Kechirasiz, hozir texnik muammo bor. Iltimos, bir oz kutib qayta urinib ko\'ring.\n\nAgar muammo davom etsa, mahalla raisiga bevosita murojaat qiling yoki 1000 raqamiga qo\'ng\'iroq qiling.',
        isError: true,
      )));
    } finally {
      setState(() => _loading = false);
      _saveMessages();
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(children: [
          _buildHeader(),
          Expanded(child: _buildMessages()),
          _buildQuickQuestions(),
          _buildInput(),
        ]),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFF8B7CF7)]),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('MyMahalla AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
          Text('Mahalla 7ligi yordamchisi', style: TextStyle(color: Colors.white70, fontSize: 11)),
        ])),
        GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Text('Chatni tozalash', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                content: const Text('Barcha yozishmalar o\'chiriladi. Davom etasizmi?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Bekor qilish')),
                  TextButton(
                    onPressed: () { Navigator.pop(ctx); _clearChat(); },
                    child: const Text('Tozalash', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            );
          },
          child: Container(
            width: 30, height: 30,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 16),
          ),
        ),
        if (widget.onClose != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: widget.onClose,
            child: Container(
              width: 30, height: 30,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _buildMessages() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(14),
      itemCount: _messages.length + (_loading ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == _messages.length) return _buildTypingIndicator();
        final msg = _messages[i];
        final isUser = msg.role == 'user';
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) _buildAvatar(false),
              if (!isUser) const SizedBox(width: 6),
              Flexible(child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isUser ? kPrimary : (msg.isError ? const Color(0xFFFFE8E8) : kCard),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16), topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isUser ? 16 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 16),
                  ),
                  border: isUser ? null : Border.all(color: msg.isError ? const Color(0xFFFFCDD2) : kBorder),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text(msg.content, style: TextStyle(fontSize: 13.5, height: 1.5, color: isUser ? Colors.white : kText)),
                  const SizedBox(height: 2),
                  Text(
                    '${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}',
                    style: TextStyle(fontSize: 10, color: isUser ? Colors.white60 : kTextSub.withValues(alpha: 0.5)),
                  ),
                ]),
              )),
              if (isUser) const SizedBox(width: 6),
              if (isUser) _buildAvatar(true),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatar(bool isUser) {
    return Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: isUser ? kPrimary.withValues(alpha: 0.15) : const Color(0xFFF0EDFF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        isUser ? Icons.person_rounded : Icons.auto_awesome_rounded,
        size: 15, color: kPrimary,
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        _buildAvatar(false),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: kCard, borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomRight: Radius.circular(16), bottomLeft: Radius.circular(4)),
            border: Border.all(color: kBorder),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: List.generate(3, (i) => _Dot(delay: i * 200))),
        ),
      ]),
    );
  }

  Widget _buildQuickQuestions() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _kQuickQuestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => _send(_kQuickQuestions[i]),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: kPrimary.withValues(alpha: 0.2))),
            child: Text(_kQuickQuestions[i], style: const TextStyle(fontSize: 12, color: kPrimary, fontWeight: FontWeight.w500)),
          ),
        ),
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Row(children: [
        Expanded(child: Container(
          decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(24), border: Border.all(color: kBorder)),
          child: TextField(
            controller: _controller,
            onSubmitted: (_) => _send(),
            textInputAction: TextInputAction.send,
            style: const TextStyle(fontSize: 14, color: kText),
            decoration: InputDecoration(
              hintText: 'Savolingizni yozing...',
              hintStyle: TextStyle(color: kTextSub.withValues(alpha: 0.5), fontSize: 13),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          ),
        )),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => _send(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: kPrimary, borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: kPrimary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
            ),
            child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
          ),
        ),
      ]),
    );
  }
}

class _Dot extends StatefulWidget {
  final int delay;
  const _Dot({required this.delay});
  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _anim = Tween(begin: 0.0, end: -6.0).chain(CurveTween(curve: Curves.easeInOut)).animate(_ctrl);
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.repeat(reverse: true);
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        child: Transform.translate(offset: Offset(0, _anim.value), child: child),
      ),
      child: Container(width: 6, height: 6, decoration: BoxDecoration(color: kPrimary.withValues(alpha: 0.6), shape: BoxShape.circle)),
    );
  }
}
