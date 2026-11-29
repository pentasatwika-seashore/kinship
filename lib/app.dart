import 'package:flutter/material.dart';

import 'core/app_config.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_shell.dart';

class KinshipApp extends StatelessWidget {
  const KinshipApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const MainShell(),
    );
  }
}
