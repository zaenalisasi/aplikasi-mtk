import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_informasi_admin.dart';
import 'tab_lainnya.dart';
import 'tab_soal_admin.dart';
import 'komponen.dart';
import 'repo.dart';

// Tab Beranda Admin: ringkasan jumlah data dan pintasan menu manajemen
class TabBerandaAdmin extends StatelessWidget {
  const TabBerandaAdmin({super.key, required this.pindahTab});

  // Dipanggil untuk pindah tab di halaman utama (1 = Kelas, 2 = Materi, 3 = Nilai, 4 = Pengguna)
  final ValueChanged<int> pindahTab;

  void _buka(BuildContext context, Widget halaman) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => halaman));
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder: tampilan otomatis diperbarui saat data Db berubah
    return ListenableBuilder(
      listenable: Db.i,
      builder: (context, _) {
        return SingleChildScrollView(
          child: Column(
            children: [
              // Judul + lonceng
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dashboard Admin',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Tema.navy,
                            ),
                          ),
                          Text(
                            'Kelola pengguna, materi, soal, dan informasi',
                            style: TextStyle(fontSize: 11, color: Tema.navy),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        _buka(context, const HalamanInformasiAdmin());
                      },
                      child: const Badge(
                        label: Text('1'),
                        child: Icon(Icons.notifications_none, color: Tema.navy),
                      ),
                    ),
                  ],
                ),
              ),
              // Tiga kartu statistik
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _kartuStatistik('${Repo.jumlahPeran('guru')}', 'Guru'),
                    const SizedBox(width: 10),
                    _kartuStatistik('${Repo.jumlahPeran('siswa')}', 'Siswa'),
                    const SizedBox(width: 10),
                    _kartuStatistik('${Repo.topik().length}', 'Topik'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Menu manajemen
              KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MANAJEMEN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Tema.navy,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.45,
                      children: [
                        _tile('U', 'Pengguna', 'Guru dan siswa', Tema.kuning, () {
                          pindahTab(4);
                        }),
                        _tile('M', 'Materi', 'Topik dan langkah', Tema.ungu, () {
                          pindahTab(2);
                        }),
                        _tile('Q', 'Soal', 'Per materi dan tingkat', Tema.pink, () {
                          _buka(context, const HalamanSoalAdmin());
                        }),
                        _tile('K', 'Kelas', 'Data kelas', Tema.mint, () {
                          pindahTab(1);
                        }),
                        _tile('N', 'Lihat Nilai', 'Semua siswa', Tema.biru, () {
                          pindahTab(3);
                        }),
                        _tile('i', 'Informasi', 'Pengumuman', Tema.kuning, () {
                          _buka(context, const HalamanInformasiAdmin());
                        }),
                      ],
                    ),
                  ],
                ),
              ),
              // Profil, keluar, dan status database
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TombolGaris(
                  teks: 'Profil, Keluar & Database',
                  onTap: () {
                    _buka(context, const TabLainnya());
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  // Kartu angka (misalnya "5 Guru")
  Widget _kartuStatistik(String angka, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              angka,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Tema.navy,
              ),
            ),
            Text(label, style: const TextStyle(fontSize: 11, color: Tema.abu)),
          ],
        ),
      ),
    );
  }

  // Satu kartu menu: huruf berwarna + judul + keterangan
  Widget _tile(
    String huruf,
    String judul,
    String ket,
    Color warna,
    VoidCallback aksi,
  ) {
    return GestureDetector(
      onTap: aksi,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F4FC),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            KotakIkon(simbol: huruf, warna: warna, ukuran: 38),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Tema.navy,
                  ),
                ),
                Text(
                  ket,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10, color: Tema.abu),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
