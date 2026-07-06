import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class TabBeranda extends StatefulWidget {
  final Function(int) onNavigate; // Menerima fungsi navigasi dari MainDashboard

  const TabBeranda({Key? key, required this.onNavigate}) : super(key: key);

  @override
  State<TabBeranda> createState() => _TabBerandaState();
}

class _TabBerandaState extends State<TabBeranda> {
  // --- DUMMY DATA DAFTAR KEGIATAN ---
  final List<Map<String, dynamic>> _listKegiatan = [
    {
      'nama': 'Rapat Persiapan 17-an',
      'tanggal': '12/08/2026',
      'tagihan': 15000,
    },
    {'nama': 'Gotong Royong Pura', 'tanggal': '01/08/2026', 'tagihan': 20000},
    {'nama': 'Piodalan', 'tanggal': '20/07/2026', 'tagihan': 50000},
    {'nama': 'Kegiatan Lama', 'tanggal': '10/07/2026', 'tagihan': 10000},
  ];

  // --- FUNGSI MEMUNCULKAN FORM DIALOG TRANSAKSI (DENGAN KAMERA & GALERI) ---
  void _tampilFormTransaksi(BuildContext context, String tipe) {
    final judulController = TextEditingController();
    final nominalController = TextEditingController();
    final isPemasukan = tipe == 'Pemasukan';
    final warnaTema = isPemasukan ? Colors.green : Colors.red;

    File? _buktiFoto;
    final ImagePicker _picker = ImagePicker();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                'Catat $tipe',
                style: TextStyle(color: warnaTema, fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: judulController,
                      decoration: InputDecoration(
                        labelText: 'Judul $tipe',
                        hintText: isPemasukan
                            ? 'Misal: Bantuan Desa'
                            : 'Misal: Beli Konsumsi',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nominal (Rp)',
                        hintText: 'Misal: 50000',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Bukti Transaksi (Opsional)',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                          ),
                          builder: (BuildContext bottomSheetContext) {
                            return SafeArea(
                              child: Wrap(
                                children: [
                                  const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Text(
                                      'Pilih Sumber Foto',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.camera_alt,
                                      color: Colors.blue,
                                    ),
                                    title: const Text('Ambil dari Kamera'),
                                    onTap: () async {
                                      Navigator.pop(bottomSheetContext);
                                      final XFile? gambar = await _picker
                                          .pickImage(
                                            source: ImageSource.camera,
                                            imageQuality: 70,
                                          );
                                      if (gambar != null) {
                                        setStateDialog(
                                          () => _buktiFoto = File(gambar.path),
                                        );
                                      }
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.photo_library,
                                      color: Colors.green,
                                    ),
                                    title: const Text('Upload dari Galeri'),
                                    onTap: () async {
                                      Navigator.pop(bottomSheetContext);
                                      final XFile? gambar = await _picker
                                          .pickImage(
                                            source: ImageSource.gallery,
                                            imageQuality: 70,
                                          );
                                      if (gambar != null) {
                                        setStateDialog(
                                          () => _buktiFoto = File(gambar.path),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: Container(
                        height: 100,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          border: Border.all(
                            color: Colors.grey,
                            style: BorderStyle.solid,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _buktiFoto == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_a_photo,
                                    color: Colors.grey[600],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Ketuk untuk upload bukti',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  _buktiFoto!,
                                  fit: BoxFit.cover,
                                ),
                              ),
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
                  style: ElevatedButton.styleFrom(backgroundColor: warnaTema),
                  onPressed: () {
                    if (judulController.text.isEmpty ||
                        nominalController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Isi judul dan nominal!')),
                      );
                      return;
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Data $tipe & Bukti Foto berhasil disimpan!',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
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

  // --- FUNGSI MEMUNCULKAN FORM INPUT KEGIATAN & DEDOSAN ---
  void _tampilFormKegiatan(BuildContext context) {
    final kegiatanController = TextEditingController();
    final nominalController = TextEditingController();
    DateTime? _tanggalPilih;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                'Input Kegiatan & Dedosan',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tagihan dedosan ini akan otomatis masuk ke daftar tagihan (ID) seluruh anggota secara serentak.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: kegiatanController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kegiatan',
                        hintText: 'Misal: Rapat Pleno',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nominalController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nominal Tagihan (Rp)',
                        hintText: 'Misal: 15000',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _tanggalPilih == null
                                  ? 'Belum pilih tanggal'
                                  : '${_tanggalPilih!.day}/${_tanggalPilih!.month}/${_tanggalPilih!.year}',
                              style: TextStyle(
                                color: _tanggalPilih == null
                                    ? Colors.grey[600]
                                    : Colors.black87,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: const Text('Kalender'),
                            onPressed: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2024),
                                lastDate: DateTime(2030),
                              );
                              if (pickedDate != null) {
                                setStateDialog(
                                  () => _tanggalPilih = pickedDate,
                                );
                              }
                            },
                          ),
                        ],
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
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (kegiatanController.text.isEmpty ||
                        nominalController.text.isEmpty ||
                        _tanggalPilih == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lengkapi semua data!')),
                      );
                      return;
                    }
                    setState(() {
                      _listKegiatan.insert(0, {
                        'nama': kegiatanController.text,
                        'tanggal':
                            '${_tanggalPilih!.day}/${_tanggalPilih!.month}/${_tanggalPilih!.year}',
                        'tagihan': int.parse(nominalController.text),
                      });
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Tagihan "${kegiatanController.text}" berhasil disebar!',
                        ),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('Kirim Tagihan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- WIDGET BANTUAN UNTUK MINI STATISTIK ---
  Widget _buildMiniStat(String label, String val, Color color) {
    return Column(
      children: [
        Text(
          val,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }

  // --- WIDGET BANTUAN UNTUK TOMBOL AKSI CEPAT ---
  Widget _buildActionBtn(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ambil maksimal 3 data terbaru untuk Beranda
    final _kegiatanTampil = _listKegiatan.take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Beranda STT Sync',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- KARTU SALDO ---
            const Text(
              'Ringkasan Finansial',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      const Color(0xFF00509E),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                padding: const EdgeInsets.all(20.0),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Saldo Kas (Aktif)',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Rp 3.450.000',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildMiniStat(
                          'Total Anggota',
                          '45 Orang',
                          Colors.white,
                        ),
                        _buildMiniStat(
                          'Masuk Bln Ini',
                          'Rp 500K',
                          Colors.greenAccent,
                        ),
                        _buildMiniStat(
                          'Keluar Bln Ini',
                          'Rp 150K',
                          Colors.redAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- KARTU PIUTANG ---
            const Text(
              'Status Tunggakan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Piutang (Dedosan)',
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                        Text(
                          'Rp 450.000',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- AKSI CEPAT ---
            const Text(
              'Aksi Cepat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionBtn(
                  context,
                  Icons.add_circle,
                  'Catat Pemasukan',
                  Colors.green,
                  () => _tampilFormTransaksi(context, 'Pemasukan'),
                ),
                _buildActionBtn(
                  context,
                  Icons.remove_circle,
                  'Catat Pengeluaran',
                  Colors.red,
                  () => _tampilFormTransaksi(context, 'Pengeluaran'),
                ),
                _buildActionBtn(
                  context,
                  Icons.gavel,
                  'Input Kegiatan',
                  Theme.of(context).colorScheme.primary,
                  () => _tampilFormKegiatan(context),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- DAFTAR KEGIATAN TERBARU (MAX 3) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Kegiatan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      widget.onNavigate(3), // PINDAH KE TAB DOKUMEN (INDEX 3)
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _kegiatanTampil.length,
              itemBuilder: (context, index) {
                final kegiatan = _kegiatanTampil[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.event,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      kegiatan['nama'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Tanggal: ${kegiatan['tanggal']}'),
                    trailing: Text(
                      'Rp ${kegiatan['tagihan']}',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
