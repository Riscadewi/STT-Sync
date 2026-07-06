import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class TabKas extends StatefulWidget {
  const TabKas({Key? key}) : super(key: key);

  @override
  State<TabKas> createState() => _TabKasState();
}

class _TabKasState extends State<TabKas> {
  final List<Map<String, dynamic>> _riwayatTransaksi = [
    {
      'tanggal': '06 Jul 2026',
      'judul': 'Beli Kopi Rapat',
      'jenis': 'keluar',
      'nominal': 50000,
    },
    {
      'tanggal': '02 Jul 2026',
      'judul': 'Dana Desa',
      'jenis': 'masuk',
      'nominal': 500000,
    },
    {
      'tanggal': '28 Jun 2026',
      'judul': 'Beli Spanduk 17-an',
      'jenis': 'keluar',
      'nominal': 120000,
    },
    {
      'tanggal': '20 Jun 2026',
      'judul': 'Iuran Kas (Budi)',
      'jenis': 'masuk',
      'nominal': 10000,
    },
  ];

  // --- FUNGSI INPUT TRANSAKSI (LOGIKA ASLIMU) ---
  void _tampilFormTransaksi(BuildContext context) {
    final judulController = TextEditingController();
    final nominalController = TextEditingController();
    String _jenisTransaksi = 'masuk';
    File? _buktiFoto;
    final ImagePicker _picker = ImagePicker();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text(
                'Catat Transaksi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: judulController,
                      decoration: const InputDecoration(labelText: 'Judul'),
                    ),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Nominal'),
                    ),
                    DropdownButtonFormField<String>(
                      value: _jenisTransaksi,
                      items: const [
                        DropdownMenuItem(
                          value: 'masuk',
                          child: Text('Pemasukan'),
                        ),
                        DropdownMenuItem(
                          value: 'keluar',
                          child: Text('Pengeluaran'),
                        ),
                      ],
                      onChanged: (val) =>
                          setStateDialog(() => _jenisTransaksi = val!),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () async {
                        final XFile? gambar = await _picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 70,
                        );
                        if (gambar != null)
                          setStateDialog(() => _buktiFoto = File(gambar.path));
                      },
                      child: Container(
                        height: 90,
                        width: double.infinity,
                        color: Colors.grey[200],
                        child: _buktiFoto == null
                            ? const Center(child: Icon(Icons.add_a_photo))
                            : Image.file(_buktiFoto!, fit: BoxFit.cover),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  onPressed: () {
                    if (judulController.text.isNotEmpty) {
                      setState(() {
                        _riwayatTransaksi.insert(0, {
                          'tanggal': 'Hari ini',
                          'judul': judulController.text,
                          'jenis': _jenisTransaksi,
                          'nominal': int.tryParse(nominalController.text) ?? 0,
                        });
                      });
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(
                    'Simpan',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Mengambil warna tema utama
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          'Buku Kas STT',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // --- KARTU SALDO SERAGAM ---
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Total Saldo Kas',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const Text(
                  'Rp 3.450.000',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Divider(color: Colors.white24, height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSummaryItem('Masuk', 'Rp 650.000', Colors.white),
                    _buildSummaryItem('Keluar', 'Rp 50.000', Colors.white70),
                  ],
                ),
              ],
            ),
          ),
          // --- LIST RIWAYAT ---
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _riwayatTransaksi.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final trx = _riwayatTransaksi[index];
                final isMasuk = trx['jenis'] == 'masuk';
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isMasuk ? Icons.arrow_downward : Icons.arrow_upward,
                        color: isMasuk ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trx['judul'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              trx['tanggal'],
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        isMasuk
                            ? '+ Rp ${trx['nominal']}'
                            : '- Rp ${trx['nominal']}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isMasuk ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _tampilFormTransaksi(context),
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}
