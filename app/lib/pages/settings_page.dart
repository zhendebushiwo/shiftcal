import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import '../ui.dart';

class SettingsPage extends StatefulWidget {
  final Store store;
  final VoidCallback onChanged;

  const SettingsPage({super.key, required this.store, required this.onChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final s = widget.store.schedule;

    return Scaffold(
      appBar: AppBar(title: const Text('周期设置')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          const SectionTitle('常用模板'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets
                .map((p) => ActionChip(
                      label: Text(p.name),
                      onPressed: () => _applyPreset(p),
                    ))
                .toList(),
          ),
          SectionTitle('当前周期 · 共 ${s.cycleDays} 天'),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                for (var i = 0; i < s.steps.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0F1F4)),
                  _stepRow(i),
                ],
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0F1F4)),
                TextButton.icon(
                  onPressed: _addStep,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('添加一段'),
                ),
              ],
            ),
          ),
          const SectionTitle('周期起始日'),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: ListTile(
              leading: const Icon(Icons.event_available, color: Color(0xFF3D5AFE)),
              title: const Text('从这天开始计算周期'),
              subtitle: Text(
                '${s.anchor.year}年${s.anchor.month}月${s.anchor.day}日 · 周期第1天',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickAnchor,
            ),
          ),
          const SectionTitle('数据'),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.restart_alt, color: Color(0xFF8A8D96)),
                  title: const Text('清除手动调整'),
                  subtitle: Text(
                    '当前手动调整 ${s.overrides.length} 天',
                    style: const TextStyle(fontSize: 12),
                  ),
                  onTap: _clearOverrides,
                ),
                const Divider(height: 1, indent: 16, endIndent: 16, color: Color(0xFFF0F1F4)),
                ListTile(
                  leading: const Icon(Icons.settings_backup_restore, color: Color(0xFF8A8D96)),
                  title: const Text('恢复默认（四班三倒）'),
                  onTap: _reset,
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 18, 4, 0),
            child: Text(
              '提示：日历里点任意一天，可以单独改成其他班或休息，不影响整个周期。',
              style: TextStyle(fontSize: 12, color: Color(0xFF8A8D96), height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepRow(int index) {
    final s = widget.store.schedule;
    final step = s.steps[index];
    final sh = s.shiftById(step.shiftId);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          ShiftDot(sh, size: 12),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sh.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  sh.isRest ? '休息' : sh.timeText,
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF8A8D96)),
                ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove_circle_outline, size: 20),
            onPressed: () => _changeDays(index, -1),
          ),
          SizedBox(
            width: 34,
            child: Center(
              child: Text('${step.days}天', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.add_circle_outline, size: 20),
            onPressed: () => _changeDays(index, 1),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, size: 18, color: Color(0xFF8A8D96)),
            onPressed: () => _removeStep(index),
          ),
        ],
      ),
    );
  }

  Future<void> _applyPreset(Preset p) async {
    await widget.store.applyPreset(p);
    setState(() {});
    widget.onChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已套用「${p.name}」'), duration: const Duration(seconds: 2)),
    );
  }

  void _changeDays(int index, int delta) {
    final steps = widget.store.schedule.steps;
    final newDays = (steps[index].days + delta).clamp(1, 30);
    setState(() {
      steps[index].days = newDays;
    });
    widget.store.updateSteps(steps);
    widget.onChanged();
  }

  void _removeStep(int index) {
    final steps = widget.store.schedule.steps;
    if (steps.length <= 1) return;
    setState(() {
      steps.removeAt(index);
    });
    widget.store.updateSteps(steps);
    widget.onChanged();
  }

  Future<void> _addStep() async {
    final s = widget.store.schedule;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('选择要添加的班次', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
            for (final sh in s.shifts)
              ListTile(
                leading: ShiftDot(sh, size: 12),
                title: Text(sh.name),
                subtitle: Text(sh.isRest ? '休息' : sh.timeText, style: const TextStyle(fontSize: 12)),
                onTap: () {
                  final steps = widget.store.schedule.steps;
                  setState(() {
                    steps.add(CycleStep(sh.id, 1));
                  });
                  widget.store.updateSteps(steps);
                  widget.onChanged();
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAnchor() async {
    final s = widget.store.schedule;
    final picked = await showDatePicker(
      context: context,
      initialDate: s.anchor,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: '选择周期起始日',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked == null) return;
    await widget.store.setAnchor(picked);
    setState(() {});
    widget.onChanged();
  }

  Future<void> _clearOverrides() async {
    await widget.store.clearOverrides();
    setState(() {});
    widget.onChanged();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已清除所有手动调整'), duration: Duration(seconds: 2)),
    );
  }

  Future<void> _reset() async {
    await widget.store.applyPreset(presets.first);
    setState(() {});
    widget.onChanged();
  }
}
