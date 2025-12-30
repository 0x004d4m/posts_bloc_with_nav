import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/ui/login_page.dart';
import 'features/auth/ui/register_page.dart';
import 'features/posts/bloc/posts_bloc.dart';
import 'features/posts/ui/home_page.dart';
import 'features/posts/ui/post_details_page.dart';
import 'features/posts/models/post.dart';
import 'app_root.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Provide AuthBloc and dispatch AppStarted event on initialization
        // This triggers the auth check from local storage
        BlocProvider(
          create: (context) => AuthBloc()..add(const AppStarted()),
        ),
        // Provide PostsBloc for the posts feature
        BlocProvider(
          create: (context) => PostsBloc(),
        ),
      ],
      child: MaterialApp(
        title: 'Session 6 Navigation',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        // Define named routes for navigation
        routes: {
          '/': (context) => const AppRoot(),
          '/login': (context) => const LoginPage(),
          '/register': (context) => const RegisterPage(),
          '/home': (context) => const HomePage(),
          '/post-details': (context) {
            final post = ModalRoute.of(context)!.settings.arguments as Post;
            return PostDetailsPage(post: post);
          },
        },
        // Start with AppRoot which handles state-driven navigation
        initialRoute: '/',
      ),
    );
  }
}
