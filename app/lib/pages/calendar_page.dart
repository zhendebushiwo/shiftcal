import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';

class CalendarPage extends StatefulWidget {
  final Store store;
  final VoidCallback onChanged;

  const CalendarPage({super.key, required this.store, required this.onChanged});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime month;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    month = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.store.schedule;
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = (first.weekday - 1) % 7;
    final total = leading + daysInMonth;
    final rows = (total / 7).ceil();
    final now = DateTime.now();
    final isThisMonth = now.year == month.year && now.month == month.month;

    return Scaffold(
      appBar: AppBar(
        title: const Text('日历'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() => month = DateTime(month.year, month.month - 1)),
          ),
          Center(
            child: Text(
              '${month.year}年${month.month}月',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1B1F)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() => month = DateTime(month.year, month.month + 1)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (!isThisMonth)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TextButton.icon(
                onPressed: () => setState(() => month = DateTime(now.year, now.month)),
                icon: const Icon(Icons.my_location, size: 16),
                label: const Text('回到本月', style: TextStyle(fontSize: 12)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: const ['一', '二', '三', '四', '五', '六', '日']
                  .map((w) => Expanded(
                        child: Center(
                          child: Text(w, style: TextStyle(fontSize: 12, color: Color(0xFF8A8D96))),
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: GridView.builder(
                itemCount: rows * 7,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  childAspectRatio: 0.74,
                ),
                itemBuilder: (context, i) {
                  final idx = i - leading;
                  if (idx < 0 || idx >= daysInMonth) return const SizedBox();
                  final date = DateTime(month.year, month.month, idx + 1);
                  final sh = s.shiftFor(date);
                  final isToday = now.year == date.year && now.month == date.month && now.day == date.day;
                  return _cell(date, sh, isToday, s.hasOverride(date));
                },
              ),
            ),
          ),
          _legend(s),
        ],
      ),
    );
  }

  Widget _cell(DateTime date, Shift sh, bool isToday, bool overridden) {
    final base = shiftColor(sh);
    return GestureDetector(
      onTap: () => _editDay(date),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: isToday ? Border.all(color: const Color(0xFF3D5AFE), width: 1.4) : null,
              ),
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  color: isToday ? const Color(0xFF3D5AFE) : const Color(0xFF1A1B1F),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: base.withAlpha(sh.isRest ? 26 : 200),
                borderRadius: BorderRadius.circular(5),
                border: overridden ? Border.all(color: const Color(0xFF1A1B1F), width: 0.8) : null,
              ),
              child: Text(
                sh.isRest ? '休' : sh.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: sh.isRest ? const Color(0xFF8A8D96) : Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(Schedule s) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Wrap(
        spacing: 14,
        runSpacing: 8,
        children: s.shifts
            .map((sh) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ShiftDot(sh, size: 8),
                    const SizedBox(width: 5),
                    Text(sh.name, style: const TextStyle(fontSize: 12, color: Color(0xFF5C6070))),
                  ],
                ))
            .toList(),
      ),
    );
  }

  Future<void> _editDay(DateTime date) async {
    final s = widget.store.schedule;
    final cycleShift = s.shiftFor(date);

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: [
                    Text(
                      '${date.month}月${date.day}日 ${weekdayText(date)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text(
                      s.hasOverride(date) ? '已调整' : '按周期',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF8A8D96)),
                    ),
                  ],
                ),
              ),
              ListTile(
                leading: const Icon(Icons.autorenew, color: Color(0xFF3D5AFE)),
                title: Text('跟随周期（${cycleShift.name}）'),
                onTap: () async {
                  await widget.store.setOverride(date, null);
                  widget.onChanged();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
              for (final sh in s.shifts)
                ListTile(
                  leading: ShiftDot(sh, size: 12),
                  title: Text(sh.name),
                  subtitle: Text(sh.isRest ? '休息' : sh.timeText, style: const TextStyle(fontSize: 12)),
                  onTap: () async {
                    await widget.store.setOverride(date, sh.isRest ? 'rest' : sh.id);
                    widget.onChanged();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }
}
