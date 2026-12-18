import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_utama_admin.dart';
import 'halaman_utama_guru.dart';
import 'halaman_utama_siswa.dart';
import 'komponen.dart';
import 'sesi.dart';

// Login satu pintu untuk tiga aktor (Siswa, Guru, Admin).
// Aplikasi mencari akun di tabel "pengguna", lalu mengarahkan sesuai kolom peran.
class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  final TextEditingController _nomor = TextEditingController();
  final TextEditingController _sandi = TextEditingController();

  bool _ingatSaya = false;
  bool _sembunyikan = true;

  @override
  void dispose() {
    _nomor.dispose();
    _sandi.dispose();
    super.dispose();
  }

  void _masuk() {
    if (_nomor.text.trim().isEmpty || _sandi.text.isEmpty) {
      pesan(context, 'NISN/NIP dan password harus diisi');
      return;
    }
    if (!Sesi.masuk(_nomor.text, _sandi.text)) {
      pesan(context, 'NISN/NIP atau password salah');
      return;
    }

    // Pilih halaman utama berdasarkan peran
    Widget tujuan;
    switch (Sesi.peran) {
      case 'admin':
        tujuan = const HalamanUtamaAdmin();
        break;
      case 'guru':
        tujuan = const HalamanUtamaGuru();
        break;
      default:
        tujuan = const HalamanUtamaSiswa();
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => tujuan),
    );
  }

  // Isi otomatis akun contoh (memudahkan demo)
  void _isiAkun(String peran) {
    for (final Baris b in Db.i.semua('pengguna')) {
      if (b['peran'] == peran) {
        setState(() {
          _nomor.text = b['nisn_nip'] ?? '';
          _sandi.text = b['password'] ?? '';
        });
        return;
      }
    }
  }

  static const TextStyle _gayaLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Tema.navy,
  );

  InputDecoration _hias(String hint, {Widget? akhir}) {
    return InputDecoration(
      hintText: hint,
      suffixIcon: akhir,
      filled: true,
      fillColor: const Color(0xFFF6F4FC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 100,
                  height: 100,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    'π',
                    style: TextStyle(
                      fontSize: 52,
                      fontWeight: FontWeight.bold,
                      color: Tema.navy,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Center(
                        child: Text(
                          'MASUK',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Tema.navy,
                          ),
                        ),
                      ),
                      const Center(
                        child: Text(
                          'Gunakan NISN (siswa) atau NIP (guru/admin)',
                          style: TextStyle(fontSize: 11, color: Tema.navy),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text('NISN / NIP', style: _gayaLabel),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nomor,
                        decoration: _hias('Masukkan NISN atau NIP'),
                      ),
                      const SizedBox(height: 14),
                      const Text('Password', style: _gayaLabel),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _sandi,
                        obscureText: _sembunyikan,
                        decoration: _hias(
                          'Masukkan password',
                          akhir: IconButton(
                            icon: Icon(
                              _sembunyikan ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _sembunyikan = !_sembunyikan;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Checkbox(
                            value: _ingatSaya,
                            onChanged: (v) {
                              setState(() {
                                _ingatSaya = v ?? false;
                              });
                            },
                          ),
                          const Text('Ingat saya', style: _gayaLabel),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TombolBiru(teks: 'MASUK', onTap: _masuk),
                      const SizedBox(height: 14),
                      const Center(
                        child: Text(
                          'Lupa password? Hubungi admin',
                          style: TextStyle(fontSize: 12, color: Tema.navy),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Akun contoh untuk demo
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xB3FFFFFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Akun contoh (ketuk untuk mengisi otomatis)',
                        style: TextStyle(fontSize: 11, color: Tema.navy),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ActionChip(
                            label: const Text('Siswa'),
                            onPressed: () {
                              _isiAkun('siswa');
                            },
                          ),
                          ActionChip(
                            label: const Text('Guru'),
                            onPressed: () {
                              _isiAkun('guru');
                            },
                          ),
                          ActionChip(
                            label: const Text('Admin'),
                            onPressed: () {
                              _isiAkun('admin');
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        Db.i.statusSumber,
                        style: const TextStyle(fontSize: 10, color: Tema.abu),
                      ),
                      if (Db.i.galat != null)
                        Text(
                          Db.i.galat!,
                          style: const TextStyle(fontSize: 10, color: Tema.merah),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
