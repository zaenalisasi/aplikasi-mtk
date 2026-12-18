import 'package:flutter/material.dart';

import 'db.dart';
import 'form_generik.dart';
import 'komponen.dart';
import 'repo.dart';

// Tab Manajemen Soal: daftar soal dengan filter topik dan tingkat
class TabSoalAdmin extends StatefulWidget {
  const TabSoalAdmin({super.key, this.tombolKembali = false});

  // true bila dibuka sebagai halaman penuh dari Beranda Admin
  final bool tombolKembali;

  @override
  State<TabSoalAdmin> createState() => _TabSoalAdminState();
}

class _TabSoalAdminState extends State<TabSoalAdmin> {
  // State: filter yang dipilih
  String _topik = 'Semua topik';
  String _tingkat = 'Semua tingkat';

  List<Baris> _daftar() {
    final List<Baris> hasil = Db.i.semua('soal').where((s) {
      if (_topik != 'Semua topik' && s['topik'] != _topik) {
        return false;
      }
      if (_tingkat != 'Semua tingkat' && s['tingkat'] != _tingkat.replaceAll('Tingkat ', '')) {
        return false;
      }
      return true;
    }).toList();
    hasil.sort((a, b) => (a['id'] ?? '').compareTo(b['id'] ?? ''));
    return hasil;
  }

  // Buka form tambah (lama == null) atau ubah
  void _bukaForm({Baris? lama}) {
    final List<FieldDef> fields = [
      FieldDef(
        'topik',
        'Materi (topik)',
        jenis: JenisField.pilihan,
        opsi: Repo.namaTopik(),
        hint: 'Pilih topik',
      ),
      const FieldDef(
        'tingkat',
        'Tingkat',
        jenis: JenisField.pilihan,
        opsi: ['1', '2', '3'],
        hint: 'Pilih tingkat',
      ),
      const FieldDef(
        'tipe',
        'Tipe soal',
        jenis: JenisField.pilihan,
        opsi: ['Isian', 'Cerita', 'Uraian'],
        hint: 'Pilih tipe',
      ),
      const FieldDef(
        'pertanyaan',
        'Pertanyaan',
        jenis: JenisField.area,
        hint: 'Tulis pertanyaan di sini...',
        catatan: 'Tambah gambar pendukung belum tersedia',
      ),
      const FieldDef('kunci', 'Kunci jawaban / pedoman', hint: 'Contoh: 5/7'),
    ];

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanForm(
          judul: lama == null ? 'Tambah Soal' : 'Ubah Soal',
          fields: fields,
          nilaiAwal: lama ?? <String, String>{},
          onSimpan: (n) async {
            if (lama == null) {
              await Db.i.tambah('soal', n);
            } else {
              await Db.i.ubah('soal', lama['id'] ?? '', n);
            }
            return null;
          },
        ),
      ),
    );
  }

  Future<void> _hapus(Baris s) async {
    final bool ok = await konfirmasiHapus(context, s['pertanyaan'] ?? '');
    if (ok) {
      await Db.i.hapus('soal', s['id'] ?? '');
    }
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
                  HeaderHalaman(
                    judul: 'Manajemen Soal',
                    tombolKembali: widget.tombolKembali,
                  ),
                  Expanded(
                    child: KartuPutih(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _dropdown(
                                  _topik,
                                  ['Semua topik', ...Repo.namaTopik()],
                                  (v) {
                                    setState(() {
                                      _topik = v;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _dropdown(
                                  _tingkat,
                                  const [
                                    'Semua tingkat',
                                    'Tingkat 1',
                                    'Tingkat 2',
                                    'Tingkat 3',
                                  ],
                                  (v) {
                                    setState(() {
                                      _tingkat = v;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Expanded(
                            child: data.isEmpty
                                ? const TampilanKosong('Soal tidak ditemukan')
                                : ListView.builder(
                                    padding: const EdgeInsets.only(bottom: 70),
                                    itemCount: data.length,
                                    itemBuilder: (context, i) {
                                      final Baris s = data[i];
                                      final String topik = s['topik'] ?? '';
                                      return BarisItem(
                                        simbol: Repo.simbolTopik(topik),
                                        warna: Repo.warnaTopik(topik),
                                        judul: s['pertanyaan'] ?? '',
                                        keterangan: '$topik · Kunci: ${s['kunci']}',
                                        panah: false,
                                        bawah: Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Row(
                                            children: [
                                              Lencana(s['tipe'] ?? ''),
                                              const SizedBox(width: 6),
                                              Lencana(
                                                'Tingkat ${s['tingkat']}',
                                                warna: Tema.kuning,
                                              ),
                                            ],
                                          ),
                                        ),
                                        kanan: TombolUbahHapus(
                                          onUbah: () {
                                            _bukaForm(lama: s);
                                          },
                                          onHapus: () {
                                            _hapus(s);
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

  // Dropdown kecil untuk filter
  Widget _dropdown(String nilai, List<String> opsi, ValueChanged<String> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4FC),
        borderRadius: BorderRadius.circular(22),
      ),
      child: DropdownButton<String>(
        isExpanded: true,
        underline: const SizedBox(),
        value: nilai,
        style: const TextStyle(fontSize: 12, color: Tema.navy),
        items: opsi
            .map((o) => DropdownMenuItem<String>(value: o, child: Text(o)))
            .toList(),
        onChanged: (v) {
          if (v != null) {
            onChanged(v);
          }
        },
      ),
    );
  }
}

// Halaman penuh Manajemen Soal (dibuka dari Beranda Admin)
class HalamanSoalAdmin extends StatelessWidget {
  const HalamanSoalAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return const PembungkusHalaman(
      sebagaiTab: false,
      child: TabSoalAdmin(tombolKembali: true),
    );
  }
}
