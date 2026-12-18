import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_welcome.dart';
import 'komponen.dart';

// Layar pembuka: memuat data dari database (Google Sheets atau data contoh)
class HalamanMuat extends StatefulWidget {
  const HalamanMuat({super.key});

  @override
  State<HalamanMuat> createState() => _HalamanMuatState();
}

class _HalamanMuatState extends State<HalamanMuat> {
  @override
  void initState() {
    super.initState();
    _mulai();
  }

  Future<void> _mulai() async {
    await Db.i.muat();
    if (!mounted) {
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HalamanWelcome()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: LatarGradasi(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: Text(
                  'π',
                  style: TextStyle(
                    fontSize: 52,
                    fontWeight: FontWeight.bold,
                    color: Tema.navy,
                  ),
                ),
              ),
              SizedBox(height: 24),
              CircularProgressIndicator(color: Tema.navy),
              SizedBox(height: 12),
              Text(
                'Menghubungkan ke database...',
                style: TextStyle(color: Tema.navy, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
