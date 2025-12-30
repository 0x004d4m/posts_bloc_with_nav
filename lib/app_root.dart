import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/auth/ui/splash_page.dart';
import 'features/auth/ui/login_page.dart';
import 'features/posts/ui/home_page.dart';

/// App root widget that handles state-driven navigation
/// 
/// This is the SINGLE place where navigation decisions are made based on auth state.
/// Navigation is state-driven: we use BlocListener to react to auth state changes
/// and navigate accordingly. This ensures:
/// - Navigation logic is centralized (not scattered in UI widgets)
/// - Navigation happens automatically when state changes
/// - UI widgets don't need to know about routing - they just dispatch events
/// 
/// Flow:
/// 1. App starts -> AppStarted event dispatched
/// 2. AuthBloc checks stored token -> emits AuthChecking -> Authenticated or Unauthenticated
/// 3. BlocListener reacts to state change -> navigates to appropriate screen
class AppRoot extends StatelessWidget {
  const AppRoot({super.key});
  
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      // Listen to auth state changes and navigate accordingly
      // This is the ONLY place where navigation based on auth state happens
      listener: (context, state) {
        // Navigation is state-driven: we react to state changes, not button clicks
        if (state is Authenticated) {
          // User is authenticated -> navigate to HomePage
          // Use pushReplacementNamed to prevent going back to login
          Navigator.of(context).pushReplacementNamed('/home');
        } else if (state is Unauthenticated) {
          // User is not authenticated -> navigate to LoginPage
          // Use pushReplacementNamed to prevent going back to splash/home
          Navigator.of(context).pushReplacementNamed('/login');
        }
        // Note: We don't navigate on AuthChecking or AuthError states
        // - AuthChecking: show splash screen
        // - AuthError: show error in LoginPage (handled by LoginPage's BlocListener)
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          // Show splash screen while checking auth status
          if (state is AuthInitial || state is AuthChecking) {
            return const SplashPage();
          }
          
          // For Authenticated/Unauthenticated states, show the appropriate screen
          // (Navigation will be handled by BlocListener above)
          if (state is Authenticated) {
            return const HomePage();
          }
          
          // Default to login page (will be replaced by navigation)
          return const LoginPage();
        },
      ),
    );
  }
}

