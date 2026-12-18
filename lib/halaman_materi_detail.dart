import 'package:flutter/material.dart';

import 'db.dart';
import 'kalkulator_susun.dart';
import 'komponen.dart';
import 'repo.dart';

// Detail materi: belajar langkah demi langkah (StatefulWidget karena langkah berubah)
class HalamanMateriDetail extends StatefulWidget {
  const HalamanMateriDetail({super.key, required this.materi});

  /// Baris tabel materi yang dikirim dari halaman sebelumnya
  final Baris materi;

  @override
  State<HalamanMateriDetail> createState() => _HalamanMateriDetailState();
}

class _HalamanMateriDetailState extends State<HalamanMateriDetail> {
  // State: langkah yang sedang dibuka (mulai dari 0)
  int _langkah = 0;

  @override
  Widget build(BuildContext context) {
    final Baris m = widget.materi;
    final List<String> daftar = Repo.langkahMateri(m);

    if (daftar.isEmpty) {
      return Scaffold(
        body: LatarGradasi(
          child: SafeArea(
            child: Column(
              children: [
                HeaderHalaman(judul: m['judul'] ?? 'Materi'),
                const Expanded(
                  child: KartuPutih(child: TampilanKosong('Langkah materi belum diisi')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final int total = daftar.length;
    final int persen = (((_langkah + 1) / total) * 100).round();
    final PecahanSoal? gambar = Repo.bacaPecahan(m['contoh'] ?? '');

    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              HeaderHalaman(
                judul: m['judul'] ?? 'Materi',
                subjudul: 'Langkah ${_langkah + 1} dari $total',
              ),
              // Ringkasan progres belajar
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  'Langkah ${_langkah + 1} dari $total · Kamu sudah $persen%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Tema.navy,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kolomNomor(total),
                    Expanded(child: _kartuIsi(m, daftar, gambar)),
                  ],
                ),
              ),
              if (operasiUntukTopik(m['topik'] ?? '') >= 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TombolGaris(
                    teks: '🧮 Latihan Matematika Susun',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => HalamanKalkulatorSusun(
                            operasiAwal: operasiUntukTopik(m['topik'] ?? ''),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              _tombolBawah(total),
            ],
          ),
        ),
      ),
    );
  }

  // Kolom nomor langkah di kiri (bisa di-scroll jika banyak)
  Widget _kolomNomor(int total) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: SingleChildScrollView(
        child: Column(
          children: List.generate(total, (i) {
            final bool aktif = i == _langkah;
            final bool selesai = i < _langkah;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _langkah = i;
                });
              },
              child: Container(
                width: 40,
                height: 46,
                margin: const EdgeInsets.only(bottom: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: aktif
                      ? Tema.aktifNav
                      : selesai
                          ? Tema.mint
                          : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Tema.navy,
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  // Kartu isi langkah di kanan
  Widget _kartuIsi(Baris m, List<String> daftar, PecahanSoal? gambar) {
    return Container(
      margin: const EdgeInsets.only(right: 16, bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xF2FFFFFF),
        borderRadius: BorderRadius.circular(24),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Langkah ${_langkah + 1}',
              style: const TextStyle(fontSize: 11, color: Tema.teal),
            ),
            Text(
              daftar[_langkah],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Tema.navy,
              ),
            ),
            if (gambar != null) ...[
              const SizedBox(height: 10),
              // Gambar bantu: kotak pecahan
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Tema.unguMuda,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    KotakPecahan(total: gambar.b, isi: gambar.a),
                    KotakPecahan(
                      total: gambar.b,
                      isi: gambar.c,
                      mulai: gambar.kurang ? 0 : gambar.a,
                      warna: Tema.pink,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            // Kata motivasi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Tema.kuning,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Color(0xFFF5B800)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      m['motivasi'] ?? '',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Tema.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Contoh soal',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Tema.navy,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Tema.unguMuda, width: 2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    m['contoh'] ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Tema.navy,
                    ),
                  ),
                  Text(
                    m['ket_contoh'] ?? '',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 10, color: Tema.abu),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tombol Sebelumnya / Berikutnya / Selesai
  Widget _tombolBawah(int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Row(
        children: [
          if (_langkah > 0)
            Expanded(
              child: TombolGaris(
                teks: 'Sebelumnya',
                onTap: () {
                  setState(() {
                    _langkah--;
                  });
                },
              ),
            ),
          if (_langkah > 0) const SizedBox(width: 10),
          Expanded(
            child: TombolBiru(
              teks: _langkah == total - 1 ? 'Selesai' : 'Berikutnya',
              onTap: () {
                if (_langkah == total - 1) {
                  Navigator.pop(context);
                } else {
                  setState(() {
                    _langkah++;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
