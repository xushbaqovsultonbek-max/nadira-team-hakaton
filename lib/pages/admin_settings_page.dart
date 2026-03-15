import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/locale_store.dart';

class AdminSettingsPage extends StatefulWidget {
  final LocaleStore localeStore;
  const AdminSettingsPage({super.key, required this.localeStore});
  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  bool _emailNotif = true;
  bool _pushNotif = true;
  bool _taskReminder = false;
  bool _teamUpdates = false;
  bool _darkMode = false;
  String _name = 'Karimov A.';
  String _phone = '+998 90 123 45 67';

  String _tr(String key) => widget.localeStore.tr(key);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.localeStore,
      builder: (ctx, _) {
        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
            title: Text(_tr('settings'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kText)),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(kPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Language selector
                _sectionTitle(_tr('lang_label')),
                Container(
                  padding: const EdgeInsets.all(kPad),
                  decoration: _cardDec(),
                  child: Column(
                    children: [
                      _langOption("O'zbek (Lotin)", 'uz'),
                      const Divider(height: 20, color: kBorder),
                      _langOption('Русский', 'ru'),
                      const Divider(height: 20, color: kBorder),
                      _langOption('Ўзбек (Кирилл)', 'uz_cyrl'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Profile section
                _sectionTitle(_tr('profile_info')),
                Container(
                  padding: const EdgeInsets.all(kPad),
                  decoration: _cardDec(),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 64, height: 64,
                            decoration: BoxDecoration(
                              color: kPrimary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Center(child: Text('👑', style: TextStyle(fontSize: 32))),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
                              const SizedBox(height: 2),
                              Text(_phone, style: const TextStyle(fontSize: 13, color: kTextSub)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: TextEditingController(text: _name),
                        onChanged: (v) => _name = v,
                        decoration: _inputDec(_tr('name_label')),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: TextEditingController(text: _phone),
                        onChanged: (v) => _phone = v,
                        decoration: _inputDec(_tr('phone_label')),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity, height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(_tr('saved')),
                                backgroundColor: kSuccess,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimary, foregroundColor: Colors.white, elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusSm)),
                          ),
                          child: Text(_tr('save'), style: const TextStyle(fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Notifications section
                _sectionTitle(_tr('notifications')),
                Container(
                  padding: const EdgeInsets.all(kPad),
                  decoration: _cardDec(),
                  child: Column(
                    children: [
                      _toggleRow(_tr('notif_email'), _tr('notif_email_sub'), _emailNotif, (v) => setState(() => _emailNotif = v)),
                      const Divider(height: 20, color: kBorder),
                      _toggleRow(_tr('notif_push'), _tr('notif_push_sub'), _pushNotif, (v) => setState(() => _pushNotif = v)),
                      const Divider(height: 20, color: kBorder),
                      _toggleRow(_tr('notif_task'), _tr('notif_task_sub'), _taskReminder, (v) => setState(() => _taskReminder = v)),
                      const Divider(height: 20, color: kBorder),
                      _toggleRow(_tr('notif_team'), _tr('notif_team_sub'), _teamUpdates, (v) => setState(() => _teamUpdates = v)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Appearance section
                _sectionTitle(_tr('appearance')),
                Container(
                  padding: const EdgeInsets.all(kPad),
                  decoration: _cardDec(),
                  child: _toggleRow(
                    _tr('dark_mode'),
                    _tr('dark_mode_sub'),
                    _darkMode,
                    (v) => setState(() => _darkMode = v),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _langOption(String label, String localeId) {
    final isSelected = widget.localeStore.locale == localeId;
    return GestureDetector(
      onTap: () => widget.localeStore.setLocale(localeId),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 14, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: isSelected ? kPrimary : kText))),
          if (isSelected) const Icon(Icons.check_circle_rounded, color: kPrimary, size: 22),
        ],
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText)),
  );

  BoxDecoration _cardDec() => BoxDecoration(
    color: kCard,
    borderRadius: BorderRadius.circular(kRadius),
    border: Border.all(color: kBorder),
    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
  );

  InputDecoration _inputDec(String label) => InputDecoration(
    labelText: label,
    filled: true, fillColor: kBg,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(kRadiusSm), borderSide: BorderSide.none),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  Widget _toggleRow(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Row(
      children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: kTextSub)),
          ],
        )),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: kPrimary,
        ),
      ],
    );
  }
}
