import '../utils.dart';
import 'player.dart';

/// Гар бөмбөгийн баг
class VbTeam {
  VbTeam({
    required this.name,
    required this.players,
    this.points = 0,
    this.sets = 0,
    this.faults = 0,
    this.setFaults = 0,
    this.timeouts = 0,
  });

  String name;
  List<Player> players;
  int points; // энэ сетийн оноо
  int sets; // хожсон сет
  int faults; // нийт багийн алдаа
  int setFaults; // энэ сетийн багийн алдаа
  int timeouts; // энэ сетийн завсарлага (2 хүртэл)

  VbTeam copy() => VbTeam(
        name: name,
        players: players.map((Player p) => p.copy()).toList(),
        points: points,
        sets: sets,
        faults: faults,
        setFaults: setFaults,
        timeouts: timeouts,
      );
}

/// Гар бөмбөгийн тоглолт: оноо, сет, алдаа, картын бүх дүрэм
class VolleyballGame {
  VolleyballGame(this.teams);

  factory VolleyballGame.fresh() => VolleyballGame(<VbTeam>[
        VbTeam(name: 'А баг', players: Player.range(1, 12)),
        VbTeam(name: 'Б баг', players: Player.range(1, 12)),
      ]);

  factory VolleyballGame.restartFrom(VolleyballGame old) {
    final VolleyballGame g = VolleyballGame(<VbTeam>[
      for (final VbTeam t in old.teams)
        VbTeam(name: t.name, players: t.players.map((Player p) => p.resetCopy()).toList()),
    ]);
    g.setPoints = old.setPoints;
    g.lastSetPoints = old.lastSetPoints;
    g.setsToWin = old.setsToWin;
    g.faultGivesPoint = old.faultGivesPoint;
    return g;
  }

  List<VbTeam> teams;
  int setNumber = 1;
  List<List<int>> setHistory = <List<int>>[];
  int serving = 0; // аль баг сервис хийж байна
  int setMs = 0; // сетийн хугацаа
  int totalMs = 0; // тоглолтын нийт хугацаа
  bool running = false;
  int setPoints = 25;
  int lastSetPoints = 15;
  int setsToWin = 3;
  bool faultGivesPoint = true;
  int? setWinner; // сет дууссан бол хожсон баг
  int? matchWinner; // тоглолт дууссан бол хожсон баг
  List<LogEntry> log = <LogEntry>[];

  VolleyballGame copy() {
    final VolleyballGame g = VolleyballGame(teams.map((VbTeam t) => t.copy()).toList());
    g.setNumber = setNumber;
    g.setHistory = setHistory.map((List<int> s) => List<int>.from(s)).toList();
    g.serving = serving;
    g.setMs = setMs;
    g.totalMs = totalMs;
    g.running = running;
    g.setPoints = setPoints;
    g.lastSetPoints = lastSetPoints;
    g.setsToWin = setsToWin;
    g.faultGivesPoint = faultGivesPoint;
    g.setWinner = setWinner;
    g.matchWinner = matchWinner;
    g.log = List<LogEntry>.from(log);
    return g;
  }

  /// Энэ сетэд хэдэн оноогоор хожих вэ
  int get targetPoints => setNumber == setsToWin * 2 - 1 ? lastSetPoints : setPoints;

  /// Сет эсвэл тоглолт дууссан үед оноо нэмэхгүй
  bool get locked => setWinner != null || matchWinner != null;

  String get scoreText => '${teams[0].points}:${teams[1].points}';

  void addLog(String text) {
    log.insert(0, LogEntry('$setNumber-р сет ${fmtUp(setMs)}', text));
    if (log.length > 500) log.removeLast();
  }

  Player? findPlayer(int team, String id) {
    for (final Player p in teams[team].players) {
      if (p.id == id) return p;
    }
    return null;
  }

  void tick(int dtMs) {
    setMs += dtMs;
    totalMs += dtMs;
  }

  bool toggleClock() {
    if (locked) return false;
    running = !running;
    return true;
  }

  bool resetSetClock() {
    setMs = 0;
    return true;
  }

  // ---------- Оноо ----------

