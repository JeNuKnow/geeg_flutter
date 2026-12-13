import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geeg_flutter/theme/theme.dart';
import 'package:geeg_flutter/theme/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geeg_flutter/pages/login_register_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Supabase.initialize(
    url: "https://fuzgcjbqxetmqchnlvws.supabase.co",
    anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImZ1emdjamJxeGV0bXFjaG5sdndzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Mzk4OTk4MTIsImV4cCI6MjA1NTQ3NTgxMn0.yKGEXGf8_rPBIgw6qMSPMYx95hRMzVhb2JdxxDFT6Ms",
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: lightMode,
      darkTheme: darkMode,
      themeMode: Provider.of<ThemeProvider>(context).themeMode,
      home: const LoginPage(),
    );
  }
}
