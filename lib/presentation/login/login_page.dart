import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snabit_task/presentation/app/app_bloc.dart';
import 'package:snabit_task/presentation/login/login_bloc.dart';

const _violet = Color(0xFF351385);
const _ink = Color(0xFF181720);
const _line = Color(0xFFD9D8DF);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _referralController = TextEditingController();
  bool _obscurePassword = true;
  bool _hasReferral = false;

  bool get _hasCredentials =>
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state.status == LoginStatus.success && state.user != null) {
          context.read<AppBloc>().add(AppLoggedIn(state.user!));
        }
      },
      builder: (context, state) {
        final submitting = state.status == LoginStatus.submitting;
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: SizedBox(
                      height: constraints.maxHeight,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 42, 24, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const Text(
                              'Login or Sign up to continue',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _input(
                              controller: _emailController,
                              hint: 'Enter your username',
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              errorText: state.emailError,
                              onChanged: (value) {
                                setState(() {});
                                context.read<LoginBloc>().add(
                                  LoginEmailChanged(value),
                                );
                              },
                            ),
                            const SizedBox(height: 10),
                            _input(
                              controller: _passwordController,
                              hint: 'Enter password',
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              errorText: state.passwordError,
                              onChanged: (value) {
                                setState(() {});
                                context.read<LoginBloc>().add(
                                  LoginPasswordChanged(value),
                                );
                              },
                              onSubmitted: (_) => _submit(context, submitting),
                              suffix: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 18,
                                  color: const Color(0xFF777681),
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            InkWell(
                              onTap: () =>
                                  setState(() => _hasReferral = !_hasReferral),
                              child: Row(
                                children: <Widget>[
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Checkbox(
                                      value: _hasReferral,
                                      activeColor: _violet,
                                      side: const BorderSide(color: _line),
                                      visualDensity: VisualDensity.compact,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      onChanged: (value) => setState(
                                        () => _hasReferral = value ?? false,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'I have a referral code (optional)',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: _ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_hasReferral) ...<Widget>[
                              const SizedBox(height: 10),
                              _input(
                                controller: _referralController,
                                hint: 'Enter referral code',
                              ),
                            ],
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
                            const SizedBox(height: 72),
                            const Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  color: Color(0xFF6D6B75),
                                  fontSize: 10,
                                ),
                                children: <InlineSpan>[
                                  TextSpan(
                                    text: 'By clicking, I accept the Terms of Use & ',
                                  ),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      color: _ink,
                                    ),
                                  ),
                                ],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 48,
                              child: FilledButton(
                                onPressed: submitting || !_hasCredentials
                                    ? null
                                    : () => _submit(context, submitting),
                                style: FilledButton.styleFrom(
                                  backgroundColor: _violet,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: const Color(
                                    0xFFEAE9ED,
                                  ),
                                  disabledForegroundColor: const Color(
                                    0xFFB9B7C0,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  textStyle: const TextStyle(fontSize: 13),
                                ),
                                child: submitting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Continue'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _input({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    String? errorText,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onSubmitted,
    Widget? suffix,
  }) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    obscureText: obscureText,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    style: const TextStyle(fontSize: 13, color: _ink),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFB5B3BD)),
      errorText: errorText,
      errorStyle: const TextStyle(fontSize: 10),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      suffixIcon: suffix,
      suffixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: const BorderSide(color: _line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: const BorderSide(color: _line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: const BorderSide(color: _violet),
      ),
    ),
  );

  void _submit(BuildContext context, bool submitting) {
    if (!submitting) context.read<LoginBloc>().add(const LoginSubmitted());
  }
}
