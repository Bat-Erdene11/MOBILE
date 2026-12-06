import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/player.dart';
import '../theme.dart';

/// Дугуй булантай самбар. accent өгвөл дээд талдаа өнгөт зураастай.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.accent,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final Color? accent;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cPanel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cLine),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (accent != null) Container(height: 4, color: accent),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

/// Товч. onTap == null бол идэвхгүй (бүдэг).
class Btn extends StatelessWidget {
  const Btn(
    this.label,
    this.onTap, {
    super.key,
    this.color,
    this.height = 40,
    this.fontSize = 15,
    this.solid = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final double height;
  final double fontSize;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final Color? c = color;
    Color background = cPanel2;
    Color border = cLine;
    Color foreground = cText;
    if (c != null) {
      if (solid) {
        background = c;
        border = c;
        foreground = c == cBad ? Colors.white : const Color(0xFF111111);
      } else {
        background = Color.alphaBlend(c.withAlpha(46), cPanel2);
        border = Color.alphaBlend(c.withAlpha(115), cPanel2);
      }
    }
    final VoidCallback? tap = onTap;
    return Opacity(
      opacity: tap == null ? 0.35 : 1.0,
      child: Material(
        color: background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: border),
        ),
        child: InkWell(
          onTap: tap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  tap();
                },
          child: SizedBox(
            height: height,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: foreground),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Товчнуудыг нэг мөрөнд тэнцүү (эсвэл flex-ээр) байрлуулна
Widget buttonRow(List<Widget> buttons, {double gap = 6, List<int>? flex}) {
  final List<Widget> children = <Widget>[];
  for (int k = 0; k < buttons.length; k++) {
    if (k > 0) children.add(SizedBox(width: gap));
    children.add(Expanded(flex: flex == null ? 1 : flex[k], child: buttons[k]));
  }
  return Row(children: children);
}

/// Засах боломжтой нэр (дээр нь дарна)
class EditableName extends StatelessWidget {
  const EditableName({super.key, required this.text, required this.onTap, this.fontSize = 17});

  final String text;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        child: Row(
          children: <Widget>[
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.edit, size: 14, color: cMute),
          ],
        ),
      ),
    );
  }
}

/// Жижиг өнгөт шошго
Widget pill(String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(99)),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        color: color == cBad ? Colors.white : Colors.black,
      ),
    ),
  );
}

/// Тоглогчийн дугаартай дугуй
Widget numberBadge(String no, Color color) {
  return Container(
    width: 32,
    height: 32,
    padding: const EdgeInsets.all(3),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: color.withAlpha(40),
      shape: BoxShape.circle,
      border: Border.all(color: color.withAlpha(140)),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(no, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: color)),
    ),
  );
}

/// Хувийн алдааны цэгүүд ●●○○○
Widget foulDots(int count, int limit) {
  if (limit > 6) {
    return Text('$count/$limit', style: TextStyle(color: count >= limit ? cBad : cMute, fontSize: 12));
  }
  final List<Widget> dots = <Widget>[];
  for (int k = 0; k < limit; k++) {
    dots.add(Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(right: 3),
      decoration: BoxDecoration(shape: BoxShape.circle, color: k < count ? cBad : cLine),
    ));
  }
  return Row(mainAxisSize: MainAxisSize.min, children: dots);
}

/// Том тоо (оноо, цаг)
Widget bigNumber(String text, Color color, {double fontSize = 64}) {
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w800, color: color, height: 1.05),
    ),
  );
}

/// Ногоон мэдэгдлийн мөр (сет/тоглолт дууссан)
Widget infoBar(String text, Widget action) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Color.alphaBlend(cOk.withAlpha(40), cPanel),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: cOk),
    ),
    child: Row(
      children: <Widget>[
        Expanded(child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
        const SizedBox(width: 10),
        SizedBox(width: 150, child: action),
      ],
    ),
  );
}

/// Тэмдэглэлийн нэг мөр
Widget logRow(LogEntry e) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 6),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: cLine))),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(width: 100, child: Text(e.time, style: tsMute12)),
        Expanded(child: Text(e.text, style: const TextStyle(fontSize: 13))),
      ],
    ),
  );
}

/// Сүүлийн 6 тэмдэглэл
class RecentLog extends StatelessWidget {
  const RecentLog({super.key, required this.log, required this.onShowAll});

  final List<LogEntry> log;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (final LogEntry e in log.take(6)) {
      rows.add(logRow(e));
    }
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Text('Тэмдэглэл', style: tsBold16),
              const Spacer(),
              TextButton(onPressed: onShowAll, child: const Text('Бүгдийг харах')),
            ],
          ),
          if (rows.isEmpty)
            const Padding(
              padding: EdgeInsets.all(6),
              child: Text('Одоогоор бүртгэл алга.', style: tsMute13),
            ),
          ...rows,
        ],
      ),
    );
  }
}

/// Утас бол дээш доош, том дэлгэц бол хажуу тийш байрлуулна
class ScoreboardLayout extends StatelessWidget {
  const ScoreboardLayout({
    super.key,
    required this.clock,
    required this.team0,
    required this.team1,
    required this.roster0,
    required this.roster1,
    required this.log,
    this.banner,
  });

  final Widget clock;
  final Widget team0;
  final Widget team1;
  final Widget roster0;
  final Widget roster1;
  final Widget log;
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final bool wide = c.maxWidth >= 900;
        final List<Widget> children = <Widget>[];
        final Widget? b = banner;
        if (b != null) children.add(b);

        if (wide) {
          children.add(Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: team0),
              const SizedBox(width: 12),
              SizedBox(width: 330, child: clock),
              const SizedBox(width: 12),
              Expanded(child: team1),
            ],
          ));
          children.add(const SizedBox(height: 12));
          children.add(Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: roster0),
              const SizedBox(width: 12),
              Expanded(child: roster1),
            ],
          ));
        } else {
          children.add(clock);
          children.add(const SizedBox(height: 10));
          children.add(Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(child: team0),
              const SizedBox(width: 10),
              Expanded(child: team1),
            ],
          ));
          children.add(const SizedBox(height: 12));
          children.add(roster0);
          children.add(const SizedBox(height: 12));
          children.add(roster1);
        }
        children.add(const SizedBox(height: 12));
        children.add(log);
        children.add(const SizedBox(height: 12));

        return ListView(padding: const EdgeInsets.all(12), children: children);
      },
    );
  }
}
