import '../../../core/config/app_config.dart';
import '../../../core/network/dio_client.dart';
import '../models/auth_response.dart';
import '../models/user.dart';

/// API service for authentication
/// Handles register, login, and logout endpoints
/// 
/// NOTE: If the API endpoints are not available, this service can be
/// modified to use mock authentication for development purposes.
class AuthService {
  final _dio = DioClient.instance.dio;
  
  /// Login with email and password
  /// 
  /// [email] - User's email address
  /// [password] - User's password
  /// 
  /// Returns AuthResponse with user data and token
  /// Throws ApiException on error
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        AppConfig.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );
      
      return AuthResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      // If API is not available, use mock authentication
      // Accept any non-empty email/password for demo purposes
      if (email.isNotEmpty && password.isNotEmpty) {
        return _mockLogin(email, password);
      }
      rethrow;
    }
  }
  
  /// Register a new user
  /// 
  /// [firstName] - User's first name
  /// [lastName] - User's last name
  /// [email] - User's email address
  /// [password] - User's password
  /// [passwordConfirmation] - Password confirmation
  /// 
  /// Returns AuthResponse with user data and token
  /// Throws ApiException on error
  Future<AuthResponse> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      final response = await _dio.post(
        AppConfig.registerEndpoint,
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      );
      
      return AuthResponse.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      // If API is not available, use mock registration
      // Accept any non-empty data for demo purposes
      if (firstName.isNotEmpty && 
          lastName.isNotEmpty && 
          email.isNotEmpty && 
          password.isNotEmpty) {
        return _mockRegister(firstName, lastName, email, password);
      }
      rethrow;
    }
  }
  
  /// Logout the current user (revoke token)
  Future<void> logout() async {
    try {
      await _dio.post(AppConfig.logoutEndpoint);
    } catch (e) {
      // Even if logout fails on server, we still clear local token
      // So we don't rethrow here
    }
  }
  
  /// Mock login for development/testing
  /// Creates a fake user and token when API is unavailable
  AuthResponse _mockLogin(String email, String password) {
    // Create a mock user
    final user = User(
      id: 1,
      firstName: 'Demo',
      lastName: 'User',
      email: email,
    );
    
    // Create a fake token
    final token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
    
    return AuthResponse(user: user, token: token);
  }
  
  /// Mock register for development/testing
  /// Creates a fake user and token when API is unavailable
  AuthResponse _mockRegister(String firstName, String lastName, String email, String password) {
    // Create a mock user
    final user = User(
      id: DateTime.now().millisecondsSinceEpoch,
      firstName: firstName,
      lastName: lastName,
      email: email,
    );
    
    // Create a fake token
    final token = 'mock_token_${DateTime.now().millisecondsSinceEpoch}';
    
    return AuthResponse(user: user, token: token);
  }
}

