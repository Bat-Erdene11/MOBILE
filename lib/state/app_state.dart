import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/basketball.dart';
import '../models/volleyball.dart';
import '../theme.dart';

/// Мэдэгдэл (SnackBar) харуулахад ашиглана
final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

/// Аппын бүх төлөв. Өөрчлөгдөх бүрт дэлгэцийг шинэчилнэ.
class AppState extends ChangeNotifier {
  BasketballGame basketball = BasketballGame.fresh();
  VolleyballGame volleyball = VolleyballGame.fresh();
  int tab = 0; // 0 = сагс, 1 = гар бөмбөг

  final List<BasketballGame> _bbHistory = <BasketballGame>[];
  final List<VolleyballGame> _vbHistory = <VolleyballGame>[];

  final Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  int _lastMs = 0;
  int? _lastClockDisplaySignature;

  /// Цаг тоологчийг эхлүүлнэ (main()-д нэг удаа)
  void start() {
    _stopwatch.start();
    _timer ??= Timer.periodic(const Duration(milliseconds: 100), (Timer t) => _tick());
  }

  void _tick() {
    final int now = _stopwatch.elapsedMilliseconds;
    final int dt = now - _lastMs;
    _lastMs = now;

    bool changed = false;
    if (basketball.running) {
      final String? message = basketball.tick(dt);
      changed = true;
      if (message != null) _alert(message);
    }
    if (volleyball.running) {
      volleyball.tick(dt);
      changed = true;
    }
    if (changed) {
      final int signature = _clockDisplaySignature();
      if (signature != _lastClockDisplaySignature) {
        _lastClockDisplaySignature = signature;
        notifyListeners();
      }
    }
  }

  int _clockDisplaySignature() {
    if (tab == 0) {
      final int clock = basketball.clockMs < 60000
          ? basketball.clockMs ~/ 100
          : (basketball.clockMs + 999) ~/ 1000;
      final int shot = basketball.shotClockOn
          ? ((basketball.shotMs < 0 ? 0 : basketball.shotMs) + 999) ~/ 1000
          : 0;
      return Object.hash(clock, shot, basketball.running);
    }
    return Object.hash(
      volleyball.setMs ~/ 1000,
      volleyball.totalMs ~/ 1000,
      volleyball.running,
    );
  }

  void _alert(String message) {
    HapticFeedback.heavyImpact();
    SystemSound.play(SystemSoundType.alert);
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        backgroundColor: cBad,
        duration: const Duration(seconds: 4),
        content: Text(
          message,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
        ),
      ),
    );
  }

  void setTab(int value) {
    tab = value;
    notifyListeners();
  }

  /// Сагсан бөмбөгт үйлдэл хийнэ. action нь true буцаавал "буцаах" түүхэнд орно.
  void bb(bool Function(BasketballGame g) action, {bool undoable = true}) {
    final BasketballGame before = basketball.copy();
    final bool changed = action(basketball);
    if (changed && undoable) {
      _bbHistory.add(before);
      if (_bbHistory.length > 200) _bbHistory.removeAt(0);
    }
    notifyListeners();
  }

  /// Гар бөмбөгт үйлдэл хийнэ.
  void vb(bool Function(VolleyballGame g) action, {bool undoable = true}) {
    final VolleyballGame before = volleyball.copy();
    final bool changed = action(volleyball);
    if (changed && undoable) {
      _vbHistory.add(before);
      if (_vbHistory.length > 200) _vbHistory.removeAt(0);
    }
    notifyListeners();
  }

  bool get canUndo => tab == 0 ? _bbHistory.isNotEmpty : _vbHistory.isNotEmpty;

  /// Сүүлийн үйлдлийг буцаана (цаг хэвээр үлдэнэ)
  void undo() {
    if (tab == 0) {
      if (_bbHistory.isEmpty) return;
      final BasketballGame previous = _bbHistory.removeLast();
      previous.clockMs = basketball.clockMs;
      previous.shotMs = basketball.shotMs;
      previous.running = basketball.running;
      basketball = previous;
    } else {
      if (_vbHistory.isEmpty) return;
      final VolleyballGame previous = _vbHistory.removeLast();
      previous.setMs = volleyball.setMs;
      previous.totalMs = volleyball.totalMs;
      previous.running = volleyball.running && !previous.locked;
      volleyball = previous;
    }
    notifyListeners();
  }

  /// Шинэ тоглолт (нэрс хадгалагдана)
  void newGame() {
    if (tab == 0) {
      basketball = BasketballGame.restartFrom(basketball);
      _bbHistory.clear();
    } else {
      volleyball = VolleyballGame.restartFrom(volleyball);
      _vbHistory.clear();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Аппын нэг л төлөв
final AppState app = AppState();