  void _givePoint(int team, Player? scorer, String? reason) {
    if (locked) return;
    final VbTeam t = teams[team];
    t.points++;
    if (scorer != null) scorer.points++;
    final String serveNote = serving != team ? ' · сервис шилжлээ' : '';
    serving = team;
    final String who = scorer != null ? ' (#${scorer.no} ${scorer.name})' : '';
    final String why = reason != null ? ' — $reason' : '';
    addLog('${t.name}: +1$who$why → $scoreText$serveNote');
    _checkSetEnd();
  }

  void _checkSetEnd() {
    for (int i = 0; i < 2; i++) {
      final VbTeam me = teams[i];
      final VbTeam other = teams[1 - i];
      if (me.points >= targetPoints && me.points - other.points >= 2) {
        setWinner = i;
        running = false;
        addLog('🏁 ${me.name} $setNumber-р сетийг авлаа $scoreText');
        return;
      }
    }
  }

  bool addPoint(int team, [String? playerId]) {
    if (locked) return false;
    final Player? p = playerId == null ? null : findPlayer(team, playerId);
    _givePoint(team, p, null);
    return true;
  }

  bool removePoint(int team) {
    if (matchWinner != null) return false;
    final VbTeam t = teams[team];
    if (t.points <= 0) return false;
    t.points--;
    setWinner = null;
    addLog('${t.name}: оноо засав −1 → $scoreText');
    return true;
  }

  bool switchServe() {
    serving = 1 - serving;
    addLog('Сервис: ${teams[serving].name}');
    return true;
  }

  // ---------- Алдаа, карт ----------

  bool addTeamFault(int team) {
    if (locked) return false;
    final VbTeam t = teams[team];
    t.faults++;
    t.setFaults++;
    addLog('${t.name}: багийн алдаа (сетэд ${t.setFaults})');
    if (faultGivesPoint) _givePoint(1 - team, null, 'өрсөлдөгчийн алдаа');
    return true;
  }

  bool addPlayerFault(int team, String id) {
    if (locked) return false;
    final Player? p = findPlayer(team, id);
    if (p == null) return false;
    final VbTeam t = teams[team];
    p.fouls++;
    t.faults++;
    t.setFaults++;
    addLog('${t.name} #${p.no} ${p.name}: алдаа (${p.fouls})');
    if (faultGivesPoint) _givePoint(1 - team, null, 'өрсөлдөгчийн алдаа');
    return true;
  }

  bool giveYellowCard(int team, String id) {
    final Player? p = findPlayer(team, id);
    if (p == null) return false;
    p.yellow++;
    addLog('🟨 ${teams[team].name} #${p.no} ${p.name}: шар карт');
    return true;
  }

  bool giveRedCard(int team, String id) {
    if (locked) return false;
    final Player? p = findPlayer(team, id);
    if (p == null) return false;
    final VbTeam t = teams[team];
    p.red++;
    t.faults++;
    t.setFaults++;
    addLog('🟥 ${t.name} #${p.no} ${p.name}: улаан карт');
    _givePoint(1 - team, null, 'улаан карт');
    return true;
  }

  bool addTimeout(int team) {
    final VbTeam t = teams[team];
    if (t.timeouts >= 2) return false;
    t.timeouts++;
    running = false;
    addLog('${t.name}: завсарлага (${t.timeouts}/2)');
    return true;
  }

  // ---------- Сет ----------

  bool nextSet() {
    final int? w = setWinner;
    if (w == null) return false;
    setHistory.add(<int>[teams[0].points, teams[1].points]);
    teams[w].sets++;
    if (teams[w].sets >= setsToWin) {
      matchWinner = w;
      setWinner = null;
      running = false;
      addLog('🏆 ${teams[w].name} тоглолтыг хожлоо ${teams[0].sets}:${teams[1].sets}');
      return true;
    }
    setNumber++;
    setWinner = null;
    setMs = 0;
    running = false;
    for (final VbTeam t in teams) {
      t.points = 0;
      t.setFaults = 0;
      t.timeouts = 0;
    }
    addLog('— $setNumber-р сет эхэллээ —');
    return true;
  }

  // ---------- Тоглогч ----------

  bool addPlayer(int team) {
    int maxNo = 0;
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
