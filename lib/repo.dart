import 'package:flutter/material.dart';

import 'db.dart';

/// Kumpulan fungsi pencarian dan perhitungan di atas data Db.
/// Semua halaman memakai fungsi ini supaya aturan (kelulusan, progres,
/// kedaluwarsa informasi) konsisten.
class Repo {
  /// Skor minimal untuk dianggap lulus satu tingkat
  static const int batasLulus = 70;

  static const int jumlahTingkat = 3;

  static Db get _db => Db.i;

  // ================= topik & materi =================

  static List<Baris> topik() => _db.semua('topik');

  static Baris? topikNama(String nama) {
    for (final Baris t in _db.semua('topik')) {
      if (t['nama'] == nama) {
        return t;
      }
    }
    return null;
  }

  static List<String> namaTopik() => topik().map((t) => t['nama'] ?? '').toList();

  static Color warnaHex(String hex) {
    final int? n = int.tryParse('FF$hex', radix: 16);
    return Color(n ?? 0xFFDDDDDD);
  }

  static Color warnaTopik(String nama) =>
      warnaHex(topikNama(nama)?['warna'] ?? 'DDDDDD');

  static String simbolTopik(String nama) => topikNama(nama)?['simbol'] ?? '?';

  /// Daftar pelajaran (materi) di sebuah topik
  static List<Baris> materiDiTopik(String topik) =>
      _db.semua('materi').where((m) => m['topik'] == topik).toList();

  /// Langkah-langkah sebuah materi (kolom langkah dipisah "||")
  static List<String> langkahMateri(Baris materi) => (materi['langkah'] ?? '')
      .split('||')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  // ================= soal =================

  /// Soal pada topik dan tingkat tertentu (urut id)
  static List<Baris> soalDi(String topik, int tingkat) {
    final List<Baris> hasil = _db
        .semua('soal')
        .where((s) => s['topik'] == topik && s['tingkat'] == '$tingkat')
        .toList();
    hasil.sort((a, b) => (a['id'] ?? '').compareTo(b['id'] ?? ''));
    return hasil;
  }

  static int jumlahSoal(String topik, int tingkat) => soalDi(topik, tingkat).length;

  /// Bandingkan jawaban siswa dengan kunci (abaikan spasi, huruf besar-kecil,
  /// dan beda koma/titik pada angka).
  static bool jawabanBenar(String jawab, String kunci) {
    String rapi(String s) =>
        s.replaceAll(' ', '').toLowerCase().replaceAll(',', '.');
    final String a = rapi(jawab);
    final String b = rapi(kunci);
    if (a.isEmpty) {
      return false;
    }
    if (a == b) {
      return true;
    }
    final double? x = double.tryParse(a);
    final double? y = double.tryParse(b);
    return x != null && y != null && x == y;
  }

  /// Jika pertanyaan berbentuk "a/b + c/b" atau "a/b − c/b" kembalikan datanya
  /// (untuk menggambar kotak pecahan). Jika bukan, kembalikan null.
  static PecahanSoal? bacaPecahan(String pertanyaan) {
    final RegExp pola = RegExp(r'(\d+)\s*/\s*(\d+)\s*([+\-−])\s*(\d+)\s*/\s*(\d+)');
    final RegExpMatch? m = pola.firstMatch(pertanyaan);
    if (m == null) {
      return null;
    }
    final int b1 = int.parse(m.group(2)!);
    final int b2 = int.parse(m.group(5)!);
    if (b1 != b2 || b1 > 12) {
      return null;
    }
    return PecahanSoal(
      a: int.parse(m.group(1)!),
      c: int.parse(m.group(4)!),
      b: b1,
      kurang: m.group(3) != '+',
    );
  }

  // ================= nilai & progres siswa =================

  static List<Baris> nilaiSiswa(String nisn) =>
      _db.semua('nilai').where((n) => n['nisn'] == nisn).toList();

  /// Semua percobaan pada topik+tingkat, urut percobaan (1, 2, 3, ...)
  static List<Baris> percobaan(String nisn, String topik, int tingkat) {
    final List<Baris> hasil = nilaiSiswa(nisn)
        .where((n) => n['topik'] == topik && n['tingkat'] == '$tingkat')
        .toList();
    hasil.sort((a, b) => (int.tryParse(a['percobaan'] ?? '0') ?? 0)
        .compareTo(int.tryParse(b['percobaan'] ?? '0') ?? 0));
    return hasil;
  }

  /// Skor tertinggi pada topik+tingkat; null jika belum pernah dikerjakan
  static int? skorTerbaik(String nisn, String topik, int tingkat) {
    int? terbaik;
    for (final Baris n in percobaan(nisn, topik, tingkat)) {
      final int s = int.tryParse(n['skor'] ?? '0') ?? 0;
      if (terbaik == null || s > terbaik) {
        terbaik = s;
      }
    }
    return terbaik;
  }

