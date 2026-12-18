import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'konfigurasi.dart';
import 'seed.dart';

// Satu baris tabel = Map nama kolom -> nilai (semua String, seperti sel spreadsheet)
typedef Baris = Map<String, String>;

/// Database aplikasi.
///
/// - Jika [urlSheets] diisi: data dibaca dari Google Sheets lewat Apps Script,
///   dan setiap tambah/ubah/hapus juga dikirim ke Sheets.
/// - Jika kosong: memakai [dataContoh] (berjalan di memori saja).
///
/// Satu sheet = satu tabel: pengguna, kelas, topik, materi, soal, nilai, informasi.
class Db extends ChangeNotifier {
  Db._();

  static final Db i = Db._();

  final Map<String, List<Baris>> _t = {};

  bool siap = false;

  /// true jika data berasal dari Google Sheets (bukan data contoh)
  bool daring = false;

  /// pesan galat terakhir (null jika tidak ada)
  String? galat;

  static const Map<String, String> _awalan = {
    'kelas': 'K',
    'topik': 'T',
    'materi': 'M',
    'soal': 'Q',
    'nilai': 'N',
    'informasi': 'I',
  };

  bool get sheetsDiatur => urlSheets.trim().isNotEmpty;

  String get statusSumber {
    if (daring) return 'Database: Google Sheets';
    if (sheetsDiatur) return 'Database: data contoh (Sheets gagal terhubung)';
    return 'Database: data contoh (offline)';
  }

  /// Muat data. Dipanggil sekali saat aplikasi dibuka.
  Future<void> muat() async {
    galat = null;
    daring = false;
    if (sheetsDiatur) {
      try {
        final http.Response r = await http
            .get(Uri.parse(urlSheets))
            .timeout(const Duration(seconds: 25));
        if (r.statusCode != 200) {
          throw Exception('status ${r.statusCode}');
        }
        final dynamic isi = jsonDecode(utf8.decode(r.bodyBytes));
        if (isi is! Map<String, dynamic>) {
          throw Exception('format data tidak dikenal');
        }
        if (isi.containsKey('galat')) {
          throw Exception(isi['galat']);
        }
        _t.clear();
        for (final MapEntry<String, dynamic> e in isi.entries) {
          final List<Baris> daftar = <Baris>[];
          for (final dynamic b in (e.value as List<dynamic>)) {
            final Baris baris = <String, String>{};
            (b as Map<dynamic, dynamic>).forEach((k, v) {
              baris[k.toString()] = v.toString();
            });
            daftar.add(baris);
          }
          _t[e.key] = daftar;
        }
        daring = true;
        siap = true;
        notifyListeners();
        return;
      } catch (e) {
        galat = 'Gagal terhubung ke Google Sheets: $e';
      }
    }
    _isiContoh();
    siap = true;
    notifyListeners();
  }

  /// Kembalikan seluruh data ke data contoh (hanya di memori).
  void resetKeContoh() {
    _isiContoh();
    daring = false;
    notifyListeners();
  }

  void _isiContoh() {
    _t.clear();
    dataContoh.forEach((tabel, daftar) {
      _t[tabel] = daftar.map((b) => Map<String, String>.from(b)).toList();
    });
  }

  // ---------------- baca ----------------

  /// Salinan daftar baris sebuah tabel (aman diurutkan).
  List<Baris> semua(String tabel) => List<Baris>.from(_t[tabel] ?? <Baris>[]);

  Baris? satu(String tabel, String id) {
    for (final Baris b in _t[tabel] ?? <Baris>[]) {
      if (b['id'] == id) {
        return b;
      }
    }
    return null;
  }

  /// Buat id baru, misalnya S013 atau Q089.
  /// Untuk tabel pengguna berikan [awalan]: 'S' siswa, 'G' guru, 'A' admin.
  String idBaru(String tabel, {String? awalan}) {
    final String p = awalan ?? _awalan[tabel] ?? 'X';
    int maks = 0;
    for (final Baris b in _t[tabel] ?? <Baris>[]) {
      final String id = b['id'] ?? '';
      if (id.startsWith(p)) {
        final int? n = int.tryParse(id.substring(p.length));
        if (n != null && n > maks) {
          maks = n;
        }
      }
    }
    return '$p${(maks + 1).toString().padLeft(3, '0')}';
  }

  // ---------------- tulis ----------------

  Future<Baris> tambah(String tabel, Baris data, {String? awalan}) async {
    final Baris baris = Map<String, String>.from(data);
    if ((baris['id'] ?? '').isEmpty) {
      baris['id'] = idBaru(tabel, awalan: awalan);
    }
    _t.putIfAbsent(tabel, () => <Baris>[]).add(baris);
    notifyListeners();
    await _kirim(<String, dynamic>{
      'aksi': 'tambah',
      'tabel': tabel,
      'data': baris,
    });
    return baris;
  }

  Future<void> ubah(String tabel, String id, Baris data) async {
    final Baris? b = satu(tabel, id);
    if (b == null) {
      return;
    }
    b.addAll(data);
    notifyListeners();
    await _kirim(<String, dynamic>{
      'aksi': 'ubah',
      'tabel': tabel,
      'id': id,
      'data': data,
    });
  }

  Future<void> hapus(String tabel, String id) async {
    _t[tabel]?.removeWhere((b) => b['id'] == id);
    notifyListeners();
    await _kirim(<String, dynamic>{
      'aksi': 'hapus',
      'tabel': tabel,
      'id': id,
    });
  }

  // Kirim perubahan ke Google Sheets (jika tersambung)
  Future<void> _kirim(Map<String, dynamic> isi) async {
    if (!daring) {
      return;
    }
    try {
      // text/plain agar tidak memicu preflight CORS di Chrome
      final http.Response r = await http
          .post(
            Uri.parse(urlSheets),
            headers: <String, String>{'Content-Type': 'text/plain;charset=utf-8'},
            body: jsonEncode(isi),
          )
          .timeout(const Duration(seconds: 25));
      if (r.statusCode >= 400) {
        galat = 'Sheets membalas ${r.statusCode}';
      }
    } catch (e) {
      galat = 'Gagal menyimpan ke Google Sheets: $e';
    }
    notifyListeners();
  }
}
