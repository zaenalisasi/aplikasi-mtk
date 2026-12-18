import 'package:flutter/material.dart';

import 'db.dart';
import 'form_generik.dart';
import 'komponen.dart';
import 'repo.dart';

// Tab Manajemen Materi: daftar pelajaran, tambah / ubah / hapus
class TabMateriAdmin extends StatefulWidget {
  const TabMateriAdmin({super.key});

  @override
  State<TabMateriAdmin> createState() => _TabMateriAdminState();
}

class _TabMateriAdminState extends State<TabMateriAdmin> {
  final TextEditingController _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  // Buka form tambah (lama == null) atau ubah
  void _bukaForm({Baris? lama}) {
    final List<FieldDef> fields = [
      FieldDef(
        'topik',
        'Topik',
        jenis: JenisField.pilihan,
        opsi: Repo.namaTopik(),
        hint: 'Pilih topik',
      ),
      const FieldDef('judul', 'Judul materi', hint: 'Contoh: Menjumlah pecahan sebaya'),
      const FieldDef(
        'langkah',
        'Langkah pengerjaan',
        jenis: JenisField.daftar,
        hint: 'Tulis satu langkah',
        catatan: 'Unggah visual belum tersedia',
      ),
      const FieldDef('contoh', 'Contoh soal', hint: 'Contoh: 1/3 + 1/3 = 2/3'),
      const FieldDef(
        'ket_contoh',
        'Keterangan contoh',
        hint: 'Penjelasan singkat contoh',
        wajib: false,
      ),
      const FieldDef('motivasi', 'Kata motivasi', hint: 'Contoh: Hebat, kamu pasti bisa!'),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanForm(
          judul: lama == null ? 'Tambah Materi' : 'Ubah Materi',
          fields: fields,
          nilaiAwal: lama ?? <String, String>{},
          onSimpan: (n) async {
            if (lama == null) {
              await Db.i.tambah('materi', n);
            } else {
              await Db.i.ubah('materi', lama['id'] ?? '', n);
            }
            return null;
          },
        ),
      ),
    );
  }

  Future<void> _hapus(Baris m) async {
    final bool ok = await konfirmasiHapus(context, m['judul'] ?? '');
    if (ok) {
      await Db.i.hapus('materi', m['id'] ?? '');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Db.i,
      builder: (context, _) {
        final String q = _cari.text.toLowerCase();
        final List<Baris> data = Db.i
            .semua('materi')
            .where((m) =>
                (m['judul'] ?? '').toLowerCase().contains(q) ||
                (m['topik'] ?? '').toLowerCase().contains(q))
            .toList();

        return Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  const HeaderHalaman(
                    judul: 'Manajemen Materi',
                    subjudul: 'Kelas 4 · Semester 1',
                    tombolKembali: false,
                  ),
                  Expanded(
                    child: KartuPutih(
                      child: Column(
                        children: [
                          KotakCari(
                            hint: 'Cari materi',
                            controller: _cari,
                            onChanged: (teks) {
                              setState(() {});
                            },
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: data.isEmpty
                                ? const TampilanKosong('Materi tidak ditemukan')
                                : ListView.builder(
                                    padding: const EdgeInsets.only(bottom: 70),
                                    itemCount: data.length,
                                    itemBuilder: (context, i) {
                                      final Baris m = data[i];
                                      final String topik = m['topik'] ?? '';
                                      return BarisItem(
                                        simbol: Repo.simbolTopik(topik),
                                        warna: Repo.warnaTopik(topik),
                                        judul: m['judul'] ?? '',
                                        keterangan:
                                            '$topik · ${Repo.langkahMateri(m).length} langkah',
                                        panah: false,
                                        kanan: TombolUbahHapus(
                                          onUbah: () {
                                            _bukaForm(lama: m);
                                          },
                                          onHapus: () {
                                            _hapus(m);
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
    );
  }
}
