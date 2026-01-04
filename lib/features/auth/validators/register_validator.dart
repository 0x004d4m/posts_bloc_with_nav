/// Registration form validation
/// 
/// Contains validation logic for registration form fields
class RegisterValidator {
  /// Validates first name field
  /// 
  /// Returns error message if validation fails, null if valid
  static String? validateFirstName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your first name';
    }
    return null;
  }
  
  /// Validates last name field
  /// 
  /// Returns error message if validation fails, null if valid
  static String? validateLastName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your last name';
    }
    return null;
  }
  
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
  
  /// Validates password confirmation field
  /// 
  /// [value] is the password confirmation value
  /// [password] is the original password to match against
  /// Returns error message if validation fails, null if valid
  static String? validatePasswordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}

