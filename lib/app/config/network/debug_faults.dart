import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DebugFaults {
  // saved, so it can fail the first load after a restart
  DebugFaults([SharedPreferences? prefs]) : failNextLoad = ValueNotifier(prefs?.getBool(_loadKey) ?? false) {
    failNextLoad.addListener(() => prefs?.setBool(_loadKey, failNextLoad.value));
  }

  static const _loadKey = 'debug_fail_next_load';
  final ValueNotifier<bool> failNextLoad;
  final failNextSave = ValueNotifier<bool>(false);

  bool takeLoadFault() => _take(failNextLoad);
  bool takeSaveFault() => _take(failNextSave);

  bool _take(ValueNotifier<bool> flag) {
    if (!flag.value) return false;
    flag.value = false;
    return true;
  }

  void dispose() {
    failNextLoad.dispose();
    failNextSave.dispose();
  }
}
