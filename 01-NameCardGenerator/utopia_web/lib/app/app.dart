// Composes the Flutter application: it owns network dependencies, theme state, and the top-level workspace.
import 'package:flutter/material.dart';

import '../core/network/network_module.dart';
import '../features/name_cards/data/repositories/name_card_repository.dart';
import '../shared/widgets/floating_workspace.dart';
import 'app_theme.dart';

class UtopiaApp extends StatefulWidget {
  const UtopiaApp({super.key});

  @override
  State<UtopiaApp> createState() => _UtopiaAppState();
}

class _UtopiaAppState extends State<UtopiaApp> {
  late final NetworkModule _networkModule;
  late final NameCardRepository _nameCardRepository;

  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _networkModule = NetworkModule();
    _nameCardRepository = NameCardRepository(_networkModule.apiClient);
  }

  @override
  void dispose() {
    _networkModule.dispose();
    super.dispose();
  }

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
        repository: _nameCardRepository,
        apiBaseUrl: _networkModule.config.baseUrl,
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}
