import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'komponen.dart';

// Latihan Matematika Susun: siswa mengisi kotak kosong pada hitungan bersusun
// (tambah, kurang, kali, bagi) dan pohon faktor prima. StatefulWidget karena
// soal, isian, dan skor berubah.

const Color _ungu = Color(0xFF667EEA);
const Color _jingga = Color(0xFFF4A261);
const Color _hijau = Color(0xFF00A651);
const Color _merahSalah = Color(0xFFE53935);
const double _lebarSel = 36;

// ------------------------------------------------------------------ model data

// Satu kotak isian
class _Kotak {
  _Kotak(this.harapan, {this.maks = 1});

  final String harapan; // jawaban yang benar
  final int maks; // jumlah digit maksimum
  final TextEditingController c = TextEditingController();
  final FocusNode fokus = FocusNode();
  bool? benar; // null = belum diperiksa

  void lepas() {
    c.dispose();
    fokus.dispose();
  }
}

// Satu sel pada grid: kosong, angka tetap, atau kotak isian
class _Sel {
  _Sel.kosong()
      : teks = null,
        kotak = null;
  _Sel.teks(this.teks) : kotak = null;
  _Sel.kotak(this.kotak) : teks = null;

  final String? teks;
  final _Kotak? kotak;
}

// Satu baris grid
class _Baris {
  _Baris(
    this.sel, {
    this.garis = false,
    this.tandaGaris = '',
    this.gutter = '',
  });

  final List<_Sel> sel;
  final bool garis; // garis di atas baris
  final String tandaGaris; // tanda (+, ×) di ujung kanan garis
  final String gutter; // teks di kiri baris (khusus pembagian)
}

// Satu soal lengkap
class _Soal {
  _Soal({required this.judul, this.pembagi, this.faktor});

  final List<String> judul; // potongan teks; indeks ganjil ditebalkan
  final List<_Baris> baris = [];
  _Baris? atas; // baris hasil bagi (khusus pembagian)
  final int? pembagi;
  final _SoalFaktor? faktor;
  final List<_Kotak> semua = [];

  void lepas() {
    for (final _Kotak k in semua) {
      k.lepas();
    }
  }
}

// Data pohon faktor prima
class _SoalFaktor {
  _SoalFaktor(this.n, this.simpul, this.lingkaran, this.faktor);

  final int n;
  final List<int> simpul; // bilangan komposit di tiap tingkat (n, n/p1, ...)
  final List<_Kotak> lingkaran; // kotak isian bilangan prima
  final List<int> faktor; // semua faktor prima berurutan
}

// ------------------------------------------------------------------- pembuat soal

List<_Sel> _selKosong(int w) => List.generate(w, (_) => _Sel.kosong());

// Angka tetap, rata kanan di selebar w kolom
List<_Sel> _selTeks(String s, int w) {
  final List<_Sel> r = _selKosong(w);
  for (int i = 0; i < s.length; i++) {
    r[w - s.length + i] = _Sel.teks(s[i]);
  }
  return r;
}

// Kotak isian untuk tiap digit s, berakhir di kolom akhir
List<_Sel> _selKotak(String s, int w, int akhir, List<_Kotak> semua) {
  final List<_Sel> r = _selKosong(w);
  for (int i = 0; i < s.length; i++) {
    final _Kotak k = _Kotak(s[i]);
    semua.add(k);
    r[akhir - (s.length - 1 - i)] = _Sel.kotak(k);
  }
  return r;
}

_Soal _soalTambah(int a, int b) {
  final int hasil = a + b;
  final int w = max(max('$a'.length, '$b'.length), '$hasil'.length);
  final _Soal s = _Soal(judul: ['Hitung: ', '$a', ' + ', '$b']);
  s.baris
    ..add(_Baris(_selTeks('$a', w)))
    ..add(_Baris(_selTeks('$b', w)))
    ..add(_Baris(
      _selKotak('$hasil', w, w - 1, s.semua),
      garis: true,
      tandaGaris: '+',
    ));
  return s;
}