  static bool tingkatLulus(String nisn, String topik, int tingkat) =>
      (skorTerbaik(nisn, topik, tingkat) ?? -1) >= batasLulus;

  /// Tingkat 1 selalu terbuka. Tingkat n terbuka jika tingkat n-1 sudah lulus.
  static bool tingkatTerbuka(String nisn, String topik, int tingkat) =>
      tingkat <= 1 || tingkatLulus(nisn, topik, tingkat - 1);

  static int jumlahTingkatLulus(String nisn, String topik) {
    int n = 0;
    for (int t = 1; t <= jumlahTingkat; t++) {
      if (tingkatLulus(nisn, topik, t)) {
        n++;
      }
    }
    return n;
  }

  /// Progres topik 0.0 - 1.0 (tingkat lulus / 3)
  static double progresTopik(String nisn, String topik) =>
      jumlahTingkatLulus(nisn, topik) / jumlahTingkat;

  static bool pernahMengerjakan(String nisn, String topik) =>
      nilaiSiswa(nisn).any((n) => n['topik'] == topik);

  /// Tingkat tertinggi yang pernah dikerjakan (0 jika belum ada)
  static int tingkatTertinggi(String nisn, String topik) {
    int maks = 0;
    for (final Baris n in nilaiSiswa(nisn)) {
      if (n['topik'] == topik) {
        final int t = int.tryParse(n['tingkat'] ?? '0') ?? 0;
        if (t > maks) {
          maks = t;
        }
      }
    }
    return maks;
  }

  /// Teks status di Beranda: "Selesai", "Tingkat 2", "Belum dimulai"
  static String infoProgres(String nisn, String topik) {
    if (jumlahTingkatLulus(nisn, topik) >= jumlahTingkat) {
      return 'Selesai';
    }
    if (!pernahMengerjakan(nisn, topik)) {
      return 'Belum dimulai';
    }
    return 'Tingkat ${tingkatTertinggi(nisn, topik)}';
  }

  /// Teks status di Latihan: "Tingkat 3 · selesai", "Belum dikerjakan"
  static String infoLatihan(String nisn, String topik) {
    if (!pernahMengerjakan(nisn, topik)) {
      return 'Belum dikerjakan';
    }
    final int t = tingkatTertinggi(nisn, topik);
    final String status = tingkatLulus(nisn, topik, t) ? 'selesai' : 'belum lulus';
    return 'Tingkat $t · $status';
  }

  /// Rata-rata skor semua percobaan pada satu topik (0 jika belum ada)
  static int rataTopik(String nisn, String topik) {
    final List<Baris> n =
        nilaiSiswa(nisn).where((x) => x['topik'] == topik).toList();
    if (n.isEmpty) {
      return 0;
    }
    int jumlah = 0;
    for (final Baris b in n) {
      jumlah += int.tryParse(b['skor'] ?? '0') ?? 0;
    }
    return (jumlah / n.length).round();
  }

  /// Rata-rata keseluruhan = rata-rata dari rata-rata topik yang sudah dikerjakan
  static int rataSiswa(String nisn) {
    int jumlah = 0;
    int banyak = 0;
    for (final String t in namaTopik()) {
      if (pernahMengerjakan(nisn, t)) {
        jumlah += rataTopik(nisn, t);
        banyak++;
      }
    }
    return banyak == 0 ? 0 : (jumlah / banyak).round();
  }

  /// Hasil terakhir yang dikerjakan siswa (null jika belum pernah)
  static Baris? nilaiTerakhir(String nisn) {
    Baris? terakhir;
    for (final Baris n in nilaiSiswa(nisn)) {
      if (terakhir == null ||
          (n['tanggal'] ?? '').compareTo(terakhir['tanggal'] ?? '') > 0) {
        terakhir = n;
      }
    }
    return terakhir;
  }

  /// Simpan hasil latihan. [detail] contoh "Q001:1;Q002:0".
  static Future<void> simpanNilai({
    required String nisn,
    required String topik,
    required int tingkat,
    required int benar,
    required int total,
    required String detail,
  }) async {
    final int skor = total == 0 ? 0 : ((benar / total) * 100).round();
    final int ke = percobaan(nisn, topik, tingkat).length + 1;
    await _db.tambah('nilai', <String, String>{
      'nisn': nisn,
      'topik': topik,
      'tingkat': '$tingkat',
      'skor': '$skor',
      'benar': '$benar',
      'total': '$total',
      'tanggal': sekarangTeks(),
      'percobaan': '$ke',
      'detail': detail,
    });
  }

