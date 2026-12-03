import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snabit_task/di/injection.dart';
import 'package:snabit_task/presentation/app/app_bloc.dart';
import 'package:snabit_task/presentation/routes/app_router.dart';
import 'package:snabit_task/presentation/theme/app_theme.dart';

class SnabitApp extends StatelessWidget {
  const SnabitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppBloc>(
      create: (_) => di<AppBloc>()..add(const AppStarted()),
      child: BlocListener<AppBloc, AppState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          final location = switch (state.status) {
            AppFlowStatus.unauthenticated => Routes.login,
            AppFlowStatus.questionnaire => Routes.questionnaire,
            AppFlowStatus.breakSession => Routes.breakSession,
            AppFlowStatus.unknown => Routes.splash,
          };
          appRouter.go(location);
        },
        child: MaterialApp.router(
          title: 'Snabit',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          routerConfig: appRouter,
        ),
      ),
    );
  }
}
