/// Login form validation
/// 
/// Contains validation logic for login form fields
class LoginValidator {
  /// Validates email field
  /// 
  /// Returns error message if validation fails, null if valid
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!value.contains('@')) {
      return 'Please enter a valid email';
    }
    return null;
  }
  
  /// Validates password field
  /// 
  /// Returns error message if validation fails, null if valid
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }
}

