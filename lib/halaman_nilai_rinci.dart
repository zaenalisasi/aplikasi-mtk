import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_riwayat.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Nilai rinci satu topik: rata-rata dan skor terbaik tiap tingkat
class HalamanNilaiRinci extends StatelessWidget {
  const HalamanNilaiRinci({super.key, required this.topik});

  final String topik;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              HeaderHalaman(judul: 'Nilai Saya', subjudul: topik),
              Expanded(
                child: ListenableBuilder(
                  listenable: Db.i,
                  builder: (context, _) {
                    final String nisn = Sesi.nomor;
                    final bool sudah = Repo.pernahMengerjakan(nisn, topik);
                    return KartuPutih(
                      child: ListView(
                        children: [
                          // Kartu mint: rata-rata topik
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Tema.mint,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Rata-rata $topik',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Tema.navy,
                                  ),
                                ),
                                Text(
                                  sudah ? '${Repo.rataTopik(nisn, topik)}' : '-',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Tema.navy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Skor terbaik per tingkat',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Tema.navy,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _kotakTingkat(context, 1),
                              _kotakTingkat(context, 2),
                              _kotakTingkat(context, 3),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Ketuk satu tingkat untuk melihat riwayat pengerjaan.',
                            style: TextStyle(fontSize: 11, color: Tema.abu),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kotakTingkat(BuildContext context, int tingkat) {
    final int? skor = Repo.skorTerbaik(Sesi.nomor, topik, tingkat);
    final int percobaan = Repo.percobaan(Sesi.nomor, topik, tingkat).length;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (percobaan == 0) {
            pesan(context, 'Tingkat $tingkat belum dikerjakan');
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HalamanRiwayat(topik: topik, tingkat: tingkat),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Tema.unguMuda,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                'Tingkat $tingkat',
                style: const TextStyle(fontSize: 10, color: Tema.abu),
              ),
              const SizedBox(height: 6),
              Text(
                skor == null ? '-' : '$skor',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Tema.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$percobaan percobaan',
                style: const TextStyle(fontSize: 9, color: Tema.abu),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
