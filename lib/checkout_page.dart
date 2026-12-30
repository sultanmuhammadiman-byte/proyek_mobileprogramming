import 'package:flutter/material.dart';

import 'keranjang.dart';
import 'database_helper.dart';
import 'pesanan.dart';
import 'format.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _kursiController = TextEditingController();
  final _catatanController = TextEditingController();
  String _metodeBayar = 'Tunai';
  bool _setuju = false;
  bool _menyimpan = false;

  @override
  void dispose() {
    _namaController.dispose();
    _kursiController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _simpanPesanan() async {
    final messenger = ScaffoldMessenger.of(context);

    if (!_formKey.currentState!.validate()) return;

    if (!_setuju) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Centang persetujuan terlebih dahulu')),
      );
      return;
    }

    if (keranjang.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Keranjang masih kosong')),
      );
      return;
    }

    setState(() => _menyimpan = true);

    final ringkasan = keranjang
        .map((i) => '${i['nama']} x${i['qty']}')
        .join(', ');
    final pesanan = Pesanan(
      namaPemesan: _namaController.text.trim(),
      nomorKursi: _kursiController.text.trim(),
      menu: ringkasan,
      jumlah: jumlahItemKeranjang,
      total: totalKeranjang,
      metodeBayar: _metodeBayar,
      catatan: _catatanController.text.trim(),
    );

    try {
      await DatabaseHelper.instance.create(pesanan); // CREATE
      keranjang.clear();
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil disimpan!')),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pesanan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Pemesanan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text('Total: ${rupiah(totalKeranjang)}'),
                subtitle: Text('$jumlahItemKeranjang item'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Pemesan',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama wajib diisi';
                }
                if (value.trim().length < 3) {
                  return 'Nama minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _kursiController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nomor Kursi (1-80)',
                prefixIcon: Icon(Icons.airline_seat_recline_normal),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final teks = value?.trim() ?? '';
                if (teks.isEmpty) return 'Nomor kursi wajib diisi';
                final nomor = int.tryParse(teks);
                if (nomor == null) return 'Nomor kursi harus berupa angka';
                if (nomor < 1 || nomor > 80)
                  return 'Nomor kursi antara 1 sampai 80';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _catatanController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Contoh: tanpa sambal',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            for (final metode in const ['Tunai', 'QRIS', 'Kartu Debit'])
              RadioListTile<String>(
                contentPadding: EdgeInsets.zero,
                title: Text(metode),
                value: metode,
                groupValue: _metodeBayar,
                onChanged: (value) => setState(() => _metodeBayar = value!),
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _setuju,
              onChanged: (v) => setState(() => _setuju = v ?? false),
              title: const Text('Saya setuju pesanan diantar ke kursi saya'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _menyimpan ? null : _simpanPesanan,
              icon: _menyimpan
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: const Text('Kirim Pesanan'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
