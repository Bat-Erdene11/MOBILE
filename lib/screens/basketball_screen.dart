import 'package:flutter/material.dart';

import '../models/basketball.dart';
import '../models/player.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets/common.dart';
import '../widgets/dialogs.dart';
import 'log_screen.dart';

/// Сагсан бөмбөгийн дэлгэц
class BasketballScreen extends StatelessWidget {
  const BasketballScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final BasketballGame g = app.basketball;
    return ScoreboardLayout(
      clock: _ClockPanel(game: g),
      team0: _TeamPanel(game: g, team: 0),
      team1: _TeamPanel(game: g, team: 1),
      roster0: _RosterPanel(game: g, team: 0),
      roster1: _RosterPanel(game: g, team: 1),
      log: RecentLog(log: g.log, onShowAll: () => openLogScreen(context)),
    );
  }
}

// ───────── Цагийн самбар ─────────
class _ClockPanel extends StatelessWidget {
  const _ClockPanel({required this.game});
  final BasketballGame game;

  @override
  Widget build(BuildContext context) {
    final BasketballGame g = game;
    final bool finished = g.clockMs <= 0;
    final int shotSeconds = ((g.shotMs < 0 ? 0 : g.shotMs) + 999) ~/ 1000;
    final Color clockColor = finished ? cBad : (g.running ? cOk : cText);

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            g.periodName,
            textAlign: TextAlign.center,
            style: const TextStyle(color: cMute, fontWeight: FontWeight.w700, fontSize: 16),
          ),
          bigNumber(fmtDown(g.clockMs), clockColor, fontSize: 60),
          if (g.shotClockOn) ...<Widget>[
            const Text('Довтолгооны цаг', textAlign: TextAlign.center, style: tsMute12),
            Text(
              '$shotSeconds',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: cWarn),
            ),
          ],
          const SizedBox(height: 8),
          Btn(
            g.running ? '⏸  Зогсоох' : '▶  Эхлүүлэх',
            finished ? null : () => app.bb((x) => x.toggleClock(), undoable: false),
            color: g.running ? cBad : cOk,
            solid: true,
            height: 52,
            fontSize: 18,
          ),
          if (g.shotClockOn) ...<Widget>[
            const SizedBox(height: 6),
            buttonRow(<Widget>[
              Btn('24 с', () => app.bb((x) => x.resetShot(24), undoable: false)),
              Btn('14 с', () => app.bb((x) => x.resetShot(14), undoable: false)),
            ]),
          ],
          const SizedBox(height: 6),
          buttonRow(<Widget>[
            Btn('−1м', () => app.bb((x) => x.adjustClock(-60000), undoable: false), fontSize: 14),
            Btn('−1с', () => app.bb((x) => x.adjustClock(-1000), undoable: false), fontSize: 14),
            Btn('+1с', () => app.bb((x) => x.adjustClock(1000), undoable: false), fontSize: 14),
            Btn('+1м', () => app.bb((x) => x.adjustClock(60000), undoable: false), fontSize: 14),
          ]),
          const SizedBox(height: 6),
          buttonRow(<Widget>[
            Btn('◀ Өмнөх үе', g.period <= 1 ? null : () => app.bb((x) => x.previousPeriod()), fontSize: 14),
            Btn('Дараагийн үе ▶', () => app.bb((x) => x.nextPeriod()), fontSize: 14),
          ]),
        ],
      ),
    );
  }
}

// ───────── Багийн самбар (оноо, багийн алдаа) ─────────
class _TeamPanel extends StatelessWidget {
  const _TeamPanel({required this.game, required this.team});
  final BasketballGame game;
  final int team;

  @override
  Widget build(BuildContext context) {
    final int i = team;
    final BbTeam t = game.teams[i];
    final Color c = teamColor(i);
    final int fouls = t.periodFouls[game.foulIndex];

    Widget? foulTag;
    if (fouls >= game.bonusLimit) {
      foulTag = pill('ТОРГУУЛЬ', cBad);
    } else if (fouls == game.bonusLimit - 1) {
      foulTag = pill('1 үлдсэн', cWarn);
    }

    final List<String> perPeriod = <String>[];
    for (int q = 0; q < 4; q++) {
      perPeriod.add('${q + 1}-р: ${t.periodFouls[q]}');
    }

    return Panel(
      accent: c,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          EditableName(
            text: t.name,
            onTap: () => editTextDialog(context, 'Багийн нэр', t.name, (String v) {
              app.bb((x) {
                x.teams[i].name = v;
                return true;
              }, undoable: false);
            }),
          ),
          bigNumber('${t.score}', c),
          buttonRow(<Widget>[
            Btn('+1', () => app.bb((x) => x.addTeamPoints(i, 1)), color: c, height: 44, fontSize: 18),
            Btn('+2', () => app.bb((x) => x.addTeamPoints(i, 2)), color: c, height: 44, fontSize: 18),
            Btn('+3', () => app.bb((x) => x.addTeamPoints(i, 3)), color: c, height: 44, fontSize: 18),
          ], gap: 4),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              const Text('Багийн алдаа:', style: tsMute13),
              Text('$fouls', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              if (foulTag != null) foulTag,
            ],
          ),
          const SizedBox(height: 2),
          Text(perPeriod.join(' · '), style: tsMute12),
          const SizedBox(height: 8),
          buttonRow(<Widget>[
            Btn('+ Алдаа', () => app.bb((x) => x.addTeamFoul(i, 1)), color: cBad, height: 38, fontSize: 14),
            Btn('−', fouls > 0 ? () => app.bb((x) => x.addTeamFoul(i, -1)) : null, height: 38, fontSize: 16),
          ], gap: 4, flex: <int>[3, 1]),
          const SizedBox(height: 6),
          Btn('Завсарлага: ${t.timeouts}  +', () => app.bb((x) => x.addTimeout(i)), height: 36, fontSize: 13),
          const SizedBox(height: 6),
          Text('Тоглогчдын нийт алдаа: ${t.playerFoulsTotal}', style: tsMute12),
        ],
      ),
    );
  }
}

