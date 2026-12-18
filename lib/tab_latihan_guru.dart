import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_detail_soal_guru.dart';
import 'komponen.dart';
import 'repo.dart';

// Tab Latihan GURU: guru hanya bisa MELIHAT soal (tanpa kunci jawaban)
class TabLatihanGuru extends StatefulWidget {
  const TabLatihanGuru({super.key});

  @override
  State<TabLatihanGuru> createState() => _TabLatihanGuruState();
}

class _TabLatihanGuruState extends State<TabLatihanGuru> {
  // State: topik terpilih dan filter tingkat (0 = semua tingkat)
  String _topik = '';
  int _tingkat = 0;

  @override
  void initState() {
    super.initState();
    final List<String> daftar = Repo.namaTopik();
    if (daftar.contains('Pecahan')) {
      _topik = 'Pecahan';
    } else if (daftar.isNotEmpty) {
      _topik = daftar.first;
    }
  }

  // Soal pada topik terpilih, sesuai filter tingkat
  List<Baris> _soalTampil() {
    final List<Baris> hasil = <Baris>[];
    for (int t = 1; t <= Repo.jumlahTingkat; t++) {
      if (_tingkat == 0 || _tingkat == t) {
        hasil.addAll(Repo.soalDi(_topik, t));
      }
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Db.i,
      builder: (context, _) {
        final List<String> daftarTopik = Repo.namaTopik();
        final List<Baris> soal = _soalTampil();

        return Column(
          children: [
            const HeaderHalaman(
              judul: 'Latihan Soal',
              subjudul: 'Hanya lihat soal',
              tombolKembali: false,
            ),
            Expanded(
              child: KartuPutih(
                child: Column(
                  children: [
                    // Dropdown pilih topik
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F4FC),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        underline: const SizedBox(),
                        value: daftarTopik.contains(_topik) ? _topik : null,
                        hint: const Text('Pilih topik'),
                        items: daftarTopik
                            .map((t) => DropdownMenuItem<String>(
                                  value: t,
                                  child: Text('Topik: $t'),
                                ))
                            .toList(),
                        onChanged: (nilai) {
                          setState(() {
                            _topik = nilai ?? _topik;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Banner mode guru
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Tema.kuning,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'Mode guru: soal tanpa kunci, tidak bisa dikerjakan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Tema.navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TabPil(
                      daftar: const ['Semua', 'Tingkat 1', 'Tingkat 2', 'Tingkat 3'],
                      indeks: _tingkat,
                      onTap: (i) {
                        setState(() {
                          _tingkat = i;
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: soal.isEmpty
                          ? const TampilanKosong('Belum ada soal pada pilihan ini')
                          : ListView.builder(
                              itemCount: soal.length,
                              itemBuilder: (context, i) => _kartuSoal(soal[i], i + 1),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Satu kartu soal: nomor + pertanyaan, lencana tipe dan tingkat
  Widget _kartuSoal(Baris soal, int nomor) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HalamanDetailSoalGuru(soal: soal, nomor: nomor),
          ),
        );
      },
      child: Container(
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
                  Text(
                    '$nomor. ${soal['pertanyaan']}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Tema.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Lencana(soal['tipe'] ?? ''),
                      const SizedBox(width: 6),
                      Lencana('Tingkat ${soal['tingkat']}', warna: Tema.kuning),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Tema.navy),
          ],
        ),
      ),
    );
  }
}
