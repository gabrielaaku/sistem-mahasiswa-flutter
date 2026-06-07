import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/mahasiswa.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/error_state_widget.dart';
import 'form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Mahasiswa> _allData = [];
  List<Mahasiswa> _filteredData = [];
  bool _isLoading = true;
  Object? _error;

  Timer? _debounce;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _apiService.getMahasiswa();
      setState(() {
        _allData = data;
        _filteredData = data;
        _isLoading = false;
      });
    } on UnauthorizedException {
      if (mounted) await context.read<AuthProvider>().logout();
    } catch (e) {
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      setState(() => _filteredData = _allData);
      return;
    }

    final lower = query.toLowerCase();
    setState(() {
      _filteredData = _allData
          .where((m) =>
              m.nama.toLowerCase().contains(lower) ||
              m.nim.toLowerCase().contains(lower) ||
              m.jurusan.toLowerCase().contains(lower))
          .toList();
    });

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      if (query == _lastQuery || query.length < 2) return;
      _lastQuery = query;
      try {
        final result = await _apiService.searchMahasiswa(query);
        if (mounted && _searchController.text == query) {
          setState(() => _filteredData = result);
        }
      } catch (_) {}
    });
  }

  Future<void> _confirmDelete(Mahasiswa mahasiswa) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Data?'),
        content: Text(
          'Yakin ingin menghapus data "${mahasiswa.nama}"?\nAksi ini tidak dapat dibatalkan.',
          style: const TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _apiService.deleteMahasiswa(mahasiswa.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('"${mahasiswa.nama}" berhasil dihapus.'),
          backgroundColor: Colors.green.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _navigateToForm({Mahasiswa? mahasiswa}) async {
    final refreshNeeded = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(mahasiswa: mahasiswa)),
    );
    if (refreshNeeded == true) _loadData();
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar?'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE31E24)),
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Mahasiswa',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Telkom University',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        backgroundColor: const Color(0xFFE31E24),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(18),
          child: Container(
            color: const Color(0xFFE31E24),
            padding: const EdgeInsets.only(bottom: 5),
            child: const Text(
              'by Bianka Rosa (103012300335)',
              style: TextStyle(color: Colors.white54, fontSize: 11),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Keluar',
            onPressed: _handleLogout,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(),
        backgroundColor: const Color(0xFFE31E24),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: const Color(0xFFE31E24),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Cari nama, NIM, atau jurusan...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withOpacity(0.15),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFE31E24)),
      );
    }

    if (_error != null) {
      return ErrorStateWidget(error: _error!, onRetry: _loadData);
    }

    if (_filteredData.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              _searchController.text.isNotEmpty
                  ? 'Tidak ada hasil untuk "${_searchController.text}"'
                  : 'Belum ada data mahasiswa.',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color(0xFFE31E24),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        itemCount: _filteredData.length,
        itemBuilder: (context, index) {
          final mhs = _filteredData[index];
          return _MahasiswaCard(
            mahasiswa: mhs,
            index: index,
            onEdit: () => _navigateToForm(mahasiswa: mhs),
            onDelete: () => _confirmDelete(mhs),
          );
        },
      ),
    );
  }
}

class _MahasiswaCard extends StatelessWidget {
  final Mahasiswa mahasiswa;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _MahasiswaCard({
    required this.mahasiswa,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  Color get _avatarColor {
    const colors = [
      Color(0xFFE31E24),
      Color(0xFFFF6B35),
      Color(0xFF8B0000),
      Color(0xFFCC0000),
      Color(0xFFFF4444),
      Color(0xFF990000),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: _avatarColor,
          foregroundColor: Colors.white,
          radius: 24,
          child: Text(
            mahasiswa.nama.isNotEmpty ? mahasiswa.nama[0].toUpperCase() : '?',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ),
        title: Text(
          mahasiswa.nama,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.badge_outlined, size: 13, color: Colors.grey),
                const SizedBox(width: 4),
                Text(mahasiswa.nim,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                const Icon(Icons.school_outlined, size: 13, color: Colors.grey),
                const SizedBox(width: 4),
                Text(mahasiswa.jurusan,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ]),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: const Color(0xFFE31E24),
              tooltip: 'Edit',
              onPressed: onEdit,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              color: Colors.red.shade400,
              tooltip: 'Hapus',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}