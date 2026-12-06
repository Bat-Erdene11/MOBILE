import '../utils.dart';
import 'player.dart';

/// Сагсан бөмбөгийн баг
class BbTeam {
  BbTeam({
    required this.name,
    required this.players,
    this.extraPoints = 0,
    this.timeouts = 0,
    List<int>? periodFouls,
  }) : periodFouls = periodFouls ?? <int>[0, 0, 0, 0];

  String name;
  List<Player> players;
  int extraPoints; // тоглогчгүй нэмсэн оноо
  int timeouts;
  List<int> periodFouls; // 1–4-р үеийн багийн алдаа (нэмэлт цаг = 4-р үе)

  int get score {
    int s = extraPoints;
    for (final Player p in players) {
      s += p.points;
    }
    return s;
  }

  int get playerFoulsTotal {
    int s = 0;
    for (final Player p in players) {
      s += p.fouls;
    }
    return s;
  }

  BbTeam copy() => BbTeam(
        name: name,
        players: players.map((Player p) => p.copy()).toList(),
        extraPoints: extraPoints,
        timeouts: timeouts,
        periodFouls: List<int>.from(periodFouls),
      );
}

/// Сагсан бөмбөгийн тоглолт: оноо, цаг, алдааны бүх дүрэм
class BasketballGame {
  BasketballGame(this.teams);

  factory BasketballGame.fresh() => BasketballGame(<BbTeam>[
        BbTeam(name: 'Гэрийн баг', players: Player.range(4, 13)),
        BbTeam(name: 'Зочин баг', players: Player.range(4, 13)),
      ]);

  /// Нэр, тохиргоог хадгалаад бусдыг тэглэнэ
  factory BasketballGame.restartFrom(BasketballGame old) {
    final BasketballGame g = BasketballGame(<BbTeam>[
      for (final BbTeam t in old.teams)
        BbTeam(name: t.name, players: t.players.map((Player p) => p.resetCopy()).toList()),
    ]);
    g.periodMinutes = old.periodMinutes;
    g.overtimeMinutes = old.overtimeMinutes;
    g.foulOutLimit = old.foulOutLimit;
    g.bonusLimit = old.bonusLimit;
    g.shotClockOn = old.shotClockOn;
    g.clockMs = g.periodMinutes * 60000;
    return g;
  }

  List<BbTeam> teams;
  int period = 1;
  int periodMinutes = 10;
  int overtimeMinutes = 5;
  int clockMs = 10 * 60000; // үлдсэн хугацаа
  int shotMs = 24000; // довтолгооны цаг
  bool shotClockOn = true;
  bool running = false;
  int foulOutLimit = 5; // хэдэн алдаагаар хасагдах
  int bonusLimit = 5; // багийн хэдэн алдаанаас торгууль
  List<LogEntry> log = <LogEntry>[];

  BasketballGame copy() {
    final BasketballGame g = BasketballGame(teams.map((BbTeam t) => t.copy()).toList());
    g.period = period;
    g.periodMinutes = periodMinutes;
    g.overtimeMinutes = overtimeMinutes;
    g.clockMs = clockMs;
    g.shotMs = shotMs;
    g.shotClockOn = shotClockOn;
    g.running = running;
    g.foulOutLimit = foulOutLimit;
    g.bonusLimit = bonusLimit;
    g.log = List<LogEntry>.from(log);
    return g;
  }

  int get foulIndex => (period > 4 ? 4 : period) - 1;
  String get periodName => periodLabel(period);
  String get scoreText => '${teams[0].score}:${teams[1].score}';

  void addLog(String text) {
    log.insert(0, LogEntry('$periodName ${fmtDown(clockMs)}', text));
    if (log.length > 500) log.removeLast();
  }

  Player? findPlayer(int team, String id) {
    for (final Player p in teams[team].players) {
      if (p.id == id) return p;
    }
    return null;
  }

  bool isFouledOut(Player p) => p.fouls >= foulOutLimit;

  // ---------- Цаг ----------

