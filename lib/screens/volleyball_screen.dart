import 'package:flutter/material.dart';

import '../models/player.dart';
import '../models/volleyball.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import 'log_screen.dart';

/// Гар бөмбөгийн дэлгэц
class VolleyballScreen extends StatelessWidget {
  const VolleyballScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final VolleyballGame g = app.volleyball;
    return ScoreboardLayout(
      banner: _banner(g),
      clock: _ClockPanel(game: g),
      team0: _TeamPanel(game: g, team: 0),
      team1: _TeamPanel(game: g, team: 1),
      roster0: _RosterPanel(game: g, team: 0),
      roster1: _RosterPanel(game: g, team: 1),
      log: RecentLog(log: g.log, onShowAll: () => openLogScreen(context)),
    );
  }

  /// Сет эсвэл тоглолт дууссан үед харагдах мөр
  Widget? _banner(VolleyballGame g) {
    final int? match = g.matchWinner;
    if (match != null) {
      return infoBar(
        '🏆 ${g.teams[match].name} тоглолтыг ${g.teams[match].sets}:${g.teams[1 - match].sets} хожлоо!',
        Btn('Шинэ тоглолт', () => app.newGame(), color: cOk, solid: true, height: 44),
      );
    }
    final int? setW = g.setWinner;
    if (setW != null) {
      final bool lastOne = g.teams[setW].sets + 1 >= g.setsToWin;
      return infoBar(
        '🏁 ${g.teams[setW].name} ${g.setNumber}-р сетийг ${g.scoreText} авлаа',
        Btn(
          lastOne ? 'Тоглолт дуусгах' : 'Дараагийн сет ▶',
          () => app.vb((x) => x.nextSet()),
          color: cOk,
          solid: true,
          height: 44,
        ),
      );
    }
    return null;
  }
}

// ───────── Цагийн самбар ─────────
class _ClockPanel extends StatelessWidget {
  const _ClockPanel({required this.game});
  final VolleyballGame game;

  @override
  Widget build(BuildContext context) {
    final VolleyballGame g = game;
    final List<Widget> history = <Widget>[];
    for (int k = 0; k < g.setHistory.length; k++) {
      history.add(Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: cPanel2,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: cLine),
        ),
        child: Text(
          '${k + 1}-р: ${g.setHistory[k][0]}–${g.setHistory[k][1]}',
          style: const TextStyle(fontSize: 13),
        ),
      ));
    }

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            '${g.setNumber}-р сет · ${g.targetPoints} оноо хүртэл',
            textAlign: TextAlign.center,
            style: const TextStyle(color: cMute, fontWeight: FontWeight.w700, fontSize: 16),
          ),
          bigNumber(fmtUp(g.setMs), g.running ? cOk : cText, fontSize: 56),
          Text('Тоглолтын нийт хугацаа: ${fmtUp(g.totalMs)}', textAlign: TextAlign.center, style: tsMute13),
          const SizedBox(height: 8),
          Btn(
            g.running ? '⏸  Зогсоох' : '▶  Цаг эхлүүлэх',
            g.locked ? null : () => app.vb((x) => x.toggleClock(), undoable: false),
            color: g.running ? cBad : cOk,
            solid: true,
            height: 52,
            fontSize: 18,
          ),
          const SizedBox(height: 6),
          buttonRow(<Widget>[
            Btn('Сервис солих', () => app.vb((x) => x.switchServe()), fontSize: 14),
            Btn('Сетийн цаг 0', () => app.vb((x) => x.resetSetClock(), undoable: false), fontSize: 14),
          ]),
          if (history.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: history),
          ],
        ],
      ),
    );
  }
}

// ───────── Багийн самбар ─────────
class _TeamPanel extends StatelessWidget {
  const _TeamPanel({required this.game, required this.team});
  final VolleyballGame game;
  final int team;

  @override
  Widget build(BuildContext context) {
    final int i = team;
    final VolleyballGame g = game;
    final VbTeam t = g.teams[i];
    final Color c = teamColor(i);
    final bool serving = g.serving == i;

    return Panel(
      accent: c,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          EditableName(
            text: t.name,
            onTap: () => editTextDialog(context, 'Багийн нэр', t.name, (String v) {
              app.vb((x) {
                x.teams[i].name = v;
                return true;
              }, undoable: false);
            }),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Flexible(child: bigNumber('${t.points}', c)),
              if (serving)
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: cWarn,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[BoxShadow(color: cWarn.withAlpha(160), blurRadius: 10)],
                  ),
                ),
            ],
          ),
          if (serving) const Text('● Сервис', textAlign: TextAlign.center, style: TextStyle(color: cWarn, fontSize: 12)),
          const SizedBox(height: 4),
          Btn('+1 оноо', g.locked ? null : () => app.vb((x) => x.addPoint(i)), color: c, height: 56, fontSize: 22),
          const SizedBox(height: 6),
          buttonRow(<Widget>[
            Btn('−1', t.points > 0 && g.matchWinner == null ? () => app.vb((x) => x.removePoint(i)) : null,
                height: 38, fontSize: 14),
            Btn('+ Алдаа', g.locked ? null : () => app.vb((x) => x.addTeamFault(i)), color: cBad, height: 38, fontSize: 14),
          ], gap: 4, flex: <int>[1, 2]),
          const SizedBox(height: 6),
          Btn('Завсарлага ${t.timeouts}/2', t.timeouts >= 2 ? null : () => app.vb((x) => x.addTimeout(i)),
              height: 36, fontSize: 13),
          const SizedBox(height: 8),
          Text('Хожсон сет: ${t.sets}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text('Алдаа: сетэд ${t.setFaults} · нийт ${t.faults}', style: tsMute12),
        ],
      ),
    );
  }
}