_Soal _soalKurang(int a, int b) {
  final int hasil = a - b;
  final int w = '$a'.length;
  final _Soal s = _Soal(judul: ['Hitung: ', '$a', ' − ', '$b']);
  s.baris
    ..add(_Baris(_selTeks('$a', w)))
    ..add(_Baris(_selTeks('$b', w)))
    ..add(_Baris(
      _selKotak('$hasil', w, w - 1, s.semua),
      garis: true,
      tandaGaris: '−',
    ));
  return s;
}

_Soal _soalKali(int a, int b) {
  final int hasil = a * b;
  final String sb = '$b';
  final int w = max('$hasil'.length, max('$a'.length, sb.length));
  final _Soal s = _Soal(judul: ['Hitung: ', '$a', ' × ', '$b']);
  final List<_Baris> daftar = s.baris;
  daftar.add(_Baris(_selTeks('$a', w)));
  daftar.add(_Baris(_selTeks(sb, w)));
  for (int j = 0; j < sb.length; j++) {
    final int d = int.parse(sb[sb.length - 1 - j]);
    daftar.add(_Baris(
      _selKotak('${a * d}', w, w - 1 - j, s.semua),
      garis: j == 0,
      tandaGaris: j == 0 ? '×' : '',
    ));
  }
  if (sb.length > 1) {
    daftar.add(_Baris(
      _selKotak('$hasil', w, w - 1, s.semua),
      garis: true,
      tandaGaris: '+',
    ));
  }
  return s;
}

// Pembagian bersusun (a habis dibagi b)
_Soal _soalBagi(int a, int b) {
  final String sa = '$a';
  final int w = sa.length;
  final _Soal s = _Soal(judul: ['Hitung: ', '$a', ' ÷ ', '$b'], pembagi: b);
  final List<_Baris> daftar = s.baris;
  daftar.add(_Baris(_selTeks(sa, w), gutter: '$b'));

  final List<_Sel> atas = _selKosong(w);
  int k = 0;
  int cur = int.parse(sa[0]);
  while (cur < b && k < w - 1) {
    k++;
    cur = cur * 10 + int.parse(sa[k]);
  }
  while (true) {
    final int q = cur ~/ b;
    final int kali = q * b;
    final int sisa = cur - kali;
    final _Kotak kq = _Kotak('$q');
    s.semua.add(kq);
    atas[k] = _Sel.kotak(kq);
    daftar.add(_Baris(_selKotak('$kali', w, k, s.semua), gutter: '−'));
    daftar.add(_Baris(_selKotak('$sisa', w, k, s.semua), garis: true));
    if (k >= w - 1) {
      break;
    }
    k++;
    cur = sisa * 10 + int.parse(sa[k]);
  }
  s.atas = _Baris(atas);
  return s;
}

_Soal _soalFaktor(int n) {
  final List<int> faktor = [];
  int sisa = n;
  for (int p = 2; p * p <= sisa; p++) {
    while (sisa % p == 0) {
      faktor.add(p);
      sisa ~/= p;
    }
  }
  if (sisa > 1) {
    faktor.add(sisa);
  }
  // Simpul komposit: n, n/f0, n/(f0*f1), ... sampai tersisa satu bilangan prima
  final List<int> simpul = [];
  int cur = n;
  for (int i = 0; i < faktor.length - 1; i++) {
    simpul.add(cur);
    cur ~/= faktor[i];
  }
  final List<_Kotak> lingkaran =
      faktor.map((f) => _Kotak('$f', maks: 3)).toList();
  final _Soal s = _Soal(
    judul: ['Faktorkan prima dari: ', '$n'],
    faktor: _SoalFaktor(n, simpul, lingkaran, faktor),
  );
  s.semua.addAll(lingkaran);
  return s;
}

bool _prima(int n) {
  if (n < 2) {
    return false;
  }
  for (int i = 2; i * i <= n; i++) {
    if (n % i == 0) {
      return false;
    }
  }
  return true;
}

// =============================================================== widget utama

class KalkulatorSusun extends StatefulWidget {
  const KalkulatorSusun({super.key, this.operasiAwal = 0});

  /// 0 = tambah, 1 = kurang, 2 = kali, 3 = bagi, 4 = faktor
  final int operasiAwal;

  @override
  State<KalkulatorSusun> createState() => _KalkulatorSusunState();
}

