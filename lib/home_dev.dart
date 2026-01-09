import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'main.dart';

void main() {
  runApp(const HomeDevApp());
}

class HomeDevApp extends StatelessWidget {
  const HomeDevApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(),
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'StreamMix - Home Dev',
            theme: appState.themeData,
            home: const Scaffold(body: SafeArea(child: HomeScreen())),
          );
        },
      ),
    );
  }
}
