import 'package:flutter/material.dart';

import 'halaman_muat.dart';
import 'komponen.dart';

// main.dart: titik awal aplikasi, mengatur tema dan halaman pertama
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Matematika Kelas 4',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Tema.biru),
        scaffoldBackgroundColor: Colors.white,
      ),
      // Halaman pertama: memuat database, lalu Welcome
      home: const HalamanMuat(),
    );
  }
}
