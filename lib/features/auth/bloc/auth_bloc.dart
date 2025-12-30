import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/network/dio_client.dart';
import '../bloc/auth_state.dart';
import '../services/auth_service.dart';
import 'auth_event.dart';

/// BLoC for managing authentication state
/// 
/// This bloc handles:
/// - App startup: checks for stored token (AppStarted event)
/// - Login: authenticates user and saves token (LoginSubmitted event)
/// - Logout: clears token and returns to unauthenticated state (LogoutRequested event)
/// 
/// Navigation is state-driven: UI listens to auth state changes and navigates accordingly.
/// This ensures navigation logic is centralized and based on state, not UI callbacks.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;
  final TokenStorage _tokenStorage;
  
  AuthBloc({
    AuthService? authService,
    TokenStorage? tokenStorage,
  })  : _authService = authService ?? AuthService(),
        _tokenStorage = tokenStorage ?? TokenStorage(),
        super(const AuthInitial()) {
    // Register event handlers
    on<AppStarted>(_onAppStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<RegisterRequested>(_onRegisterRequested);
  }
  
  /// Handle app started event
  /// Checks stored token and restores authentication state
  /// Emits AuthChecking -> Authenticated or Unauthenticated
  Future<void> _onAppStarted(
    AppStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthChecking());
    
    final token = await _tokenStorage.getToken();
    final user = await _tokenStorage.getUser();
    
    if (token != null && token.isNotEmpty && user != null) {
      // Restore authentication state
      _updateDioToken(token);
      emit(Authenticated(user));
    } else {
      // Clear any partial data
      if (token != null) await _tokenStorage.deleteToken();
      emit(const Unauthenticated());
    }
  }
  
  /// Handle login submitted event
  /// Authenticates user and saves token
  /// Emits AuthChecking -> Authenticated or AuthError
  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthChecking());
    
    try {
      final authResponse = await _authService.login(
        email: event.email,
        password: event.password,
      );
      
      // Save token and user data
      await _tokenStorage.saveToken(authResponse.token);
      await _tokenStorage.saveUser(authResponse.user);
      
      // Update Dio client with token
      _updateDioToken(authResponse.token);
      
      emit(Authenticated(authResponse.user));
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      emit(AuthError(errorMessage));
    }
  }
  
  /// Handle register requested event
  /// Registers user and saves token
  /// Emits AuthChecking -> Authenticated or AuthError
  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthChecking());
    
    try {
      final authResponse = await _authService.register(
        firstName: event.firstName,
        lastName: event.lastName,
        email: event.email,
        password: event.password,
        passwordConfirmation: event.passwordConfirmation,
      );
      
      // Save token and user data
      await _tokenStorage.saveToken(authResponse.token);
      await _tokenStorage.saveUser(authResponse.user);
      
      // Update Dio client with token
      _updateDioToken(authResponse.token);
      
      emit(Authenticated(authResponse.user));
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      emit(AuthError(errorMessage));
    }
  }
  
  /// Handle logout requested event
  /// Clears token and returns to unauthenticated state
  /// Emits AuthChecking -> Unauthenticated
  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthChecking());
    
    try {
      await _authService.logout();
    } catch (e) {
      // Even if logout fails on server, clear local token
    } finally {
      // Clear token from storage
      await _tokenStorage.deleteToken();
      
      // Remove token from Dio client
      _updateDioToken(null);
      
      emit(const Unauthenticated());
    }
  }
  
  /// Update Dio client with authentication token
  /// This ensures all subsequent API calls include the auth token
  void _updateDioToken(String? token) {
    final dio = DioClient.instance.dio;
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      dio.options.headers.remove('Authorization');
    }
  }
}

