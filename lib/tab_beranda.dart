import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_informasi.dart';
import 'halaman_pilihan_soal.dart';
import 'komponen.dart';
import 'navigasi_siswa.dart';
import 'repo.dart';
import 'sesi.dart';

// Tab Beranda siswa: sapaan, riwayat terakhir, daftar topik dengan progres
class TabBeranda extends StatefulWidget {
  const TabBeranda({super.key, this.pindahTab});

  /// Dipanggil untuk pindah tab (misalnya ke tab Latihan = 2)
  final ValueChanged<int>? pindahTab;

  @override
  State<TabBeranda> createState() => _TabBerandaState();
}

class _TabBerandaState extends State<TabBeranda> {
  final TextEditingController _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ListenableBuilder: tampilan dibangun ulang otomatis jika data Db berubah
    return ListenableBuilder(
      listenable: Db.i,
      builder: (context, _) {
        final String q = _cari.text.toLowerCase();
        final List<Baris> data = Repo.topik()
            .where((t) => (t['nama'] ?? '').toLowerCase().contains(q))
            .toList();
        final int jumlahInfo = Repo.informasiUntuk('siswa')
            .where((i) => !Repo.kedaluwarsa(i))
            .length;

        return Column(
          children: [
            _kartuSapaan(jumlahInfo),
            _bannerRiwayat(),
            const SizedBox(height: 10),
            Expanded(
              child: KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    KotakCari(
                      hint: 'Cari materi',
                      controller: _cari,
                      onChanged: (teks) {
                        setState(() {});
                      },
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'MATERI',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Tema.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: data.isEmpty
                          ? const TampilanKosong('Materi tidak ditemukan')
                          : ListView.builder(
                              itemCount: data.length,
                              itemBuilder: (context, i) => _barisTopik(data[i]),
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

  // Kartu putih: inisial, sapaan, lonceng informasi
  Widget _kartuSapaan(int jumlahInfo) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Tema.ungu,
            child: Text(
              Sesi.inisial,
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
                  'Halo, ${Sesi.namaSapaan}!',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Tema.navy,
                  ),
                ),
                Text(
                  'Kelas ${Sesi.kelas} · NISN ${Sesi.nomor}',
                  style: const TextStyle(fontSize: 10, color: Tema.navy),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HalamanInformasi()),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Badge(
                label: Text('$jumlahInfo'),
                isLabelVisible: jumlahInfo > 0,
                child: const Icon(Icons.notifications_none, color: Tema.navy),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Banner kuning: topik yang terakhir dikerjakan
  Widget _bannerRiwayat() {
    final Baris? n = Repo.nilaiTerakhir(Sesi.nomor);
    final String topik = n?['topik'] ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Tema.kuning,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          if (n != null)
            KotakIkon(
              simbol: Repo.simbolTopik(topik),
              warna: Repo.warnaTopik(topik),
            )
          else
            const KotakIkon(simbol: '★', warna: Tema.ungu),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  n != null ? 'Riwayat terakhir' : 'Belum ada riwayat',
                  style: const TextStyle(fontSize: 10, color: Color(0xFF7A5B00)),
                ),
                Text(
                  n != null
                      ? '$topik · Tingkat ${n['tingkat']} · Skor ${n['skor']}'
                      : 'Ayo mulai latihan pertamamu!',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Tema.navy,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              if (n != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HalamanPilihanSoal(topik: topik),
                  ),
                );
              } else if (widget.pindahTab != null) {
                widget.pindahTab!(2); // pindah ke tab Latihan
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Tema.biru,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Mulai',
                style: TextStyle(fontSize: 11, color: Tema.navy),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Satu baris topik + bar progres
  Widget _barisTopik(Baris t) {
    final String nama = t['nama'] ?? '';
    final double progres = Repo.progresTopik(Sesi.nomor, nama);
    return BarisItem(
      simbol: t['simbol'] ?? '',
      warna: Repo.warnaHex(t['warna'] ?? ''),
      judul: nama,
      keterangan: Repo.infoProgres(Sesi.nomor, nama),
      bawah: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: BarProgres(nilai: progres),
      ),
      kanan: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Text(
          '${(progres * 100).round()}%',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: progres >= 1.0 ? Tema.teal : Tema.navy,
          ),
        ),
      ),
      onTap: () {
        bukaMateri(context, nama);
      },
    );
  }
}
