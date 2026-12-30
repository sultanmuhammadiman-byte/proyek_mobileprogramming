import 'package:flutter/material.dart';
import 'pesanan.dart';

class Menu {
  final String nama;
  final String emoji;
  final String kategori;
  final String deskripsi;
  final int harga;

  const Menu({
    required this.nama,
    required this.emoji,
    required this.kategori,
    required this.deskripsi,
    required this.harga,
  });
}

const daftarMenu = <Menu>[
  Menu(
    nama: 'Nasi Goreng',
    emoji: '🍛',
    kategori: 'Makanan',
    deskripsi: 'Nasi goreng spesial dengan telur dan pilihan bumbu khas.',
    harga: 18000,
  ),
  Menu(
    nama: 'Ayam Geprek',
    emoji: '🍗',
    kategori: 'Makanan',
    deskripsi: 'Ayam goreng renyah dengan sambal geprek pedas.',
    harga: 20000,
  ),
];

String rupiah(int harga) => 'Rp ${harga.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Kertajaya Food',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1A3A8F)),
        home: const HomePage(),
      );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('🚆 Kertajaya Food'), actions: [
          IconButton(
            tooltip: 'Pesanan saya',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PesananPage())),
          ),
        ]),
        body: GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
          padding: const EdgeInsets.all(12),
          childAspectRatio: 0.85,
          children: [
            for (final m in daftarMenu)
              Card(
                child: InkWell(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => DetailPage(menu: m))),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(m.emoji, style: const TextStyle(fontSize: 56)),
                    Text(m.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text(rupiah(m.harga)),
                  ]),
                ),
              ),
          ],
        ),
      );
}

class DetailPage extends StatelessWidget {
  final Menu menu;
  const DetailPage({super.key, required this.menu});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(menu.nama)),
        body: ListView(padding: const EdgeInsets.all(20), children: [
          Center(child: Text(menu.emoji, style: const TextStyle(fontSize: 110))),
          Chip(label: Text(menu.kategori)),
          Text(rupiah(menu.harga), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(menu.deskripsi),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.shopping_cart),
            label: const Text('Pesan Sekarang'),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => FormPage(menu: menu as dynamic))),
          ),
        ]),
      );
}
