import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_kucing/screens/login_page.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Inisialisasi Supabase
  await Supabase.initialize(
    url:
        'https://fereyazpqxonlpwslgpd.supabase.co', // Ganti dengan URL proyek Supabase Anda
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZlcmV5YXpwcXhvbmxwd3NsZ3BkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDk2NjY5ODksImV4cCI6MjA2NTI0Mjk4OX0.V5gsF3wFZzfKVFh4WKyfiUUa7NBtsqDj7llbdf7cUHI', // Ganti dengan Anon Key
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 255, 174, 0),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const LoginPage(), // Halaman awal adalah LoginPage
    );
  }
}
