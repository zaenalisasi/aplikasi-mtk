import 'package:flutter/material.dart';

// Komponen tampilan yang dipakai berulang di banyak halaman

class Tema {
  static const Color navy = Color(0xFF12355B);
  static const Color biru = Color(0xFF9EDCFB);
  static const Color ungu = Color(0xFFB1A5D6);
  static const Color unguMuda = Color(0xFFEEE9FB);
  static const Color kuning = Color(0xFFFEEEB8);
  static const Color mint = Color(0xFFB5F0DE);
  static const Color teal = Color(0xFF0E8C7F);
  static const Color pink = Color(0xFFE8A9CB);
  static const Color abu = Color(0xFF5B6B80);
  static const Color merah = Color(0xFFD64545);
  static const Color aktifNav = Color(0xFFA6EEF3);
}

void pesan(BuildContext context, String teks) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
}

/// Dialog konfirmasi hapus. Mengembalikan true jika pengguna memilih Hapus.
Future<bool> konfirmasiHapus(BuildContext context, String nama) async {
  final bool? hasil = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus data?'),
        content: Text('"$nama" akan dihapus dari database.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx, false);
            },
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx, true);
            },
            child: const Text('Hapus', style: TextStyle(color: Tema.merah)),
          ),
        ],
      );
    },
  );
  return hasil ?? false;
}

/// Latar belakang gradasi biru -> pink -> ungu
class LatarGradasi extends StatelessWidget {
  const LatarGradasi({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFA7DEFA),
            Color(0xFFE3EEFD),
            Color(0xFFFBE0EC),
            Color(0xFFE0D3F8),
          ],
        ),
      ),
      child: child,
    );
  }
}

/// Judul halaman dengan tombol kembali bulat
class HeaderHalaman extends StatelessWidget {
  const HeaderHalaman({
    super.key,
    required this.judul,
    this.subjudul,
    this.tombolKembali = true,
    this.aksi,
  });

  final String judul;
  final String? subjudul;
  final bool tombolKembali;

  /// Widget di kanan judul (misalnya ikon lonceng)
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          if (tombolKembali)
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: const CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: Icon(Icons.arrow_back_ios_new, size: 18, color: Tema.navy),
              ),
            ),
          if (tombolKembali) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Tema.navy,
                  ),
                ),
                if (subjudul != null)
                  Text(
                    subjudul!,
                    style: const TextStyle(fontSize: 11, color: Tema.navy),
                  ),
              ],
            ),
          ),
          if (aksi != null) aksi!,
        ],
      ),
    );
  }
}

/// Kartu putih besar bersudut membulat
class KartuPutih extends StatelessWidget {
  const KartuPutih({super.key, required this.child, this.padding = 16});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: const Color(0xF2FFFFFF),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Color(0x1A5B4B9A), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}

/// Kotak kecil berisi simbol (+, −, ×, ÷, ½) atau huruf
class KotakIkon extends StatelessWidget {
  const KotakIkon({
    super.key,
    required this.simbol,
    required this.warna,
    this.ukuran = 46,
  });

  final String simbol;
  final Color warna;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: warna,
        borderRadius: BorderRadius.circular(ukuran * 0.3),
      ),
      child: Text(
        simbol,
        style: TextStyle(
          fontSize: ukuran * 0.43,
          fontWeight: FontWeight.bold,
          color: Tema.navy,
        ),
      ),
    );
  }
}

/// Tombol biru lebar (Masuk, Simpan, Periksa jawaban, dan lain-lain)
class TombolBiru extends StatelessWidget {
  const TombolBiru({super.key, required this.teks, required this.onTap});

  final String teks;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Tema.biru,
          foregroundColor: Tema.navy,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        ),
        onPressed: onTap,
        child: Text(
          teks,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Tombol berbingkai (Batal, Keluar, Sebelumnya)
class TombolGaris extends StatelessWidget {
  const TombolGaris({
    super.key,
    required this.teks,
    required this.onTap,
    this.warna = Tema.navy,
  });

  final String teks;
  final VoidCallback onTap;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: warna,
          backgroundColor: Colors.white,
          side: BorderSide(color: warna.withAlpha(120)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        ),
        onPressed: onTap,
        child: Text(teks, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

/// Kotak pencarian
class KotakCari extends StatelessWidget {
  const KotakCari({
    super.key,
    required this.hint,
    required this.controller,
    required this.onChanged,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F4FC),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Tema.abu),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(hintText: hint, border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris daftar: ikon, judul, keterangan, widget kanan, panah.
/// Dipakai untuk topik, materi, soal, pengguna, dan lain-lain.
class BarisItem extends StatelessWidget {
  const BarisItem({
    super.key,
    required this.simbol,
    required this.warna,
    required this.judul,
    required this.keterangan,
    this.onTap,
    this.bawah,
    this.kanan,
    this.panah = true,
  });

  final String simbol;
  final Color warna;
  final String judul;
  final String keterangan;
  final VoidCallback? onTap;
  final Widget? bawah;
  final Widget? kanan;
  final bool panah;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            KotakIkon(simbol: simbol, warna: warna),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Tema.navy,
                    ),
                  ),
                  if (keterangan.isNotEmpty)
                    Text(
                      keterangan,
                      style: const TextStyle(fontSize: 11, color: Tema.abu),
                    ),
                  if (bawah != null) bawah!,
                ],
              ),
            ),
            if (kanan != null) kanan!,
            if (panah) const Icon(Icons.chevron_right, color: Tema.navy),
          ],
        ),
      ),
    );
  }
}

