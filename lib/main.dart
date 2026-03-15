import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/complaint_store.dart';
import 'data/feed_store.dart';
import 'data/locale_store.dart';
import 'data/navbat_store.dart';
import 'data/hashar_store.dart';
import 'data/gamification_store.dart';
import 'data/yordam_store.dart';
import 'pages/citizen_page.dart';
import 'pages/profile_page.dart';
import 'pages/yordam_page.dart';
import 'pages/ai_chat_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));
  runApp(const MyMahallaApp());
}

class MyMahallaApp extends StatefulWidget {
  const MyMahallaApp({super.key});
  @override
  State<MyMahallaApp> createState() => _MyMahallaAppState();
}

class _MyMahallaAppState extends State<MyMahallaApp> {
  final _store = ComplaintStore();
  final _feedStore = FeedStore();
  final _localeStore = LocaleStore();
  final _navbatStore = NavbatStore();
  final _hasharStore = HasharStore();
  final _gamStore = GamificationStore();
  final _yordamStore = YordamStore();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _feedStore.setComplaintStore(_store);
    Future.wait([_store.init(), _feedStore.init(), _localeStore.init(), _navbatStore.init(), _hasharStore.init(), _gamStore.init(), _yordamStore.init()])
        .then((_) => setState(() => _loading = false));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    return ListenableBuilder(
      listenable: _localeStore,
      builder: (context, _) => MaterialApp(
        title: 'MyMahalla',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          fontFamily: '.SF Pro Display',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C5CE7),
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF8F9FD),
          useMaterial3: true,
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: CupertinoPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
        ),
        home: MainShell(
          store: _store,
          feedStore: _feedStore,
          localeStore: _localeStore,
          navbatStore: _navbatStore,
          hasharStore: _hasharStore,
          gamStore: _gamStore,
          yordamStore: _yordamStore,
        ),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final ComplaintStore store;
  final FeedStore feedStore;
  final LocaleStore localeStore;
  final NavbatStore navbatStore;
  final HasharStore hasharStore;
  final GamificationStore gamStore;
  final YordamStore yordamStore;
  const MainShell({super.key, required this.store, required this.feedStore, required this.localeStore, required this.navbatStore, required this.hasharStore, required this.gamStore, required this.yordamStore});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final _citizenKey = GlobalKey<CitizenPageState>();

  String _tr(String key) => widget.localeStore.tr(key);

  @override
  Widget build(BuildContext context) {
    final isAiChat = _index == 2;

    Widget page;
    if (_index == 3) {
      page = ProfilePage(store: widget.store, localeStore: widget.localeStore);
    } else if (isAiChat) {
      page = const AiChatPage();
    } else {
      page = CitizenPage(key: _citizenKey, store: widget.store, feedStore: widget.feedStore, localeStore: widget.localeStore, navbatStore: widget.navbatStore, hasharStore: widget.hasharStore, gamStore: widget.gamStore, yordamStore: widget.yordamStore);
    }

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: page,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, -4))],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_rounded, _tr('nav_home')),
                _addButton(),
                _aiChatButton(),
                _navItem(3, Icons.person_rounded, _tr('nav_profil')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMurojaatSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _sheetIconBtn(
                    ctx,
                    icon: Icons.warning_amber_rounded,
                    gradientColors: const [Color(0xFFE17055), Color(0xFFFF7675)],
                    label: _tr('sheet_muammo'),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() => _index = 0);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _citizenKey.currentState?.openForm();
                      });
                    },
                  )),
                  const SizedBox(width: 16),
                  Expanded(child: _sheetIconBtn(
                    ctx,
                    icon: Icons.forum_rounded,
                    gradientColors: const [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                    label: _tr('sheet_taklif'),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() => _index = 0);
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        _citizenKey.currentState?.openFeedNewPost();
                      });
                    },
                  )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sheetIconBtn(BuildContext ctx, {required IconData icon, required List<Color> gradientColors, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradientColors),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: gradientColors[0].withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey.shade700)),
        ],
      ),
    );
  }

  Widget _addButton() {
    final selected = _index == 1;
    return GestureDetector(
      onTap: _showMurojaatSheet,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: const Color(0xFF6C5CE7).withValues(alpha: selected ? 0.4 : 0.2), blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 4),
          Text(
            _tr('nav_murojaat'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? const Color(0xFF6C5CE7) : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiChatButton() {
    final selected = _index == 2;
    return GestureDetector(
      onTap: () => setState(() => _index = selected ? 0 : 2),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              gradient: selected
                  ? const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFF8B7CF7)])
                  : null,
              color: selected ? null : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(14),
              boxShadow: selected
                  ? [BoxShadow(color: const Color(0xFF6C5CE7).withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 3))]
                  : null,
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: selected ? Colors.white : Colors.grey.shade500,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'AI Yordam',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? const Color(0xFF6C5CE7) : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(int i, IconData icon, String label) {
    final selected = _index == i;
    return GestureDetector(
      onTap: () => setState(() => _index = i),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 24, color: selected ? const Color(0xFF6C5CE7) : Colors.grey.shade500),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: selected ? const Color(0xFF6C5CE7) : Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}
