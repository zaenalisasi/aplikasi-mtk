import 'package:flutter/material.dart';

import 'db.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Informasi / pengumuman untuk siswa dan guru.
// Tab "Terbaru" = belum lewat jam selesai, tab "Sudah ada" = sudah lewat.
class HalamanInformasi extends StatefulWidget {
  const HalamanInformasi({super.key});

  @override
  State<HalamanInformasi> createState() => _HalamanInformasiState();
}

class _HalamanInformasiState extends State<HalamanInformasi> {
  // State: tab yang dipilih (0 = Terbaru, 1 = Sudah ada)
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              const HeaderHalaman(
                judul: 'Informasi',
                subjudul: 'Pengumuman dari sekolah dan admin',
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: Db.i,
                  builder: (context, _) {
                    final bool lewat = _tab == 1;
                    final List<Baris> data = Repo.informasiUntuk(Sesi.peran)
                        .where((i) => Repo.kedaluwarsa(i) == lewat)
                        .toList();
                    // Terbaru: yang paling dekat dulu. Sudah ada: yang paling baru lewat dulu.
                    data.sort((a, b) {
                      final String ka = '${a['tanggal']} ${a['jam_mulai']}';
                      final String kb = '${b['tanggal']} ${b['jam_mulai']}';
                      return lewat ? kb.compareTo(ka) : ka.compareTo(kb);
                    });

                    return KartuPutih(
                      child: Column(
                        children: [
                          TabPil(
                            daftar: const ['Terbaru', 'Sudah ada'],
                            indeks: _tab,
                            onTap: (i) {
                              setState(() {
                                _tab = i;
                              });
                            },
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: data.isEmpty
                                ? const TampilanKosong('Belum ada informasi')
                                : ListView(
                                    children: [
                                      ...data.map(_kartuInfo),
                                      _catatan(),
                                    ],
                                  ),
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

  Widget _kartuInfo(Baris i) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4FC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Lencana(i['untuk'] ?? 'Semua'),
              Text(
                '${i['jam_mulai']} – ${i['jam_selesai']}',
                style: const TextStyle(fontSize: 11, color: Tema.abu),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            i['judul'] ?? '',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            i['isi'] ?? '',
            style: const TextStyle(fontSize: 12, color: Tema.navy),
          ),
          const SizedBox(height: 6),
          Text(
            Repo.tanggalIndo(i['tanggal'] ?? ''),
            style: const TextStyle(fontSize: 10, color: Tema.abu),
          ),
          Text(
            'Berlaku sampai ${i['jam_selesai']}',
            style: const TextStyle(fontSize: 10, color: Tema.teal),
          ),
        ],
      ),
    );
  }

  // Catatan kuning di bawah daftar
  Widget _catatan() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Tema.kuning,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text(
        'Setelah jam selesai lewat, informasi pindah otomatis ke tab Sudah ada.',
        style: TextStyle(fontSize: 11, color: Tema.navy),
      ),
    );
  }
}
