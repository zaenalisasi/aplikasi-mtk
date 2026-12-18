import 'package:flutter/material.dart';

import 'db.dart';
import 'halaman_materi_detail.dart';
import 'komponen.dart';
import 'repo.dart';

// Buka materi sebuah topik.
// - tidak ada materi : tampilkan pesan
// - satu materi      : langsung dibuka
// - banyak materi    : pilih dulu lewat bottom sheet
void bukaMateri(BuildContext context, String topik) {
  final List<Baris> daftar = Repo.materiDiTopik(topik);
  if (daftar.isEmpty) {
    pesan(context, 'Materi belum tersedia');
    return;
  }
  if (daftar.length == 1) {
    _bukaDetail(context, daftar.first);
    return;
  }
  showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Pilih materi · $topik',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Tema.navy,
                ),
              ),
            ),
            ...daftar.map((m) {
              return ListTile(
                leading: KotakIkon(
                  simbol: Repo.simbolTopik(topik),
                  warna: Repo.warnaTopik(topik),
                  ukuran: 40,
                ),
                title: Text(m['judul'] ?? ''),
                subtitle: Text('${Repo.langkahMateri(m).length} langkah'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.pop(ctx);
                  _bukaDetail(context, m);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

void _bukaDetail(BuildContext context, Baris materi) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => HalamanMateriDetail(materi: materi)),
  );
}
