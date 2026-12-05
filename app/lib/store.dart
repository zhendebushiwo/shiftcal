import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class Store extends ChangeNotifier {
  static const _key = 'shiftcal.v1';

  Schedule schedule;

  Store(this.schedule);

  static Future<Store> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    Schedule s = defaultSchedule();
    if (raw != null && raw.isNotEmpty) {
      try {
        s = decodeSchedule(raw);
      } catch (_) {
        s = defaultSchedule();
      }
    }
    return Store(s);
  }

  Future<void> persist() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, encodeSchedule(schedule));
    notifyListeners();
  }

  Future<void> applyPreset(Preset p) async {
    schedule.steps = p.steps.map((e) => CycleStep(e.shiftId, e.days)).toList();
    schedule.overrides.clear();
    await persist();
  }

  Future<void> setAnchor(DateTime d) async {
    schedule.anchor = DateTime(d.year, d.month, d.day);
    schedule.overrides.clear();
    await persist();
  }

  Future<void> setOverride(DateTime day, String? shiftId) async {
    final key = Schedule.dateKey(day);
    if (shiftId == null) {
      schedule.overrides.remove(key);
    } else {
      schedule.overrides[key] = shiftId;
    }
    await persist();
  }

  Future<void> clearOverrides() async {
    schedule.overrides.clear();
    await persist();
  }

  Future<void> updateSteps(List<CycleStep> steps) async {
    schedule.steps = steps;
    await persist();
  }
}
