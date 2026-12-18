import 'db.dart';

/// Pengguna yang sedang login.
class Sesi {
  static Baris? pengguna;

  static bool get sudahMasuk => pengguna != null;
  static String get id => pengguna?['id'] ?? '';
  static String get peran => pengguna?['peran'] ?? '';
  static String get nomor => pengguna?['nisn_nip'] ?? '';
  static String get nama => pengguna?['nama'] ?? '';
  static String get kelas => pengguna?['kelas'] ?? '';

  /// Nama depan untuk sapaan: "Ahmad Fauzi" -> "Ahmad", "Bu Siti Rahma" -> "Bu Siti"
  static String get namaSapaan {
    final List<String> bagian = nama.split(' ');
    if (peran == 'guru' && bagian.length >= 2) {
      return '${bagian[0]} ${bagian[1]}';
    }
    return bagian.isEmpty ? '' : bagian.first;
  }

  static String get inisial => nama.isEmpty ? '?' : nama[0].toUpperCase();

  /// Kelas yang diampu guru, misalnya ['4A', '4B']
  static List<String> get kelasDiampu =>
      kelas.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  /// Cari pengguna yang cocok. Mengembalikan true jika berhasil login.
  static bool masuk(String nomorLogin, String sandi) {
    for (final Baris b in Db.i.semua('pengguna')) {
      if (b['nisn_nip'] == nomorLogin.trim() && b['password'] == sandi) {
        pengguna = b;
        return true;
      }
    }
    return false;
  }

  static void keluar() {
    pengguna = null;
  }
}
