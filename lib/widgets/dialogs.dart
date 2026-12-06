import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';

/// Нэг мөр текст засах цонх (багийн нэр)
Future<void> editTextDialog(
  BuildContext context,
  String title,
  String initial,
  void Function(String value) onSave,
) async {
  final TextEditingController controller = TextEditingController(text: initial);
  final String? result = await showDialog<String>(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        backgroundColor: cPanel,
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          onSubmitted: (String v) => Navigator.of(ctx).pop(v),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Болих')),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Хадгалах'),
          ),
        ],
      );
    },
  );
  if (result != null && result.trim().isNotEmpty) onSave(result.trim());
}

/// Тоглогчийн дугаар, нэр засах цонх
Future<void> editPlayerDialog(
  BuildContext context,
  String no,
  String name,
  void Function(String no, String name) onSave,
) async {
  final TextEditingController noCtl = TextEditingController(text: no);
  final TextEditingController nameCtl = TextEditingController(text: name);
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        backgroundColor: cPanel,
        title: const Text('Тоглогч засах'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: noCtl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Дугаар'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameCtl,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Нэр'),
              onSubmitted: (String _) => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Болих')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Хадгалах')),
        ],
      );
    },
  );
  if (ok == true) {
    final String newName = nameCtl.text.trim();
    onSave(noCtl.text.trim(), newName.isEmpty ? name : newName);
  }
}

/// Шинэ тоглолт эхлүүлэх үү гэж асууна
Future<void> confirmNewGame(BuildContext context) async {
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext ctx) {
      return AlertDialog(
        backgroundColor: cPanel,
        title: const Text('Шинэ тоглолт эхлүүлэх үү?'),
        content: const Text('Оноо, алдаа, цаг, тэмдэглэл тэглэгдэнэ. Баг, тоглогчдын нэр хэвээр үлдэнэ.'),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Болих')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Эхлүүлэх')),
        ],
      );
    },
  );
  if (ok == true) app.newGame();
}

/// Тоо нэмж хасах мөр (тохиргоонд)
class NumberSetting extends StatelessWidget {
  const NumberSetting({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
        IconButton(
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: value > min ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}

/// Тохиргооны доод цонх
void showSettingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: cPanel,
    isScrollControlled: true,
    builder: (BuildContext ctx) {
      return AnimatedBuilder(
        animation: app,
        builder: (BuildContext ctx2, Widget? _) {
          final List<Widget> items = app.tab == 0 ? _basketballSettings() : _volleyballSettings();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    app.tab == 0 ? 'Тохиргоо — Сагсан бөмбөг' : 'Тохиргоо — Гар бөмбөг',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  ...items,
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

List<Widget> _basketballSettings() {
  final b = app.basketball;
  return <Widget>[
    NumberSetting(
      label: 'Үеийн урт (минут)',
      value: b.periodMinutes,
      min: 1,
      max: 60,
      onChanged: (int v) => app.bb((g) {
        final bool clockWasFull = g.clockMs == g.periodMinutes * 60000;
        g.periodMinutes = v;
        if (clockWasFull && g.period <= 4 && !g.running) g.clockMs = v * 60000;
        return true;
      }, undoable: false),
    ),
    NumberSetting(
      label: 'Нэмэлт цаг (минут)',
      value: b.overtimeMinutes,
      min: 1,
      max: 30,
      onChanged: (int v) => app.bb((g) {
        g.overtimeMinutes = v;
        return true;
      }, undoable: false),
    ),
    NumberSetting(
      label: 'Хасагдах хувийн алдаа',
      value: b.foulOutLimit,
      min: 1,
      max: 10,
      onChanged: (int v) => app.bb((g) {
        g.foulOutLimit = v;
        return true;
      }, undoable: false),
    ),
    NumberSetting(
      label: 'Торгууль эхлэх багийн алдаа',
      value: b.bonusLimit,
      min: 1,
      max: 15,
      onChanged: (int v) => app.bb((g) {
        g.bonusLimit = v;
        return true;
      }, undoable: false),
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Довтолгооны цаг (24 с)'),
      value: b.shotClockOn,
      onChanged: (bool v) => app.bb((g) {
        g.shotClockOn = v;
        return true;
      }, undoable: false),
    ),
  ];
}

List<Widget> _volleyballSettings() {
  final v0 = app.volleyball;
  return <Widget>[
    NumberSetting(
      label: 'Сетийн оноо',
      value: v0.setPoints,
      min: 5,
      max: 50,
      onChanged: (int v) => app.vb((g) {
        g.setPoints = v;
        return true;
      }, undoable: false),
    ),
    NumberSetting(
      label: 'Шийдвэрлэх сетийн оноо',
      value: v0.lastSetPoints,
      min: 5,
      max: 50,
      onChanged: (int v) => app.vb((g) {
        g.lastSetPoints = v;
        return true;
      }, undoable: false),
    ),
    NumberSetting(
      label: 'Хожихын тулд авах сет',
      value: v0.setsToWin,
      min: 1,
      max: 3,
      onChanged: (int v) => app.vb((g) {
        g.setsToWin = v;
        return true;
      }, undoable: false),
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Алдаа гарвал өрсөлдөгчид оноо өгөх'),
      value: v0.faultGivesPoint,
      onChanged: (bool v) => app.vb((g) {
        g.faultGivesPoint = v;
        return true;
      }, undoable: false),
    ),
  ];
}
