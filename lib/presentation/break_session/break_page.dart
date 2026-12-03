import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snabit_task/core/utils/formatters.dart';
import 'package:snabit_task/domain/entities/break_session.dart';
import 'package:snabit_task/presentation/app/app_bloc.dart';
import 'package:snabit_task/presentation/break_session/break_bloc.dart';
import 'package:snabit_task/presentation/break_session/widgets/break_ended_widget.dart';
import 'package:snabit_task/presentation/theme/app_theme.dart';

const Color _dark = Color(0xFF151B35);
const Color _blue = Color(0xFF4058E9);

class BreakPage extends StatefulWidget {
  const BreakPage({super.key, required this.userId, this.userName = 'there'});

  final String userId;
  final String userName;

  @override
  State<BreakPage> createState() => _BreakPageState();
}

class _BreakPageState extends State<BreakPage> with WidgetsBindingObserver {
  Timer? _timer;
  final TextEditingController _reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _reasonController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  void _tick() {
    if (!mounted) return;
    context.read<BreakBloc>().add(BreakTicked(DateTime.now()));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BreakBloc, BreakState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: _dark,
          body: Column(
            children: <Widget>[
              _BreakToolbar(onReset: _confirmReset, onSignOut: _confirmSignOut),
              if (state.errorMessage != null)
                _ErrorBanner(message: state.errorMessage!),
              Expanded(child: _buildContent(context, state)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, BreakState state) {
    if (state.status == BreakViewStatus.loading ||
        state.status == BreakViewStatus.initial) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == BreakViewStatus.failure) {
      return _ErrorState(
        message: state.errorMessage ?? 'Unable to load break information.',
        onRetry: () =>
            context.read<BreakBloc>().add(const BreakReloadRequested()),
      );
    }

    final session = state.session;
    if (session == null) {
      return BreakEndedWidget(
        session: null,
        isStarting: state.status == BreakViewStatus.loading,
        onStart: () =>
            context.read<BreakBloc>().add(const BreakStartRequested()),
      );
    }

    final now = state.now ?? DateTime.now();
    final status = session.statusAt(now);
    if (status == BreakStatus.endedEarly || status == BreakStatus.completed) {
      return BreakEndedWidget(
        session: session,
        isStarting: state.status == BreakViewStatus.loading,
        onStart: () =>
            context.read<BreakBloc>().add(const BreakStartRequested()),
      );
    }

    return _ActiveBreakView(
      session: session,
      now: now,
      userName: widget.userName,
      isRunning: status != BreakStatus.paused,
      isEnding: state.status == BreakViewStatus.ending,
      onEndEarly: () => _showEndEarlyDialog(context),
      onStart: () => context.read<BreakBloc>().add(const BreakStartRequested()),
    );
  }

  void _confirmReset() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset break timer?'),
        content: const Text(
          'The timer will return to 20:00 and stay stopped until you press Start.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<BreakBloc>().add(const BreakResetRequested());
            },
            child: const Text('Reset timer'),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your questionnaire answers and break timer will stay saved on this device.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<AppBloc>().add(const AppLoggedOut());
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }

  void _showEndEarlyDialog(BuildContext context) {
    _reasonController.clear();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('End break early?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Text(
              'This will be saved on your device. Tell us why you are ending now.',
              style: TextStyle(fontSize: 14, color: AppTheme.muted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              autofocus: true,
              maxLines: 3,
              minLines: 2,
              decoration: const InputDecoration(
                hintText: 'e.g. Need to join a meeting',
              ),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final reason = _reasonController.text.trim();
              Navigator.of(dialogContext).pop();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a reason.')),
                );
                return;
              }
              context.read<BreakBloc>().add(BreakEndRequested(reason));
            },
            child: const Text('End break'),
          ),
        ],
      ),
    );
  }
}

class _BreakToolbar extends StatelessWidget {
  const _BreakToolbar({required this.onReset, required this.onSignOut});

  final VoidCallback onReset;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      child: Row(
        children: <Widget>[
          TextButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.restart_alt, size: 18),
            label: const Text('Reset timer'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              textStyle: const TextStyle(fontSize: 12),
            ),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('Need help?'),
                content: const Text(
                  'Your timer is saved on this device. Resetting it leaves it stopped until you press Start.',
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Got it'),
                  ),
                ],
              ),
            ),
            icon: const Icon(Icons.call_outlined, size: 15),
            label: const Text('Help'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              minimumSize: const Size(82, 34),
              textStyle: const TextStyle(fontSize: 12),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'More options',
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'sign_out') onSignOut();
            },
            itemBuilder: (context) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(value: 'sign_out', child: Text('Sign out')),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ActiveBreakView extends StatelessWidget {
  const _ActiveBreakView({
    required this.session,
    required this.now,
    required this.userName,
    required this.isRunning,
    required this.isEnding,
    required this.onEndEarly,
    required this.onStart,
  });

  final BreakSessionEntity session;
  final DateTime now;
  final String userName;
  final bool isRunning;
  final bool isEnding;
  final VoidCallback onEndEarly;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final remaining = session.remainingAt(now);
    final progress = session.progressAt(now);
    final upcoming = session.statusAt(now) == BreakStatus.upcoming;
    final paused = !isRunning;
    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final remainingSpace = constraints.maxHeight - 410;
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    color: _dark,
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Hi, $userName!',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          paused
                              ? 'Your break is ready'
                              : upcoming
                              ? 'Your break starts soon'
                              : 'You are on break!',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: <Color>[_blue, Color(0xFF4726CC)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          paused
                              ? 'Press Start when you are ready.'
                              : upcoming
                              ? 'Your break is coming up'
                              : 'We value your hard work!\nTake this time to relax',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _TimerRing(
                          remaining: remaining,
                          progress: 1 - progress,
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Break',
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          paused
                              ? '20-minute break'
                              : 'Break ends at ${formatTime(session.plannedEndTime)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 38,
                          child: FilledButton(
                            onPressed: isEnding
                                ? null
                                : paused
                                ? onStart
                                : onEndEarly,
                            style: FilledButton.styleFrom(
                              backgroundColor: paused
                                  ? _blue
                                  : const Color(0xFFC94D43),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFFB87874),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                              textStyle: const TextStyle(fontSize: 10),
                            ),
                            child: isEnding
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(paused ? 'Start break' : 'End my break'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (remainingSpace > 0)
                    SizedBox(
                      height: remainingSpace,
                      child: const ColoredBox(color: Colors.white),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TimerRing extends StatelessWidget {
  const _TimerRing({required this.remaining, required this.progress});

  final Duration remaining;
  final double progress;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 126,
    height: 126,
    child: Stack(
      alignment: Alignment.center,
      children: <Widget>[
        SizedBox.expand(
          child: CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: 6,
            backgroundColor: const Color(0xFF8FA7ED),
            color: Colors.white,
          ),
        ),
        Text(
          formatDuration(remaining),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    ),
  );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      color: AppTheme.danger,
      child: Row(
        children: <Widget>[
          const Icon(Icons.error_outline, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.wifi_off_rounded, size: 52, color: Colors.white70),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
