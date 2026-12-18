import 'package:flutter/material.dart';

import 'komponen.dart';

/// Jenis isian pada [HalamanForm].
///
/// - teks, sandi, area: kolom teks biasa, kolom password, kolom teks panjang
/// - pilihan: dropdown satu pilihan (nilai = salah satu opsi)
/// - banyakPilihan: kotak centang (nilai = "4A,4B")
/// - tanggal: pemilih tanggal (nilai = "2026-12-30")
/// - jam: pemilih jam (nilai = "07:30")
/// - daftar: daftar isian yang bisa ditambah (nilai = "satu||dua||tiga")
enum JenisField { teks, sandi, area, pilihan, banyakPilihan, tanggal, jam, daftar }

class FieldDef {
  const FieldDef(
    this.kunci,
    this.label, {
    this.hint = '',
    this.jenis = JenisField.teks,
    this.opsi = const <String>[],
    this.wajib = true,
    this.terkunci = false,
    this.catatan = '',
  });

  /// Nama kolom di spreadsheet
  final String kunci;
  final String label;
  final String hint;
  final JenisField jenis;
  final List<String> opsi;
  final bool wajib;

  /// true = tidak bisa diubah (tampil abu-abu)
  final bool terkunci;

  /// teks kecil di bawah isian
  final String catatan;
}

/// Halaman form serbaguna untuk tambah/ubah data (pengguna, materi, soal, informasi).
///
/// [onSimpan] menerima nilai semua kolom (Map kunci -> String). Kembalikan
/// pesan galat (String) jika gagal, atau null jika berhasil. Jika berhasil,
/// halaman menutup dan mengembalikan true ke halaman pemanggil.
class HalamanForm extends StatefulWidget {
  const HalamanForm({
    super.key,
    required this.judul,
    required this.fields,
    required this.onSimpan,
    this.subjudul,
    this.nilaiAwal = const <String, String>{},
    this.teksSimpan = 'Simpan',
  });

  final String judul;
  final String? subjudul;
  final List<FieldDef> fields;
  final Map<String, String> nilaiAwal;
  final Future<String?> Function(Map<String, String> nilai) onSimpan;
  final String teksSimpan;

  @override
  State<HalamanForm> createState() => _HalamanFormState();
}

