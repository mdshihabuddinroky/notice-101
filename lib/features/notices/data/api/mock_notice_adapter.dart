import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice101/app/config/network/debug_faults.dart';
import 'package:notice101/app/config/network/reachability.dart';
import 'package:notice101/features/notices/data/local/read_state_store.dart';
import 'package:notice101/features/notices/data/models/notice_model.dart';

class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({
    required this.loadSeed,
    required this.store,
    required this.reachability,
    required this.faults,
    this.now = DateTime.now,
    this.getDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 500),
  });

  final Future<String> Function() loadSeed;
  final ReadStateStore store;
  final Reachability reachability;
  final DebugFaults faults;
  final DateTime Function() now;
  final Duration getDelay;
  final Duration saveDelay;

  List<NoticeModel>? _seed;
  final Map<String, bool> _flags = {};
  final Map<String, bool> _changed = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isGet = options.method == 'GET';
    // the delay runs alongside the check, so it is not 5 s plus the check
    final delay = Future<void>.delayed(isGet ? getDelay : saveDelay);
    if (!await reachability.isOnline()) {
      throw DioException(requestOptions: options, type: DioExceptionType.connectionError);
    }
    final fault = isGet ? faults.takeLoadFault() : faults.takeSaveFault();
    await delay;
    if (fault) return _json(500, {'error': 'debug fault'});
    return _route(options);
  }

  Future<ResponseBody> _route(RequestOptions options) async {
    final parts = options.uri.pathSegments;
    if (parts.isEmpty || parts.first != 'notices') return _json(404, {'error': 'not found'});
    if (options.method == 'GET' && parts.length == 1) {
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      return _json(200, await _feed(unreadOnly));
    }
    if (options.method != 'POST') return _json(405, {'error': 'method not allowed'});
    // flags must be loaded before a save
    await _readSeed();
    if (parts.length == 2 && parts[1] == 'read-all') {
      final unread = [
        for (final e in _flags.entries)
          if (!e.value) e.key,
      ];
      if (!await _persist({for (final id in unread) id: true})) return _json(500, {'error': 'storage'});
      return _json(200, {'updated': unread.length});
    }
    if (parts.length == 3 && (parts[2] == 'read' || parts[2] == 'unread')) {
      final id = parts[1];
      if (!_flags.containsKey(id)) return _json(404, {'error': 'unknown notice'});
      final read = parts[2] == 'read';
      if (!await _persist({id: read})) return _json(500, {'error': 'storage'});
      return _json(200, {'id': id, 'is_read': read});
    }
    return _json(404, {'error': 'not found'});
  }

  // memory changes only after the device storage accepted them
  Future<bool> _persist(Map<String, bool> changes) async {
    if (!await store.save({..._changed, ...changes})) return false;
    _changed.addAll(changes);
    _flags.addAll(changes);
    return true;
  }

  Future<Map<String, dynamic>> _feed(bool unreadOnly) async {
    final current = now();
    var all = await _notices(current);
    if (unreadOnly) all = all.where((n) => !n.isRead).toList();
    return {'server_time': current.toUtc().toIso8601String(), 'notices': all.map((n) => n.toJson()).toList()};
  }

  Future<List<NoticeModel>> _notices(DateTime current) async {
    var seed = <NoticeModel>[];
    // COMMENT OUT THE NEXT LINE to get an empty response (empty state)
    seed = await _readSeed();
    if (seed.isEmpty) return seed;
    // shift the dates so the newest is 2 hours old now
    final newest = seed.map((n) => n.publishedAt).reduce((a, b) => a.isAfter(b) ? a : b);
    final shift = current.difference(newest) - const Duration(hours: 2);
    return [for (final n in seed) n.copyWith(publishedAt: n.publishedAt.add(shift), isRead: _flags[n.id])]
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  }

  Future<List<NoticeModel>> _readSeed() async {
    final cached = _seed;
    if (cached != null) return cached;
    final json = jsonDecode(await loadSeed()) as Map<String, dynamic>;
    final seed = [
      for (final item in json['notices'] as List<dynamic>) NoticeModel.fromJson(item as Map<String, dynamic>),
    ];
    final saved = store.load();
    _changed.addAll(saved);
    for (final n in seed) {
      _flags[n.id] = saved[n.id] ?? n.isRead;
    }
    return _seed = seed;
  }

  ResponseBody _json(int status, Map<String, dynamic> body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
