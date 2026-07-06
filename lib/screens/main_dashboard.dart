import 'package:flutter/material.dart';
import 'package:stt_sync/screens/tab_profil.dart';
// Sesuaikan path import di bawah dengan struktur folder proyekmu
import 'tab_beranda.dart';
import 'tab_anggota.dart';
import 'tab_kas.dart';
import 'tab_dokumentasi.dart'; // Asumsi nama file tab dokumenmu

class MainDashboard extends StatefulWidget {
  const MainDashboard({Key? key}) : super(key: key);

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _selectedIndex = 0;

  // Fungsi untuk mengubah index tab aktif
  void _onNavigate(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Daftar halaman tab
    final List<Widget> _pages = [
      TabBeranda(onNavigate: _onNavigate), // Tab 0: Kirim fungsi pindah tab
      const TabAnggota(), // Tab 1
      const TabKas(), // Tab 2
      const TabDokumentasi(),
      const TabProfil(), // Tab 3
    ];

    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onNavigate, // Ganti tab saat menu bawah ditekan
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Anggota'),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'Kas',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.folder), label: 'Dokumen'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
