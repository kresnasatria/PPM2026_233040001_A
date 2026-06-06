import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../catatan.dart';

class DetailCatatanPage extends StatelessWidget {
  final Catatan catatan;
  const DetailCatatanPage({super.key, required this.catatan});

  IconData _iconKategori(String k) {
    switch (k) {
      case 'Kuliah': return Icons.school_rounded;
      case 'Tugas': return Icons.assignment_rounded;
      case 'Pribadi': return Icons.person_rounded;
      default: return Icons.more_horiz_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tgl = DateFormat('dd MMM yyyy, HH:mm').format(catatan.dibuatPada);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Catatan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () async {
              final result = await Navigator.pushNamed(context, '/form', arguments: catatan);
              if (result != null) {
                // If we edited, we might want to refresh. 
                // In this simple app, we just pop back to list to refresh.
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_iconKategori(catatan.kategori), size: 16, color: cs.onPrimaryContainer),
                      const SizedBox(width: 8),
                      Text(catatan.kategori, style: TextStyle(color: cs.onPrimaryContainer, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const Spacer(),
                Text(tgl, style: TextStyle(color: cs.onSurface.withOpacity(0.5), fontSize: 12)),
              ],
            ),
            const SizedBox(height: 24),
            Text(catatan.judul, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Divider(height: 48),
            Text(catatan.isi, style: const TextStyle(fontSize: 16, height: 1.6)),
          ],
        ),
      ),
    );
  }
}
