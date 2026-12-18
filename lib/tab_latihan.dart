import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_pilihan_soal.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Tab Latihan: pilih topik latihan soal
class TabLatihan extends StatefulWidget {
  const TabLatihan({super.key});

  @override
  State<TabLatihan> createState() => _TabLatihanState();
}

class _TabLatihanState extends State<TabLatihan> {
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
              judul: 'Latihan Soal',
              subjudul: 'Pilih topik latihan',
              tombolKembali: false,
            ),
            Expanded(
              child: KartuPutih(
                child: Column(
                  children: [
                    KotakCari(
                      hint: 'Cari topik latihan',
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
                                  keterangan: Repo.infoLatihan(Sesi.nomor, nama),
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            HalamanPilihanSoal(topik: nama),
                                      ),
                                    );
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
