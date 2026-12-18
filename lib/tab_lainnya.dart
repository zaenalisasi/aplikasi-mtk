import 'package:flutter/material.dart';

import 'db.dart';
import 'komponen.dart';
import 'tab_profil.dart';

// Halaman Pengaturan Admin (dibuka dari Beranda): Profil & Keluar + status database
class TabLainnya extends StatefulWidget {
  const TabLainnya({super.key});

  @override
  State<TabLainnya> createState() => _TabLainnyaState();
}

class _TabLainnyaState extends State<TabLainnya> {
  // State: sedang memuat ulang data dari database
  bool _memuat = false;

  void _buka(Widget halaman) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => halaman));
  }

  Future<void> _muatUlang() async {
    setState(() {
      _memuat = true;
    });
    await Db.i.muat();
    if (!mounted) {
      return;
    }
    setState(() {
      _memuat = false;
    });
    pesan(context, 'Data dimuat ulang');
  }

  @override
  Widget build(BuildContext context) {
    return PembungkusHalaman(
      sebagaiTab: false,
      child: SingleChildScrollView(
      child: Column(
        children: [
          const HeaderHalaman(
            judul: 'Pengaturan',
            subjudul: 'Profil, keluar, dan database',
          ),
          KartuPutih(
            child: Column(
              children: [
                BarisItem(
                  simbol: 'P',
                  warna: Tema.ungu,
                  judul: 'Profil & Keluar',
                  keterangan: 'Ubah password atau keluar',
                  onTap: () {
                    _buka(const _HalamanProfilAdmin());
                  },
                ),
              ],
            ),
          ),
          // Status database (Google Sheets / data contoh)
          ListenableBuilder(
            listenable: Db.i,
            builder: (context, _) {
              return KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DATABASE',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Tema.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      Db.i.statusSumber,
                      style: const TextStyle(fontSize: 12, color: Tema.navy),
                    ),
                    if (Db.i.galat != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          Db.i.galat!,
                          style: const TextStyle(fontSize: 11, color: Tema.merah),
                        ),
                      ),
                    const SizedBox(height: 12),
                    TombolBiru(
                      teks: _memuat ? 'Memuat...' : 'Muat ulang dari database',
                      onTap: () {
                        if (!_memuat) {
                          _muatUlang();
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      ),
    );
  }
}

// Halaman penuh Profil Admin: membungkus TabProfil
class _HalamanProfilAdmin extends StatelessWidget {
  const _HalamanProfilAdmin();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: LatarGradasi(
        child: SafeArea(
          child: Column(
            children: [
              HeaderHalaman(judul: 'Profil Admin'),
              Expanded(child: TabProfil()),
            ],
          ),
        ),
      ),
    );
  }
}
