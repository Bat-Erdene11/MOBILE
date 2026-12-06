// Туслах функцууд: цаг форматлах, ID үүсгэх

int _seq = DateTime.now().millisecondsSinceEpoch;

/// Давтагдашгүй ID
String newId() {
  _seq++;
  return 'p${_seq.toRadixString(36)}';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Буурч тоолох цаг: 1 минутаас их бол "9:45", бага бол "45.3"
String fmtDown(int ms) {
  if (ms < 0) ms = 0;
  if (ms < 60000) {
    final int tenths = ms ~/ 100;
    return '${tenths ~/ 10}.${tenths % 10}';
  }
  final int s = (ms + 999) ~/ 1000;
  return '${s ~/ 60}:${_two(s % 60)}';
}

/// Өсч тоолох цаг: "05:12" эсвэл "1:05:12"
String fmtUp(int ms) {
  if (ms < 0) ms = 0;
  final int s = ms ~/ 1000;
  final int h = s ~/ 3600;
  final int m = (s % 3600) ~/ 60;
  if (h > 0) return '$h:${_two(m)}:${_two(s % 60)}';
  return '${_two(m)}:${_two(s % 60)}';
}

/// Сагсан бөмбөгийн үеийн нэр
String periodLabel(int p) => p <= 4 ? '$p-р үе' : 'Нэмэлт ${p - 4}';
