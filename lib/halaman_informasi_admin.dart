import 'package:flutter/material.dart';

import 'db.dart';
import 'form_generik.dart';
import 'komponen.dart';
import 'repo.dart';
import 'sesi.dart';

// Halaman Manajemen Informasi: pengumuman untuk siswa dan guru
class HalamanInformasiAdmin extends StatefulWidget {
  const HalamanInformasiAdmin({super.key});

  @override
  State<HalamanInformasiAdmin> createState() => _HalamanInformasiAdminState();
}

class _HalamanInformasiAdminState extends State<HalamanInformasiAdmin> {
  // State: tab yang aktif (0 = Terbaru, 1 = Sudah ada)
  int _tab = 0;

  // Informasi pada tab aktif, terbaru di atas
  List<Baris> _daftar() {
    final bool lama = _tab == 1;
    final List<Baris> hasil =
        Db.i.semua('informasi').where((i) => Repo.kedaluwarsa(i) == lama).toList();
    hasil.sort((a, b) => '${b['tanggal']} ${b['jam_mulai']}'
        .compareTo('${a['tanggal']} ${a['jam_mulai']}'));
    return hasil;
  }

  // Buka form tambah (lama == null) atau ubah
  void _bukaForm({Baris? lama}) {
    const List<FieldDef> fields = [
      FieldDef('judul', 'Judul', hint: 'Mis. Jam tambahan Matematika'),
      FieldDef(
        'isi',
        'Isi informasi',
        jenis: JenisField.area,
        hint: 'Tulis isi informasi',
      ),
      FieldDef(
        'untuk',
        'Ditujukan untuk',
        jenis: JenisField.pilihan,
        opsi: ['Semua', 'Siswa', 'Guru'],
        hint: 'Semua / Siswa / Guru',
      ),
      FieldDef(
        'tanggal',
        'Tanggal berlaku',
        jenis: JenisField.tanggal,
        hint: 'Pilih tanggal',
      ),
      FieldDef('jam_mulai', 'Jam mulai', jenis: JenisField.jam, hint: 'Pilih jam'),
      FieldDef('jam_selesai', 'Jam selesai', jenis: JenisField.jam, hint: 'Pilih jam'),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanForm(
          judul: lama == null ? 'Tambah Informasi' : 'Ubah Informasi',
          fields: fields,
          nilaiAwal: lama ?? <String, String>{},
          onSimpan: (n) async {
            // Jam selesai harus setelah jam mulai (format HH:mm bisa dibandingkan sebagai teks)
            if ((n['jam_selesai'] ?? '').compareTo(n['jam_mulai'] ?? '') <= 0) {
              return 'Jam selesai harus setelah jam mulai';
            }
            if (lama == null) {
              await Db.i.tambah(
                'informasi',
                <String, String>{...n, 'dibuat_oleh': Sesi.nama},
              );
            } else {
              await Db.i.ubah('informasi', lama['id'] ?? '', n);
            }
            return null;
          },
        ),
      ),
    );
  }

  Future<void> _hapus(Baris info) async {
    final bool ok = await konfirmasiHapus(context, info['judul'] ?? '');
    if (ok) {
      await Db.i.hapus('informasi', info['id'] ?? '');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Db.i,
            builder: (context, _) {
              final List<Baris> data = _daftar();
              return Stack(
                children: [
                  Positioned.fill(
                    child: Column(
                      children: [
                        const HeaderHalaman(judul: 'Manajemen Informasi'),
                        Expanded(
                          child: KartuPutih(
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
                                const SizedBox(height: 10),
                                Expanded(
                                  child: ListView(
                                    padding: const EdgeInsets.only(bottom: 70),
                                    children: [
                                      if (data.isEmpty)
                                        const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 24),
                                          child: TampilanKosong('Belum ada informasi'),
                                        ),
                                      ...data.map(_kartuInfo),
                                      // Catatan aturan otomatis
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF6E0),
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        child: const Text(
                                          'Setelah jam selesai lewat, informasi '
                                          'pindah otomatis ke tab Sudah ada.',
                                          style: TextStyle(fontSize: 11, color: Tema.navy),
                                        ),
                                      ),
                                    ],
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
        ),
      ),
    );
  }

  // Kartu satu informasi
  Widget _kartuInfo(Baris info) {
    final bool selesai = Repo.kedaluwarsa(info);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Lencana(info['untuk'] ?? '', warna: Tema.kuning),
              const SizedBox(width: 6),
              Lencana(
                selesai ? 'Selesai' : 'Aktif',
                warna: selesai ? const Color(0xFFE6E6E6) : Tema.mint,
              ),
              const Spacer(),
              TombolUbahHapus(
                onUbah: () {
                  _bukaForm(lama: info);
                },
                onHapus: () {
                  _hapus(info);
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            info['judul'] ?? '',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            info['isi'] ?? '',
            style: const TextStyle(fontSize: 11, color: Tema.abu),
          ),
          const SizedBox(height: 4),
          Text(
            '${Repo.tanggalIndo(info['tanggal'] ?? '')} · '
            '${info['jam_mulai']} – ${info['jam_selesai']}',
            style: const TextStyle(fontSize: 11, color: Tema.teal),
          ),
        ],
      ),
    );
  }
}
