import 'package:flutter/material.dart';
import 'package:proyek_flutter/data.dart';

class FormPage extends StatefulWidget {
  final Menu? menu;
  final Map<String, Object?>? lama; // terisi saat edit
  const FormPage({super.key, this.menu, this.lama});
  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final key = GlobalKey<FormState>();
  late final nama = TextEditingController(text: '${widget.lama?['nama'] ?? ''}');
  late final gerbong = TextEditingController(text: '${widget.lama?['gerbong'] ?? ''}');
  late final kursi = TextEditingController(text: '${widget.lama?['kursi'] ?? ''}');
  late final jumlah = TextEditingController(text: '${widget.lama?['jumlah'] ?? 1}');
  late String bayar = widget.lama?['bayar'] as String? ?? 'Tunai';

  @override
  void dispose() {
    for (final c in [nama, gerbong, kursi, jumlah]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget input(TextEditingController c, String label, {bool angka = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          keyboardType: angka ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return '$label wajib diisi';
            if (angka && (int.tryParse(v) ?? 0) <= 0) return '$label harus angka lebih dari 0';
            return null;
          },
        ),
      );

  Future<void> simpan() async {
    if (!key.currentState!.validate()) return;
    final data = <String, Object?>{
      'menu': widget.lama?['menu'] ?? widget.menu!.nama,
      'harga': widget.lama?['harga'] ?? widget.menu!.harga,
      'nama': nama.text.trim(),
      'gerbong': int.parse(gerbong.text),
      'kursi': kursi.text.trim().toUpperCase(),
      'jumlah': int.parse(jumlah.text),
      'bayar': bayar,
    };
    if (widget.lama == null) {
      await Db.create(data);
    } else {
      await Db.update(widget.lama!['id'] as int, data);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Pesanan disimpan')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.lama == null ? 'Form Pesanan' : 'Ubah Pesanan')),
        body: Form(
          key: key,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              input(nama, 'Nama penumpang'),
              input(gerbong, 'Nomor gerbong', angka: true),
              input(kursi, 'Nomor kursi (mis. 12A)'),
              input(jumlah, 'Jumlah', angka: true),
              DropdownButtonFormField<String>(
                initialValue: bayar,
                decoration: const InputDecoration(labelText: 'Pembayaran'),
                items: [
                  for (final b in ['Tunai', 'QRIS'])
                    DropdownMenuItem(value: b, child: Text(b)),
                ],
                onChanged: (v) => bayar = v!,
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: simpan, child: const Text('Simpan')),
            ]),
          ),
        ),
      );
}

class PesananPage extends StatefulWidget {
  const PesananPage({super.key});
  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage> {
  List<Map<String, Object?>> data = [];

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    final hasil = await Db.read();
    if (mounted) setState(() => data = hasil);
  }

  Future<void> hapus(int id) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(title: const Text('Hapus pesanan?'), actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
      ]),
    );
    if (ya == true) {
      await Db.delete(id);
      await muat();
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pesanan Saya')),
        body: data.isEmpty
            ? const Center(child: Text('Belum ada pesanan'))
            : ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, i) {
                  final p = data[i];
                  final total = (p['harga'] as int) * (p['jumlah'] as int);
                  return Card(
                    child: ListTile(
                      title: Text('${p['menu']} x${p['jumlah']}'),
                      subtitle: Text('${p['nama']} • Gerbong ${p['gerbong']} / ${p['kursi']}\n${rupiah(total)} • ${p['bayar']}'),
                      isThreeLine: true,
                      onTap: () async {
                        await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => FormPage(lama: p)));
                        await muat();
                      },
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => hapus(p['id'] as int),
                      ),
                    ),
                  );
                },
              ),
      );
}
