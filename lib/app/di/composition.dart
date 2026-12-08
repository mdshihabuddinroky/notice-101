import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:notice101/app/config/network/debug_faults.dart';
import 'package:notice101/app/config/network/reachability.dart';
import 'package:notice101/app/di/providers.dart';
import 'package:notice101/features/notices/data/api/mock_notice_adapter.dart';
import 'package:notice101/features/notices/data/api/notice_api.dart';
import 'package:notice101/features/notices/data/local/read_state_store.dart';
import 'package:notice101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice101/features/notices/presentation/providers/notice_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<Override> appOverrides(SharedPreferences prefs) {
  final faults = DebugFaults(prefs);
  final dio = Dio(BaseOptions(baseUrl: 'https://notices.mock'))
    ..httpClientAdapter = MockNoticeAdapter(
      loadSeed: () => rootBundle.loadString('assets/mock/notices.json'),
      store: ReadStateStore(prefs),
      reachability: const SocketReachability(),
      faults: faults,
    );
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    debugFaultsProvider.overrideWithValue(faults),
    noticeRepositoryProvider.overrideWithValue(NoticeRepositoryImpl(NoticeApi(dio))),
  ];
}