/// Ikon pensil dan tempat sampah untuk baris yang bisa diubah/dihapus (admin)
class TombolUbahHapus extends StatelessWidget {
  const TombolUbahHapus({super.key, required this.onUbah, required this.onHapus});

  final VoidCallback onUbah;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onUbah,
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Icon(Icons.edit_outlined, size: 20, color: Tema.navy),
          ),
        ),
        GestureDetector(
          onTap: onHapus,
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: Icon(Icons.delete_outline, size: 20, color: Tema.merah),
          ),
        ),
      ],
    );
  }
}

/// Lencana kecil berwarna (Isian, Tingkat 1, Online, dan lain-lain)
class Lencana extends StatelessWidget {
  const Lencana(this.teks, {super.key, this.warna = Tema.mint});

  final String teks;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(10)),
      child: Text(teks, style: const TextStyle(fontSize: 10, color: Tema.navy)),
    );
  }
}

/// Tab berbentuk pil (Terbaru | Sudah ada)
class TabPil extends StatelessWidget {
  const TabPil({
    super.key,
    required this.daftar,
    required this.indeks,
    required this.onTap,
  });

  final List<String> daftar;
  final int indeks;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1EFF8),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: List.generate(daftar.length, (i) {
          final bool aktif = i == indeks;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                onTap(i);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: aktif ? Tema.biru : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  daftar[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
                    color: Tema.navy,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Bar progres horizontal (0.0 - 1.0)
class BarProgres extends StatelessWidget {
  const BarProgres({super.key, required this.nilai, this.warna = Tema.ungu});

  final double nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: nilai.clamp(0.0, 1.0),
        minHeight: 7,
        color: warna,
        backgroundColor: Tema.unguMuda,
      ),
    );
  }
}

/// Bar navigasi bawah berisi huruf besar (B M L N P / B U M Q ...)
class BarNavigasi extends StatelessWidget {
  const BarNavigasi({
    super.key,
    required this.indeks,
    required this.onTap,
    required this.huruf,
    required this.label,
  });

  final int indeks;
  final ValueChanged<int> onTap;
  final List<String> huruf;
  final List<String> label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xCCFFFFFF),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(huruf.length, (i) {
          final bool aktif = i == indeks;
          return GestureDetector(
            onTap: () {
              onTap(i);
            },
            child: Column(
              children: [
                Container(
                  width: 50,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: aktif ? Tema.aktifNav : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    huruf[i],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: aktif ? Tema.teal : Tema.navy,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(label[i], style: const TextStyle(fontSize: 10, color: Tema.navy)),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/// Baris kotak pecahan untuk gambar bantu (isi = jumlah kotak berwarna)
class KotakPecahan extends StatelessWidget {
  const KotakPecahan({
    super.key,
    required this.total,
    required this.isi,
    this.mulai = 0,
    this.warna = Tema.ungu,
  });

  final int total;
  final int isi;
  final int mulai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final bool terisi = i >= mulai && i < mulai + isi;
        return Container(
          width: 28,
          height: 28,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: terisi ? warna : Colors.white,
            border: Border.all(color: Tema.ungu, width: 1.5),
            borderRadius: BorderRadius.circular(6),
          ),
        );
      }),
    );
  }
}

/// Teks kosong di tengah (daftar tidak ada isinya)
class TampilanKosong extends StatelessWidget {
  const TampilanKosong(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          teks,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Tema.abu),
        ),
      ),
    );
  }
}

/// Pembungkus halaman: bila [sebagaiTab] true, isi dipakai apa adanya di dalam
/// tab (latar dan SafeArea sudah disediakan halaman utama). Bila false,
/// dibungkus Scaffold + latar gradasi sebagai halaman penuh.
class PembungkusHalaman extends StatelessWidget {
  const PembungkusHalaman({
    super.key,
    required this.sebagaiTab,
    required this.child,
  });

  final bool sebagaiTab;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (sebagaiTab) {
      return child;
    }
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(child: child),
      ),
    );
  }
}
