import 'package:flutter/material.dart';

import 'komponen.dart';
import 'tab_beranda_guru.dart';
import 'tab_latihan_guru.dart';
import 'tab_materi.dart';
import 'tab_profil.dart';
import 'tab_siswa_guru.dart';

// Halaman utama GURU dengan 5 tab: Beranda, Materi, Latihan, Siswa, Profil.
// StatefulWidget karena tab yang aktif bisa berubah.
class HalamanUtamaGuru extends StatefulWidget {
  const HalamanUtamaGuru({super.key});

  @override
  State<HalamanUtamaGuru> createState() => _HalamanUtamaGuruState();
}

class _HalamanUtamaGuruState extends State<HalamanUtamaGuru> {
  // State: nomor tab yang sedang aktif (0 = Beranda)
  int _tab = 0;

  // Dipanggil oleh tab Beranda untuk pindah ke tab lain
  void _pindahTab(int indeks) {
    setState(() {
      _tab = indeks;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              // IndexedStack: semua tab dibuat, hanya satu yang terlihat
              Expanded(
                child: IndexedStack(
                  index: _tab,
                  children: [
                    TabBerandaGuru(pindahTab: _pindahTab),
                    const TabMateri(),
                    const TabLatihanGuru(),
                    const TabSiswaGuru(),
                    const TabProfil(),
                  ],
                ),
              ),
              BarNavigasi(
                indeks: _tab,
                onTap: _pindahTab,
                huruf: const ['B', 'M', 'L', 'S', 'P'],
                label: const ['Beranda', 'Materi', 'Latihan', 'Siswa', 'Profil'],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
