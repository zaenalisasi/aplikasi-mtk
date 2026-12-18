import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_informasi.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Tab Beranda GURU: sapaan, ringkasan, pencarian, pintasan, progres per kelas
class TabBerandaGuru extends StatefulWidget {
  const TabBerandaGuru({super.key, required this.pindahTab});

  // Fungsi untuk pindah tab (1 = Materi, 2 = Latihan, 3 = Siswa, 4 = Profil)
  final ValueChanged<int> pindahTab;

  @override
  State<TabBerandaGuru> createState() => _TabBerandaGuruState();
}

class _TabBerandaGuruState extends State<TabBerandaGuru> {
  static const String _semuaKelas = 'Semua kelas saya';

  final TextEditingController _cari = TextEditingController();

  // State: kelas yang dipilih pada dropdown
  String _kelas = _semuaKelas;

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Siswa menurut kelas yang dipilih (hanya kelas yang diampu guru)
  List<Baris> _siswaTerpilih() {
    if (_kelas == _semuaKelas) {
      return Repo.siswaDiKelasKelas(Sesi.kelasDiampu);
    }
    return Repo.siswaDiKelas(_kelas);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Db.i,
      builder: (context, _) {
        final List<Baris> siswa = _siswaTerpilih();
        final int sudah = siswa
            .where((s) => Repo.nilaiSiswa(s['nisn_nip'] ?? '').isNotEmpty)
            .length;

        return SingleChildScrollView(
          child: Column(
            children: [
              _kartuSapaan(),
              _barisRingkasan(sudah, siswa.length),
              _kartuCari(),
              _kartuProgres(),
            ],
          ),
        );
      },
    );
  }

  // Kartu putih: inisial guru, sapaan, NIP, lonceng
  Widget _kartuSapaan() {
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
                  'Selamat pagi, ${Sesi.namaSapaan}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Tema.navy,
                  ),
                ),
                Text(
                  'Guru · NIP ${Sesi.nomor}',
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
            child: const Badge(
              label: Text('1'),
              child: Icon(Icons.notifications_none, color: Tema.navy),
            ),
          ),
        ],
      ),
    );
  }

  // Dua kotak kecil: dropdown kelas dan jumlah siswa yang sudah latihan
  Widget _barisRingkasan(int sudah, int total) {
    final List<String> pilihan = <String>[_semuaKelas, ...Sesi.kelasDiampu];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: DropdownButton<String>(
                isExpanded: true,
                underline: const SizedBox(),
                value: pilihan.contains(_kelas) ? _kelas : _semuaKelas,
                items: pilihan
                    .map((k) => DropdownMenuItem<String>(
                          value: k,
                          child: Text(k == _semuaKelas ? k : 'Kelas $k'),
                        ))
                    .toList(),
                onChanged: (nilai) {
                  setState(() {
                    _kelas = nilai ?? _semuaKelas;
                  });
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                '$sudah / $total sudah latihan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Tema.navy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu: kotak cari, hasil cari, dan empat pintasan
  Widget _kartuCari() {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: KartuPutih(
        child: Column(
          children: [
            KotakCari(
              hint: 'Cari siswa atau materi',
              controller: _cari,
              onChanged: (teks) {
                setState(() {});
              },
            ),
            const SizedBox(height: 12),
            if (_cari.text.trim().isEmpty) _pintasan() else _hasilCari(),
          ],
        ),
      ),
    );
  }

  // Empat pintasan: Materi, Latihan Soal, Data Siswa, Profil
  Widget _pintasan() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _satuPintasan('M', 'Materi', const Color(0xFFFDEBB0), 1),
        _satuPintasan('L', 'Latihan Soal', const Color(0xFFB7F0E0), 2),
        _satuPintasan('S', 'Data Siswa', Tema.ungu, 3),
        _satuPintasan('P', 'Profil', const Color(0xFFD08FC0), 4),
      ],
    );
  }

  Widget _satuPintasan(String huruf, String nama, Color warna, int tujuan) {
    return GestureDetector(
      onTap: () {
        widget.pindahTab(tujuan);
      },
      child: Column(
        children: [
          KotakIkon(simbol: huruf, warna: warna, ukuran: 56),
          const SizedBox(height: 6),
          Text(nama, style: const TextStyle(fontSize: 10, color: Tema.navy)),
        ],
      ),
    );
  }

  // Hasil pencarian: siswa (ke tab Siswa) dan topik (ke tab Materi)
  Widget _hasilCari() {
    final String q = _cari.text.trim().toLowerCase();
    final List<Baris> siswa = Repo.siswaDiKelasKelas(Sesi.kelasDiampu)
        .where((s) => (s['nama'] ?? '').toLowerCase().contains(q))
        .take(4)
        .toList();
    final List<String> topik = Repo.namaTopik()
        .where((t) => t.toLowerCase().contains(q))
        .take(3)
        .toList();

    if (siswa.isEmpty && topik.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Tidak ada hasil', style: TextStyle(color: Tema.abu)),
      );
    }

    return Column(
      children: [
        ...siswa.map((s) {
          return BarisItem(
            simbol: (s['nama'] ?? '?')[0],
            warna: Tema.mint,
            judul: s['nama'] ?? '',
            keterangan: 'Siswa · Kelas ${s['kelas']}',
            onTap: () {
              widget.pindahTab(3);
            },
          );
        }),
        ...topik.map((t) {
          return BarisItem(
            simbol: Repo.simbolTopik(t),
            warna: Repo.warnaTopik(t),
            judul: t,
            keterangan: 'Materi',
            onTap: () {
              widget.pindahTab(1);
            },
          );
        }),
      ],
    );
  }

  // Kartu ungu muda: progres tiap kelas yang diampu
  Widget _kartuProgres() {
    final List<String> kelas = Sesi.kelasDiampu;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Tema.unguMuda,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Progres siswa per kelas',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
          const Text(
            'Ringkasan saja. Detail ada di Data Siswa.',
            style: TextStyle(fontSize: 11, color: Tema.navy),
          ),
          const SizedBox(height: 10),
          if (kelas.isEmpty)
            const Text('Belum ada kelas yang Anda ampu.')
          else
            ...kelas.map(_barisKelas),
          const SizedBox(height: 8),
          const Text(
            'Guru hanya dapat melihat data kelas dan memantau nilai siswa. '
            'Tidak bisa mengerjakan soal.',
            style: TextStyle(fontSize: 11, color: Tema.navy),
          ),
        ],
      ),
    );
  }

  Widget _barisKelas(String kelas) {
    final int persen = Repo.persenSudahLatihan(kelas);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Kelas $kelas',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Tema.navy,
                ),
              ),
              Text(
                '$persen% selesai',
                style: const TextStyle(fontSize: 11, color: Tema.teal),
              ),
            ],
          ),
          const SizedBox(height: 8),
          BarProgres(nilai: persen / 100),
        ],
      ),
    );
  }
}
