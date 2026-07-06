import 'package:flutter/material.dart';

class TabAnggota extends StatefulWidget {
  const TabAnggota({Key? key}) : super(key: key);

  @override
  State<TabAnggota> createState() => _TabAnggotaState();
}

class _TabAnggotaState extends State<TabAnggota> {
  // --- DATA ANGGOTA ---
  final List<Map<String, dynamic>> _daftarAnggota = [
    {
      'nama': 'Aditya (Ketua)',
      'id': 'STT-001',
      'tagihan': [
        {'nama_tagihan': 'Kas Bulan Juni', 'nominal': 10000, 'is_lunas': true},
      ],
    },
    {
      'nama': 'Budi Santoso',
      'id': 'STT-002',
      'tagihan': [
        {
          'nama_tagihan': 'Kas Bulan Juni',
          'nominal': 10000,
          'is_lunas': false,
          'is_selected': false,
        },
        {
          'nama_tagihan': 'Dedosan Rapat Banjar',
          'nominal': 15000,
          'is_lunas': false,
          'is_selected': false,
        },
      ],
    },
    {
      'nama': 'Dewi Lestari',
      'id': 'STT-004',
      'tagihan': [
        {
          'nama_tagihan': 'Dedosan Gotong Royong',
          'nominal': 25000,
          'is_lunas': false,
          'is_selected': false,
        },
      ],
    },
  ];

  // --- VARIABEL SEARCH ---
  List<Map<String, dynamic>> _anggotaTerfilter = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _anggotaTerfilter = _daftarAnggota;
  }

  void _cariAnggota(String query) {
    setState(() {
      _anggotaTerfilter = _daftarAnggota
          .where(
            (item) => item['nama']!.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  int _hitungTotalTunggakan(List tagihanList) {
    int total = 0;
    for (var t in tagihanList) {
      if (t['is_lunas'] == false) total += (t['nominal'] as int);
    }
    return total;
  }

  void _tampilDialogDetailTagihan(Map<String, dynamic> anggota) {
    final List tagihanList = anggota['tagihan'];
    int totalTunggakan = _hitungTotalTunggakan(tagihanList);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(anggota['nama']),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (totalTunggakan == 0)
                      const Text(
                        'Anggota ini tidak memiliki tunggakan! 🎉',
                        style: TextStyle(color: Colors.green),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: tagihanList.length,
                          itemBuilder: (context, i) {
                            final item = tagihanList[i];
                            if (item['is_lunas'])
                              return const SizedBox.shrink();
                            return CheckboxListTile(
                              title: Text(item['nama_tagihan']),
                              subtitle: Text('Rp ${item['nominal']}'),
                              value: item['is_selected'] ?? false,
                              onChanged: (bool? value) => setStateDialog(
                                () => item['is_selected'] = value,
                              ),
                            );
                          },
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
                if (totalTunggakan > 0)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      // Memanggil warna primary dari tema agar sama persis dengan tombol Kirim Tagihan
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        for (var t in tagihanList) {
                          if (t['is_selected'] == true) {
                            t['is_lunas'] = true;
                            t['is_selected'] = false;
                          }
                        }
                      });
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Pembayaran dicatat!')),
                      );
                    },
                    child: const Text('Simpan Bayar'),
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
          'Daftar Anggota',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      backgroundColor: Colors.grey[100],
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Anggota:',
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      '${_anggotaTerfilter.length} Orang',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  onChanged: _cariAnggota,
                  decoration: InputDecoration(
                    hintText: 'Cari nama anggota...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[200],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _anggotaTerfilter.length,
              itemBuilder: (context, index) {
                final anggota = _anggotaTerfilter[index];
                final totalTunggakan = _hitungTotalTunggakan(
                  anggota['tagihan'],
                );
                final bool isLunas = totalTunggakan == 0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    onTap: () => _tampilDialogDetailTagihan(anggota),
                    leading: CircleAvatar(
                      backgroundColor: isLunas
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      child: Icon(
                        Icons.person,
                        color: isLunas ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(
                      anggota['nama'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('ID: ${anggota['id']}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isLunas ? Colors.green : Colors.red,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isLunas ? 'Lunas' : 'Nunggak',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        if (!isLunas)
                          Text(
                            'Rp $totalTunggakan',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
