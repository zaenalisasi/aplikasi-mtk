import 'package:flutter/material.dart';

import 'db.dart';
import 'komponen.dart';
import 'repo.dart';

// Satu baris tabel nilai: siswa, kelas, materi, skor
class _BarisNilai {
  final String nama;
  final String kelas;
  final String materi;
  final int? skor; // null = belum ada nilai

  const _BarisNilai(this.nama, this.kelas, this.materi, this.skor);
}

// Halaman Nilai Semua Siswa (khusus lihat, akses admin)
class HalamanNilaiAdmin extends StatefulWidget {
  const HalamanNilaiAdmin({super.key, this.sebagaiTab = false});

  // true bila dipakai sebagai tab di menu bawah Admin (tanpa tombol kembali)
  final bool sebagaiTab;

  @override
  State<HalamanNilaiAdmin> createState() => _HalamanNilaiAdminState();
}

class _HalamanNilaiAdminState extends State<HalamanNilaiAdmin> {
  final TextEditingController _cari = TextEditingController();

  // State: filter
  String _kelas = 'Semua';
  String _topik = 'Semua';

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Susun baris tabel: satu baris per siswa x topik yang pernah dikerjakan
  List<_BarisNilai> _susun() {
    final String q = _cari.text.toLowerCase();
    final List<Baris> siswa = Repo.pengguna('siswa').where((s) {
      if (_kelas != 'Semua' && s['kelas'] != _kelas) {
        return false;
      }
      return (s['nama'] ?? '').toLowerCase().contains(q);
    }).toList();
    siswa.sort((a, b) => (a['nama'] ?? '').compareTo(b['nama'] ?? ''));

    final List<_BarisNilai> hasil = <_BarisNilai>[];
    for (final Baris s in siswa) {
      final String nisn = s['nisn_nip'] ?? '';
      final String nama = s['nama'] ?? '';
      final String kelas = s['kelas'] ?? '';
      if (_topik == 'Semua') {
        // Rata-rata keseluruhan siswa
        final bool ada = Repo.nilaiSiswa(nisn).isNotEmpty;
        hasil.add(_BarisNilai(nama, kelas, 'Semua', ada ? Repo.rataSiswa(nisn) : null));
      } else if (Repo.pernahMengerjakan(nisn, _topik)) {
        hasil.add(_BarisNilai(nama, kelas, _topik, Repo.rataTopik(nisn, _topik)));
      }
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    return PembungkusHalaman(
      sebagaiTab: widget.sebagaiTab,
      child: ListenableBuilder(
            listenable: Db.i,
            builder: (context, _) {
              final List<_BarisNilai> data = _susun();
              return Column(
                children: [
                  HeaderHalaman(
                    judul: 'Nilai Semua Siswa',
                    subjudul: 'Hanya dilihat, tidak diubah',
                    tombolKembali: !widget.sebagaiTab,
                  ),
                  Expanded(
                    child: KartuPutih(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _dropdown(
                                  _kelas,
                                  ['Semua', ...Repo.namaKelas()],
                                  'Kelas',
                                  (v) {
                                    setState(() {
                                      _kelas = v;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _dropdown(
                                  _topik,
                                  ['Semua', ...Repo.namaTopik()],
                                  'Materi',
                                  (v) {
                                    setState(() {
                                      _topik = v;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          KotakCari(
                            hint: 'Cari siswa',
                            controller: _cari,
                            onChanged: (teks) {
                              setState(() {});
                            },
                          ),
                          const SizedBox(height: 10),
                          _kepalaTabel(),
                          const SizedBox(height: 6),
                          Expanded(
                            child: data.isEmpty
                                ? const TampilanKosong('Belum ada nilai yang cocok')
                                : ListView.builder(
                                    itemCount: data.length,
                                    itemBuilder: (context, i) => _baris(data[i]),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
      ),
    );
  }

  // Dropdown filter dengan awalan label (misalnya "Kelas: Semua")
  Widget _dropdown(
    String nilai,
    List<String> opsi,
    String label,
    ValueChanged<String> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4FC),
        borderRadius: BorderRadius.circular(22),
      ),
      child: DropdownButton<String>(
        isExpanded: true,
        underline: const SizedBox(),
        value: nilai,
        style: const TextStyle(fontSize: 12, color: Tema.navy),
        items: opsi
            .map((o) => DropdownMenuItem<String>(value: o, child: Text('$label: $o')))
            .toList(),
        onChanged: (v) {
          if (v != null) {
            onChanged(v);
          }
        },
      ),
    );
  }

  // Judul kolom tabel
  Widget _kepalaTabel() {
    const TextStyle gaya = TextStyle(fontSize: 11, color: Tema.abu);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Tema.unguMuda,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Expanded(flex: 4, child: Text('Siswa', style: gaya)),
          Expanded(flex: 1, child: Text('Kelas', style: gaya)),
          Expanded(flex: 3, child: Text('Materi', style: gaya)),
          SizedBox(width: 36, child: Text('Skor', textAlign: TextAlign.right, style: gaya)),
        ],
      ),
    );
  }

  // Satu baris data; skor di bawah batas lulus berwarna merah
  Widget _baris(_BarisNilai b) {
    final int? skor = b.skor;
    final bool rendah = skor != null && skor < Repo.batasLulus;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              b.nama,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Tema.navy,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(b.kelas, style: const TextStyle(fontSize: 12, color: Tema.abu)),
          ),
          Expanded(
            flex: 3,
            child: Text(b.materi, style: const TextStyle(fontSize: 12, color: Tema.navy)),
          ),
          SizedBox(
            width: 36,
            child: Text(
              skor == null ? '-' : '$skor',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: rendah ? Tema.merah : Tema.teal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