// ───────── Тоглогчдын жагсаалт ─────────
class _RosterPanel extends StatelessWidget {
  const _RosterPanel({required this.game, required this.team});
  final BasketballGame game;
  final int team;

  @override
  Widget build(BuildContext context) {
    final int i = team;
    final BbTeam t = game.teams[i];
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
          const Text('Нэр дээр дарж засах, хасах, алдаа буцаах', style: tsMute12),
          const SizedBox(height: 4),
          ...rows,
          const SizedBox(height: 8),
          Btn('+ Тоглогч нэмэх', () => app.bb((x) => x.addPlayer(i)), height: 40, fontSize: 14),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({required this.game, required this.team, required this.player});
  final BasketballGame game;
  final int team;
  final Player player;

  @override
  Widget build(BuildContext context) {
    final int i = team;
    final Player p = player;
    final String id = p.id;
    final bool out = game.isFouledOut(p);
    final Color c = teamColor(i);

    Widget smallButton(String label, VoidCallback? onTap, Color color, double width, double fontSize) {
      return Padding(
        padding: const EdgeInsets.only(left: 4),
        child: SizedBox(
          width: width,
          child: Btn(label, onTap, color: color, height: 38, fontSize: fontSize),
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
              child: Opacity(
                opacity: out ? 0.55 : 1.0,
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
                          Wrap(
                            spacing: 6,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Text('${p.points} оноо', style: tsMute12),
                              foulDots(p.fouls, game.foulOutLimit),
                              if (out) pill('ХАСАГДСАН', cBad),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          smallButton('+1', out ? null : () => app.bb((x) => x.addPlayerPoints(i, id, 1)), c, 40, 14),
          smallButton('+2', out ? null : () => app.bb((x) => x.addPlayerPoints(i, id, 2)), c, 40, 14),
          smallButton('+3', out ? null : () => app.bb((x) => x.addPlayerPoints(i, id, 3)), c, 40, 14),
          smallButton('Алдаа', out ? null : () => app.bb((x) => x.addPlayerFoul(i, id, 1)), cBad, 58, 13),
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
          final BasketballGame g = app.basketball;
          final Player? p = g.findPlayer(i, id);
          if (p == null) return const SizedBox(height: 80);
          final bool out = g.isFouledOut(p);
          final Color c = teamColor(i);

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
                    '${g.teams[i].name} · ${p.points} оноо · ${p.fouls} алдаа${out ? ' · ХАСАГДСАН' : ''}',
                    style: tsMute13,
                  ),
                  const SizedBox(height: 14),
                  const Text('Оноо', style: tsMute12),
                  const SizedBox(height: 4),
                  buttonRow(<Widget>[
                    Btn('+1', out ? null : () => app.bb((x) => x.addPlayerPoints(i, id, 1)), color: c, height: 44),
                    Btn('+2', out ? null : () => app.bb((x) => x.addPlayerPoints(i, id, 2)), color: c, height: 44),
                    Btn('+3', out ? null : () => app.bb((x) => x.addPlayerPoints(i, id, 3)), color: c, height: 44),
                    Btn('−1', p.points > 0 ? () => app.bb((x) => x.addPlayerPoints(i, id, -1)) : null, height: 44),
                  ]),
                  const SizedBox(height: 12),
                  const Text('Хувийн алдаа', style: tsMute12),
                  const SizedBox(height: 4),
                  buttonRow(<Widget>[
                    Btn('+ Алдаа', out ? null : () => app.bb((x) => x.addPlayerFoul(i, id, 1)), color: cBad, height: 44),
                    Btn('− Алдаа засах', p.fouls > 0 ? () => app.bb((x) => x.addPlayerFoul(i, id, -1)) : null, height: 44),
                  ]),
                  const SizedBox(height: 16),
                  buttonRow(<Widget>[
                    Btn('✎ Нэр, дугаар', () {
                      editPlayerDialog(ctx, p.no, p.name, (String no, String name) {
                        app.bb((x) {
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
                      app.bb((x) => x.removePlayer(i, id));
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
