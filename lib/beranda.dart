import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Halaman_Utama extends StatefulWidget {
  const Halaman_Utama({super.key});

  @override
  State<Halaman_Utama> createState() => _Halaman_UtamaState();
}

class _Halaman_UtamaState extends State<Halaman_Utama> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _npmController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final List<String> _prodiList = ['Informatika', 'Mesin', 'Sipil', 'Arsitek'];
  final List<String> _kelasList = ['A', 'B', 'C', 'D', 'E'];
  final List<String> _fakultasList = [
    'Fakultas Teknik',
    'Fakultas Hukum',
    'Fakultas Ilmu Pendidikan'
  ];

  String? _selectedProdi;
  String? _selectedKelas;
  String? _selectedFakultas;

  String _jenisKelamin = 'Pria';

  List<Map<String, dynamic>> _items = [];
  static const String _prefsKey = 'submissions';

  int? _editingIndex;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _npmController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey);
    if (raw != null) {
      setState(() {
        _items = raw.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
      });
    }
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = _items.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList(_prefsKey, raw);
  }

  void _addOrUpdateItem() {
    final nama = _namaController.text.trim();
    final alamat = _alamatController.text.trim();
    final npm = _npmController.text.trim();
    final email = _emailController.text.trim();

    if (nama.isEmpty || npm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama dan NPM wajib diisi')),
      );
      return;
    }

    if (_editingIndex == null) {
      final item = {
        'nama': nama,
        'alamat': alamat,
        'npm': npm,
        'email': email,
        'fakultas': _selectedFakultas ?? '-',
        'kelas': _selectedKelas ?? '-',
        'prodi': _selectedProdi ?? '-',
        'jk': _jenisKelamin,
        'createdAt': DateTime.now().toIso8601String(),
      };

      setState(() {
        _items.insert(0, item);
      });

      _saveAll();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil ditambahkan')),
      );
    } else {
      final oldCreatedAt = _items[_editingIndex!]['createdAt'];

      final updated = {
        'nama': nama,
        'alamat': alamat,
        'npm': npm,
        'email': email,
        'fakultas': _selectedFakultas ?? '-',
        'kelas': _selectedKelas ?? '-',
        'prodi': _selectedProdi ?? '-',
        'jk': _jenisKelamin,
        'createdAt': oldCreatedAt,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      setState(() {
        _items[_editingIndex!] = updated;
        _editingIndex = null;
      });

      _saveAll();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil diperbarui')),
      );
    }

    _clearForm();
  }

  Future<void> _removeItem(int index) async {
    setState(() => _items.removeAt(index));
    await _saveAll();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data dihapus')),
    );
  }

  void _startEdit(int index) {
    final item = _items[index];
    setState(() {
      _editingIndex = index;
      _namaController.text = item['nama'];
      _alamatController.text = item['alamat'];
      _npmController.text = item['npm'];
      _emailController.text = item['email'];

      _selectedKelas = item['kelas'];
      _selectedProdi = item['prodi'];
      _selectedFakultas = item['fakultas'];

      _jenisKelamin = item['jk'];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mode edit: perbarui form lalu tekan Update')),
    );
  }

  void _clearForm() {
    _namaController.clear();
    _alamatController.clear();
    _npmController.clear();
    _emailController.clear();

    setState(() {
      _selectedKelas = null;
      _selectedProdi = null;
      _selectedFakultas = null;
      _jenisKelamin = 'Pria';
      _editingIndex = null;
    });
  }

  void _showDetail(Map<String, dynamic> item, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Detail'),
        content: Text(
          'Nama: ${item['nama']}\n'
          'Alamat: ${item['alamat']}\n'
          'NPM: ${item['npm']}\n'
          'Email: ${item['email']}\n'
          'Fakultas: ${item['fakultas']}\n'
          'Kelas: ${item['kelas']}\n'
          'Prodi: ${item['prodi']}\n'
          'Jenis Kelamin: ${item['jk']}\n'
          'Waktu dibuat: ${item['createdAt']}\n'
          'Waktu diperbarui: ${item['updatedAt'] ?? '-'}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startEdit(index);
            },
            child: const Text('Edit'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _removeItem(index);
            },
            child: const Text('Hapus'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  InputDecoration _decor(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.blue.shade50.withOpacity(0.4),
      labelStyle: const TextStyle(color: Colors.black87),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.lightBlue, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Beranda'),
        centerTitle: true,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xff9ad0f5), Color(0xffcbe7ff)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.blue.shade50.withOpacity(0.4)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _namaController, decoration: _decor('Nama')),
            const SizedBox(height: 12),

            TextField(controller: _npmController, decoration: _decor('NPM')),
            const SizedBox(height: 12),

            TextField(controller: _emailController, decoration: _decor('Email')),
            const SizedBox(height: 12),

            TextField(controller: _alamatController, decoration: _decor('Alamat')),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: _decor('Fakultas'),
              value: _selectedFakultas,
              items: _fakultasList
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedFakultas = v),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: _decor('Prodi'),
              value: _selectedProdi,
              items: _prodiList
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedProdi = v),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              isExpanded: true,
              decoration: _decor('Kelas'),
              value: _selectedKelas,
              items: _kelasList
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedKelas = v),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                const Text('Jenis Kelamin:'),
                const SizedBox(width: 12),

                Row(
                  children: [
                    Radio(
                      value: 'Pria',
                      groupValue: _jenisKelamin,
                      onChanged: (v) => setState(() => _jenisKelamin = v!),
                    ),
                    const Text('Pria'),
                  ],
                ),

                Row(
                  children: [
                    Radio(
                      value: 'Perempuan',
                      groupValue: _jenisKelamin,
                      onChanged: (v) => setState(() => _jenisKelamin = v!),
                    ),
                    const Text('Perempuan'),
                  ],
                ),
              ],
            ),

            const Spacer(),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _addOrUpdateItem,
                    child: Text(
                      _editingIndex == null ? 'Submit' : 'Update',
                      style: const TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),

                if (_editingIndex != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: _clearForm,
                    child: const Text('Batal'),
                  ),
                ]
              ],
            ),

            const SizedBox(height: 16),
            const Divider(),

            Expanded(
              child: _items.isEmpty
                  ? const Center(child: Text('Belum ada data'))
                  : ListView.builder(
                      itemCount: _items.length,
                      itemBuilder: (context, index) {
                        final item = _items[index];

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Dismissible(
                            key: Key(item['createdAt']),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              child: const Icon(Icons.delete, color: Colors.red),
                            ),
                            onDismissed: (_) => _removeItem(index),
                            child: ListTile(
                              title: Text(item['nama']),
                              subtitle: Text('${item['npm']} • ${item['prodi']}'),
                              trailing: Text(item['kelas']),
                              onTap: () => _showDetail(item, index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