class _KalkulatorSusunState extends State<KalkulatorSusun> {
  static const List<String> _simbol = ['+', '−', '×', '÷', '🌳'];
  static const List<String> _nama = ['Tambah', 'Kurang', 'Kali', 'Bagi', 'Faktor'];

  final Random _acak = Random();

  // State: operasi, soal, skor, dan status hasil
  int _op = 0;
  late _Soal _soal;
  int _benar = 0;
  int _salah = 0;
  bool _tampilHasil = false;

  @override
  void initState() {
    super.initState();
    _op = widget.operasiAwal;
    _soal = _buat(_op);
  }

  @override
  void dispose() {
    _soal.lepas();
    super.dispose();
  }

  _Soal _buat(int op) {
    switch (op) {
      case 0:
        return _soalTambah(100 + _acak.nextInt(800), 100 + _acak.nextInt(800));
      case 1:
        final int a = 200 + _acak.nextInt(800);
        final int b = 100 + _acak.nextInt(a - 100);
        return _soalKurang(a, b);
      case 2:
        return _soalKali(10 + _acak.nextInt(90), 10 + _acak.nextInt(90));
      case 3:
        final int b = 2 + _acak.nextInt(8);
        return _soalBagi(b * (100 + _acak.nextInt(900)), b);
      default:
        int n = 12 + _acak.nextInt(139);
        while (_prima(n)) {
          n = 12 + _acak.nextInt(139);
        }
        return _soalFaktor(n);
    }
  }

