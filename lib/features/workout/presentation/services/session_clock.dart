import 'dart:async';

class SessionClock {
  final Stopwatch _sw = Stopwatch();
  final StreamController<Duration> _tickController = StreamController.broadcast();
  Timer? _ticker;

  Stream<Duration> get tick => _tickController.stream;
  Duration get elapsed => _sw.elapsed;
  bool get isRunning => _sw.isRunning;

  void start() {
    _ticker?.cancel();
    _sw.start();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      _tickController.add(_sw.elapsed);
    });
  }

  void pause() { _sw.stop(); _ticker?.cancel(); }
  void reset() { _sw.stop(); _sw.reset(); _ticker?.cancel(); }
  void dispose() { _ticker?.cancel(); _tickController.close(); }
}
