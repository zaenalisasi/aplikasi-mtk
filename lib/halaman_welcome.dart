import 'package:flutter/material.dart';

import 'halaman_login.dart';
import 'komponen.dart';

// HALAMAN 1: Welcome (3 slide) - StatefulWidget karena slide bisa berpindah
class HalamanWelcome extends StatefulWidget {
  const HalamanWelcome({super.key});

  @override
  State<HalamanWelcome> createState() => _HalamanWelcomeState();
}

class _HalamanWelcomeState extends State<HalamanWelcome> {
  final PageController _pc = PageController();

  // State: slide yang sedang tampil
  int _slide = 0;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _lanjut() {
    if (_slide < 2) {
      _pc.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _keLogin();
    }
  }

  void _keLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HalamanLogin()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _keLogin,
                  child: const Text(
                    'Lewati',
                    style: TextStyle(color: Tema.navy),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pc,
                  onPageChanged: (i) {
                    setState(() {
                      _slide = i;
                    });
                  },
                  children: [
                    _slide1(),
                    _slide2(),
                    _slide3(),
                  ],
                ),
              ),
              // Titik indikator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  return Container(
                    width: i == _slide ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _slide ? Tema.navy : Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: TombolBiru(
                  teks: _slide == 2 ? 'Mulai' : 'Lanjut',
                  onTap: _lanjut,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Slide 1: logo + nama aplikasi
  Widget _slide1() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 160,
          height: 160,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const Text(
            'π',
            style: TextStyle(
              fontSize: 80,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Matematika Kelas 4',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Tema.navy,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'SDN Lerep 04 · Semester 1',
          style: TextStyle(fontSize: 12, color: Tema.navy),
        ),
      ],
    );
  }

  // Slide 2: ilustrasi kotak + penjelasan
  Widget _slide2() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 170,
          height: 170,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KotakPecahan(total: 3, isi: 1, warna: Tema.kuning),
              KotakPecahan(total: 3, isi: 2, warna: Tema.mint),
              KotakPecahan(total: 3, isi: 3, warna: Tema.pink),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _kartuTeks(
          'Belajar Matematika\nJadi Menyenangkan',
          'Aplikasi belajar Matematika untuk siswa Kelas 4 SDN Lerep 04, '
              'lengkap dengan langkah dan kata motivasi.',
        ),
      ],
    );
  }

  // Slide 3: bintang + penjelasan
  Widget _slide3() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _kartuTeks(
          'Latihan Bertahap\ndan Apresiasi',
          'Selesaikan tiap tingkat untuk membuka tingkat berikutnya.',
        ),
        const SizedBox(height: 24),
        Container(
          width: 170,
          height: 170,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.star, size: 110, color: Color(0xFFF5B800)),
        ),
      ],
    );
  }

  Widget _kartuTeks(String judul, String isi) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text(
            judul,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isi,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Tema.abu),
          ),
        ],
      ),
    );
  }
}
