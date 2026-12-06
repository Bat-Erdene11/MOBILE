import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/player.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

void openLogScreen(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (BuildContext _) => const LogScreen()),
  );
}

/// Бүх тэмдэглэл (цагтай)
class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: app,
      builder: (BuildContext context, Widget? _) {
        final List<LogEntry> log = app.tab == 0 ? app.basketball.log : app.volleyball.log;
        return Scaffold(
          appBar: AppBar(
            title: Text(app.tab == 0 ? 'Тэмдэглэл — Сагс' : 'Тэмдэглэл — Гар бөмбөг'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Хуулах',
                icon: const Icon(Icons.copy),
                onPressed: () {
                  final String text = log.reversed.map((LogEntry e) => '${e.time}  ${e.text}').join('\n');
                  Clipboard.setData(ClipboardData(text: text));
                  messengerKey.currentState?.showSnackBar(
                    const SnackBar(content: Text('Тэмдэглэл хуулагдлаа')),
                  );
                },
              ),
            ],
          ),
          body: log.isEmpty
              ? const Center(child: Text('Одоогоор бүртгэл алга.', style: tsMute13))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: log.length,
                  itemBuilder: (BuildContext _, int k) => logRow(log[k]),
                ),
        );
      },
    );
  }
}
