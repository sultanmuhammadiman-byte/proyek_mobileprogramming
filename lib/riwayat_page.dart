import 'package:flutter/material.dart';

import 'database_helper.dart';
import 'pesanan.dart';
import 'format.dart';

const List<String> daftarStatus = ['Diproses', 'Diantar', 'Selesai'];

class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  late Future<List<Pesanan>> _futurePesanan;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  void _muatData() {
    _futurePesanan = DatabaseHelper.instance.readAll(); // READ
  }

  Future<void> _ubahStatus(Pesanan pesanan, String statusBaru) async {
    final messenger = ScaffoldMessenger.of(context);
    await DatabaseHelper.instance.updateStatus(
      pesanan.id!,
      statusBaru,
    ); // UPDATE
    if (!mounted) return;
    setState(_muatData);
    messenger.showSnackBar(
      SnackBar(content: Text('Status diubah menjadi $statusBaru')),
    );
  }

  Future<void> _hapus(Pesanan pesanan) async {
    final messenger = ScaffoldMessenger.of(context);
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus pesanan?'),
        content: Text('Pesanan atas nama ${pesanan.namaPemesan} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;

    await DatabaseHelper.instance.delete(pesanan.id!); // DELETE
    if (!mounted) return;
    setState(_muatData);
    messenger.showSnackBar(const SnackBar(content: Text('Pesanan dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: FutureBuilder<List<Pesanan>>(
        future: _futurePesanan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }
          final daftar = snapshot.data ?? [];
          if (daftar.isEmpty) {
            return const Center(child: Text('Belum ada pesanan'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final p = daftar[index];
              return Card(
                child: ListTile(
                  isThreeLine: true,
                  leading: CircleAvatar(child: Text(p.nomorKursi)),
                  title: Text('${p.namaPemesan} • Kursi ${p.nomorKursi}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.menu,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text('${rupiah(p.total)} • ${p.metodeBayar}'),
                      Chip(
                        label: Text(p.status),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PopupMenuButton<String>(
                        tooltip: 'Ubah status',
                        icon: const Icon(Icons.edit),
                        onSelected: (status) => _ubahStatus(p, status),
                        itemBuilder: (_) => daftarStatus
                            .map(
                              (s) => PopupMenuItem<String>(
                                value: s,
                                child: Text(s),
                              ),
                            )
                            .toList(),
                      ),
                      IconButton(
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _hapus(p),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
