import 'package:flutter/material.dart';

// ============================================================
// MODEL
// ============================================================
class Catatan {
  final String judul;
  final String isi;
  final String kategori;
  final String emailPengirim; // FITUR 3 — field email
  final DateTime dibuatPada;

  Catatan({
    required this.judul,
    required this.isi,
    required this.kategori,
    required this.emailPengirim,
    required this.dibuatPada,
  });

  // FITUR 1 — copyWith untuk menghasilkan objek baru saat edit
  Catatan copyWith({
    String? judul,
    String? isi,
    String? kategori,
    String? emailPengirim,
    DateTime? dibuatPada,
  }) {
    return Catatan(
      judul: judul ?? this.judul,
      isi: isi ?? this.isi,
      kategori: kategori ?? this.kategori,
      emailPengirim: emailPengirim ?? this.emailPengirim,
      dibuatPada: dibuatPada ?? this.dibuatPada,
    );
  }
}

// ============================================================
// HELPER — Format tanggal
// ============================================================
String _formatTanggal(DateTime dt) {
  const bulan = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];
  final jam = dt.hour.toString().padLeft(2, '0');
  final menit = dt.minute.toString().padLeft(2, '0');
  return '${dt.day} ${bulan[dt.month]} ${dt.year}, $jam:$menit';
}

