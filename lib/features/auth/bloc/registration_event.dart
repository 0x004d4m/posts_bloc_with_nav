import 'package:equatable/equatable.dart';

/// Base event class for registration
/// All events extend this for type safety
abstract class RegistrationEvent extends Equatable {
  const RegistrationEvent();
  
  @override
  List<Object?> get props => [];
}

/// Event to move to next step
class RegistrationNextStepRequested extends RegistrationEvent {
  const RegistrationNextStepRequested();
}

/// Event to move to previous step
class RegistrationPreviousStepRequested extends RegistrationEvent {
  const RegistrationPreviousStepRequested();
}

/// Event to update step 1 data (personal info)
class RegistrationStep1DataUpdated extends RegistrationEvent {
  final String firstName;
  final String lastName;
  
  const RegistrationStep1DataUpdated({
    required this.firstName,
    required this.lastName,
  });
  
  @override
  List<Object?> get props => [firstName, lastName];
}

/// Event to update step 2 data (account info)
class RegistrationStep2DataUpdated extends RegistrationEvent {
  final String email;
  final String password;
  final String passwordConfirmation;
  
  const RegistrationStep2DataUpdated({
    required this.email,
    required this.password,
    required this.passwordConfirmation,
  });
  
  @override
  List<Object?> get props => [email, password, passwordConfirmation];
}

/// Event to submit registration
class RegistrationSubmitted extends RegistrationEvent {
  const RegistrationSubmitted();
}

/// Event to reset registration form
class RegistrationReset extends RegistrationEvent {
  const RegistrationReset();
}

