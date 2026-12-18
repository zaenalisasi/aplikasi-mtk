import 'package:flutter/material.dart';

import 'db.dart';
import 'form_generik.dart';
import 'komponen.dart';
import 'repo.dart';

// Halaman Manajemen Kelas: daftar kelas, wali kelas, jumlah siswa
class HalamanKelas extends StatefulWidget {
  const HalamanKelas({super.key, this.sebagaiTab = false});

  // true bila dipakai sebagai tab di menu bawah Admin (tanpa tombol kembali)
  final bool sebagaiTab;

  @override
  State<HalamanKelas> createState() => _HalamanKelasState();
}

class _HalamanKelasState extends State<HalamanKelas> {
  final TextEditingController _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Buka form tambah (lama == null) atau ubah
  void _bukaForm({Baris? lama}) {
    const List<FieldDef> fields = [
      FieldDef('nama', 'Nama kelas', hint: 'Contoh: 4E'),
      FieldDef('tahun', 'Tahun ajaran', hint: '2026/2027'),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanForm(
          judul: lama == null ? 'Tambah Kelas' : 'Ubah Kelas',
          fields: fields,
          nilaiAwal: lama ?? <String, String>{'tahun': '2026/2027'},
          onSimpan: (n) async {
            final String nama = n['nama'] ?? '';
            // Nama kelas harus unik
            final bool kembar = Db.i
                .semua('kelas')
                .any((k) => k['nama'] == nama && k['id'] != lama?['id']);
            if (kembar) {
              return 'Kelas $nama sudah ada';
            }
            if (lama == null) {
              await Db.i.tambah('kelas', n);
            } else {
              final String lamaNama = lama['nama'] ?? '';
              await Db.i.ubah('kelas', lama['id'] ?? '', n);
              if (lamaNama != nama) {
                await _gantiNamaKelas(lamaNama, nama);
              }
            }
            return null;
          },
        ),
      ),
    );
  }

  // Jika nama kelas diubah, siswa dan guru ikut diperbarui
  Future<void> _gantiNamaKelas(String lama, String baru) async {
    for (final Baris p in Db.i.semua('pengguna')) {
      final String peran = p['peran'] ?? '';
      if (peran == 'siswa' && p['kelas'] == lama) {
        await Db.i.ubah('pengguna', p['id'] ?? '', <String, String>{'kelas': baru});
      }
      if (peran == 'guru' && Repo.kelasDiampu(p).contains(lama)) {
        final List<String> daftar =
            Repo.kelasDiampu(p).map((k) => k == lama ? baru : k).toList();
        await Db.i.ubah('pengguna', p['id'] ?? '', <String, String>{'kelas': daftar.join(',')});
      }
    }
  }

  Future<void> _hapus(Baris k) async {
    final String nama = k['nama'] ?? '';
    final int jumlah = Repo.siswaDiKelas(nama).length;
    // Kelas yang masih punya siswa tidak boleh dihapus
    if (jumlah > 0) {
      pesan(context, 'Kelas $nama masih memiliki $jumlah siswa');
      return;
    }
    final bool ok = await konfirmasiHapus(context, 'Kelas $nama');
    if (!ok) {
      return;
    }
    // Lepaskan kelas ini dari guru yang mengampu
    for (final Baris g in Repo.guruDiKelas(nama)) {
      final List<String> sisa = Repo.kelasDiampu(g).where((x) => x != nama).toList();
      await Db.i.ubah('pengguna', g['id'] ?? '', <String, String>{'kelas': sisa.join(',')});
    }
    await Db.i.hapus('kelas', k['id'] ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return PembungkusHalaman(
      sebagaiTab: widget.sebagaiTab,
      child: ListenableBuilder(
            listenable: Db.i,
            builder: (context, _) {
              final String q = _cari.text.toLowerCase();
              final List<Baris> data = Db.i
                  .semua('kelas')
                  .where((k) => (k['nama'] ?? '').toLowerCase().contains(q))
                  .toList();
              data.sort((a, b) => (a['nama'] ?? '').compareTo(b['nama'] ?? ''));

              return Stack(
                children: [
                  Positioned.fill(
                    child: Column(
                      children: [
                        HeaderHalaman(judul: 'Manajemen Kelas', tombolKembali: !widget.sebagaiTab),
                        Expanded(
                          child: KartuPutih(
                            child: Column(
                              children: [
                                KotakCari(
                                  hint: 'Cari kelas',
                                  controller: _cari,
                                  onChanged: (teks) {
                                    setState(() {});
                                  },
                                ),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: data.isEmpty
                                      ? const TampilanKosong('Kelas tidak ditemukan')
                                      : ListView.builder(
                                          padding: const EdgeInsets.only(bottom: 70),
                                          itemCount: data.length,
                                          itemBuilder: (context, i) {
                                            final Baris k = data[i];
                                            final String nama = k['nama'] ?? '';
                                            return BarisItem(
                                              simbol: nama,
                                              warna: i.isEven ? Tema.kuning : Tema.mint,
                                              judul: 'Kelas $nama',
                                              keterangan: 'Wali: ${Repo.waliKelas(nama)}',
                                              panah: false,
                                              bawah: Text(
                                                '${Repo.siswaDiKelas(nama).length} siswa',
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Tema.teal,
                                                ),
                                              ),
                                              kanan: TombolUbahHapus(
                                                onUbah: () {
                                                  _bukaForm(lama: k);
                                                },
                                                onHapus: () {
                                                  _hapus(k);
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
                  Positioned(
                    right: 28,
                    bottom: 24,
                    child: GestureDetector(
                      onTap: () {
                        _bukaForm();
                      },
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
      ),
    );
  }
}
