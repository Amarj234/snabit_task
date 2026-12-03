import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:snabit_task/domain/entities/user.dart';
import 'package:snabit_task/domain/usecases/login.dart';

enum LoginStatus { initial, submitting, success, failure }

class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.email = '',
    this.password = '',
    this.emailError,
    this.passwordError,
    this.errorMessage,
    this.user,
  });

  final LoginStatus status;
  final String email;
  final String password;
  final String? emailError;
  final String? passwordError;
  final String? errorMessage;
  final UserEntity? user;

  bool get isValid =>
      emailError == null &&
      passwordError == null &&
      email.isNotEmpty &&
      password.isNotEmpty;

  LoginState copyWith({
    LoginStatus? status,
    String? email,
    String? password,
    String? emailError,
    String? passwordError,
    String? errorMessage,
    UserEntity? user,
    bool clearFieldErrors = false,
    bool clearErrorMessage = false,
    bool clearUser = false,
  }) {
    return LoginState(
      status: status ?? this.status,
      email: email ?? this.email,
      password: password ?? this.password,
      emailError: clearFieldErrors ? null : emailError ?? this.emailError,
      passwordError: clearFieldErrors
          ? null
          : passwordError ?? this.passwordError,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      user: clearUser ? null : user ?? this.user,
    );
  }

  @override
  List<Object?> get props => [
    status,
    email,
    password,
    emailError,
    passwordError,
    errorMessage,
    user,
  ];
}

abstract class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => const <Object?>[];
}

final class LoginEmailChanged extends LoginEvent {
  const LoginEmailChanged(this.email);

  final String email;

  @override
  List<Object?> get props => [email];
}

final class LoginPasswordChanged extends LoginEvent {
  const LoginPasswordChanged(this.password);

  final String password;

  @override
  List<Object?> get props => [password];
}

final class LoginSubmitted extends LoginEvent {
  const LoginSubmitted();
}

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required this.login}) : super(const LoginState()) {
    on<LoginEmailChanged>(_onEmailChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginUseCase login;

  void _onEmailChanged(LoginEmailChanged event, Emitter<LoginState> emit) {
    final value = event.email.trim();
    final valid = _isValidLoginId(value);
    emit(
      state.copyWith(
        email: event.email,
        emailError: value.isEmpty || valid
            ? null
            : 'Enter a valid username or email.',
        clearErrorMessage: true,
        clearUser: true,
      ),
    );
  }

  void _onPasswordChanged(
    LoginPasswordChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(
      state.copyWith(
        password: event.password,
        passwordError: event.password.isEmpty || event.password.length >= 6
            ? null
            : 'At least 6 characters.',
        clearErrorMessage: true,
        clearUser: true,
      ),
    );
  }

  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    final emailValid = _isValidLoginId(state.email.trim());
    final passwordValid = state.password.length >= 6;

    if (!emailValid || !passwordValid) {
      emit(
        state.copyWith(
          status: LoginStatus.failure,
          emailError: emailValid ? null : 'Enter a valid username or email.',
          passwordError: passwordValid ? null : 'At least 6 characters.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: LoginStatus.submitting, clearErrorMessage: true),
    );
    final loginId = state.email.trim();
    final email = loginId.contains('@') ? loginId : '$loginId@snabit.local';
    final result = await login(email: email, password: state.password);

    result.fold(
      onSuccess: (user) => emit(
        state.copyWith(
          status: LoginStatus.success,
          user: user,
          clearErrorMessage: true,
        ),
      ),
      onFailure: (failure) => emit(
        state.copyWith(
          status: LoginStatus.failure,
          errorMessage: failure.message,
          clearUser: true,
        ),
      ),
    );
  }

  bool _isValidLoginId(String value) {
    final email = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    final username = RegExp(r'^[a-zA-Z0-9][a-zA-Z0-9._-]{1,31}$');
    return email.hasMatch(value) || username.hasMatch(value);
  }
}