  /// Цаг урагшлуулна. Цаг дуусвал мессеж буцаана.
  String? tick(int dtMs) {
    String? message;
    clockMs -= dtMs;
    if (shotClockOn) {
      shotMs -= dtMs;
      if (shotMs <= 0) {
        shotMs = 0;
        running = false;
        message = 'Довтолгооны цаг дууслаа';
        addLog('⏱ $message');
      }
    }
    if (clockMs <= 0) {
      clockMs = 0;
      running = false;
      message = '$periodName дууслаа ($scoreText)';
      addLog('🔔 $message');
    }
    return message;
  }

  bool toggleClock() {
    if (clockMs <= 0) return false;
    running = !running;
    if (running && shotClockOn && shotMs <= 0) shotMs = 24000;
    return true;
  }

  bool resetShot(int seconds) {
    shotMs = seconds * 1000;
    return true;
  }

  bool adjustClock(int deltaMs) {
    clockMs += deltaMs;
    if (clockMs < 0) clockMs = 0;
    return true;
  }

  bool nextPeriod() {
    period++;
    running = false;
    clockMs = (period > 4 ? overtimeMinutes : periodMinutes) * 60000;
    shotMs = 24000;
    addLog('— $periodName эхэллээ —');
    return true;
  }

  bool previousPeriod() {
    if (period <= 1) return false;
    period--;
    running = false;
    return true;
  }

  // ---------- Оноо ----------

  bool addTeamPoints(int team, int value) {
    teams[team].extraPoints += value;
    addLog('${teams[team].name}: +$value оноо ($scoreText)');
    if (shotClockOn) shotMs = 24000;
    return true;
  }

  bool addPlayerPoints(int team, String id, int value) {
    final Player? p = findPlayer(team, id);
    if (p == null) return false;
    if (value < 0 && p.points <= 0) return false;
    p.points += value;
    if (value > 0) {
      addLog('${teams[team].name} #${p.no} ${p.name}: +$value оноо ($scoreText)');
      if (shotClockOn) shotMs = 24000;
    } else {
      addLog('${teams[team].name} #${p.no}: оноо засав $value ($scoreText)');
    }
    return true;
  }

  // ---------- Алдаа ----------

  bool addPlayerFoul(int team, String id, int value) {
    final Player? p = findPlayer(team, id);
    if (p == null) return false;
    if (value < 0 && p.fouls <= 0) return false;
    final BbTeam t = teams[team];
    p.fouls += value;
    int teamFouls = t.periodFouls[foulIndex] + value;
    if (teamFouls < 0) teamFouls = 0;
    t.periodFouls[foulIndex] = teamFouls;
    if (value > 0) {
      running = false;
      addLog('${t.name} #${p.no} ${p.name}: хувийн алдаа (${p.fouls}) · багийн $teamFouls');
      if (p.fouls >= foulOutLimit) {
        addLog('⛔ #${p.no} ${p.name} $foulOutLimit алдаагаар хасагдлаа');
      }
    } else {
      addLog('${t.name} #${p.no}: алдаа засав −1');
    }
    return true;
  }

  bool addTeamFoul(int team, int value) {
    final BbTeam t = teams[team];
    if (value < 0 && t.periodFouls[foulIndex] <= 0) return false;
    t.periodFouls[foulIndex] += value;
    if (value > 0) {
      running = false;
      addLog('${t.name}: багийн алдаа (${t.periodFouls[foulIndex]})');
    } else {
      addLog('${t.name}: багийн алдаа засав −1');
    }
    return true;
  }

  bool addTimeout(int team) {
    teams[team].timeouts++;
    running = false;
    addLog('${teams[team].name}: завсарлага (${teams[team].timeouts})');
    return true;
  }

  // ---------- Тоглогч ----------

  bool addPlayer(int team) {
    int maxNo = 3;
    for (final Player p in teams[team].players) {
      final int n = int.tryParse(p.no) ?? 0;
      if (n > maxNo) maxNo = n;
    }
    final int no = maxNo + 1;
    teams[team].players.add(Player(id: newId(), no: '$no', name: 'Тоглогч $no'));
    return true;
  }

  bool removePlayer(int team, String id) {
    final int before = teams[team].players.length;
    teams[team].players.removeWhere((Player p) => p.id == id);
    return teams[team].players.length != before;
  }
}