  // ================= pengguna & kelas =================

  static List<Baris> pengguna(String peran) =>
      _db.semua('pengguna').where((p) => p['peran'] == peran).toList();

  static Baris? penggunaDariNomor(String nomor) {
    for (final Baris p in _db.semua('pengguna')) {
      if (p['nisn_nip'] == nomor) {
        return p;
      }
    }
    return null;
  }

  static List<String> namaKelas() {
    final List<String> hasil =
        _db.semua('kelas').map((k) => k['nama'] ?? '').toList();
    hasil.sort();
    return hasil;
  }

  static List<Baris> siswaDiKelas(String kelas) => pengguna('siswa')
      .where((p) => p['kelas'] == kelas)
      .toList();

  /// Semua siswa dari beberapa kelas (untuk guru)
  static List<Baris> siswaDiKelasKelas(List<String> daftarKelas) => pengguna('siswa')
      .where((p) => daftarKelas.contains(p['kelas']))
      .toList();

  static List<String> kelasDiampu(Baris guru) => (guru['kelas'] ?? '')
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();

  static List<Baris> guruDiKelas(String kelas) =>
      pengguna('guru').where((g) => kelasDiampu(g).contains(kelas)).toList();

  /// Nama wali kelas (guru pertama yang mengampu), atau "Belum ada wali"
  static String waliKelas(String kelas) {
    final List<Baris> g = guruDiKelas(kelas);
    return g.isEmpty ? 'Belum ada wali' : (g.first['nama'] ?? '');
  }

  /// Persentase siswa di suatu kelas yang sudah pernah latihan (0-100)
  static int persenSudahLatihan(String kelas) {
    final List<Baris> s = siswaDiKelas(kelas);
    if (s.isEmpty) {
      return 0;
    }
    final int sudah =
        s.where((x) => nilaiSiswa(x['nisn_nip'] ?? '').isNotEmpty).length;
    return ((sudah / s.length) * 100).round();
  }

  // ================= informasi =================

  /// Waktu berakhirnya informasi (tanggal + jam selesai), null jika format salah
  static DateTime? waktuSelesai(Baris info) {
    return DateTime.tryParse(
        '${info['tanggal'] ?? ''} ${info['jam_selesai'] ?? '23:59'}');
  }

  /// Informasi otomatis pindah ke tab "Sudah ada" setelah jam selesai lewat
  static bool kedaluwarsa(Baris info) {
    final DateTime? w = waktuSelesai(info);
    return w != null && DateTime.now().isAfter(w);
  }

  /// Informasi yang ditujukan untuk peran tertentu ('siswa' atau 'guru')
  static List<Baris> informasiUntuk(String peran) {
    final String tujuan = peran == 'guru' ? 'Guru' : 'Siswa';
    return _db
        .semua('informasi')
        .where((i) => i['untuk'] == 'Semua' || i['untuk'] == tujuan)
        .toList();
  }

  // ================= format tanggal =================

  static const List<String> _hari = [
    'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'
  ];
  static const List<String> _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  static String sekarangTeks() {
    final DateTime n = DateTime.now();
    String d(int x) => x.toString().padLeft(2, '0');
    return '${n.year}-${d(n.month)}-${d(n.day)} ${d(n.hour)}:${d(n.minute)}';
  }

  /// "2026-11-25" -> "Rabu, 25 Nov 2026"
  static String tanggalIndo(String iso) {
    final DateTime? t = DateTime.tryParse(iso);
    if (t == null) {
      return iso;
    }
    return '${_hari[t.weekday - 1]}, ${t.day} ${_bulan[t.month - 1]} ${t.year}';
  }

  /// "2026-11-25 14:20" -> "Rabu, 25 Nov · 14.20"
  static String waktuIndo(String teks) {
    final DateTime? t = DateTime.tryParse(teks);
    if (t == null) {
      return teks;
    }
    String d(int x) => x.toString().padLeft(2, '0');
    return '${_hari[t.weekday - 1]}, ${t.day} ${_bulan[t.month - 1]} · '
        '${d(t.hour)}.${d(t.minute)}';
  }

  // ================= statistik (admin) =================

  static int jumlahPeran(String peran) => pengguna(peran).length;
}

/// Data soal penjumlahan/pengurangan pecahan sebaya untuk gambar kotak.
class PecahanSoal {
  final int a;
  final int c;
  final int b;
  final bool kurang;

  const PecahanSoal({
    required this.a,
    required this.c,
    required this.b,
    required this.kurang,
  });
}

// Pembantu kecil: nama siswa dari NISN
String namaDariNisn(String nisn) {
  final Baris? p = Repo.penggunaDariNomor(nisn);
  return p?['nama'] ?? nisn;
}
