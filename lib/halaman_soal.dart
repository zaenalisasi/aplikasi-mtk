import 'package:flutter/material.dart';

import 'db.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Latihan soal interaktif untuk satu topik dan satu tingkat (StatefulWidget)
class HalamanSoal extends StatefulWidget {
  const HalamanSoal({super.key, required this.topik, required this.tingkat});

  final String topik;
  final int tingkat;

  @override
  State<HalamanSoal> createState() => _HalamanSoalState();
}

class _HalamanSoalState extends State<HalamanSoal> {
  final TextEditingController _jawab = TextEditingController();

  late List<Baris> _soal;

  // State
  int _no = 0; // nomor soal sekarang (mulai dari 0)
  int _benar = 0; // jumlah jawaban benar
  bool _sudahCek = false; // sudah menekan "Periksa jawaban"
  bool _jawabanBenar = false;
  bool _menyimpan = false;
  final List<String> _detail = <String>[]; // contoh: "Q001:1"

  @override
  void initState() {
    super.initState();
    _soal = Repo.soalDi(widget.topik, widget.tingkat);
  }

  @override
  void dispose() {
    _jawab.dispose();
    super.dispose();
  }

  void _periksa() {
    if (_jawab.text.trim().isEmpty) {
      pesan(context, 'Isi jawabanmu dulu ya');
      return;
    }
    final Baris s = _soal[_no];
    final bool benar = Repo.jawabanBenar(_jawab.text, s['kunci'] ?? '');
    setState(() {
      _sudahCek = true;
      _jawabanBenar = benar;
      if (benar) {
        _benar++;
      }
      _detail.add('${s['id']}:${benar ? 1 : 0}');
    });
  }

  void _berikutnya() {
    if (_no < _soal.length - 1) {
      setState(() {
        _no++;
        _sudahCek = false;
        _jawab.clear();
      });
    } else {
      _selesai();
    }
  }

  void _ulang() {
    setState(() {
      _no = 0;
      _benar = 0;
      _sudahCek = false;
      _menyimpan = false;
      _detail.clear();
      _jawab.clear();
    });
  }

  // Simpan hasil ke database lalu tampilkan dialog Apresiasi
  Future<void> _selesai() async {
    if (_menyimpan) {
      return;
    }
    setState(() {
      _menyimpan = true;
    });
    await Repo.simpanNilai(
      nisn: Sesi.nomor,
      topik: widget.topik,
      tingkat: widget.tingkat,
      benar: _benar,
      total: _soal.length,
      detail: _detail.join(';'),
    );
    if (!mounted) {
      return;
    }
    _tampilApresiasi();
  }

  void _tampilApresiasi() {
    final int skor = ((_benar / _soal.length) * 100).round();
    final bool lulus = skor >= Repo.batasLulus;
    final bool adaLanjut = lulus && widget.tingkat < Repo.jumlahTingkat;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  lulus ? Icons.star : Icons.star_border,
                  size: 64,
                  color: const Color(0xFFF5B800),
                ),
                Text(
                  lulus
                      ? 'Selamat, ${Sesi.namaSapaan}!'
                      : 'Semangat, ${Sesi.namaSapaan}!',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Kamu menyelesaikan ${widget.topik} · Tingkat ${widget.tingkat}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
                  decoration: BoxDecoration(
                    color: Tema.unguMuda,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$skor',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Tema.navy,
                        ),
                      ),
                      const Text('Skor kamu', style: TextStyle(fontSize: 10)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Benar $_benar dari ${_soal.length} soal',
                  style: const TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Tema.kuning,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    lulus
                        ? 'Apresiasi: Bintang ${widget.topik}. Bukti kamu sudah belajar.'
                        : 'Ayo coba lagi. Skor minimal ${Repo.batasLulus} untuk membuka tingkat berikutnya.',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _ulang();
              },
              child: const Text('Kerjakan ulang'),
            ),
            if (adaLanjut)
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx); // tutup dialog
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HalamanSoal(
                        topik: widget.topik,
                        tingkat: widget.tingkat + 1,
                      ),
                    ),
                  );
                },
                child: Text('Lanjut Tingkat ${widget.tingkat + 1}'),
              )
            else
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx); // tutup dialog
                  Navigator.pop(context); // kembali ke halaman sebelumnya
                },
                child: const Text('Selesai'),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_soal.isEmpty) {
      return Scaffold(
        body: LatarGradasi(
          child: SafeArea(
            child: Column(
              children: [
                HeaderHalaman(judul: '${widget.topik} · Tingkat ${widget.tingkat}'),
                const Expanded(
                  child: KartuPutih(child: TampilanKosong('Soal belum tersedia')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final Baris soal = _soal[_no];
    final int total = _soal.length;
    final String tanya = soal['pertanyaan'] ?? '';
    final PecahanSoal? gambar = Repo.bacaPecahan(tanya);

    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              HeaderHalaman(
                judul: '${widget.topik} · Tingkat ${widget.tingkat}',
                subjudul: 'Soal ${_no + 1} dari $total',
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: KartuPutih(
                    child: Column(
                      children: [
                        _titikNomor(total),
                        const SizedBox(height: 14),
                        _kartuSoal(soal, tanya, gambar),
                        const SizedBox(height: 14),
                        _kotakJawaban(soal),
                        const SizedBox(height: 16),
                        if (!_sudahCek)
                          TombolBiru(teks: 'Periksa jawaban', onTap: _periksa)
                        else
                          TombolBiru(
                            teks: _no == total - 1 ? 'Lihat hasil' : 'Soal berikutnya',
                            onTap: _berikutnya,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Deretan titik nomor soal (bisa di-scroll jika banyak)
  Widget _titikNomor(int total) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(total, (i) {
          return Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _no
                  ? Tema.mint
                  : i == _no
                      ? Tema.ungu
                      : Tema.unguMuda,
            ),
            child: Text(
              '${i + 1}',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Tema.navy,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _kartuSoal(Baris soal, String tanya, PecahanSoal? gambar) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Tema.unguMuda,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Text(
            'Soal ${_no + 1} · ${(soal['tipe'] ?? 'Isian').toLowerCase()}',
            style: const TextStyle(fontSize: 11, color: Tema.navy),
          ),
          const SizedBox(height: 8),
          Text(
            tanya,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: tanya.length > 40 ? 16 : 24,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
          if (gambar != null) ...[
            const SizedBox(height: 10),
            KotakPecahan(total: gambar.b, isi: gambar.a),
            KotakPecahan(
              total: gambar.b,
              isi: gambar.c,
              mulai: gambar.kurang ? 0 : gambar.a,
              warna: Tema.pink,
            ),
            const SizedBox(height: 6),
            const Text('Gambar membantu menghitung', style: TextStyle(fontSize: 11)),
          ],
        ],
      ),
    );
  }

  Widget _kotakJawaban(Baris soal) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EFF8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jawabanmu',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Tema.navy),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _jawab,
            enabled: !_sudahCek,
            decoration: InputDecoration(
              hintText: 'Contoh: 1/2',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (_sudahCek)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                children: [
                  Icon(
                    _jawabanBenar ? Icons.check_circle : Icons.cancel,
                    color: _jawabanBenar ? Tema.teal : Tema.merah,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _jawabanBenar
                          ? 'Benar! Hebat, ${Sesi.namaSapaan}!'
                          : 'Belum tepat. Jawaban yang benar: ${soal['kunci']}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Tema.navy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
