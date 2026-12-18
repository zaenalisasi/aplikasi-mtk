import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_soal.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Riwayat pengerjaan satu topik dan satu tingkat
class HalamanRiwayat extends StatelessWidget {
  const HalamanRiwayat({super.key, required this.topik, required this.tingkat});

  final String topik;
  final int tingkat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              HeaderHalaman(
                judul: 'Riwayat Pengerjaan',
                subjudul: '$topik · Tingkat $tingkat',
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: Db.i,
                  builder: (context, _) {
                    // Percobaan terbaru ditampilkan paling atas
                    final List<Baris> daftar =
                        Repo.percobaan(Sesi.nomor, topik, tingkat).reversed.toList();
                    final int? terbaik = Repo.skorTerbaik(Sesi.nomor, topik, tingkat);

                    return KartuPutih(
                      child: Column(
                        children: [
                          // Kartu mint: nilai yang dipakai di halaman nilai
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Tema.mint,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Nilai di halaman nilai (skor terbaik)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Tema.navy,
                                    ),
                                  ),
                                ),
                                Text(
                                  terbaik == null ? '-' : '$terbaik',
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                    color: Tema.navy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: daftar.isEmpty
                                ? const TampilanKosong('Belum ada riwayat pengerjaan')
                                : ListView.builder(
                                    itemCount: daftar.length,
                                    itemBuilder: (context, i) =>
                                        _barisPercobaan(daftar[i], i == 0),
                                  ),
                          ),
                          const SizedBox(height: 8),
                          TombolBiru(
                            teks: 'Kerjakan ulang dari nomor 1',
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      HalamanSoal(topik: topik, tingkat: tingkat),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Mengulang selalu dimulai dari soal pertama.',
                            style: TextStyle(fontSize: 10, color: Tema.abu),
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

  Widget _barisPercobaan(Baris n, bool terbaru) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Percobaan ${n['percobaan']}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Tema.navy,
                      ),
                    ),
                    if (terbaru) const SizedBox(width: 8),
                    if (terbaru) const Lencana('Terbaru', warna: Tema.kuning),
                  ],
                ),
                Text(
                  Repo.waktuIndo(n['tanggal'] ?? ''),
                  style: const TextStyle(fontSize: 11, color: Tema.abu),
                ),
                Text(
                  '${n['benar']} dari ${n['total']} soal benar',
                  style: const TextStyle(fontSize: 11, color: Tema.abu),
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Tema.unguMuda,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${n['skor']}',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Tema.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
