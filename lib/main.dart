import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/shared/theme/app_theme.dart';
import 'package:project/shared/theme/theme_controller.dart';
import 'package:project/shared/routing/root_router.dart';

void main() {
  runApp(
      ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeController.isDark,
      builder: (context, isDark, _) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
          theme: isDark ? AppTheme.dark : AppTheme.light,
          routerConfig: RootRouter.router,
        );
      },
    );
  }
}
