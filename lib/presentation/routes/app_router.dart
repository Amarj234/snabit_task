import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:snabit_task/di/injection.dart';
import 'package:snabit_task/presentation/app/app_bloc.dart';
import 'package:snabit_task/presentation/break_session/break_bloc.dart';
import 'package:snabit_task/presentation/break_session/break_page.dart';
import 'package:snabit_task/presentation/login/login_bloc.dart';
import 'package:snabit_task/presentation/login/login_page.dart';
import 'package:snabit_task/presentation/questionnaire/questionnaire_bloc.dart';
import 'package:snabit_task/presentation/questionnaire/questionnaire_page.dart';
import 'package:snabit_task/presentation/splash/splash_page.dart';

abstract final class Routes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String questionnaire = '/questionnaire';
  static const String breakSession = '/break';
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: Routes.splash,
  debugLogDiagnostics: false,
  routes: <RouteBase>[
    GoRoute(
      path: Routes.splash,
      builder: (BuildContext context, GoRouterState state) =>
          const SplashPage(),
    ),
    GoRoute(
      path: Routes.login,
      builder: (BuildContext context, GoRouterState state) =>
          BlocProvider<LoginBloc>(
            create: (_) => di<LoginBloc>(),
            child: const LoginPage(),
          ),
    ),
    GoRoute(
      path: Routes.questionnaire,
      builder: (BuildContext context, GoRouterState state) {
        final user = context.read<AppBloc>().state.user;
        if (user == null) {
          return BlocProvider<LoginBloc>(
            create: (_) => di<LoginBloc>(),
            child: const LoginPage(),
          );
        }
        return BlocProvider<QuestionnaireBloc>(
          create: (_) =>
              di<QuestionnaireBloc>()..add(QuestionnaireStarted(user.id)),
          child: QuestionnairePage(userId: user.id),
        );
      },
    ),
    GoRoute(
      path: Routes.breakSession,
      builder: (BuildContext context, GoRouterState state) {
        final user = context.read<AppBloc>().state.user;
        if (user == null) {
          return BlocProvider<LoginBloc>(
            create: (_) => di<LoginBloc>(),
            child: const LoginPage(),
          );
        }
        return BlocProvider<BreakBloc>(
          create: (_) => di<BreakBloc>()..add(BreakStarted(user.id)),
          child: BreakPage(userId: user.id, userName: user.name),
        );
      },
    ),
  ],
  errorBuilder: (BuildContext context, GoRouterState state) =>
      Scaffold(body: Center(child: Text('Page not found: ${state.uri}'))),
);
