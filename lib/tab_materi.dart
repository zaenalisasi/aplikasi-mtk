import 'package:flutter/material.dart';

import 'db.dart';
import 'komponen.dart';
import 'navigasi_siswa.dart';
import 'repo.dart';

// Tab Materi: daftar topik. Dipakai oleh Siswa dan Guru (tidak memakai data siswa).
class TabMateri extends StatefulWidget {
  const TabMateri({super.key});

  @override
  State<TabMateri> createState() => _TabMateriState();
}

class _TabMateriState extends State<TabMateri> {
  final TextEditingController _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Db.i,
      builder: (context, _) {
        final String q = _cari.text.toLowerCase();
        final List<Baris> data = Repo.topik()
            .where((t) => (t['nama'] ?? '').toLowerCase().contains(q))
            .toList();

        return Column(
          children: [
            const HeaderHalaman(
              judul: 'Materi',
              subjudul: 'Kelas 4 · Semester 1',
              tombolKembali: false,
            ),
            Expanded(
              child: KartuPutih(
                child: Column(
                  children: [
                    KotakCari(
                      hint: 'Cari topik materi',
                      controller: _cari,
                      onChanged: (teks) {
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: data.isEmpty
                          ? const TampilanKosong('Topik tidak ditemukan')
                          : ListView.builder(
                              itemCount: data.length,
                              itemBuilder: (context, i) {
                                final Baris t = data[i];
                                final String nama = t['nama'] ?? '';
                                return BarisItem(
                                  simbol: t['simbol'] ?? '',
                                  warna: Repo.warnaHex(t['warna'] ?? ''),
                                  judul: nama,
                                  keterangan: '${t['kategori']} kategori',
                                  onTap: () {
                                    bukaMateri(context, nama);
                                  },
                                );
                              },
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
}
