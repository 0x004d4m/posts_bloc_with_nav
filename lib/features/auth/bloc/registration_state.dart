import 'package:equatable/equatable.dart';

/// Base state class for registration
/// All states extend this for type safety
abstract class RegistrationState extends Equatable {
  const RegistrationState();
  
  @override
  List<Object?> get props => [];
}

/// Registration data model
class RegistrationData extends Equatable {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? password;
  final String? passwordConfirmation;
  
  const RegistrationData({
    this.firstName,
    this.lastName,
    this.email,
    this.password,
    this.passwordConfirmation,
  });
  
  RegistrationData copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? password,
    String? passwordConfirmation,
  }) {
    return RegistrationData(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      password: password ?? this.password,
      passwordConfirmation: passwordConfirmation ?? this.passwordConfirmation,
    );
  }
  
  bool get isStep1Valid => 
      firstName != null && 
      firstName!.isNotEmpty && 
      lastName != null && 
      lastName!.isNotEmpty;
  
  bool get isStep2Valid => 
      email != null && 
      email!.isNotEmpty && 
      email!.contains('@') &&
      password != null && 
      password!.isNotEmpty && 
      password!.length >= 6 &&
      passwordConfirmation != null &&
      passwordConfirmation == password;
  
  bool get isStep3Valid => isStep1Valid && isStep2Valid;
  
  @override
  List<Object?> get props => [
    firstName, 
    lastName, 
    email, 
    password, 
    passwordConfirmation
  ];
}

/// Initial state - step 1 (Personal Info)
class RegistrationStep1 extends RegistrationState {
  final RegistrationData data;
  
  const RegistrationStep1({this.data = const RegistrationData()});
  
  @override
  List<Object?> get props => [data];
}

/// Step 2 state - Account Info
class RegistrationStep2 extends RegistrationState {
  final RegistrationData data;
  
  const RegistrationStep2({required this.data});
  
  @override
  List<Object?> get props => [data];
}

/// Step 3 state - Review/Confirm
class RegistrationStep3 extends RegistrationState {
  final RegistrationData data;
  
  const RegistrationStep3({required this.data});
  
  @override
  List<Object?> get props => [data];
}

/// Loading state - submitting registration
class RegistrationLoading extends RegistrationState {
  final RegistrationData data;
  
  const RegistrationLoading({required this.data});
  
  @override
  List<Object?> get props => [data];
}

/// Success state - registration completed
class RegistrationSuccess extends RegistrationState {
  const RegistrationSuccess();
}

/// Error state - registration failed
class RegistrationError extends RegistrationState {
  final String message;
  final RegistrationData data;
  
  const RegistrationError({
    required this.message,
    required this.data,
  });
  
  @override
  List<Object?> get props => [message, data];
}

