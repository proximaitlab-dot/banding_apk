import 'package:coachingsheba/core/constants/student_route_list.dart';
import 'package:coachingsheba/features/auth/presentation/bloc/login_bloc.dart';
import 'package:coachingsheba/features/home/presentation/bloc/home_bloc.dart';
import 'package:coachingsheba/features/home/presentation/pages/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'core/di/injection_container.dart' as di;
import 'features/auth/domain/repositories/auth_repository.dart';

import 'student_routes.dart';

class AppRouter {
  // GlobalKey for the NavigatorState
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) async {
      final isLoggedIn = await di.sl<AuthRepository>().isLoggedIn();
      final isLoggingIn = state.matchedLocation == '/login';

      if (!isLoggedIn && !isLoggingIn) {
        return '/login';
      }

      final currentUser = await di.sl<AuthRepository>().getCurrentUser();
      if (currentUser?.role == 'student') {
        return StudentRouteList.dashboard.route;
      }

      return null;
    },
    debugLogDiagnostics: true, // এটি অন করলে কনসোলে এররটি লাল রঙে দেখা যাবে
    routes: [
      GoRoute(
        name: 'home',
        path: '/',
        builder: (context, state) => BlocProvider(
          create: (_) => di.sl<HomeBloc>(),
          child: const HomePage(),
        ),
      ),
      GoRoute(
        name: 'login',
        path: '/login',
        builder: (context, state) => BlocProvider(
          create: (_) => di.sl<LoginBloc>(),
          child: const LoginPage(),
        ),
      ),
      ...StudentRoutes.routes,
    ],
  );
}
