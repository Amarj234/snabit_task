import 'package:flutter/material.dart';
import 'package:snabit_task/domain/entities/break_session.dart';

const _navy = Color(0xFF172342);
const _blue = Color(0xFF4058E9);

class BreakEndedWidget extends StatelessWidget {
  const BreakEndedWidget({
    super.key,
    required this.session,
    required this.onStart,
    this.isStarting = false,
  });

  final BreakSessionEntity? session;
  final VoidCallback onStart;
  final bool isStarting;

  @override
  Widget build(BuildContext context) {
    final hasBreak = session != null;
    return Column(
      children: <Widget>[
        Expanded(
          flex: 6,
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[_navy, Color(0xFF263C72)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: SizedBox(
                  width: double.infinity,
                  height: 205,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: <Color>[_blue, Color(0xFF4B25C8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Positioned(
                          top: 24,
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: .2),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: .24),
                                width: 8,
                              ),
                            ),
                            child: Container(
                              margin: const EdgeInsets.all(9),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: _blue,
                                size: 31,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 22,
                          top: 26,
                          child: Icon(
                            Icons.auto_awesome,
                            color: Colors.white.withValues(alpha: .6),
                            size: 15,
                          ),
                        ),
                        Positioned(
                          right: 24,
                          top: 64,
                          child: Icon(
                            Icons.auto_awesome,
                            color: Colors.white.withValues(alpha: .55),
                            size: 12,
                          ),
                        ),
                        Positioned(
                          bottom: 24,
                          left: 18,
                          right: 18,
                          child: Text(
                            hasBreak ? 'Break complete' : 'All caught up',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(24, 26, 24, 20),
            child: Column(
              children: <Widget>[
                Text(
                  hasBreak
                      ? 'Hope you are feeling refreshed and ready to start working again'
                      : 'There is no break scheduled for you right now',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF20202A),
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 44,
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isStarting ? null : onStart,
                    style: FilledButton.styleFrom(
                      backgroundColor: _blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      textStyle: const TextStyle(fontSize: 12),
                    ),
                    child: isStarting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Start break'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
