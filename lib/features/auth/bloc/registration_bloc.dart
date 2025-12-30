import 'package:flutter_bloc/flutter_bloc.dart';
import 'registration_event.dart';
import 'registration_state.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart' show RegisterRequested;

/// Registration BLoC - manages 3-step registration flow
/// 
/// Step 1: Personal Info (firstName, lastName)
/// Step 2: Account Info (email, password, passwordConfirmation)
/// Step 3: Review/Confirm
/// 
/// Navigation between steps is controlled by state management.
/// Each step validates its data before allowing progression.
class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  final AuthBloc _authBloc;
  
  RegistrationBloc({
    required AuthBloc authBloc,
  })  : _authBloc = authBloc,
        super(const RegistrationStep1()) {
    // Register event handlers
    on<RegistrationStep1DataUpdated>(_onStep1DataUpdated);
    on<RegistrationStep2DataUpdated>(_onStep2DataUpdated);
    on<RegistrationNextStepRequested>(_onNextStepRequested);
    on<RegistrationPreviousStepRequested>(_onPreviousStepRequested);
    on<RegistrationSubmitted>(_onSubmitted);
    on<RegistrationReset>(_onReset);
  }
  
  /// Handle step 1 data update
  void _onStep1DataUpdated(
    RegistrationStep1DataUpdated event,
    Emitter<RegistrationState> emit,
  ) {
    final currentState = state;
    final currentData = currentState is RegistrationStep1 
        ? currentState.data 
        : currentState is RegistrationStep2
            ? currentState.data
            : currentState is RegistrationStep3
                ? currentState.data
                : const RegistrationData();
    
    // Create updated data - form validation ensures these are non-empty
    final updatedData = currentData.copyWith(
      firstName: event.firstName,
      lastName: event.lastName,
    );
    
    // If we're on step 1, update data and stay on step 1
    // The next step request will handle moving to step 2
    if (currentState is RegistrationStep1) {
      emit(RegistrationStep1(data: updatedData));
    } else if (currentState is RegistrationStep2) {
      emit(RegistrationStep2(data: updatedData));
    } else if (currentState is RegistrationStep3) {
      emit(RegistrationStep3(data: updatedData));
    } else {
      emit(RegistrationStep1(data: updatedData));
    }
  }
  
  /// Handle step 2 data update
  void _onStep2DataUpdated(
    RegistrationStep2DataUpdated event,
    Emitter<RegistrationState> emit,
  ) {
    final currentState = state;
    RegistrationData currentData;
    
    if (currentState is RegistrationStep1) {
      currentData = currentState.data;
    } else if (currentState is RegistrationStep2) {
      currentData = currentState.data;
    } else if (currentState is RegistrationStep3) {
      currentData = currentState.data;
    } else {
      currentData = const RegistrationData();
    }
    
    // Create updated data - form validation ensures these are valid
    final updatedData = currentData.copyWith(
      email: event.email,
      password: event.password,
      passwordConfirmation: event.passwordConfirmation,
    );
    
    if (currentState is RegistrationStep1) {
      emit(RegistrationStep2(data: updatedData));
    } else if (currentState is RegistrationStep2) {
      emit(RegistrationStep2(data: updatedData));
    } else if (currentState is RegistrationStep3) {
      emit(RegistrationStep3(data: updatedData));
    }
  }
  
  /// Handle next step request
  void _onNextStepRequested(
    RegistrationNextStepRequested event,
    Emitter<RegistrationState> emit,
  ) {
    final currentState = state;
    
    if (currentState is RegistrationStep1) {
      // Validate step 1 before moving to step 2
      final data = currentState.data;
      // Check if data is valid - firstName and lastName must be non-empty
      if (data.firstName != null && 
          data.firstName!.isNotEmpty && 
          data.lastName != null && 
          data.lastName!.isNotEmpty) {
        emit(RegistrationStep2(data: data));
      }
      // If validation fails, stay on step 1
      // The UI form validation should prevent this from being called if fields are empty
    } else if (currentState is RegistrationStep2) {
      // Validate step 2 before moving to step 3
      final data = currentState.data;
      if (data.email != null && 
          data.email!.isNotEmpty && 
          data.email!.contains('@') &&
          data.password != null && 
          data.password!.isNotEmpty && 
          data.password!.length >= 6 &&
          data.passwordConfirmation != null &&
          data.passwordConfirmation == data.password) {
        emit(RegistrationStep3(data: data));
      }
      // If validation fails, stay on step 2
    }
    // Step 3 doesn't have a next step - it submits
  }
  
  /// Handle previous step request
  void _onPreviousStepRequested(
    RegistrationPreviousStepRequested event,
    Emitter<RegistrationState> emit,
  ) {
    final currentState = state;
    
    if (currentState is RegistrationStep2) {
      emit(RegistrationStep1(data: currentState.data));
    } else if (currentState is RegistrationStep3) {
      emit(RegistrationStep2(data: currentState.data));
    }
  }
  
  /// Handle registration submission
  Future<void> _onSubmitted(
    RegistrationSubmitted event,
    Emitter<RegistrationState> emit,
  ) async {
    final currentState = state;
    
    if (currentState is! RegistrationStep3) return;
    
    final data = currentState.data;
    
    // Validate all data before submission
    if (!data.isStep3Valid) {
      emit(RegistrationError(
        message: 'Please complete all steps correctly',
        data: data,
      ));
      return;
    }
    
    emit(RegistrationLoading(data: data));
    
    try {
      // Dispatch register event to AuthBloc to save token
      // AuthBloc will handle the API call and token storage
      _authBloc.add(RegisterRequested(
        firstName: data.firstName!,
        lastName: data.lastName!,
        email: data.email!,
        password: data.password!,
        passwordConfirmation: data.passwordConfirmation!,
      ));
      
      emit(const RegistrationSuccess());
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      emit(RegistrationError(
        message: errorMessage,
        data: data,
      ));
    }
  }
  
  /// Handle reset
  void _onReset(
    RegistrationReset event,
    Emitter<RegistrationState> emit,
  ) {
    emit(const RegistrationStep1());
  }
}

