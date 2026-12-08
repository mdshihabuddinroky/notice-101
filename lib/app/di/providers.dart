import 'package:notice101/app/config/network/debug_faults.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) => throw UnimplementedError('override in bootstrap');

@Riverpod(keepAlive: true)
DebugFaults debugFaults(Ref ref) {
  final faults = DebugFaults();
  ref.onDispose(faults.dispose);
  return faults;
}
