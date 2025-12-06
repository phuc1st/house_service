import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/staff/staff_router.dart';
import 'app_router.dart';

class RootRouter {
  const RootRouter._();

  static GoRouter get router => _router;

  static final GoRouter _router = GoRouter(
    initialLocation: AppRouter.welcome,
    routes: [
      ...AppRouter.routes,
      ...StaffRouter.routes,
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Error: ${state.error}'),
      ),
    ),
  );
}