// ============================================================
// MAIN
// ============================================================
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catatan Mahasiswa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
      },
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/tambah':
          // arg null = mode tambah baru; arg Catatan = mode edit
            final catatanLama = settings.arguments as Catatan?;
            return MaterialPageRoute(
              builder: (_) => TambahCatatanPage(catatanLama: catatanLama),
            );
          case '/detail':
            final catatan = settings.arguments as Catatan;
            return MaterialPageRoute(
              builder: (_) => DetailCatatanPage(catatan: catatan),
            );
        }
        return null;
      },
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.note_alt_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada catatan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap tombol + untuk menambahkan catatan baru',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HOME PAGE
// FITUR 1 — terima hasil edit & update item di list (bukan add)
// FITUR 2 — filter berdasarkan kategori via dropdown AppBar
// ============================================================
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Catatan> _catatan = [
    Catatan(
      judul: 'Belajar Flutter',
      isi: 'Mempelajari Stateful Widget, Form, dan Navigation.',
      kategori: 'Kuliah',
      emailPengirim: 'mahasiswa@kampus.ac.id',
      dibuatPada: DateTime.now(),
    ),
    Catatan(
      judul: 'Tugas Algoritma',
      isi: 'Selesaikan soal sorting dan searching sebelum UTS.',
      kategori: 'Tugas',
      emailPengirim: 'dosen@kampus.ac.id',
      dibuatPada: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  // FITUR 2 — state filter aktif; 'Semua' = tampilkan semua
  String _filterKategori = 'Semua';
  static const _opsiFilter = ['Semua', 'Kuliah', 'Tugas', 'Pribadi', 'Lainnya'];

  // FITUR 2 — getter list yang sudah difilter
  List<Catatan> get _catatanTerfilter {
    if (_filterKategori == 'Semua') return _catatan;
    return _catatan.where((c) => c.kategori == _filterKategori).toList();
  }

  // Buka form mode Tambah (tanpa argumen)
  Future<void> _bukaTambahCatatan() async {
    final hasil = await Navigator.pushNamed(context, '/tambah');
    if (hasil is Catatan) {
      setState(() => _catatan.add(hasil));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Catatan "${hasil.judul}" ditambahkan')),
      );
    }
  }

  // FITUR 1 — Buka form mode Edit (kirim catatan lama sebagai argumen)
  Future<void> _bukaEditCatatan(Catatan catatan) async {
    final hasil = await Navigator.pushNamed(
      context,
      '/tambah',
      arguments: catatan, // <-- kirim data lama
    );
    if (hasil is Catatan) {
      setState(() {
        final idx = _catatan.indexOf(catatan);
        if (idx != -1) _catatan[idx] = hasil; // update di posisi yang sama
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Catatan "${hasil.judul}" diperbarui')),
      );
    }
  }

  void _hapusCatatan(Catatan catatan) {
    setState(() => _catatan.remove(catatan));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Catatan "${catatan.judul}" dihapus')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final listTampil = _catatanTerfilter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catatan Mahasiswa'),
        // FITUR 2 — Dropdown filter di AppBar
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: DropdownButton<String>(
              value: _filterKategori,
              underline: const SizedBox.shrink(),
              icon: const Icon(Icons.filter_list),
              borderRadius: BorderRadius.circular(12),
              items: _opsiFilter
                  .map((k) => DropdownMenuItem(
                value: k,
                child: Text(k),
              ))
                  .toList(),
              onChanged: (v) => setState(() => _filterKategori = v!),
            ),
          ),
        ],
      ),
      body: listTampil.isEmpty
          ? _catatan.isEmpty
          ? const _EmptyState()
      // Pesan khusus saat filter aktif tapi tidak ada hasil
          : Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off,
                size: 64,
                color: Theme.of(context).colorScheme.outlineVariant),
            const SizedBox(height: 12),
            Text(
              'Tidak ada catatan kategori "$_filterKategori"',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        itemCount: listTampil.length,
        itemBuilder: (context, i) {
          final c = listTampil[i];
          return ListTile(
            title: Text(c.judul),
            subtitle: Text(
              '${c.kategori}  ·  ${_formatTanggal(c.dibuatPada)}',
            ),
            onTap: () async {
              // Tap item → buka detail, lalu tangkap hasil edit dari sana
              final hasil = await Navigator.pushNamed(
                context,
                '/detail',
                arguments: c,
              );
              // FITUR 1 — DetailPage bisa memicu edit & mengirim balik
              if (hasil is Catatan) {
                await _bukaEditCatatan(hasil);
              }
            },
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // FITUR 1 — Tombol edit langsung dari list
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: 'Edit catatan',
                  onPressed: () => _bukaEditCatatan(c),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Hapus catatan',
                  onPressed: () => _hapusCatatan(c),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaTambahCatatan,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// ============================================================
// FORM PAGE — TAMBAH & EDIT (reuse widget yang sama)
// FITUR 1 — catatanLama != null → mode Edit, field terisi data lama
// FITUR 3 — field email dengan validasi regex
// ============================================================
class TambahCatatanPage extends StatefulWidget {
  // null = mode Tambah, non-null = mode Edit
  final Catatan? catatanLama;

  const TambahCatatanPage({super.key, this.catatanLama});

  @override
  State<TambahCatatanPage> createState() => _TambahCatatanPageState();
}

class _TambahCatatanPageState extends State<TambahCatatanPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _isiCtrl;
  late final TextEditingController _emailCtrl; // FITUR 3

  late String _kategori;
  static const _kategoriOpsi = ['Kuliah', 'Tugas', 'Pribadi', 'Lainnya'];

  // FITUR 1 — true jika sedang edit, false jika tambah baru
  bool get _modeEdit => widget.catatanLama != null;

  @override
  void initState() {
    super.initState();
    // FITUR 1 — isi controller dengan data lama jika mode edit
    final lama = widget.catatanLama;
    _judulCtrl = TextEditingController(text: lama?.judul ?? '');
    _isiCtrl = TextEditingController(text: lama?.isi ?? '');
    _emailCtrl = TextEditingController(text: lama?.emailPengirim ?? '');
    _kategori = lama?.kategori ?? 'Kuliah';
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _isiCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  // FITUR 3 — regex validasi format email
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    // FITUR 1 — mode edit: pertahankan dibuatPada asli
    final hasil = Catatan(
      judul: _judulCtrl.text.trim(),
      isi: _isiCtrl.text.trim(),
      kategori: _kategori,
      emailPengirim: _emailCtrl.text.trim(),
      dibuatPada: widget.catatanLama?.dibuatPada ?? DateTime.now(),
    );

    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // FITUR 1 — judul AppBar berubah sesuai mode
        title: Text(_modeEdit ? 'Edit Catatan' : 'Tambah Catatan'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Judul ──
            TextFormField(
              controller: _judulCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul',
                prefixIcon: Icon(Icons.title),
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Judul wajib diisi';
                if (v.trim().length < 3) return 'Minimal 3 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // ── Kategori ──
            DropdownButtonFormField<String>(
              value: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                prefixIcon: Icon(Icons.category),
                border: OutlineInputBorder(),
              ),
              items: _kategoriOpsi
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => _kategori = v!),
            ),
            const SizedBox(height: 16),

            // ── Isi ──
            TextFormField(
              controller: _isiCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Isi',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Isi wajib diisi' : null,
            ),
            const SizedBox(height: 16),

            // ── FITUR 3 — Email pengirim ──
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Pengirim',
                hintText: 'contoh@domain.com',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Email wajib diisi';
                }
                if (!_emailRegex.hasMatch(v.trim())) {
                  return 'Format email tidak valid (contoh: nama@domain.com)';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _simpan,
              icon: Icon(_modeEdit ? Icons.update : Icons.save),
              label: Text(_modeEdit ? 'Perbarui' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DETAIL PAGE
// FITUR 1 — tombol Edit yang membuka form dengan data terisi
// ============================================================
class DetailCatatanPage extends StatelessWidget {
  final Catatan catatan;
  const DetailCatatanPage({super.key, required this.catatan});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Catatan'),
        actions: [
          // FITUR 1 — Tombol Edit di AppBar Detail
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit catatan ini',
            onPressed: () async {
              // Buka form dengan data catatan ini, tangkap hasilnya
              final hasil = await Navigator.pushNamed(
                context,
                '/tambah',
                arguments: catatan,
              );
              // Kirim hasil edit balik ke HomePage via pop
              if (hasil is Catatan && context.mounted) {
                Navigator.pop(context, hasil);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              catatan.judul,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(label: Text(catatan.kategori)),
                Text(
                  _formatTanggal(catatan.dibuatPada),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            Text(
              catatan.isi,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 16),
            // FITUR 3 — tampilkan email di detail
            Row(
              children: [
                Icon(Icons.email_outlined,
                    size: 16,
                    color: Theme.of(context).colorScheme.outline),
                const SizedBox(width: 6),
                Text(
                  catatan.emailPengirim,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali ke Daftar'),
            ),
          ],
        ),
      ),
    );
  }
}