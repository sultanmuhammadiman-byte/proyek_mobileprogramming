import 'package:flutter/material.dart';

import 'keranjang.dart';
import 'format.dart';
import 'gambar_menu.dart';

// Halaman detail menerima data menu dari halaman sebelumnya.
class DetailMenuPage extends StatefulWidget {
  final Map<String, dynamic> menu;

  const DetailMenuPage({super.key, required this.menu});

  @override
  State<DetailMenuPage> createState() => _DetailMenuPageState();
}

class _DetailMenuPageState extends State<DetailMenuPage> {
  int _qty = 1;

  void _tambahKeKeranjang() {
    tambahKeKeranjang(widget.menu, _qty);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.menu['nama']} x$_qty ditambahkan ke keranjang'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final menu = widget.menu;
    final harga = menu['harga'] as int;

    return Scaffold(
      appBar: AppBar(title: Text(menu['nama'] as String)),
      body: ListView(
        children: [
          SizedBox(height: 220, child: GambarMenu(menu['gambar'] as String)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Chip(
                  avatar: const Icon(Icons.category, size: 18),
                  label: Text(menu['kategori'] as String),
                ),
                const SizedBox(height: 8),
                Text(
                  menu['nama'] as String,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(harga),
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.deepOrange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(menu['deskripsi'] as String),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        '$_qty',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () => setState(() => _qty++),
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Subtotal: ${rupiah(harga * _qty)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _tambahKeKeranjang,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text('Tambah ke Keranjang'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
