import 'package:equatable/equatable.dart';
import '../models/user.dart';

/// Authentication state base class
abstract class AuthState extends Equatable {
  const AuthState();
  
  @override
  List<Object?> get props => [];
}

/// Initial state - app just started, checking auth status
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Checking state - verifying stored token/session
class AuthChecking extends AuthState {
  const AuthChecking();
}

/// Authenticated state - user is logged in
class Authenticated extends AuthState {
  final User user;
  
  const Authenticated(this.user);
  
  @override
  List<Object?> get props => [user];
}

/// Unauthenticated state - user is not logged in
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Error state - authentication operation failed
class AuthError extends AuthState {
  final String message;
  
  const AuthError(this.message);
  
  @override
  List<Object?> get props => [message];
}

