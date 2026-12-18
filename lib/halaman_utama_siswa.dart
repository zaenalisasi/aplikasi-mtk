import 'package:flutter/material.dart';

import 'komponen.dart';
import 'tab_beranda.dart';
import 'tab_latihan.dart';
import 'tab_materi.dart';
import 'tab_nilai.dart';
import 'tab_profil.dart';

// Halaman utama SISWA dengan 5 tab: Beranda, Materi, Latihan, Nilai, Profil.
// StatefulWidget karena tab yang aktif berubah.
class HalamanUtamaSiswa extends StatefulWidget {
  const HalamanUtamaSiswa({super.key});

  @override
  State<HalamanUtamaSiswa> createState() => _HalamanUtamaSiswaState();
}

class _HalamanUtamaSiswaState extends State<HalamanUtamaSiswa> {
  // State: nomor tab yang sedang tampil
  int _tab = 0;

  void _pindah(int indeks) {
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
                    TabBeranda(pindahTab: _pindah),
                    const TabMateri(),
                    const TabLatihan(),
                    const TabNilai(),
                    const TabProfil(),
                  ],
                ),
              ),
              BarNavigasi(
                indeks: _tab,
                onTap: _pindah,
                huruf: const ['B', 'M', 'L', 'N', 'P'],
                label: const ['Beranda', 'Materi', 'Latihan', 'Nilai', 'Profil'],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