  // Controller lama dibuang setelah frame selesai agar tidak dipakai saat dibongkar
  void _lepasNanti(_Soal lama) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      lama.lepas();
    });
  }

  void _ganti(int op) {
    if (op == _op) {
      return;
    }
    final _Soal lama = _soal;
    setState(() {
      _op = op;
      _soal = _buat(op);
      _tampilHasil = false;
    });
    _lepasNanti(lama);
  }

  void _soalBaru() {
    final _Soal lama = _soal;
    setState(() {
      _soal = _buat(_op);
      _tampilHasil = false;
    });
    _lepasNanti(lama);
  }

  void _reset() {
    setState(() {
      for (final _Kotak k in _soal.semua) {
        k.c.clear();
        k.benar = null;
      }
      _tampilHasil = false;
    });
  }

  void _cek() {
    FocusScope.of(context).unfocus();
    final bool kosong = _soal.semua.any((k) => k.c.text.trim().isEmpty);
    if (kosong) {
      pesan(context, 'Isi semua kotak dulu ya');
      return;
    }
    bool semuaBenar = true;
    for (final _Kotak k in _soal.semua) {
      final bool ok = k.c.text.trim() == k.harapan;
      k.benar = ok;
      if (!ok) {
        semuaBenar = false;
      }
    }
    setState(() {
      if (semuaBenar) {
        _benar++;
      } else {
        _salah++;
      }
      _tampilHasil = true;
    });
    pesan(context, semuaBenar ? 'Benar! Hebat 🎉' : 'Belum tepat, coba perbaiki kotak yang merah');
  }

  @override
  Widget build(BuildContext context) {
    return KartuPutih(
      child: Column(
        children: [
          _barisOperasi(),
          const SizedBox(height: 10),
          _infoSoal(),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _soal.faktor != null ? _pohon(_soal.faktor!) : _papan(),
              ),
            ),
          ),
          if (_tampilHasil && _soal.faktor != null) _hasilFaktor(_soal.faktor!),
          const SizedBox(height: 12),
          _tombol('🎲 Acak Soal', _jingga, _soalBaru),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _tombol('✅ Cek Jawaban', _hijau, _cek)),
              const SizedBox(width: 8),
              Expanded(child: _tombol('🔄 Reset', _ungu, _reset)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F2FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Benar: $_benar | Salah: $_salah',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Tema.navy),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisOperasi() {
    return Row(
      children: List.generate(5, (i) {
        final bool aktif = i == _op;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              _ganti(i);
            },
            child: Container(
              margin: EdgeInsets.only(right: i < 4 ? 6 : 0),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: aktif ? _ungu : Colors.white,
                border: Border.all(color: _ungu, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    _simbol[i],
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: aktif ? Colors.white : _ungu,
                    ),
                  ),
                  Text(
                    _nama[i],
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: aktif ? Colors.white : _ungu,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _infoSoal() {
    final List<TextSpan> potongan = [];
    for (int i = 0; i < _soal.judul.length; i++) {
      potongan.add(TextSpan(
        text: _soal.judul[i],
        style: TextStyle(
          fontWeight: i.isOdd ? FontWeight.bold : FontWeight.normal,
        ),
      ));
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2FF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 12, color: Tema.abu),
          children: potongan,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _tombol(String teks, Color warna, VoidCallback aksi) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: warna,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: aksi,
        child: Text(
          teks,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // ------------------------------------------------------------- papan susun

  Widget _papan() {
    final bool bagi = _soal.pembagi != null;
    final int w = _soal.baris.first.sel.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (bagi && _soal.atas != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(width: 47),
              ..._soal.atas!.sel.map(_selWidget),
            ],
          ),
        ...List.generate(_soal.baris.length, (i) {
          return _barisWidget(_soal.baris[i], w, bagi, i == 0);
        }),
      ],
    );
  }

  Widget _barisWidget(_Baris b, int w, bool bagi, bool pertama) {
    final Widget sel = Row(
      mainAxisSize: MainAxisSize.min,
      children: b.sel.map(_selWidget).toList(),
    );
    final Widget garis = b.garis
        ? Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: _lebarSel * w, height: 3, color: Tema.navy),
                SizedBox(
                  width: 24,
                  child: Text(
                    b.tandaGaris,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Tema.navy,
                    ),
                  ),
                ),
              ],
            ),
          )
        : const SizedBox.shrink();

    if (!bagi) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [garis, sel],
      );
    }
    // Pembagian: gutter di kiri, lalu garis tegak (dan garis atas di baris pertama)
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 44,
          child: Padding(
            padding: const EdgeInsets.only(right: 6, top: 4),
            child: Text(
              b.gutter,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: b.gutter == '−' ? _merahSalah : Tema.navy,
              ),
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border(
              left: const BorderSide(color: Tema.navy, width: 3),
              top: pertama
                  ? const BorderSide(color: Tema.navy, width: 3)
                  : BorderSide.none,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [garis, sel],
          ),
        ),
      ],
    );
  }

  Widget _selWidget(_Sel s) {
    if (s.kotak != null) {
      return _kotakWidget(s.kotak!, lebar: 34, margin: 1);
    }
    return SizedBox(
      width: _lebarSel,
      height: 42,
      child: Center(
        child: Text(
          s.teks ?? '',
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Tema.navy,
          ),
        ),
      ),
    );
  }

  Widget _kotakWidget(_Kotak k, {double lebar = 34, double margin = 0}) {
    final Color warna = k.benar == null
        ? const Color(0xFFB0B0B0)
        : (k.benar! ? _hijau : _merahSalah);
    return Container(
      width: lebar + margin * 2,
      height: 42,
      padding: EdgeInsets.symmetric(horizontal: margin, vertical: 2),
      child: TextField(
        controller: k.c,
        focusNode: k.fokus,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: k.maks,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Tema.navy,
        ),
        onChanged: (v) {
          if (k.benar != null) {
            setState(() {
              k.benar = null;
            });
          }
          if (v.length >= k.maks) {
            FocusScope.of(context).nextFocus();
          }
        },
        decoration: InputDecoration(
          counterText: '',
          isDense: true,
          filled: true,
          fillColor: k.benar == null
              ? Colors.white
              : (k.benar! ? const Color(0xFFE6F7EC) : const Color(0xFFFDECEC)),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(color: warna, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(6),
            borderSide: BorderSide(
              color: k.benar == null ? _ungu : warna,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ pohon faktor

  Widget _pohon(_SoalFaktor f) {
    final int m = f.simpul.length; // jumlah simpul komposit
    const double x0 = 130;
    const double dx = 32;
    const double dy = 58;
    const double lebar = 360;
    final double tinggi = dy * m + 84;

    Offset pusatSimpul(int i) => Offset(x0 + i * dx, 26 + i * dy);
    Offset pusatKiri(int i) => Offset(pusatSimpul(i).dx - 44, pusatSimpul(i).dy + 50);
    Offset pusatAkhir() =>
        Offset(pusatSimpul(m - 1).dx + dx, pusatSimpul(m - 1).dy + dy);

    final List<Widget> isi = [
      Positioned.fill(
        child: CustomPaint(
          painter: _GarisPohon(
            [
              for (int i = 0; i < m; i++) ...[
                _Garis(pusatSimpul(i) + const Offset(-8, 16), pusatKiri(i) + const Offset(6, -22)),
                if (i < m - 1)
                  _Garis(pusatSimpul(i) + const Offset(8, 16), pusatSimpul(i + 1) + const Offset(-8, -16)),
              ],
              _Garis(pusatSimpul(m - 1) + const Offset(8, 16), pusatAkhir() + const Offset(-6, -22)),
            ],
          ),
        ),
      ),
    ];

    for (int i = 0; i < m; i++) {
      final Offset p = pusatSimpul(i);
      isi.add(Positioned(
        left: p.dx - 28,
        top: p.dy - 16,
        child: Container(
          width: 56,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Tema.navy, width: 2),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '${f.simpul[i]}',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
        ),
      ));
      final Offset c = pusatKiri(i);
      isi.add(_lingkaran(f.lingkaran[i], c));
    }
    isi.add(_lingkaran(f.lingkaran[m], pusatAkhir()));

    return SizedBox(
      width: lebar,
      height: tinggi,
      child: Stack(children: isi),
    );
  }

  Widget _lingkaran(_Kotak k, Offset pusat) {
    final Color warna = k.benar == null
        ? const Color(0xFFB0B0B0)
        : (k.benar! ? _hijau : _merahSalah);
    return Positioned(
      left: pusat.dx - 24,
      top: pusat.dy - 24,
      child: SizedBox(
        width: 48,
        height: 48,
        child: TextField(
          controller: k.c,
          focusNode: k.fokus,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: k.maks,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Tema.navy,
          ),
          onChanged: (v) {
            if (k.benar != null) {
              setState(() {
                k.benar = null;
              });
            }
          },
          decoration: InputDecoration(
            counterText: '',
            filled: true,
            fillColor: k.benar == null
                ? Colors.white
                : (k.benar! ? const Color(0xFFE6F7EC) : const Color(0xFFFDECEC)),
            contentPadding: EdgeInsets.zero,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: warna, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: BorderSide(color: k.benar == null ? _ungu : warna, width: 2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _hasilFaktor(_SoalFaktor f) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        border: Border.all(color: _jingga, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text(
            'Faktorisasi Prima:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Tema.navy,
            ),
          ),
          Text(
            '${f.n} = ${f.faktor.join(' × ')}',
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _hijau,
            ),
          ),
        ],
      ),
    );
  }
}

// Garis penghubung pada pohon faktor
class _Garis {
  const _Garis(this.dari, this.ke);

  final Offset dari;
  final Offset ke;
}

class _GarisPohon extends CustomPainter {
  _GarisPohon(this.garis);

  final List<_Garis> garis;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint cat = Paint()
      ..color = Tema.navy
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final _Garis g in garis) {
      canvas.drawLine(g.dari, g.ke, cat);
    }
  }

  @override
  bool shouldRepaint(covariant _GarisPohon lama) => true;
}

// Halaman penuh Latihan Matematika Susun (dibuka dari detail materi)
class HalamanKalkulatorSusun extends StatelessWidget {
  const HalamanKalkulatorSusun({super.key, this.operasiAwal = 0});

  final int operasiAwal;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              const HeaderHalaman(
                judul: 'Latihan Matematika Susun',
                subjudul: 'Isi kotak yang kosong, lalu cek jawabanmu',
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: KalkulatorSusun(operasiAwal: operasiAwal),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nomor operasi untuk nama topik (0 tambah, 1 kurang, 2 kali, 3 bagi,
/// 4 faktor), atau -1 bila topik tidak memakai latihan susun.
int operasiUntukTopik(String namaTopik) {
  final String t = namaTopik.toLowerCase();
  if (t.contains('penjumlahan')) {
    return 0;
  }
  if (t.contains('pengurangan')) {
    return 1;
  }
  if (t.contains('perkalian')) {
    return 2;
  }
  if (t.contains('pembagian')) {
    return 3;
  }
  if (t.contains('faktor')) {
    return 4;
  }
  return -1;
}
