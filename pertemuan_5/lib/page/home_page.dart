import 'package:flutter/material.dart';
import '../catatan.dart';
import '../api_client.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Catatan>> _futureCatatan;

  @override
  void initState() {
    super.initState();
    _muatUlang();
  }

  Future<void> _muatUlang() async {
    final future = ApiClient.instance.getAll();
    setState(() {
      _futureCatatan = future;
    });
    try {
      await future;
    } catch (_) {
      // Error ditangani oleh FutureBuilder
    }
  }

  IconData _iconKategori(String k) {
    switch (k) {
      case 'Kuliah': return Icons.school_rounded;
      case 'Tugas': return Icons.assignment_rounded;
      case 'Pribadi': return Icons.person_rounded;
      default: return Icons.more_horiz_rounded;
    }
  }

  Future<void> _konfirmasiHapus(Catatan c) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan?'),
        content: Text('Apakah Anda yakin ingin menghapus "${c.judul}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (yakin == true) {
      try {
        await ApiClient.instance.delete(c.id!);
        _muatUlang();
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus: ${e.message}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Catatan (REST API)', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(onPressed: _muatUlang, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<List<Catatan>>(
        future: _futureCatatan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            final e = snapshot.error;
            final pesan = e is ApiException ? e.message : 'Error: $e';
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(pesan),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _muatUlang, child: const Text('Coba Lagi')),
                ],
              ),
            );
          }
          
          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const Center(child: Text('Belum ada catatan di server.'));
          }

          return RefreshIndicator(
            onRefresh: () async => _muatUlang(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: data.length,
              itemBuilder: (context, i) {
                final c = data[i];
                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Icon(_iconKategori(c.kategori), size: 20),
                    ),
                    title: Text(c.judul, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(c.isi, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                      onPressed: () => _konfirmasiHapus(c),
                    ),
                    onTap: () async {
                      await Navigator.pushNamed(context, '/detail', arguments: c);
                      _muatUlang();
                    },
                    onLongPress: () => _konfirmasiHapus(c),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/form');
          _muatUlang();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