// ───────── Тоглогчдын жагсаалт ─────────
class _RosterPanel extends StatelessWidget {
  const _RosterPanel({required this.game, required this.team});
  final VolleyballGame game;
  final int team;

  @override
  Widget build(BuildContext context) {
    final int i = team;
    final VbTeam t = game.teams[i];
    final List<Widget> rows = <Widget>[];
    for (final Player p in t.players) {
      rows.add(_PlayerRow(game: game, team: i, player: p));
    }
    return Panel(
      accent: teamColor(i),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('${t.name} — тоглогчид', style: tsBold16),
          const Text('Нэр дээр дарж засах, хасах', style: tsMute12),
          const SizedBox(height: 4),
          ...rows,
          const SizedBox(height: 8),
          Btn('+ Тоглогч нэмэх', () => app.vb((x) => x.addPlayer(i)), height: 40, fontSize: 14),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({required this.game, required this.team, required this.player});
  final VolleyballGame game;
  final int team;
  final Player player;

  @override
  Widget build(BuildContext context) {
    final int i = team;
    final Player p = player;
    final String id = p.id;
    final bool locked = game.locked;
    final Color c = teamColor(i);

    String stats = '${p.points} оноо · ${p.fouls} алдаа';
    if (p.yellow > 0) stats += ' · шар ${p.yellow}';
    if (p.red > 0) stats += ' · улаан ${p.red}';

    Widget smallButton(String label, VoidCallback? onTap, Color color, double width, bool solid) {
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: SizedBox(
          width: width,
          child: Btn(label, onTap, color: color, solid: solid, height: 38, fontSize: 13),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: cLine))),
      child: Row(
        children: <Widget>[
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _showPlayerSheet(context, i, id),
              child: Row(
                children: <Widget>[
                  numberBadge(p.no, c),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          p.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 3),
                        Text(stats, maxLines: 1, overflow: TextOverflow.ellipsis, style: tsMute12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          smallButton('+1', locked ? null : () => app.vb((x) => x.addPoint(i, id)), c, 40, false),
          smallButton('Алдаа', locked ? null : () => app.vb((x) => x.addPlayerFault(i, id)), cBad, 58, false),
          smallButton('Ш', () => app.vb((x) => x.giveYellowCard(i, id)), cYellowCard, 34, true),
          smallButton('У', locked ? null : () => app.vb((x) => x.giveRedCard(i, id)), cBad, 34, true),
        ],
      ),
    );
  }
}

// ───────── Тоглогчийн дэлгэрэнгүй цонх ─────────
void _showPlayerSheet(BuildContext context, int i, String id) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: cPanel,
    isScrollControlled: true,
    builder: (BuildContext sheetContext) {
      return AnimatedBuilder(
        animation: app,
        builder: (BuildContext ctx, Widget? _) {
          final VolleyballGame g = app.volleyball;
          final Player? p = g.findPlayer(i, id);
          if (p == null) return const SizedBox(height: 80);
          final bool locked = g.locked;

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('#${p.no} ${p.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(
                    '${g.teams[i].name} · ${p.points} оноо · ${p.fouls} алдаа · шар ${p.yellow} · улаан ${p.red}',
                    style: tsMute13,
                  ),
                  const SizedBox(height: 14),
                  buttonRow(<Widget>[
                    Btn('+1 оноо', locked ? null : () => app.vb((x) => x.addPoint(i, id)), color: teamColor(i), height: 44),
                    Btn('+ Алдаа', locked ? null : () => app.vb((x) => x.addPlayerFault(i, id)), color: cBad, height: 44),
                  ]),
                  const SizedBox(height: 8),
                  buttonRow(<Widget>[
                    Btn('Шар карт', () => app.vb((x) => x.giveYellowCard(i, id)), color: cYellowCard, height: 44),
                    Btn('Улаан карт', locked ? null : () => app.vb((x) => x.giveRedCard(i, id)), color: cBad, height: 44),
                  ]),
                  const SizedBox(height: 4),
                  const Text('Буруу дарсан бол дээд талын ↶ товчоор буцаана.', style: tsMute12),
                  const SizedBox(height: 16),
                  buttonRow(<Widget>[
                    Btn('✎ Нэр, дугаар', () {
                      editPlayerDialog(ctx, p.no, p.name, (String no, String name) {
                        app.vb((x) {
                          final Player? q = x.findPlayer(i, id);
                          if (q == null) return false;
                          q.no = no;
                          q.name = name;
                          return true;
                        }, undoable: false);
                      });
                    }, height: 44),
                    Btn('🗑 Хасах', () {
                      Navigator.of(sheetContext).pop();
                      app.vb((x) => x.removePlayer(i, id));
                    }, color: cBad, height: 44),
                  ]),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
