import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_soal.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Pilihan tingkat latihan (Tingkat 1-3) untuk satu topik.
// StatefulWidget karena kartu bisa dibuka/ditutup (accordion).
class HalamanPilihanSoal extends StatefulWidget {
  const HalamanPilihanSoal({super.key, required this.topik});

  final String topik;

  @override
  State<HalamanPilihanSoal> createState() => _HalamanPilihanSoalState();
}

class _HalamanPilihanSoalState extends State<HalamanPilihanSoal> {
  // State: tingkat yang sedang diperluas (0 = tidak ada)
  int _diperluas = 0;

  void _kerjakan(int tingkat) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanSoal(topik: widget.topik, tingkat: tingkat),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              HeaderHalaman(judul: 'Latihan Soal', subjudul: widget.topik),
              Expanded(
                // Data berubah setelah mengerjakan soal -> bangun ulang otomatis
                child: ListenableBuilder(
                  listenable: Db.i,
                  builder: (context, _) {
                    return KartuPutih(
                      child: ListView(
                        children: [
                          _kartuTingkat(1),
                          _kartuTingkat(2),
                          _kartuTingkat(3),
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

  Widget _kartuTingkat(int tingkat) {
    final String nisn = Sesi.nomor;
    final List<Baris> soal = Repo.soalDi(widget.topik, tingkat);
    final bool terbuka = Repo.tingkatTerbuka(nisn, widget.topik, tingkat);
    final int? skor = Repo.skorTerbaik(nisn, widget.topik, tingkat);
    final bool lulus = Repo.tingkatLulus(nisn, widget.topik, tingkat);
    final List<Baris> percobaan = Repo.percobaan(nisn, widget.topik, tingkat);
    final String jenis = soal.isEmpty ? 'Isian' : (soal.first['tipe'] ?? 'Isian');
    final bool dibuka = _diperluas == tingkat && percobaan.isNotEmpty;

    // Teks tombol sesuai status
    String teksTombol = 'Kerjakan';
    if (percobaan.isNotEmpty) {
      teksTombol = lulus ? 'Kerjakan ulang' : 'Lanjutkan latihan';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: terbuka ? Colors.white : const Color(0xFFF1EFF8),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris judul tingkat (ketuk untuk memperluas)
          GestureDetector(
            onTap: () {
              if (percobaan.isEmpty) {
                return;
              }
              setState(() {
                _diperluas = _diperluas == tingkat ? 0 : tingkat;
              });
            },
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: terbuka ? Tema.mint : const Color(0xFFDDD9EA),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '$tingkat',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Tema.navy,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tingkat $tingkat',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Tema.navy,
                        ),
                      ),
                      Text(
                        '$jenis · ${soal.length} soal',
                        style: const TextStyle(fontSize: 11, color: Tema.abu),
                      ),
                    ],
                  ),
                ),
                if (!terbuka)
                  const Icon(Icons.lock, color: Tema.abu)
                else if (skor != null)
                  Lencana(
                    lulus ? 'Selesai · Skor $skor' : 'Skor $skor',
                    warna: lulus ? Tema.mint : Tema.kuning,
                  ),
                if (percobaan.isNotEmpty)
                  Icon(
                    dibuka ? Icons.expand_less : Icons.expand_more,
                    color: Tema.navy,
                  ),
              ],
            ),
          ),
          if (!terbuka)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Selesaikan Tingkat ${tingkat - 1} dengan nilai cukup '
                '(minimal ${Repo.batasLulus}) untuk membuka tingkat ini.',
                style: const TextStyle(fontSize: 11, color: Tema.abu),
              ),
            ),
          // Detail percobaan terakhir per soal
          if (dibuka) _detailPercobaan(percobaan.last),
          if (terbuka && soal.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: TombolBiru(
                teks: teksTombol,
                onTap: () {
                  _kerjakan(tingkat);
                },
              ),
            ),
          if (terbuka && soal.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Soal belum tersedia.',
                style: TextStyle(fontSize: 11, color: Tema.abu),
              ),
            ),
        ],
      ),
    );
  }

  // Hasil percobaan terakhir: tiap soal dengan tanda benar/salah
  Widget _detailPercobaan(Baris nilai) {
    final List<String> bagian = (nilai['detail'] ?? '')
        .split(';')
        .where((e) => e.isNotEmpty)
        .toList();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4FC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Percobaan ke-${nilai['percobaan']} · Skor ${nilai['skor']} '
            '(${nilai['benar']}/${nilai['total']} benar)',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Tema.navy,
            ),
          ),
          const SizedBox(height: 6),
          ...List.generate(bagian.length, (i) {
            final List<String> pasangan = bagian[i].split(':');
            final String idSoal = pasangan.first;
            final bool benar = pasangan.length > 1 && pasangan[1] == '1';
            final String tanya = Db.i.satu('soal', idSoal)?['pertanyaan'] ?? idSoal;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Text(
                    'Soal ${i + 1}',
                    style: const TextStyle(fontSize: 11, color: Tema.abu),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      tanya,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: Tema.navy),
                    ),
                  ),
                  Icon(
                    benar ? Icons.check_circle : Icons.cancel,
                    size: 18,
                    color: benar ? Tema.teal : Tema.merah,
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
