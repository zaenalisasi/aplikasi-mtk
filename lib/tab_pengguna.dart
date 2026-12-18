import 'package:flutter/material.dart';

import 'db.dart';
import 'form_generik.dart';
import 'komponen.dart';
import 'repo.dart';

// Tab Manajemen Pengguna: daftar guru dan siswa, tambah / ubah / hapus
class TabPengguna extends StatefulWidget {
  const TabPengguna({super.key});

  @override
  State<TabPengguna> createState() => _TabPenggunaState();
}

class _TabPenggunaState extends State<TabPengguna> {
  final TextEditingController _cari = TextEditingController();

  // State: filter peran yang dipilih
  String _peran = 'Semua peran';

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Daftar pengguna setelah difilter peran dan pencarian
  List<Baris> _daftar() {
    final String q = _cari.text.toLowerCase();
    final List<Baris> hasil = Db.i.semua('pengguna').where((p) {
      if (_peran == 'Guru' && p['peran'] != 'guru') {
        return false;
      }
      if (_peran == 'Siswa' && p['peran'] != 'siswa') {
        return false;
      }
      return (p['nama'] ?? '').toLowerCase().contains(q) ||
          (p['nisn_nip'] ?? '').contains(q);
    }).toList();
    hasil.sort((a, b) => (a['nama'] ?? '').compareTo(b['nama'] ?? ''));
    return hasil;
  }

  String _keterangan(Baris p) {
    final String peran = p['peran'] ?? '';
    final String kelas = (p['kelas'] ?? '').split(',').map((e) => e.trim()).join(', ');
    if (peran == 'guru') {
      return 'NIP ${p['nisn_nip']} · Guru · ${kelas.isEmpty ? 'Belum ada kelas' : 'Kelas $kelas'}';
    }
    if (peran == 'siswa') {
      return 'NISN ${p['nisn_nip']} · Siswa · Kelas $kelas';
    }
    return 'Admin';
  }

  Color _warna(String peran) {
    if (peran == 'guru') {
      return Tema.mint;
    }
    if (peran == 'siswa') {
      return Tema.kuning;
    }
    return Tema.ungu;
  }

  // Pilih mau menambah guru atau siswa
  void _pilihTambah() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.person_add, color: Tema.navy),
                title: const Text('Tambah Guru'),
                onTap: () {
                  Navigator.pop(ctx);
                  _bukaForm('guru');
                },
              ),
              ListTile(
                leading: const Icon(Icons.school, color: Tema.navy),
                title: const Text('Tambah Siswa'),
                onTap: () {
                  Navigator.pop(ctx);
                  _bukaForm('siswa');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Buka form tambah (lama == null) atau ubah (lama berisi data pengguna)
  void _bukaForm(String peran, {Baris? lama}) {
    final bool guru = peran == 'guru';
    final List<FieldDef> fields = [
      FieldDef(
        'nisn_nip',
        guru ? 'NIP' : 'NISN',
        hint: guru ? 'Masukkan NIP' : 'Masukkan NISN',
        terkunci: lama != null,
      ),
      const FieldDef('nama', 'Nama', hint: 'Masukkan nama lengkap'),
      if (guru)
        FieldDef(
          'kelas',
          'Kelas yang diampu (boleh lebih dari satu)',
          jenis: JenisField.banyakPilihan,
          opsi: Repo.namaKelas(),
          wajib: false,
        )
      else
        FieldDef(
          'kelas',
          'Kelas',
          jenis: JenisField.pilihan,
          opsi: Repo.namaKelas(),
          hint: 'Pilih kelas',
        ),
      const FieldDef(
        'password',
        'Password',
        jenis: JenisField.sandi,
        hint: 'Buat password',
      ),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanForm(
          judul: lama == null
              ? (guru ? 'Tambah Guru' : 'Tambah Siswa')
              : (guru ? 'Ubah Guru' : 'Ubah Siswa'),
          fields: fields,
          nilaiAwal: lama ?? <String, String>{},
          onSimpan: (n) async {
            if (lama == null) {
              // NISN/NIP harus unik
              if (Repo.penggunaDariNomor(n['nisn_nip'] ?? '') != null) {
                return 'NISN/NIP sudah terdaftar';
              }
              await Db.i.tambah(
                'pengguna',
                <String, String>{...n, 'peran': peran},
                awalan: guru ? 'G' : 'S',
              );
            } else {
              await Db.i.ubah('pengguna', lama['id'] ?? '', n);
            }
            return null;
          },
        ),
      ),
    );
  }

  Future<void> _hapus(Baris p) async {
    final bool ok = await konfirmasiHapus(context, p['nama'] ?? '');
    if (!ok) {
      return;
    }
    // Hapus juga nilai milik siswa itu
    if (p['peran'] == 'siswa') {
      for (final Baris n in Repo.nilaiSiswa(p['nisn_nip'] ?? '')) {
        await Db.i.hapus('nilai', n['id'] ?? '');
      }
    }
    await Db.i.hapus('pengguna', p['id'] ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Db.i,
      builder: (context, _) {
        final List<Baris> data = _daftar();
        return Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  const HeaderHalaman(
                    judul: 'Manajemen Pengguna',
                    tombolKembali: false,
                  ),
                  Expanded(
                    child: KartuPutih(
                      child: Column(
                        children: [
                          _dropdown(),
                          const SizedBox(height: 8),
                          KotakCari(
                            hint: 'Cari nama, NIP, atau NISN',
                            controller: _cari,
                            onChanged: (teks) {
                              setState(() {});
                            },
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: data.isEmpty
                                ? const TampilanKosong('Pengguna tidak ditemukan')
                                : ListView.builder(
                                    padding: const EdgeInsets.only(bottom: 70),
                                    itemCount: data.length,
                                    itemBuilder: (context, i) {
                                      final Baris p = data[i];
                                      final bool admin = p['peran'] == 'admin';
                                      return BarisItem(
                                        simbol: (p['nama'] ?? '?')[0].toUpperCase(),
                                        warna: _warna(p['peran'] ?? ''),
                                        judul: p['nama'] ?? '',
                                        keterangan: _keterangan(p),
                                        panah: false,
                                        kanan: admin
                                            ? null
                                            : TombolUbahHapus(
                                                onUbah: () {
                                                  _bukaForm(p['peran'] ?? '', lama: p);
                                                },
                                                onHapus: () {
                                                  _hapus(p);
                                                },
                                              ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Tombol tambah mengambang
            Positioned(
              right: 28,
              bottom: 24,
              child: GestureDetector(
                onTap: _pilihTambah,
                child: const CircleAvatar(
                  radius: 28,
                  backgroundColor: Tema.ungu,
                  child: Icon(Icons.add, color: Colors.white, size: 30),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Dropdown filter peran
  Widget _dropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4FC),
        borderRadius: BorderRadius.circular(22),
      ),
      child: DropdownButton<String>(
        isExpanded: true,
        underline: const SizedBox(),
        value: _peran,
        items: const ['Semua peran', 'Guru', 'Siswa']
            .map((o) => DropdownMenuItem<String>(value: o, child: Text(o)))
            .toList(),
        onChanged: (v) {
          setState(() {
            _peran = v ?? 'Semua peran';
          });
        },
      ),
    );
  }
}
