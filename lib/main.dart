import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

// Import sesuai struktur folder di sidebar kamu
// Perhatikan tambahan 'models/' di jalurnya
// Benar (sesuai struktur folder di sidebar kamu)
import 'models/providers/cart_provider.dart';
import 'models/screens/splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => CartProvider())],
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
      title: 'GoFood Mini',
      theme: ThemeData(
        // Menggunakan font modern agar mirip Gojek
        textTheme: GoogleFonts.poppinsTextTheme(),
        primarySwatch: Colors.green,
        useMaterial3: true,
      ),
      // Jalankan Splash Screen sebagai halaman pertama
      home: SplashScreen(),
    );
  }
}
