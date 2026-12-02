
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Katalog Buku',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: const BukuPage(),
    );
  }
}

class BukuPage extends StatefulWidget {
  const BukuPage({super.key});

  @override
  State<BukuPage> createState() => _BukuPageState();
}

class _BukuPageState extends State<BukuPage> {
  final TextEditingController searchController =
      TextEditingController(text: 'Laskar Pelangi');

  List<Map<String, dynamic>> buku = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchBuku('Laskar Pelangi');
  }

  // READ - mengambil buku asli dari Open Library
  Future<void> fetchBuku(String keyword) async {
    if (keyword.trim().isEmpty) return;

    setState(() {
      isLoading = true;
    });

    try {
      final uri = Uri.https(
        'openlibrary.org',
        '/search.json',
        {
          'q': keyword,
          'lang': 'id',
          'fields':
              'key,title,author_name,first_publish_year,cover_i,publisher',
          'limit': '30',
        },
      );

      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          buku = (data['docs'] as List).map((item) {
            return <String, dynamic>{
              'id': item['key'],
              'judul': item['title'] ?? 'Tanpa Judul',
              'penulis': (item['author_name'] as List?)
                      ?.join(', ') ??
                  'Tidak diketahui',
              'penerbit': (item['publisher'] as List?)
                      ?.firstOrNull ??
                  'Tidak diketahui',
              'tahun':
                  item['first_publish_year']?.toString() ??
                      'Tidak diketahui',
              'cover': item['cover_i'],
              'lokal': false,
            };
          }).toList();
        });

        if (buku.isEmpty) {
          showMessage('Buku tidak ditemukan');
        }
      } else {
        showMessage('Gagal mengambil data buku');
      }
    } catch (e) {
      showMessage('Terjadi kesalahan: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // CREATE - menambahkan buku secara lokal
  void addBuku(
    String judul,
    String penulis,
    String penerbit,
    String tahun,
  ) {
    setState(() {
      buku.insert(0, {
        'id': DateTime.now().microsecondsSinceEpoch,
        'judul': judul,
        'penulis': penulis,
        'penerbit': penerbit,
        'tahun': tahun,
        'cover': null,
        'lokal': true,
      });
    });

    showMessage('Buku berhasil ditambahkan');
  }

  // UPDATE - mengubah data buku secara lokal
  void updateBuku(
    int index,
    String judul,
    String penulis,
    String penerbit,
    String tahun,
  ) {
    setState(() {
      buku[index] = {
        ...buku[index],
        'judul': judul,
        'penulis': penulis,
        'penerbit': penerbit,
        'tahun': tahun,
      };
    });

    showMessage('Buku berhasil diubah');
  }

  // DELETE - menghapus buku dari daftar aplikasi
  void deleteBuku(int index) {
    setState(() {
      buku.removeAt(index);
    });

    showMessage('Buku berhasil dihapus dari daftar');
  }

  // Pesan notifikasi
  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Form tambah dan edit buku
  void showBukuForm({int? index}) {
    final item = index == null ? null : buku[index];

    final judulController =
        TextEditingController(text: item?['judul'] ?? '');
    final penulisController =
        TextEditingController(text: item?['penulis'] ?? '');
    final penerbitController =
        TextEditingController(text: item?['penerbit'] ?? '');
    final tahunController =
        TextEditingController(text: item?['tahun'] ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            index == null ? 'Tambah Buku' : 'Edit Buku',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: judulController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Buku',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: penulisController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Penulis',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: penerbitController,
                  decoration: const InputDecoration(
                    labelText: 'Penerbit',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tahunController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tahun Terbit',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                judulController.dispose();
                penulisController.dispose();
                penerbitController.dispose();
                tahunController.dispose();
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                final judul = judulController.text.trim();
                final penulis = penulisController.text.trim();
                final penerbit = penerbitController.text.trim();
                final tahun = tahunController.text.trim();

                if (judul.isEmpty ||
                    penulis.isEmpty ||
                    penerbit.isEmpty ||
                    tahun.isEmpty) {
                  showMessage('Semua data harus diisi');
                  return;
                }

                if (index == null) {
                  addBuku(
                    judul,
                    penulis,
                    penerbit,
                    tahun,
                  );
                } else {
                  updateBuku(
                    index,
                    judul,
                    penulis,
                    penerbit,
                    tahun,
                  );
                }

                Navigator.pop(dialogContext);
                judulController.dispose();
                penulisController.dispose();
                penerbitController.dispose();
                tahunController.dispose();
              },
              child: Text(
                index == null ? 'Tambah' : 'Simpan',
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Buku'),
        centerTitle: true,
      ),

      body: Column(
        children: [
          // Pencarian buku
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: searchController,
              onSubmitted: fetchBuku,
              decoration: InputDecoration(
                hintText: 'Cari judul atau penulis buku...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: () {
                    fetchBuku(searchController.text);
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Daftar buku
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : buku.isEmpty
                    ? const Center(
                        child: Text('Belum ada data buku'),
                      )
                    : RefreshIndicator(
                        onRefresh: () => fetchBuku(
                          searchController.text,
                        ),
                        child: ListView.builder(
                          itemCount: buku.length,
                          itemBuilder: (context, index) {
                            final item = buku[index];
                            final cover = item['cover'];

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: ListTile(
                                contentPadding:
                                    const EdgeInsets.all(10),
                                leading: cover != null
                                    ? Image.network(
                                        'https://covers.openlibrary.org/b/id/$cover-M.jpg',
                                        width: 55,
                                        height: 75,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stack) {
                                          return const Icon(
                                            Icons.book,
                                            size: 45,
                                          );
                                        },
                                      )
                                    : const Icon(
                                        Icons.book,
                                        size: 45,
                                      ),
                                title: Text(
                                  item['judul'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Penulis: ${item['penulis']}\n'
                                  'Penerbit: ${item['penerbit']}\n'
                                  'Tahun: ${item['tahun']}',
                                ),
                                isThreeLine: true,
                                trailing: PopupMenuButton(
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'hapus',
                                      child: Text('Hapus'),
                                    ),
                                  ],
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      showBukuForm(index: index);
                                    } else if (value == 'hapus') {
                                      deleteBuku(index);
                                    }
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showBukuForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
