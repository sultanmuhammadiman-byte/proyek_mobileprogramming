import 'package:flutter/material.dart';

import 'keranjang.dart';
import 'menu_data.dart';
import 'format.dart';
import 'gambar_menu.dart';
import 'detail_menu_page.dart';
import 'keranjang_page.dart';
import 'riwayat_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _tampilGrid = false;
  String _kategori = 'Semua';
  final List<String> _daftarKategori = const [
    'Semua',
    'Makanan',
    'Snack',
    'Minuman',
  ];

  List<Map<String, dynamic>> get _menuTampil {
    if (_kategori == 'Semua') return menuKereta;
    return menuKereta.where((m) => m['kategori'] == _kategori).toList();
  }

  void _bukaDetail(Map<String, dynamic> menu) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailMenuPage(menu: menu)),
    ).then((_) => setState(() {}));
  }

  void _bukaKeranjang() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const KeranjangPage()),
    ).then((_) => setState(() {}));
  }

  void _bukaRiwayat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RiwayatPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = _menuTampil;

    return Scaffold(
      appBar: AppBar(
        title: const Text('KertaJaya Food'),
        actions: [
          IconButton(
            tooltip: 'Ganti tampilan',
            icon: Icon(_tampilGrid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _tampilGrid = !_tampilGrid),
          ),
          IconButton(
            tooltip: 'Riwayat',
            icon: const Icon(Icons.history),
            onPressed: _bukaRiwayat,
          ),
          IconButton(
            tooltip: 'Keranjang',
            onPressed: _bukaKeranjang,
            icon: Badge(
              isLabelVisible: jumlahItemKeranjang > 0,
              label: Text('$jumlahItemKeranjang'),
              child: const Icon(Icons.shopping_cart),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: _daftarKategori.map((k) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 10,
                  ),
                  child: ChoiceChip(
                    label: Text(k),
                    selected: k == _kategori,
                    onSelected: (_) => setState(() => _kategori = k),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _tampilGrid ? _buildGrid(daftar) : _buildList(daftar),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<Map<String, dynamic>> daftar) {
    if (daftar.isEmpty) return const Center(child: Text('Menu belum tersedia'));
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: daftar.length,
      itemBuilder: (context, index) {
        final item = daftar[index];
        return Card(
          child: ListTile(
            onTap: () => _bukaDetail(item),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: GambarMenu(item['gambar'] as String, size: 60),
            ),
            title: Text(item['nama'] as String),
            subtitle: Text(rupiah(item['harga'] as int)),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }

  Widget _buildGrid(List<Map<String, dynamic>> daftar) {
    if (daftar.isEmpty) return const Center(child: Text('Menu belum tersedia'));
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: daftar.length,
      itemBuilder: (context, index) {
        final item = daftar[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _bukaDetail(item),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: GambarMenu(item['gambar'] as String)),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['nama'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        rupiah(item['harga'] as int),
                        style: const TextStyle(color: Colors.deepOrange),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
