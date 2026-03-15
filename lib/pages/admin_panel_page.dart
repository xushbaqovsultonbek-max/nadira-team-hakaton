import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/complaint_store.dart';
import '../data/locale_store.dart';
import 'mahalla_page.dart';
import 'worker_page.dart';
import 'tuman_page.dart';
import 'admin_tasks_page.dart';
import 'admin_calendar_page.dart';
import 'admin_team_page.dart';
import 'admin_settings_page.dart';
import 'admin_help_page.dart';

class AdminPanelPage extends StatefulWidget {
  final ComplaintStore store;
  final LocaleStore localeStore;
  const AdminPanelPage({super.key, required this.store, required this.localeStore});
  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  String _role = ''; // raisi, worker, tuman
  bool _loggedIn = false;
  String _login = '';
  String _password = '';
  String _loginError = '';
  String _selectedWorker = '';
  int _sidebarIndex = 0;

  String _tr(String key) => widget.localeStore.tr(key);

  void _handleLogin() {
    if (_role == 'raisi' && _login == 'raisi' && _password == '1234') {
      setState(() { _loggedIn = true; _loginError = ''; });
    } else if (_role == 'tuman' && _login == 'tuman' && _password == '5678') {
      setState(() { _loggedIn = true; _loginError = ''; });
    } else if (_role == 'worker' && _selectedWorker.isNotEmpty && _password == '1234') {
      setState(() { _loggedIn = true; _loginError = ''; });
    } else {
      setState(() => _loginError = _tr('login_error'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.localeStore,
      builder: (ctx, _) {
        if (!_loggedIn) return _buildRoleSelect();
        return _buildAdminShell();
      },
    );
  }

  Widget _buildRoleSelect() {
    if (_role.isEmpty) return _buildRolePicker();
    return _buildLoginForm();
  }

  Widget _buildRolePicker() {
    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Container(
          width: 400, padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 40),
              ),
              const SizedBox(height: 20),
              Text(_tr('admin_panel'), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 4),
              Text(_tr('select_role'), style: const TextStyle(fontSize: 14, color: kTextSub)),
              const SizedBox(height: 32),
              _roleCard('raisi', Icons.account_balance_rounded, _tr('role_raisi'), _tr('role_raisi_sub'), const [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
              const SizedBox(height: 12),
              _roleCard('worker', Icons.engineering_rounded, _tr('role_worker'), _tr('role_worker_sub'), const [Color(0xFF00B894), Color(0xFF55EFC4)]),
              const SizedBox(height: 12),
              _roleCard('tuman', Icons.domain_rounded, _tr('role_tuman'), _tr('role_tuman_sub'), const [Color(0xFFE17055), Color(0xFFFF7675)]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard(String role, IconData icon, String title, String sub, List<Color> colors) {
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(kRadius),
          border: Border.all(color: kBorder),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
                Text(sub, style: const TextStyle(fontSize: 12, color: kTextSub)),
              ],
            )),
            const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: kTextSub),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    String hint1 = _role == 'raisi' ? 'raisi' : _role == 'tuman' ? 'tuman' : '';
    String hint2 = _role == 'tuman' ? '5678' : '1234';
    String title = _role == 'raisi' ? _tr('role_raisi') : _role == 'tuman' ? _tr('role_tuman') : _tr('role_worker');
    IconData ic = _role == 'raisi' ? Icons.account_balance_rounded : _role == 'tuman' ? Icons.domain_rounded : Icons.engineering_rounded;

    return Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: Container(
          width: 380, padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => setState(() { _role = ''; _loginError = ''; }),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_back_rounded, size: 18, color: kTextSub),
                      const SizedBox(width: 4),
                      Text(_tr('back'), style: const TextStyle(color: kTextSub, fontSize: 13)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                  borderRadius: BorderRadius.circular(kRadius),
                ),
                child: Icon(ic, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kText)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: kCard, borderRadius: BorderRadius.circular(kRadius),
                  border: Border.all(color: kBorder),
                  boxShadow: [BoxShadow(color: kPrimary.withValues(alpha: 0.06), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: Column(children: [
                  if (_role == 'worker')
                    DropdownButtonFormField<String>(
                      value: _selectedWorker.isEmpty ? null : _selectedWorker,
                      decoration: _dec(_tr('who_are_you'), ''),
                      items: workers.where((w) => w.id != 'raisi').map((w) => DropdownMenuItem(value: w.id, child: Text('${w.emoji} ${w.uz}'))).toList(),
                      onChanged: (v) => setState(() => _selectedWorker = v ?? ''),
                    )
                  else
                    TextField(decoration: _dec('Login', hint1), onChanged: (v) => _login = v, onSubmitted: (_) => _handleLogin()),
                  const SizedBox(height: 12),
                  TextField(decoration: _dec(_tr('password'), hint2), obscureText: true, onChanged: (v) => _password = v, onSubmitted: (_) => _handleLogin()),
                  if (_loginError.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_loginError, style: const TextStyle(color: kDanger, fontSize: 13))),
                  const SizedBox(height: 16),
                  SizedBox(width: double.infinity, height: 52, child: ElevatedButton(
                    onPressed: _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimary, foregroundColor: Colors.white, elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                    ),
                    child: Text(_tr('btn_login'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  )),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec(String label, String hint) => InputDecoration(
    labelText: label, hintText: hint,
    hintStyle: TextStyle(color: kTextSub.withValues(alpha: 0.4)),
    filled: true, fillColor: kCard,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kBorder)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kBorder)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: const BorderSide(color: kPrimary, width: 2)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  List<_SideItem> get _sideItems {
    return <_SideItem>[
      _SideItem(Icons.dashboard_rounded, _tr('dashboard')),
      _SideItem(Icons.check_circle_rounded, _tr('tasks')),
      _SideItem(Icons.calendar_month_rounded, _tr('calendar')),
      _SideItem(Icons.people_rounded, _tr('team')),
      _SideItem(Icons.settings_rounded, _tr('settings')),
      _SideItem(Icons.help_rounded, _tr('help')),
    ];
  }

  Widget _buildAdminShell() {
    final isWide = MediaQuery.of(context).size.width > 700;

    Widget body;
    switch (_sidebarIndex) {
      case 0:
        if (_role == 'raisi') body = MahallPage(store: widget.store);
        else if (_role == 'tuman') body = TumanPage(store: widget.store);
        else body = WorkerPage(store: widget.store);
        break;
      case 1: body = AdminTasksPage(store: widget.store, localeStore: widget.localeStore); break;
      case 2: body = AdminCalendarPage(localeStore: widget.localeStore); break;
      case 3: body = AdminTeamPage(store: widget.store, localeStore: widget.localeStore); break;
      case 4: body = AdminSettingsPage(localeStore: widget.localeStore); break;
      case 5: body = AdminHelpPage(localeStore: widget.localeStore); break;
      default: body = MahallPage(store: widget.store);
    }

    if (isWide) {
      return Scaffold(
        backgroundColor: kBg,
        body: Row(
          children: [
            _buildSidebar(),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: kBg,
      body: body,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildSidebar() {
    final items = _sideItems;
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: kCard,
        border: Border(right: BorderSide(color: kBorder)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10)],
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text('MyMahalla', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: kText)),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: kBorder),
          const SizedBox(height: 8),
          ...items.asMap().entries.map((e) {
            final i = e.key;
            final item = e.value;
            final sel = _sidebarIndex == i;
            return GestureDetector(
              onTap: () => setState(() => _sidebarIndex = i),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: sel ? kPrimary.withValues(alpha: 0.1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(item.icon, size: 20, color: sel ? kPrimary : kTextSub),
                    const SizedBox(width: 12),
                    Text(item.label, style: TextStyle(fontSize: 14, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel ? kPrimary : kText)),
                  ],
                ),
              ),
            );
          }),
          const Spacer(),
          const Divider(height: 1, color: kBorder),
          GestureDetector(
            onTap: () => setState(() { _loggedIn = false; _role = ''; _sidebarIndex = 0; }),
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.logout_rounded, size: 20, color: kDanger),
                  const SizedBox(width: 12),
                  Text(_tr('logout'), style: const TextStyle(fontSize: 14, color: kDanger)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final items = _sideItems;
    return Container(
      decoration: BoxDecoration(
        color: kCard,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.asMap().entries.map((e) {
              final i = e.key;
              final item = e.value;
              final sel = _sidebarIndex == i;
              return GestureDetector(
                onTap: () => setState(() => _sidebarIndex = i),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon, size: 22, color: sel ? kPrimary : kTextSub),
                    const SizedBox(height: 2),
                    Text(item.label, style: TextStyle(fontSize: 9, fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel ? kPrimary : kTextSub)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _SideItem {
  final IconData icon;
  final String label;
  _SideItem(this.icon, this.label);
}
