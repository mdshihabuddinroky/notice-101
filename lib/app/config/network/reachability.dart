import 'dart:async';
import 'dart:io';

abstract interface class Reachability {
  Future<bool> isOnline();
}

// a real TCP connect to an IP, so a cached DNS answer cannot fake "online"
class SocketReachability implements Reachability {
  const SocketReachability({this.timeout = const Duration(seconds: 2), this.targets = const ['1.1.1.1', '8.8.8.8']});

  final Duration timeout;
  final List<String> targets;

  @override
  Future<bool> isOnline() async {
    final done = Completer<bool>();
    var failed = 0;
    for (final host in targets) {
      _canConnect(host).then((ok) {
        if (done.isCompleted) return;
        if (ok) {
          done.complete(true);
        } else if (++failed == targets.length) {
          done.complete(false);
        }
      });
    }
    return done.future;
  }

  Future<bool> _canConnect(String host) async {
    try {
      final socket = await Socket.connect(host, 443, timeout: timeout);
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }
}