class _HalamanFormState extends State<HalamanForm> {
  final Map<String, String> _nilai = <String, String>{};
  final Map<String, TextEditingController> _pengendali =
      <String, TextEditingController>{};
  final Map<String, List<TextEditingController>> _daftar =
      <String, List<TextEditingController>>{};

  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    for (final FieldDef f in widget.fields) {
      final String awal = widget.nilaiAwal[f.kunci] ?? '';
      _nilai[f.kunci] = awal;
      if (f.jenis == JenisField.teks ||
          f.jenis == JenisField.sandi ||
          f.jenis == JenisField.area) {
        _pengendali[f.kunci] = TextEditingController(text: awal);
      }
      if (f.jenis == JenisField.daftar) {
        final List<String> isi = awal.isEmpty ? <String>[''] : awal.split('||');
        _daftar[f.kunci] = isi.map((e) => TextEditingController(text: e)).toList();
      }
    }
  }

  @override
  void dispose() {
    for (final TextEditingController c in _pengendali.values) {
      c.dispose();
    }
    for (final List<TextEditingController> l in _daftar.values) {
      for (final TextEditingController c in l) {
        c.dispose();
      }
    }
    super.dispose();
  }

  // Kumpulkan nilai dari semua pengendali ke satu Map
  Map<String, String> _kumpulkan() {
    final Map<String, String> hasil = Map<String, String>.from(_nilai);
    _pengendali.forEach((k, c) {
      hasil[k] = c.text.trim();
    });
    _daftar.forEach((k, l) {
      hasil[k] = l
          .map((c) => c.text.trim())
          .where((e) => e.isNotEmpty)
          .join('||');
    });
    return hasil;
  }

  Future<void> _simpan() async {
    final Map<String, String> nilai = _kumpulkan();
    for (final FieldDef f in widget.fields) {
      if (f.wajib && (nilai[f.kunci] ?? '').isEmpty) {
        pesan(context, 'Lengkapi isian "${f.label}" dulu ya');
        return;
      }
    }
    setState(() {
      _menyimpan = true;
    });
    final String? galat = await widget.onSimpan(nilai);
    if (!mounted) {
      return;
    }
    setState(() {
      _menyimpan = false;
    });
    if (galat != null) {
      pesan(context, galat);
      return;
    }
    pesan(context, 'Tersimpan');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              HeaderHalaman(judul: widget.judul, subjudul: widget.subjudul),
              Expanded(
                child: KartuPutih(
                  child: ListView(
                    children: [
                      ...widget.fields.map(_bangunField),
                      const SizedBox(height: 8),
                      Opacity(
                        opacity: _menyimpan ? 0.5 : 1,
                        child: TombolBiru(
                          teks: _menyimpan ? 'Menyimpan...' : widget.teksSimpan,
                          onTap: () {
                            if (!_menyimpan) {
                              _simpan();
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      TombolGaris(
                        teks: 'Batal',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const TextStyle _gayaLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Tema.navy,
  );

  InputDecoration _hias(String hint, {bool terkunci = false}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: terkunci ? const Color(0xFFEDEBF3) : const Color(0xFFF6F4FC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _bangunField(FieldDef f) {
    Widget isi;
    switch (f.jenis) {
      case JenisField.teks:
      case JenisField.sandi:
      case JenisField.area:
        isi = TextField(
          controller: _pengendali[f.kunci],
          obscureText: f.jenis == JenisField.sandi,
          enabled: !f.terkunci,
          minLines: f.jenis == JenisField.area ? 3 : 1,
          maxLines: f.jenis == JenisField.area ? 6 : 1,
          decoration: _hias(f.hint, terkunci: f.terkunci),
        );
        break;
      case JenisField.pilihan:
        final String sekarang = _nilai[f.kunci] ?? '';
        isi = Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: f.terkunci ? const Color(0xFFEDEBF3) : const Color(0xFFF6F4FC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: DropdownButton<String>(
            isExpanded: true,
            underline: const SizedBox(),
            value: f.opsi.contains(sekarang) ? sekarang : null,
            hint: Text(f.hint.isEmpty ? 'Pilih' : f.hint),
            items: f.opsi
                .map((o) => DropdownMenuItem<String>(value: o, child: Text(o)))
                .toList(),
            onChanged: f.terkunci
                ? null
                : (v) {
                    setState(() {
                      _nilai[f.kunci] = v ?? '';
                    });
                  },
          ),
        );
        break;
      case JenisField.banyakPilihan:
        final List<String> dipilih = (_nilai[f.kunci] ?? '')
            .split(',')
            .where((e) => e.isNotEmpty)
            .toList();
        isi = Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF6F4FC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              ...f.opsi.map((o) {
                return CheckboxListTile(
                  dense: true,
                  title: Text(o),
                  value: dipilih.contains(o),
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        dipilih.add(o);
                      } else {
                        dipilih.remove(o);
                      }
                      dipilih.sort();
                      _nilai[f.kunci] = dipilih.join(',');
                    });
                  },
                );
              }),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${dipilih.length} dipilih',
                  style: const TextStyle(fontSize: 11, color: Tema.teal),
                ),
              ),
            ],
          ),
        );
        break;
      case JenisField.tanggal:
        isi = _kotakPilih(
          teks: (_nilai[f.kunci] ?? '').isEmpty ? f.hint : _nilai[f.kunci]!,
          ikon: Icons.calendar_today,
          kosong: (_nilai[f.kunci] ?? '').isEmpty,
          onTap: () async {
            final DateTime? awal = DateTime.tryParse(_nilai[f.kunci] ?? '');
            final DateTime? dipilih = await showDatePicker(
              context: context,
              initialDate: awal ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2035),
            );
            if (dipilih != null) {
              String d(int x) => x.toString().padLeft(2, '0');
              setState(() {
                _nilai[f.kunci] = '${dipilih.year}-${d(dipilih.month)}-${d(dipilih.day)}';
              });
            }
          },
        );
        break;
      case JenisField.jam:
        isi = _kotakPilih(
          teks: (_nilai[f.kunci] ?? '').isEmpty ? f.hint : _nilai[f.kunci]!,
          ikon: Icons.access_time,
          kosong: (_nilai[f.kunci] ?? '').isEmpty,
          onTap: () async {
            final TimeOfDay? dipilih = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (dipilih != null) {
              String d(int x) => x.toString().padLeft(2, '0');
              setState(() {
                _nilai[f.kunci] = '${d(dipilih.hour)}:${d(dipilih.minute)}';
              });
            }
          },
        );
        break;
      case JenisField.daftar:
        final List<TextEditingController> baris = _daftar[f.kunci]!;
        isi = Column(
          children: [
            ...List.generate(baris.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: Tema.mint,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(fontSize: 11, color: Tema.navy),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: baris[i],
                        decoration: _hias(f.hint),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Tema.merah),
                      onPressed: () {
                        setState(() {
                          if (baris.length > 1) {
                            baris.removeAt(i).dispose();
                          } else {
                            baris[0].clear();
                          }
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
            GestureDetector(
              onTap: () {
                setState(() {
                  baris.add(TextEditingController());
                });
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border.all(color: Tema.ungu),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  '+ Tambah langkah',
                  style: TextStyle(color: Tema.navy, fontSize: 12),
                ),
              ),
            ),
          ],
        );
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(f.label, style: _gayaLabel),
          const SizedBox(height: 6),
          isi,
          if (f.catatan.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                f.catatan,
                style: const TextStyle(fontSize: 10, color: Tema.abu),
              ),
            ),
        ],
      ),
    );
  }

  Widget _kotakPilih({
    required String teks,
    required IconData ikon,
    required bool kosong,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F4FC),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                teks.isEmpty ? 'Pilih' : teks,
                style: TextStyle(color: kosong ? Tema.abu : Tema.navy),
              ),
            ),
            Icon(ikon, size: 18, color: Tema.abu),
          ],
        ),
      ),
    );
  }
}
