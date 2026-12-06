import 'package:flutter/material.dart';

import 'screens/basketball_screen.dart';
import 'screens/log_screen.dart';
import 'screens/volleyball_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/dialogs.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  app.start();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Онооны самбар',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: buildTheme(),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: app,
      builder: (BuildContext context, Widget? _) {
        final bool isBasketball = app.tab == 0;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              isBasketball ? '🏀 Сагсан бөмбөг' : '🏐 Гар бөмбөг',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: <Widget>[
              IconButton(
                tooltip: 'Буцаах',
                icon: const Icon(Icons.undo),
                onPressed: app.canUndo ? app.undo : null,
              ),
              PopupMenuButton<String>(
                onSelected: (String value) {
                  if (value == 'settings') showSettingsSheet(context);
                  if (value == 'log') openLogScreen(context);
                  if (value == 'new') confirmNewGame(context);
                },
                itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String>>[
                  const PopupMenuItem<String>(
                    value: 'settings',
                    child: Text('Тохиргоо'),
                  ),
                  const PopupMenuItem<String>(
                    value: 'log',
                    child: Text('Тэмдэглэл'),
                  ),
                  const PopupMenuItem<String>(
                    value: 'new',
                    child: Text('Шинэ тоглолт'),
                  ),
                ],
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: isBasketball
                ? const BasketballScreen()
                : const VolleyballScreen(),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: app.tab,
            onDestinationSelected: app.setTab,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.sports_basketball),
                label: 'Сагсан бөмбөг',
              ),
              NavigationDestination(
                icon: Icon(Icons.sports_volleyball),
                label: 'Гар бөмбөг',
              ),
            ],
          ),
        );
      },
    );
  }
}
