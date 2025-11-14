import 'package:flutter/material.dart';
import 'package:riverpod/riverpod.dart';

/// Main app widget with Riverpod provider scope
/// Sets up the application-wide state management and dependencies
class ARKPOSApp extends ConsumerWidget {
  const ARKPOSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'ARKPOS Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'ARKPOS Mobile App\nPhase 1 & 2 Implementation Complete',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}