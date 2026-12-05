import 'dart:convert';

/// 班次
class Shift {
  final String id;
  final String name;
  final int color;
  final String start;
  final String end;
  final bool isRest;

  const Shift({
    required this.id,
    required this.name,
    required this.color,
    required this.start,
    required this.end,
    this.isRest = false,
  });

  bool get overnight => !isRest && end.compareTo(start) < 0;

  String get timeText {
    if (isRest) return '休息';
    if (overnight) return '$start - 次日$end';
    return '$start - $end';
  }

  String get shortName {
    if (name.isEmpty) return '?';
    return name.substring(0, 1);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'start': start,
        'end': end,
        'isRest': isRest,
      };

  factory Shift.fromJson(Map<String, dynamic> j) => Shift(
        id: j['id'] as String,
        name: j['name'] as String,
        color: j['color'] as int,
        start: j['start'] as String,
        end: j['end'] as String,
        isRest: j['isRest'] as bool? ?? false,
      );
}

/// 周期中的一段：某班次连续几天
class CycleStep {
  String shiftId;
  int days;

  CycleStep(this.shiftId, this.days);

  Map<String, dynamic> toJson() => {'shiftId': shiftId, 'days': days};

  factory CycleStep.fromJson(Map<String, dynamic> j) =>
      CycleStep(j['shiftId'] as String, j['days'] as int);
}

class Preset {
  final String name;
  final List<CycleStep> steps;
  const Preset(this.name, this.steps);
}

/// 周期排班表：周期 = 若干段班次，按固定规则循环
class Schedule {
  List<Shift> shifts;
  List<CycleStep> steps;
  DateTime anchor;
  Map<String, String> overrides;

  Schedule({
    required this.shifts,
    required this.steps,
    required this.anchor,
    required this.overrides,
  });

  int get cycleDays => steps.fold(0, (a, b) => a + b.days);

  Shift shiftById(String id) {
    for (final s in shifts) {
      if (s.id == id) return s;
    }
    return shifts.last;
  }

  static String dateKey(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  /// 某天的班次（先看手动调整，再按周期推算）
  Shift shiftFor(DateTime date) {
    final key = dateKey(date);
    final ov = overrides[key];
    if (ov != null) return shiftById(ov);

    final offset = dayOffset(date);
    if (offset <= 0) return shiftById(steps.isEmpty ? 'rest' : steps.first.shiftId);

    var acc = 0;
    for (final s in steps) {
      acc += s.days;
      if (offset <= acc) return shiftById(s.shiftId);
    }
    return shiftById(steps.isEmpty ? 'rest' : steps.last.shiftId);
  }

  /// 周期内第几天（从 1 开始）
  int dayOffset(DateTime date) {
    if (cycleDays <= 0) return 1;
    final a = DateTime(anchor.year, anchor.month, anchor.day);
    final d = DateTime(date.year, date.month, date.day);
    var offset = d.difference(a).inDays % cycleDays;
    if (offset < 0) offset += cycleDays;
    return offset + 1;
  }

  bool hasOverride(DateTime date) => overrides.containsKey(dateKey(date));

  Map<String, dynamic> toJson() => {
        'shifts': shifts.map((s) => s.toJson()).toList(),
        'steps': steps.map((s) => s.toJson()).toList(),
        'anchor': anchor.toIso8601String(),
        'overrides': overrides,
      };

  factory Schedule.fromJson(Map<String, dynamic> j) {
    final shifts = (j['shifts'] as List)
        .map((e) => Shift.fromJson(e as Map<String, dynamic>))
        .toList();
    final steps = (j['steps'] as List)
        .map((e) => CycleStep.fromJson(e as Map<String, dynamic>))
        .toList();
    return Schedule(
      shifts: shifts.isEmpty ? defaultShifts() : shifts,
      steps: steps,
      anchor: DateTime.parse(j['anchor'] as String),
      overrides: Map<String, String>.from(j['overrides'] as Map),
    );
  }
}

List<Shift> defaultShifts() => const [
      Shift(id: 'day', name: '白班', color: 0xFF2E7D32, start: '08:00', end: '16:00'),
      Shift(id: 'mid', name: '中班', color: 0xFFEF6C00, start: '16:00', end: '00:00'),
      Shift(id: 'night', name: '夜班', color: 0xFF1565C0, start: '00:00', end: '08:00'),
      Shift(id: 'rest', name: '休息', color: 0xFF757575, start: '-', end: '-', isRest: true),
    ];

final List<Preset> presets = [
  Preset('四班三倒', [CycleStep('day', 2), CycleStep('mid', 2), CycleStep('night', 2), CycleStep('rest', 2)]),
  Preset('三班两倒', [CycleStep('day', 2), CycleStep('night', 2), CycleStep('rest', 2)]),
  Preset('四班两倒', [CycleStep('day', 2), CycleStep('night', 2), CycleStep('rest', 4)]),
  Preset('白夜休休', [CycleStep('day', 2), CycleStep('night', 2), CycleStep('rest', 2)]),
  Preset('上24休48', [CycleStep('day', 1), CycleStep('rest', 2)]),
];

Schedule defaultSchedule() => Schedule(
      shifts: defaultShifts(),
      steps: [
        CycleStep('day', 2),
        CycleStep('mid', 2),
        CycleStep('night', 2),
        CycleStep('rest', 2),
      ],
      anchor: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
      overrides: {},
    );

String weekdayText(DateTime d) {
  const names = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
  return names[d.weekday - 1];
}

String dateText(DateTime d) => '${d.month}月${d.day}日 ${weekdayText(d)}';

String encodeSchedule(Schedule s) => jsonEncode(s.toJson());

Schedule decodeSchedule(String raw) =>
    Schedule.fromJson(jsonDecode(raw) as Map<String, dynamic>);
