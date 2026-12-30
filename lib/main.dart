import 'package:flutter/material.dart';
import 'home_page.dart';

void main() {
  runApp(const KertajayaApp());
}

class KertajayaApp extends StatelessWidget {
  const KertajayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PEMESANAN MAKANANA KA KERTAJAYA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1565C0),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}