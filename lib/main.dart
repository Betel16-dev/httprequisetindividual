import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/note_provider.dart';
import 'screens/note_home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => PostProvider()..loadPosts(), // Instantly fetch when app boots
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'DevKeep Provider',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF7E22CE),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}