import 'package:equatable/equatable.dart';

/// Base event class for authentication
/// All events extend this for type safety
abstract class AuthEvent extends Equatable {
  const AuthEvent();
  
  @override
  List<Object?> get props => [];
}

/// Event dispatched when app starts
/// Triggers auth state check from local storage
class AppStarted extends AuthEvent {
  const AppStarted();
}

/// Event to login with email and password
class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;
  
  const LoginSubmitted({
    required this.email,
    required this.password,
  });
  
  @override
  List<Object?> get props => [email, password];
}

/// Event to logout current user
class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

/// Event to register a new user
class RegisterRequested extends AuthEvent {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String passwordConfirmation;
  
  const RegisterRequested({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });
  
  @override
  List<Object?> get props => [firstName, lastName, email, password, passwordConfirmation];
}

