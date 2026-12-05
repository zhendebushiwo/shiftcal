import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';

class HomePage extends StatelessWidget {
  final Store store;
  final VoidCallback onChanged;

  const HomePage({super.key, required this.store, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final s = store.schedule;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final shift = s.shiftFor(today);
    final next = _nextWork(s, today);
    final days = List.generate(7, (i) => today.add(Duration(days: i)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('倒班表'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${now.year}年${now.month}月',
                style: const TextStyle(fontSize: 13, color: Color(0xFF8A8D96)),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          _todayCard(s, today, shift),
          const SizedBox(height: 14),
          _nextCard(context, s, next),
          const SectionTitle('接下来 7 天'),
          _weekList(s, days),
        ],
      ),
    );
  }

  Widget _todayCard(Schedule s, DateTime today, Shift shift) {
    final base = shiftColor(shift);
    final end = Color.lerp(base, Colors.black, 0.22)!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [base, end], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: base.withAlpha(60), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateText(today),
            style: const TextStyle(color: Colors.white70, fontSize: 13, letterSpacing: 0.4),
          ),
          const SizedBox(height: 10),
          Text(
            shift.isRest ? '休息' : shift.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            shift.isRest ? '今天不用上班，好好休息' : shift.timeText,
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _pill(
                '周期第 ${s.dayOffset(today)} / ${s.cycleDays} 天',
              ),
              if (s.hasOverride(today)) ...[
                const SizedBox(width: 8),
                _pill('已手动调整'),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(46),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }

  Widget _nextCard(BuildContext context, Schedule s, ({DateTime date, Shift shift})? next) {
    final String title;
    final String sub;
    if (next == null) {
      title = '未来 90 天都是休息';
      sub = '检查一下周期设置';
    } else {
      final now = DateTime.now();
      final t0 = DateTime(now.year, now.month, now.day);
      final gap = next.date.difference(t0).inDays;
      title = '${next.date.month}月${next.date.day}日 ${weekdayText(next.date)} · ${next.shift.name}';
      sub = gap <= 1 ? '明天上班' : '$gap 天后';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF3D5AFE).withAlpha(24),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.alarm, color: Color(0xFF3D5AFE), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('下一个班', style: TextStyle(fontSize: 12, color: Color(0xFF8A8D96))),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1B1F)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(sub, style: const TextStyle(fontSize: 12, color: Color(0xFF8A8D96))),
        ],
      ),
    );
  }

  Widget _weekList(Schedule s, List<DateTime> days) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: List.generate(days.length, (i) {
          final d = days[i];
          final sh = s.shiftFor(d);
          return Column(
            children: [
              if (i > 0)
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0F1F4)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                child: Row(
                  children: [
                    SizedBox(
                      width: 74,
                      child: Text(
                        i == 0 ? '今天' : '${d.month}/${d.day} ${weekdayText(d)}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: i == 0 ? FontWeight.w600 : FontWeight.normal,
                          color: i == 0 ? const Color(0xFF1A1B1F) : const Color(0xFF5C6070),
                        ),
                      ),
                    ),
                    ShiftDot(sh, size: 8),
                    const SizedBox(width: 8),
                    Text(
                      sh.name,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1A1B1F)),
                    ),
                    const Spacer(),
                    Text(
                      sh.isRest ? '—' : sh.timeText,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF8A8D96)),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  ({DateTime date, Shift shift})? _nextWork(Schedule s, DateTime from) {
    for (var i = 1; i <= 90; i++) {
      final d = from.add(Duration(days: i));
      final sh = s.shiftFor(d);
      if (!sh.isRest) {
        return (date: d, shift: sh);
      }
    }
    return null;
  }
}
