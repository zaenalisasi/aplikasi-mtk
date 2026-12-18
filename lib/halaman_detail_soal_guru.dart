import 'package:flutter/material.dart';

import 'db.dart';
import 'komponen.dart';
import 'repo.dart';

// Detail satu soal untuk GURU. Kunci jawaban sengaja TIDAK ditampilkan.
class HalamanDetailSoalGuru extends StatelessWidget {
  const HalamanDetailSoalGuru({super.key, required this.soal, required this.nomor});

  // Baris soal dari tabel "soal" dan nomor urut di daftar
  final Baris soal;
  final int nomor;

  @override
  Widget build(BuildContext context) {
    final String pertanyaan = soal['pertanyaan'] ?? '';
    final PecahanSoal? pecahan = Repo.bacaPecahan(pertanyaan);

    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              const HeaderHalaman(
                judul: 'Latihan Soal',
                subjudul: 'Detail soal (tanpa kunci)',
              ),
              Expanded(
                child: KartuPutih(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Soal $nomor · Tingkat ${soal['tingkat']}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Tema.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Lencana(soal['topik'] ?? '', warna: Tema.unguMuda),
                            const SizedBox(width: 6),
                            Lencana(soal['tipe'] ?? ''),
                            const SizedBox(width: 6),
                            Lencana('Tingkat ${soal['tingkat']}', warna: Tema.kuning),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Tema.unguMuda,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: pecahan == null
                              ? _soalBiasa(pertanyaan)
                              : _soalPecahan(pecahan),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1EFF8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Jawaban dan kolom isian tidak ditampilkan untuk guru',
                            style: TextStyle(fontSize: 11, color: Tema.abu),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TombolBiru(
                          teks: 'Kembali',
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Soal cerita / isian biasa: tampilkan teks pertanyaan
  Widget _soalBiasa(String pertanyaan) {
    return Text(
      pertanyaan,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Tema.navy,
      ),
    );
  }

  // Soal pecahan: teks besar + gambar kotak pembantu
  Widget _soalPecahan(PecahanSoal p) {
    final String tanda = p.kurang ? '−' : '+';
    return Column(
      children: [
        const Text(
          'Hitunglah hasil dari:',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Tema.navy),
        ),
        const SizedBox(height: 6),
        Text(
          '${p.a}/${p.b} $tanda ${p.c}/${p.b}',
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            fontStyle: FontStyle.italic,
            color: Tema.navy,
          ),
        ),
        const SizedBox(height: 10),
        KotakPecahan(total: p.b, isi: p.a),
        KotakPecahan(
          total: p.b,
          isi: p.c,
          // Penjumlahan: kotak kedua mulai setelah kotak pertama.
          // Pengurangan: kotak yang dikurangi ada di ujung kanan bagian pertama.
          mulai: p.kurang ? p.a - p.c : p.a,
          warna: Tema.pink,
        ),
        const SizedBox(height: 8),
        const Text('Gambar membantu menghitung', style: TextStyle(fontSize: 11)),
      ],
    );
  }
}
