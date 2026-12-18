import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_login.dart';
import 'komponen.dart';
import 'sesi.dart';

// Tab Profil: dipakai semua peran (siswa, guru, admin).
// Menampilkan data akun, ubah password, dan tombol Keluar.
class TabProfil extends StatefulWidget {
  const TabProfil({super.key});

  @override
  State<TabProfil> createState() => _TabProfilState();
}

class _TabProfilState extends State<TabProfil> {
  final TextEditingController _passwordBaru = TextEditingController();

  @override
  void dispose() {
    _passwordBaru.dispose();
    super.dispose();
  }

  static const TextStyle _gayaLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Tema.navy,
  );

  // Teks lencana di bawah nama
  String get _teksPeran {
    if (Sesi.peran == 'siswa') {
      return 'Siswa · Kelas ${Sesi.kelas}';
    }
    if (Sesi.peran == 'guru') {
      return Sesi.kelasDiampu.isEmpty
          ? 'Guru'
          : 'Guru · Kelas ${Sesi.kelasDiampu.join(', ')}';
    }
    return 'Admin';
  }

  Future<void> _simpan() async {
    final String baru = _passwordBaru.text;
    if (baru.length < 4) {
      pesan(context, 'Password baru minimal 4 karakter');
      return;
    }
    await Db.i.ubah('pengguna', Sesi.id, <String, String>{'password': baru});
    if (!mounted) {
      return;
    }
    _passwordBaru.clear();
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Tema.mint,
                child: Icon(Icons.check, color: Tema.teal, size: 30),
              ),
              SizedBox(height: 12),
              Text(
                'Perubahan tersimpan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 6),
              Text(
                'Password kamu sudah berhasil diperbarui.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: const Text('Oke'),
            ),
          ],
        );
      },
    );
  }

  void _keluar() {
    Sesi.keluar();
    // Kembali ke Login dan hapus semua halaman sebelumnya
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const HalamanLogin()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 20, bottom: 12),
            child: Text(
              'Profil',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Tema.navy,
              ),
            ),
          ),
          Stack(
            alignment: Alignment.topCenter,
            clipBehavior: Clip.none,
            children: [
              // Kartu putih berisi data akun
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 46, 16, 8),
                padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        Sesi.nama,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Tema.navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(child: Lencana(_teksPeran)),
                    const SizedBox(height: 16),
                    _terkunci(Sesi.peran == 'siswa' ? 'NISN' : 'NIP', Sesi.nomor),
                    _terkunci('Nama lengkap', Sesi.nama),
                    if (Sesi.peran == 'siswa') _terkunci('Kelas', 'Kelas ${Sesi.kelas}'),
                    if (Sesi.peran == 'guru' && Sesi.kelasDiampu.isNotEmpty)
                      _terkunci('Kelas yang diampu', Sesi.kelasDiampu.join(', ')),
                    const SizedBox(height: 8),
                    const Text('Ubah password', style: _gayaLabel),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordBaru,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: 'Masukkan password baru',
                        filled: true,
                        fillColor: const Color(0xFFF6F4FC),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TombolBiru(teks: 'Simpan', onTap: _simpan),
                    const SizedBox(height: 10),
                    TombolGaris(teks: 'Keluar', onTap: _keluar, warna: Tema.merah),
                  ],
                ),
              ),
              // Avatar bulat di atas kartu
              CircleAvatar(
                radius: 46,
                backgroundColor: Tema.ungu,
                child: Text(
                  Sesi.inisial,
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.bold,
                    color: Tema.navy,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Kolom isian yang tidak bisa diubah (ada ikon gembok)
  Widget _terkunci(String label, String isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _gayaLabel),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1EFF8),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(isi, style: const TextStyle(color: Tema.navy))),
                const Icon(Icons.lock, size: 18, color: Tema.abu),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
