import 'package:flutter/material.dart';

class TabDokumentasi extends StatefulWidget {
  const TabDokumentasi({Key? key}) : super(key: key);

  @override
  State<TabDokumentasi> createState() => _TabDokumentasiState();
}

// Tambahkan SingleTickerProviderStateMixin untuk animasi Tab
class _TabDokumentasiState extends State<TabDokumentasi>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // --- DUMMY DATA ARSIP TRANSAKSI ---
  final List<Map<String, dynamic>> _listArsip = [
    {
      'judul': 'Nota Beli Spanduk',
      'tanggal': '28 Jun 2026',
      'jenis': 'Pengeluaran',
    },
    {
      'judul': 'Bukti Transfer Dana Desa',
      'tanggal': '02 Jul 2026',
      'jenis': 'Pemasukan',
    },
    {
      'judul': 'Nota Konsumsi Rapat',
      'tanggal': '06 Jul 2026',
      'jenis': 'Pengeluaran',
    },
  ];

  // --- DUMMY DATA RIWAYAT KEGIATAN ---
  final List<Map<String, dynamic>> _listKegiatan = [
    {'nama': 'Rapat Pleno 1', 'tanggal': '12/08/2026', 'tagihan': 15000},
    {'nama': 'Gotong Royong', 'tanggal': '01/08/2026', 'tagihan': 20000},
    {'nama': 'Piodalan Pura', 'tanggal': '20/07/2026', 'tagihan': 50000},
    {'nama': 'Kegiatan Lama', 'tanggal': '10/07/2026', 'tagihan': 10000},
  ];

  @override
  void initState() {
    super.initState();
    // Inisialisasi 2 Tab
    _tabController = TabController(length: 2, vsync: this);
    // Listener ini berfungsi agar UI mengecek posisi tab saat digeser
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- FUNGSI MEMUNCULKAN FORM INPUT KEGIATAN (Warna Navy Blue) ---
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
                  color: Theme.of(context).colorScheme.primary, // Navy Blue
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
                                setStateDialog(() {
                                  _tanggalPilih = pickedDate;
                                });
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
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primary, // Navy Blue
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

                    // Tambahkan data baru ke list paling atas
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
                  child: const Text(
                    'Kirim Tagihan',
                    style: TextStyle(fontWeight: FontWeight.bold),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pusat Arsip STT',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Theme.of(context).colorScheme.primary,
          tabs: const [
            Tab(icon: Icon(Icons.receipt_long), text: 'Bukti Kas'),
            Tab(icon: Icon(Icons.event_available), text: 'Kegiatan'),
          ],
        ),
      ),
      backgroundColor: Colors.grey[100],
      body: TabBarView(
        controller: _tabController,
        children: [
          // --- TAB 1: DAFTAR ARSIP BUKTI KAS ---
          ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: _listArsip.length,
            itemBuilder: (context, index) {
              final arsip = _listArsip[index];
              final isMasuk = arsip['jenis'] == 'Pemasukan';
              return Card(
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.image, color: Colors.grey),
                  ),
                  title: Text(
                    arsip['judul'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(arsip['tanggal']),
                  trailing: Text(
                    arsip['jenis'],
                    style: TextStyle(
                      color: isMasuk ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              );
            },
          ),

          // --- TAB 2: DAFTAR RIWAYAT KEGIATAN ---
          ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: _listKegiatan.length,
            itemBuilder: (context, index) {
              final k = _listKegiatan[index];
              return Card(
                elevation: 1,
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
                    k['nama'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('Pelaksanaan: ${k['tanggal']}'),
                  trailing: Text(
                    'Rp ${k['tagihan']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      // --- FLOATING ACTION BUTTON DINAMIS ---
      // Tombol hanya muncul jika user sedang berada di Tab Kegiatan (Index 1)
      floatingActionButton: _tabController.index == 1
          ? FloatingActionButton.extended(
              onPressed: () => _tampilFormKegiatan(context),
              backgroundColor: Theme.of(context).colorScheme.primary,
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text(
                'Input Kegiatan',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null, // Kalau di tab Bukti Kas, tombolnya hilang
    );
  }
}
