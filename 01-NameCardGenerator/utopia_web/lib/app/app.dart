import 'package:flutter/material.dart';
import 'app_theme.dart';
import '../shared/widgets/floating_workspace.dart';

class UtopiaApp extends StatefulWidget {
  const UtopiaApp({super.key});

  @override
  State<UtopiaApp> createState() => _UtopiaAppState();
}

class _UtopiaAppState extends State<UtopiaApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UTOPIA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: FloatingWorkspace(
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}
