import 'package:flutter/material.dart';

import 'db.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Tab Siswa GURU: data siswa kelas yang diampu beserta nilainya
class TabSiswaGuru extends StatefulWidget {
  const TabSiswaGuru({super.key});

  @override
  State<TabSiswaGuru> createState() => _TabSiswaGuruState();
}

class _TabSiswaGuruState extends State<TabSiswaGuru> {
  static const String _semua = 'Semua kelas';

  final TextEditingController _cari = TextEditingController();

  // State: kelas terpilih dan siswa yang kartunya sedang terbuka (diperluas)
  String _kelas = _semua;
  final Set<String> _terbuka = <String>{};

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Siswa sesuai kelas dan kata kunci pencarian (nama atau NISN)
  List<Baris> _siswaTampil() {
    final List<Baris> data = _kelas == _semua
        ? Repo.siswaDiKelasKelas(Sesi.kelasDiampu)
        : Repo.siswaDiKelas(_kelas);
    final String q = _cari.text.trim().toLowerCase();
    final List<Baris> hasil = data.where((s) {
      return (s['nama'] ?? '').toLowerCase().contains(q) ||
          (s['nisn_nip'] ?? '').toLowerCase().contains(q);
    }).toList();
    hasil.sort((a, b) => (a['nama'] ?? '').compareTo(b['nama'] ?? ''));
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Db.i,
      builder: (context, _) {
        final List<Baris> siswa = _siswaTampil();
        final List<String> pilihan = <String>[_semua, ...Sesi.kelasDiampu];

        return Column(
          children: [
            const HeaderHalaman(
              judul: 'Data Siswa & Nilai',
              subjudul: 'Semua siswa kelas yang saya ampu',
              tombolKembali: false,
            ),
            // Filter kelas + pencarian
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: DropdownButton<String>(
                      underline: const SizedBox(),
                      value: pilihan.contains(_kelas) ? _kelas : _semua,
                      items: pilihan
                          .map((k) => DropdownMenuItem<String>(
                                value: k,
                                child: Text(k == _semua ? k : 'Kelas $k'),
                              ))
                          .toList(),
                      onChanged: (nilai) {
                        setState(() {
                          _kelas = nilai ?? _semua;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: KotakCari(
                      hint: 'Nama / NISN',
                      controller: _cari,
                      onChanged: (teks) {
                        setState(() {});
                      },
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: KartuPutih(
                padding: 10,
                child: siswa.isEmpty
                    ? const TampilanKosong('Tidak ada siswa yang cocok')
                    : ListView.builder(
                        itemCount: siswa.length,
                        itemBuilder: (context, i) => _kartuSiswa(siswa[i]),
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Satu kartu siswa; diketuk untuk membuka/menutup rincian nilai
  Widget _kartuSiswa(Baris s) {
    final String nisn = s['nisn_nip'] ?? '';
    final bool terbuka = _terbuka.contains(nisn);
    final int rata = Repo.rataSiswa(nisn);
    final String nama = s['nama'] ?? '';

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
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                if (terbuka) {
                  _terbuka.remove(nisn);
                } else {
                  _terbuka.add(nisn);
                }
              });
            },
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: terbuka ? Tema.ungu : Tema.mint,
                  child: Text(
                    nama.isEmpty ? '?' : nama[0].toUpperCase(),
                    style: const TextStyle(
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
                        nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Tema.navy,
                        ),
                      ),
                      Text(
                        'NISN $nisn · ${s['kelas']}',
                        style: const TextStyle(fontSize: 10, color: Tema.abu),
                      ),
                    ],
                  ),
                ),
                // Kartu tertutup: tampilkan kelas dan rata-rata
                if (!terbuka)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Lencana(s['kelas'] ?? '', warna: Tema.kuning),
                      const SizedBox(height: 2),
                      Text(
                        rata == 0 ? 'Belum ada nilai' : 'Rata-rata $rata',
                        style: const TextStyle(fontSize: 10, color: Tema.navy),
                      ),
                    ],
                  ),
                Icon(
                  terbuka ? Icons.expand_less : Icons.expand_more,
                  color: Tema.navy,
                ),
              ],
            ),
          ),
          if (terbuka) _rincianNilai(nisn, rata),
        ],
      ),
    );
  }

  // Rincian: per topik yang sudah dikerjakan, tiga bar skor tingkat, rata-rata
  Widget _rincianNilai(String nisn, int rata) {
    final List<String> topikDikerjakan =
        Repo.namaTopik().where((t) => Repo.pernahMengerjakan(nisn, t)).toList();

    if (topikDikerjakan.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 12),
        child: Text(
          'Belum ada latihan yang dikerjakan.',
          style: TextStyle(fontSize: 12, color: Tema.abu),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...topikDikerjakan.map((t) => _blokTopik(nisn, t)),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rata-rata',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Tema.teal,
                ),
              ),
              Text(
                '$rata',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Tema.teal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _blokTopik(String nisn, String topik) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            topik,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
          const SizedBox(height: 4),
          ...List.generate(Repo.jumlahTingkat, (i) {
            final int tingkat = i + 1;
            final int? skor = Repo.skorTerbaik(nisn, topik, tingkat);
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 62,
                    child: Text(
                      'Tingkat $tingkat',
                      style: const TextStyle(fontSize: 11, color: Tema.navy),
                    ),
                  ),
                  Expanded(child: BarProgres(nilai: (skor ?? 0) / 100)),
                  SizedBox(
                    width: 32,
                    child: Text(
                      skor == null ? '-' : '$skor',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 11, color: Tema.navy),
                    ),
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
