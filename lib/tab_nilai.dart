import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_nilai_rinci.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Tab Nilai: rata-rata keseluruhan dan rata-rata per topik
class TabNilai extends StatefulWidget {
  const TabNilai({super.key});

  @override
  State<TabNilai> createState() => _TabNilaiState();
}

class _TabNilaiState extends State<TabNilai> {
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
              judul: 'Nilai Saya',
              subjudul: 'Per tingkat dan rata-rata',
              tombolKembali: false,
            ),
            Expanded(
              child: KartuPutih(
                child: Column(
                  children: [
                    KotakCari(
                      hint: 'Contoh: Perkalian',
                      controller: _cari,
                      onChanged: (teks) {
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    // Kartu mint: rata-rata keseluruhan
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Tema.mint,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Rata-rata keseluruhan',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Tema.navy,
                            ),
                          ),
                          Text(
                            '${Repo.rataSiswa(Sesi.nomor)}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Tema.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: data.isEmpty
                          ? const TampilanKosong('Topik tidak ditemukan')
                          : ListView.builder(
                              itemCount: data.length,
                              itemBuilder: (context, i) => _barisNilai(data[i]),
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

  Widget _barisNilai(Baris t) {
    final String nama = t['nama'] ?? '';
    final bool sudah = Repo.pernahMengerjakan(Sesi.nomor, nama);
    return BarisItem(
      simbol: t['simbol'] ?? '',
      warna: Repo.warnaHex(t['warna'] ?? ''),
      judul: nama,
      keterangan: sudah
          ? 'Rata-rata ${Repo.rataTopik(Sesi.nomor, nama)}'
          : 'Belum dikerjakan',
      panah: false,
      kanan: Container(
        width: 48,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Tema.unguMuda,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          sudah ? '${Repo.rataTopik(Sesi.nomor, nama)}' : '-',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Tema.navy,
          ),
        ),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => HalamanNilaiRinci(topik: nama)),
        );
      },
    );
  }
}
