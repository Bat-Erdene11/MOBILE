import '../utils.dart';

/// Тоглогч. Сагсан бөмбөг, гар бөмбөг хоёуланд ашиглана.
class Player {
  Player({
    required this.id,
    required this.no,
    required this.name,
    this.points = 0,
    this.fouls = 0,
    this.yellow = 0,
    this.red = 0,
  });

  final String id;
  String no; // өмсгөлийн дугаар
  String name;
  int points;
  int fouls; // хувийн алдаа
  int yellow; // шар карт (гар бөмбөг)
  int red; // улаан карт (гар бөмбөг)

  /// Шинэ тоглолтод: нэр, дугаар хэвээр, тоо 0
  Player resetCopy() => Player(id: id, no: no, name: name);

  Player copy() => Player(
        id: id,
        no: no,
        name: name,
        points: points,
        fouls: fouls,
        yellow: yellow,
        red: red,
      );

  static List<Player> range(int from, int to) {
    final List<Player> list = <Player>[];
    for (int n = from; n <= to; n++) {
      list.add(Player(id: newId(), no: '$n', name: 'Тоглогч $n'));
    }
    return list;
  }
}

/// Тэмдэглэлийн нэг мөр
class LogEntry {
  const LogEntry(this.time, this.text);
  final String time;
  final String text;
}
