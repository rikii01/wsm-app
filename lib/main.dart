import 'package:flutter/material.dart';
import 'views/welcome_page.dart';

void main() {
  runApp(const WSMApp());
}

class WSMApp extends StatelessWidget {
  const WSMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WSM App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const WelcomePage(),
    );
  }
}
