import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:snabit_task/domain/entities/questionnaire.dart';
import 'package:snabit_task/presentation/app/app_bloc.dart';
import 'package:snabit_task/presentation/questionnaire/questionnaire_bloc.dart';

const _purple = Color(0xFF351385);
const _ink = Color(0xFF171620);
const _muted = Color(0xFF777681);
const _line = Color(0xFFE2E1E6);

class QuestionnairePage extends StatelessWidget {
  const QuestionnairePage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuestionnaireBloc, QuestionnaireState>(
      listener: (context, state) {
        if (state.status == QuestionnaireStatus.success) {
          context.read<AppBloc>().add(const AppQuestionnaireCompleted());
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  children: <Widget>[
                    _QuestionnaireHeader(
                      progress: _progress(state.questionnaire),
                      onBack: () => context.go('/login'),
                    ),
                    if (state.status == QuestionnaireStatus.initial ||
                        state.status == QuestionnaireStatus.loading)
                      const Expanded(
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (state.status == QuestionnaireStatus.failure &&
                        state.questionnaire == null)
                      Expanded(
                        child: _LoadError(
                          message:
                              state.errorMessage ??
                              'Unable to load your skills.',
                          onRetry: () => context.read<QuestionnaireBloc>().add(
                            const QuestionnaireRetryRequested(),
                          ),
                        ),
                      )
                    else ...<Widget>[
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                          children: <Widget>[
                            const Text(
                              'Skills',
                              style: TextStyle(
                                fontSize: 17,
                                height: 1.3,
                                color: _ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Tell us a bit more about yourself',
                              style: TextStyle(fontSize: 12, color: _muted),
                            ),
                            const SizedBox(height: 22),
                            _QuestionTitle(kQuestionnaireQuestions[0].prompt),
                            const SizedBox(height: 9),
                            _TaskChoices(
                              value:
                                  state.questionnaire?.answerFor('tasks') ?? '',
                              onChanged: (value) =>
                                  _answer(context, 'tasks', value),
                            ),
                            const SizedBox(height: 20),
                            _QuestionTitle(kQuestionnaireQuestions[1].prompt),
                            const SizedBox(height: 8),
                            _YesNoChoices(
                              value: state.questionnaire?.answerFor(
                                'has_phone',
                              ),
                              onChanged: (value) =>
                                  _answer(context, 'has_phone', value),
                            ),
                            if (state.questionnaire?.answerFor('has_phone') ==
                                'No') ...<Widget>[
                              const SizedBox(height: 18),
                              _QuestionTitle(kQuestionnaireQuestions[2].prompt),
                              const SizedBox(height: 8),
                              _YesNoChoices(
                                value: state.questionnaire?.answerFor(
                                  'can_get_phone',
                                ),
                                onChanged: (value) =>
                                    _answer(context, 'can_get_phone', value),
                              ),
                            ],
                            const SizedBox(height: 18),
                            _QuestionTitle(kQuestionnaireQuestions[3].prompt),
                            const SizedBox(height: 8),
                            _YesNoChoices(
                              value: state.questionnaire?.answerFor(
                                'used_maps',
                              ),
                              onChanged: (value) =>
                                  _answer(context, 'used_maps', value),
                            ),
                            const SizedBox(height: 18),
                            _QuestionTitle(kQuestionnaireQuestions[4].prompt),
                            const SizedBox(height: 8),
                            _DateOfBirthInput(
                              value:
                                  state.questionnaire?.answerFor(
                                    'date_of_birth',
                                  ) ??
                                  '',
                              onChanged: (value) =>
                                  _answer(context, 'date_of_birth', value),
                            ),
                            if (state.errorMessage != null) ...<Widget>[
                              const SizedBox(height: 14),
                              Text(
                                state.errorMessage!,
                                style: const TextStyle(
                                  color: Color(0xFFB3261E),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      _ContinueFooter(
                        isSubmitting:
                            state.status == QuestionnaireStatus.submitting,
                        canContinue: state.questionnaire?.isComplete ?? false,
                        onContinue: () => context.read<QuestionnaireBloc>().add(
                          const QuestionnaireSubmitted(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double _progress(QuestionnaireEntity? questionnaire) {
    final answered = questionnaire?.answeredCount ?? 0;
    return (0.35 + answered * 0.13).clamp(0.35, 1.0);
  }

  void _answer(BuildContext context, String id, String value) {
    context.read<QuestionnaireBloc>().add(
      QuestionnaireAnswerChanged(questionId: id, value: value),
    );
  }
}

class _QuestionnaireHeader extends StatelessWidget {
  const _QuestionnaireHeader({required this.progress, required this.onBack});

  final double progress;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
    child: Column(
      children: <Widget>[
        SizedBox(
          height: 34,
          child: Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 30),
              icon: const Icon(Icons.chevron_left, size: 24, color: _ink),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: _line,
            color: const Color(0xFF4237C7),
          ),
        ),
      ],
    ),
  );
}

class _QuestionTitle extends StatelessWidget {
  const _QuestionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: const TextStyle(
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w500,
      color: _ink,
    ),
  );
}

class _TaskChoices extends StatelessWidget {
  const _TaskChoices({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  static const _options = <String>[
    'Cutting vegetables',
    'Sweeping',
    'Mopping',
    'Cleaning bathroom',
    'Laundry',
    'Washing dishes',
    'None of the above',
  ];

  @override
  Widget build(BuildContext context) {
    final selected = value.isEmpty ? <String>{} : value.split('|').toSet();
    return Wrap(
      spacing: 4,
      runSpacing: 1,
      children: _options.map((option) {
        final checked = selected.contains(option);
        return SizedBox(
          width: option == 'None of the above' ? double.infinity : 170,
          child: InkWell(
            onTap: () {
              final updated = Set<String>.from(selected);
              if (option == 'None of the above') {
                if (checked) {
                  updated.remove(option);
                } else {
                  updated
                    ..clear()
                    ..add(option);
                }
              } else {
                updated.remove('None of the above');
                checked ? updated.remove(option) : updated.add(option);
              }
              onChanged(updated.join('|'));
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: Checkbox(
                      value: checked,
                      activeColor: _purple,
                      side: const BorderSide(color: Color(0xFFD7D6DE)),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (_) {
                        final updated = Set<String>.from(selected);
                        if (option == 'None of the above') {
                          if (checked) {
                            updated.remove(option);
                          } else {
                            updated
                              ..clear()
                              ..add(option);
                          }
                        } else {
                          updated.remove('None of the above');
                          checked
                              ? updated.remove(option)
                              : updated.add(option);
                        }
                        onChanged(updated.join('|'));
                      },
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      option,
                      style: const TextStyle(fontSize: 10, color: _ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _YesNoChoices extends StatelessWidget {
  const _YesNoChoices({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      for (final option in const <String>['Yes', 'No'])
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: InkWell(
            onTap: () => onChanged(option),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  width: 17,
                  height: 17,
                  child: Semantics(
                    button: true,
                    selected: value == option,
                    label: option,
                    onTap: () => onChanged(option),
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: value == option
                              ? _purple
                              : const Color(0xFFD7D6DE),
                          width: 1.2,
                        ),
                      ),
                      child: value == option
                          ? Center(
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: _purple,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Text(option, style: const TextStyle(fontSize: 10, color: _ink)),
              ],
            ),
          ),
        ),
    ],
  );
}

class _DateOfBirthInput extends StatefulWidget {
  const _DateOfBirthInput({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_DateOfBirthInput> createState() => _DateOfBirthInputState();
}

class _DateOfBirthInputState extends State<_DateOfBirthInput> {
  late final _controllers = List<TextEditingController>.generate(3, (index) {
    final parts = widget.value.split('/');
    return TextEditingController(
      text: index < parts.length ? parts[index] : '',
    );
  });

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _emit() => widget.onChanged(
    _controllers.map((controller) => controller.text).join('/'),
  );

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      _part(0, 'DD', 46, 2),
      const SizedBox(width: 7),
      _part(1, 'MM', 46, 2),
      const SizedBox(width: 7),
      _part(2, 'YYYY', 68, 4),
    ],
  );

  Widget _part(int index, String hint, double width, int length) => SizedBox(
    width: width,
    height: 34,
    child: TextField(
      controller: _controllers[index],
      keyboardType: TextInputType.number,
      maxLength: length,
      onChanged: (_) => _emit(),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 11, color: _ink),
      decoration: InputDecoration(
        counterText: '',
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 10, color: Color(0xFFB8B6C0)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: _line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: _purple),
        ),
      ),
    ),
  );
}

class _ContinueFooter extends StatelessWidget {
  const _ContinueFooter({
    required this.isSubmitting,
    required this.canContinue,
    required this.onContinue,
  });

  final bool isSubmitting;
  final bool canContinue;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 8),
      child: SizedBox(
        height: 48,
        width: double.infinity,
        child: FilledButton(
          onPressed: isSubmitting || !canContinue ? null : onContinue,
          style: FilledButton.styleFrom(
            backgroundColor: _purple,
            disabledBackgroundColor: const Color(0xFFEAE9ED),
            foregroundColor: Colors.white,
            disabledForegroundColor: const Color(0xFFB9B7C0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            textStyle: const TextStyle(fontSize: 12),
          ),
          child: isSubmitting
              ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Continue'),
        ),
      ),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    ),
  );
}
