import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/registration_bloc.dart';
import '../bloc/registration_event.dart';
import '../bloc/registration_state.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_state.dart';

/// 3-step registration page
/// 
/// Step 1: Personal Info (firstName, lastName)
/// Step 2: Account Info (email, password, passwordConfirmation)
/// Step 3: Review/Confirm
/// 
/// Navigation between steps is controlled by RegistrationBloc state management.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmationController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscurePasswordConfirmation = true;
  
  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmationController.dispose();
    super.dispose();
  }
  
  void _updateStep1Data(BuildContext context) {
    context.read<RegistrationBloc>().add(
      RegistrationStep1DataUpdated(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
      ),
    );
  }
  
  void _updateStep2Data(BuildContext context) {
    context.read<RegistrationBloc>().add(
      RegistrationStep2DataUpdated(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        passwordConfirmation: _passwordConfirmationController.text,
      ),
    );
  }
  
  void _handleNext(BuildContext context) {
    final bloc = context.read<RegistrationBloc>();
    final currentState = bloc.state;
    
    if (currentState is RegistrationStep1) {
      if (_step1FormKey.currentState!.validate()) {
        final firstName = _firstNameController.text.trim();
        final lastName = _lastNameController.text.trim();
        
        // Create updated data with the form values
        final updatedData = currentState.data.copyWith(
          firstName: firstName,
          lastName: lastName,
        );
        
        // Update data first - this will emit a new state
        bloc.add(
          RegistrationStep1DataUpdated(
            firstName: firstName,
            lastName: lastName,
          ),
        );
        
        // Immediately request next step - bloc processes events synchronously
        // so the state will have the updated data when this event is processed
        bloc.add(const RegistrationNextStepRequested());
      }
    } else if (currentState is RegistrationStep2) {
      if (_step2FormKey.currentState!.validate()) {
        final email = _emailController.text.trim();
        final password = _passwordController.text;
        final passwordConfirmation = _passwordConfirmationController.text;
        
        // Update data first
        bloc.add(
          RegistrationStep2DataUpdated(
            email: email,
            password: password,
            passwordConfirmation: passwordConfirmation,
          ),
        );
        
        // Request next step
        bloc.add(const RegistrationNextStepRequested());
      }
    }
  }
  
  void _handlePrevious(BuildContext context) {
    context.read<RegistrationBloc>().add(const RegistrationPreviousStepRequested());
  }
  
  void _handleSubmit(BuildContext context) {
    final state = context.read<RegistrationBloc>().state;
    if (state is RegistrationStep3) {
      _updateStep1Data(context);
      _updateStep2Data(context);
      context.read<RegistrationBloc>().add(const RegistrationSubmitted());
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegistrationBloc(
        authBloc: context.read<AuthBloc>(),
      ),
      child: BlocListener<RegistrationBloc, RegistrationState>(
        listenWhen: (previous, current) {
          // Listen for step transitions
          return (previous is RegistrationStep1 && current is RegistrationStep2) ||
                 (previous is RegistrationStep2 && current is RegistrationStep3) ||
                 current is RegistrationSuccess ||
                 current is RegistrationError;
        },
        listener: (context, state) {
          if (state is RegistrationSuccess) {
            // Registration successful - AuthBloc will handle navigation
            Navigator.of(context).pop();
          } else if (state is RegistrationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) => current is Authenticated,
          listener: (context, state) {
            if (state is Authenticated) {
              // User is now authenticated - navigate to home
              Navigator.of(context).pushReplacementNamed('/home');
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Register'),
              elevation: 0,
            ),
            body: BlocBuilder<RegistrationBloc, RegistrationState>(
              builder: (context, state) {
                return SafeArea(
                  child: Column(
                    children: [
                      // Step indicator
                      _buildStepIndicator(state),
                      // Form content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: _buildStepContent(context, state),
                        ),
                      ),
                      // Navigation buttons
                      _buildNavigationButtons(context, state),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildStepIndicator(RegistrationState state) {
    int currentStep = 1;
    if (state is RegistrationStep2) currentStep = 2;
    if (state is RegistrationStep3) currentStep = 3;
    
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          _buildStepCircle(1, currentStep >= 1, currentStep == 1),
          _buildStepLine(currentStep > 1),
          _buildStepCircle(2, currentStep >= 2, currentStep == 2),
          _buildStepLine(currentStep > 2),
          _buildStepCircle(3, currentStep >= 3, currentStep == 3),
        ],
      ),
    );
  }
  
  Widget _buildStepCircle(int step, bool completed, bool active) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active
            ? Theme.of(context).colorScheme.primary
            : completed
                ? Colors.green
                : Colors.grey[300],
      ),
      child: Center(
        child: completed && !active
            ? const Icon(Icons.check, color: Colors.white, size: 20)
            : Text(
                step.toString(),
                style: TextStyle(
                  color: active || completed ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
  
  Widget _buildStepLine(bool completed) {
    return Expanded(
      child: Container(
        height: 2,
        color: completed ? Colors.green : Colors.grey[300],
      ),
    );
  }
  
  Widget _buildStepContent(BuildContext context, RegistrationState state) {
    if (state is RegistrationStep1) {
      return _buildStep1Form(context);
    } else if (state is RegistrationStep2) {
      return _buildStep2Form(context);
    } else if (state is RegistrationStep3) {
      return _buildStep3Review(state.data);
    } else if (state is RegistrationLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    } else {
      return _buildStep1Form(context);
    }
  }
  
  Widget _buildStep1Form(BuildContext context) {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.person_outline,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 24),
          const Text(
            'Personal Information',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Step 1 of 3',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TextFormField(
            controller: _firstNameController,
            decoration: InputDecoration(
              labelText: 'First Name',
              hintText: 'Enter your first name',
              prefixIcon: const Icon(Icons.person_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your first name';
              }
              return null;
            },
            onChanged: (_) => _updateStep1Data(context),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _lastNameController,
            decoration: InputDecoration(
              labelText: 'Last Name',
              hintText: 'Enter your last name',
              prefixIcon: const Icon(Icons.person_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your last name';
              }
              return null;
            },
            onChanged: (_) => _updateStep1Data(context),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStep2Form(BuildContext context) {
    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.email_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 24),
          const Text(
            'Account Information',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Step 2 of 3',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email',
              hintText: 'Enter your email',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!value.contains('@')) {
                return 'Please enter a valid email';
              }
              return null;
            },
            onChanged: (_) => _updateStep2Data(context),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
            onChanged: (_) => _updateStep2Data(context),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordConfirmationController,
            obscureText: _obscurePasswordConfirmation,
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              hintText: 'Confirm your password',
              prefixIcon: const Icon(Icons.lock_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePasswordConfirmation
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                onPressed: () {
                  setState(() {
                    _obscurePasswordConfirmation = !_obscurePasswordConfirmation;
                  });
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[100],
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
            onChanged: (_) => _updateStep2Data(context),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStep3Review(RegistrationData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.check_circle_outline,
          size: 80,
          color: Colors.green,
        ),
        const SizedBox(height: 24),
        const Text(
          'Review & Confirm',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'Step 3 of 3',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        _buildReviewCard(
          'Personal Information',
          [
            _buildReviewItem('First Name', data.firstName ?? ''),
            _buildReviewItem('Last Name', data.lastName ?? ''),
          ],
        ),
        const SizedBox(height: 16),
        _buildReviewCard(
          'Account Information',
          [
            _buildReviewItem('Email', data.email ?? ''),
            _buildReviewItem('Password', '••••••••'),
          ],
        ),
      ],
    );
  }
  
  Widget _buildReviewCard(String title, List<Widget> items) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...items,
          ],
        ),
      ),
    );
  }
  
  Widget _buildReviewItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildNavigationButtons(BuildContext context, RegistrationState state) {
    final isLoading = state is RegistrationLoading;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(51), // 0.2 opacity
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (state is! RegistrationStep1)
            Expanded(
              child: OutlinedButton(
                onPressed: isLoading ? null : () => _handlePrevious(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Previous'),
              ),
            ),
          if (state is! RegistrationStep1) const SizedBox(width: 16),
          Expanded(
            flex: state is RegistrationStep1 ? 1 : 1,
            child: ElevatedButton(
              onPressed: isLoading
                  ? null
                  : state is RegistrationStep3
                      ? () => _handleSubmit(context)
                      : () => _handleNext(context),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      state is RegistrationStep3 ? 'Submit' : 'Next',
                      style: const TextStyle(fontSize: 16),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

