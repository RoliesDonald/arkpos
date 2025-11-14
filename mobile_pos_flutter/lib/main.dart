import 'package:flutter/material.dart';

/// Main entry point for the ARKPOS Flutter Mobile App
void main() {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Run the app with basic MaterialApp for testing Phase 1 & 2
  runApp(const ARKPOSApp());
}

/// Simple app widget showing Phase 1 & 2 completion
class ARKPOSApp extends StatelessWidget {
  const ARKPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ARKPOS Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle,
                size: 100,
                color: Colors.green,
              ),
              SizedBox(height: 20),
              Text(
                'ARKPOS Mobile App',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Phase 1 & 2 Implementation Complete ✅',
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.grey[700],
                ),
              ),
              SizedBox(height: 30),
              Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Core Infrastructure Ready:\n'
                  '• Flutter project structure\n'
                  '• Dependencies configured\n'
                  '• Database setup (Drift + SQLite)\n'
                  '• Network layer (Dio)\n'
                  '• Security & encryption\n'
                  '• Error handling & logging\n'
                  '• Connectivity monitoring',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Next: Implement User Stories (US1-US5)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}