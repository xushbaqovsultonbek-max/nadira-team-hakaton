import 'package:flutter/material.dart';
import '../data/constants.dart';
import '../data/locale_store.dart';

class AdminCalendarPage extends StatefulWidget {
  final LocaleStore localeStore;
  const AdminCalendarPage({super.key, required this.localeStore});
  @override
  State<AdminCalendarPage> createState() => _AdminCalendarPageState();
}

class _AdminCalendarPageState extends State<AdminCalendarPage> {
  late DateTime _currentMonth;
  late DateTime _selectedDate;
  final List<_CalEvent> _events = [
    _CalEvent(title: 'Mahalla yig\'ilishi', time: '09:00', duration: '1 soat', color: kPrimary, date: DateTime(2026, 3, 15)),
    _CalEvent(title: 'Suv quvuri ta\'mirlash', time: '11:00', duration: '2 soat', color: kSuccess, date: DateTime(2026, 3, 15)),
    _CalEvent(title: 'Tuman hisoboti', time: '14:00', duration: '1 soat', color: kDanger, date: DateTime(2026, 3, 15)),
    _CalEvent(title: 'Yoshlar uchrashivi', time: '16:30', duration: '45 min', color: kWarning, date: DateTime(2026, 3, 15)),
    _CalEvent(title: 'Hashar — ko\'cha tozalash', time: '08:00', duration: '3 soat', color: kSuccess, date: DateTime(2026, 3, 17)),
    _CalEvent(title: 'Elektr nazorati', time: '10:00', duration: '1 soat', color: kWarning, date: DateTime(2026, 3, 18)),
    _CalEvent(title: 'Haftalik rejalashtirish', time: '09:00', duration: '30 min', color: kPrimary, date: DateTime(2026, 3, 20)),
    _CalEvent(title: 'Fuqarolar qabuli', time: '14:00', duration: '2 soat', color: const Color(0xFFE84393), date: DateTime(2026, 3, 20)),
  ];

  String _tr(String key) => widget.localeStore.tr(key);

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(2026, 3, 1);
    _selectedDate = DateTime(2026, 3, 15);
  }

  List<_CalEvent> get _todayEvents => _events.where((e) =>
    e.date.year == _selectedDate.year && e.date.month == _selectedDate.month && e.date.day == _selectedDate.day
  ).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        title: Text(_tr('calendar'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kText)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(kPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCalendar(),
            const SizedBox(height: 20),
            Text(
              '${_selectedDate.day}-${_monthName(_selectedDate.month)} ${_tr('events_suffix')}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText),
            ),
            const SizedBox(height: 12),
            if (_todayEvents.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(kRadius), border: Border.all(color: kBorder)),
                child: Column(children: [
                  Icon(Icons.event_available_rounded, size: 40, color: kTextSub.withValues(alpha: 0.3)),
                  const SizedBox(height: 8),
                  Text(_tr('no_events'), style: TextStyle(color: kTextSub.withValues(alpha: 0.5))),
                ]),
              )
            else
              ..._todayEvents.map(_eventCard),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    final daysInMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 0).day;
    final firstWeekday = DateTime(_currentMonth.year, _currentMonth.month, 1).weekday;
    final today = DateTime(2026, 3, 15);
    final weekdays = [
      _tr('weekday_mon'), _tr('weekday_tue'), _tr('weekday_wed'),
      _tr('weekday_thu'), _tr('weekday_fri'), _tr('weekday_sat'), _tr('weekday_sun'),
    ];

    return Container(
      padding: const EdgeInsets.all(kPad),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => setState(() => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1)),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.chevron_left_rounded, color: kTextSub, size: 20),
                ),
              ),
              Text(
                '${_monthName(_currentMonth.month)} ${_currentMonth.year}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: kText),
              ),
              GestureDetector(
                onTap: () => setState(() => _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1)),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.chevron_right_rounded, color: kTextSub, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: weekdays.map((d) => Expanded(
              child: Center(child: Text(d, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kTextSub))),
            )).toList(),
          ),
          const SizedBox(height: 8),
          ...List.generate(6, (week) {
            return Row(
              children: List.generate(7, (weekday) {
                final dayIndex = week * 7 + weekday - (firstWeekday - 1);
                if (dayIndex < 1 || dayIndex > daysInMonth) return const Expanded(child: SizedBox(height: 40));

                final date = DateTime(_currentMonth.year, _currentMonth.month, dayIndex);
                final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
                final isSelected = date.year == _selectedDate.year && date.month == _selectedDate.month && date.day == _selectedDate.day;
                final hasEvent = _events.any((e) => e.date.year == date.year && e.date.month == date.month && e.date.day == date.day);

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedDate = date),
                    child: Container(
                      height: 40,
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isSelected ? kPrimary : isToday ? kPrimary.withValues(alpha: 0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayIndex',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isToday || isSelected ? FontWeight.w700 : FontWeight.w400,
                              color: isSelected ? Colors.white : isToday ? kPrimary : kText,
                            ),
                          ),
                          if (hasEvent) Container(
                            width: 4, height: 4, margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.white : kPrimary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }

  Widget _eventCard(_CalEvent event) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            width: 4, height: 48,
            decoration: BoxDecoration(color: event.color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(event.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: kText)),
              const SizedBox(height: 4),
              Row(children: [
                Icon(Icons.access_time_rounded, size: 13, color: kTextSub),
                const SizedBox(width: 4),
                Text(event.time, style: const TextStyle(fontSize: 12, color: kTextSub)),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: event.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                  child: Text(event.duration, style: TextStyle(fontSize: 11, color: event.color, fontWeight: FontWeight.w500)),
                ),
              ]),
            ],
          )),
        ],
      ),
    );
  }

  String _monthName(int m) => _tr('month_$m');
}

class _CalEvent {
  final String title, time, duration;
  final Color color;
  final DateTime date;
  _CalEvent({required this.title, required this.time, required this.duration, required this.color, required this.date});
}
