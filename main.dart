import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth.dart';
import 'home.dart';

SupabaseClient get db => Supabase.instance.client;
String get me => db.auth.currentUser!.id;

const ink = Color(0xFF0D2327), panel = Color(0xFF16363B), saffron = Color(0xFFF2B134);

void toast(BuildContext c, String text) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(text)));

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_KEY'),
  );
  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: saffron, brightness: Brightness.dark)
          .copyWith(primary: saffron, onPrimary: ink, surface: ink),
      scaffoldBackgroundColor: ink,
      inputDecorationTheme: const InputDecorationTheme(
          filled: true, fillColor: panel, border: OutlineInputBorder(borderSide: BorderSide.none)),
    ),
    home: StreamBuilder(
      stream: db.auth.onAuthStateChange,
      builder: (_, __) => db.auth.currentSession == null ? const AuthPage() : const HomePage(),
    ),
  ));
}
