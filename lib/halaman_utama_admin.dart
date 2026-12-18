import 'package:flutter/material.dart';

import 'komponen.dart';
import 'tab_beranda_admin.dart';
import 'halaman_kelas.dart';
import 'halaman_nilai_admin.dart';
import 'tab_materi_admin.dart';
import 'tab_pengguna.dart';

// Halaman utama Admin: 5 tab (Beranda, Kelas, Materi, Nilai, Pengguna).
// Soal dan Informasi dibuka dari Beranda sebagai halaman terpisah.
// StatefulWidget karena tab yang aktif bisa berubah.
class HalamanUtamaAdmin extends StatefulWidget {
  const HalamanUtamaAdmin({super.key});

  @override
  State<HalamanUtamaAdmin> createState() => _HalamanUtamaAdminState();
}

class _HalamanUtamaAdminState extends State<HalamanUtamaAdmin> {
  // State: nomor tab yang sedang aktif
  int _tab = 0;

  void _pindah(int i) {
    setState(() {
      _tab = i;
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
                    TabBerandaAdmin(pindahTab: _pindah),
                    const HalamanKelas(sebagaiTab: true),
                    const TabMateriAdmin(),
                    const HalamanNilaiAdmin(sebagaiTab: true),
                    const TabPengguna(),
                  ],
                ),
              ),
              BarNavigasi(
                indeks: _tab,
                onTap: _pindah,
                huruf: const ['B', 'K', 'M', 'N', 'P'],
                label: const ['Beranda', 'Kelas', 'Materi', 'Nilai', 'Pengguna'],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
