import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:notestack/screens/home_screen.dart';
import 'package:notestack/screens/splash_screen.dart'; // Import the new file
import 'package:notestack/services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load();
  
  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseKey = dotenv.env['SUPABASE_ANON_KEY'];
  
  print('Supabase URL: $supabaseUrl');
  print('Supabase Key length: ${supabaseKey?.length}');
  
  // Initialize Supabase
  try {
    await SupabaseService.initialize(
      supabaseUrl ?? '',
      supabaseKey ?? '',
    );
    print('Supabase initialized successfully');
  } catch (e) {
    print('Error initializing Supabase: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MarkPage',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      // CHANGE THIS LINE: Load SplashScreen first instead of AuthGate
      home: const SplashScreen(), 
    );
  }
}
