
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const WisataApp());
}

class WisataApp extends StatelessWidget {
  const WisataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jelajah Nusantara',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF087E78),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class Wisata {
  String id, nama, lokasi, deskripsi, gambar, harga;

  Wisata({
    required this.id,
    required this.nama,
    required this.lokasi,
    required this.deskripsi,
    required this.gambar,
    required this.harga,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'lokasi': lokasi,
    'deskripsi': deskripsi,
    'gambar': gambar,
    'harga': harga,
  };

  factory Wisata.fromJson(Map<String, dynamic> json) {
    return Wisata(
      id: json['id'],
      nama: json['nama'],
      lokasi: json['lokasi'],
      deskripsi: json['deskripsi'],
      gambar: json['gambar'],
      harga: json['harga'],
    );
  }
}

class Penyimpanan {
  static const String key = 'data_wisata';

  static Future<List<Wisata>> ambil() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(key);

    if (data == null) {
      return [
        Wisata(
          id: '1',
          nama: 'Danau Toba',
          lokasi: 'Sumatera Utara',
          deskripsi: 'Danau vulkanik yang terkenal dengan pemandangan alam dan Pulau Samosir.',
          gambar: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470',
          harga: 'Rp25.000',
        ),
        Wisata(
          id: '2',
          nama: 'Pantai Kuta',
          lokasi: 'Bali',
          deskripsi: 'Pantai populer dengan pemandangan laut dan matahari terbenam.',
          gambar: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e',
          harga: 'Gratis',
        ),
        Wisata(
          id: '3',
          nama: 'Borobudur',
          lokasi: 'Magelang',
          deskripsi: 'Candi bersejarah dengan arsitektur dan relief yang menarik.',
          gambar: 'https://images.unsplash.com/photo-1596402184320-417e7178b2cd',
          harga: 'Rp50.000',
        ),
      ];
    }

    return (jsonDecode(data) as List)
        .map((e) => Wisata.fromJson(e))
        .toList();
  }

  static Future<void> simpan(List<Wisata> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      key,
      jsonEncode(data.map((e) => e.toJson()).toList()),
    );
  }
}

// HALAMAN 1: LOGIN
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();

  void masuk() {
    if (email.text.isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan password harus diisi')),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(user: email.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            children: [
              const Icon(
                Icons.travel_explore,
                size: 85,
                color: Color(0xFF087E78),
              ),
              const SizedBox(height: 15),
              const Text(
                'Jelajah Nusantara',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('Temukan destinasi wisata favoritmu'),
              const SizedBox(height: 35),
              TextField(
                controller: email,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: masuk,
                  child: const Text('MASUK'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// HALAMAN 2: BERANDA
class HomePage extends StatefulWidget {
  final String user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Wisata> daftar = [];
  String pencarian = '';
  int halaman = 0;

  @override
  void initState() {
    super.initState();
    muatData();
  }

  Future<void> muatData() async {
    final data = await Penyimpanan.ambil();
    if (!mounted) return;
    setState(() => daftar = data);
  }

  Future<void> hapus(Wisata wisata) async {
    daftar.removeWhere((e) => e.id == wisata.id);
    await Penyimpanan.simpan(daftar);
    if (mounted) setState(() {});
  }

  Future<void> formWisata([Wisata? wisata]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormWisata(wisata: wisata),
      ),
    );
    muatData();
  }

  @override
  Widget build(BuildContext context) {
    final hasil = daftar.where((w) {
      return ('${w.nama} ${w.lokasi}')
          .toLowerCase()
          .contains(pencarian.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Jelajah Nusantara',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: halaman == 2
          ? ProfilPage(
              user: widget.user,
              keluar: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginPage(),
                  ),
                  (route) => false,
                );
              },
            )
          : halaman == 1
              ? const Center(child: Text('Koleksi Wisata'))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Jelajahi Keindahan Indonesia',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text('Temukan tempat wisata favoritmu.'),
                          const SizedBox(height: 15),
                          TextField(
                            onChanged: (value) {
                              setState(() => pencarian = value);
                            },
                            decoration: const InputDecoration(
                              hintText: 'Cari destinasi wisata...',
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: hasil.isEmpty
                          ? const Center(
                              child: Text('Wisata tidak ditemukan'),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: hasil.length,
                              itemBuilder: (context, index) {
                                final wisata = hasil[index];

                                return Card(
                                  margin: const EdgeInsets.only(bottom: 15),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => DetailPage(
                                            wisata: wisata,
                                            edit: () {
                                              Navigator.pop(context);
                                              formWisata(wisata);
                                            },
                                            hapus: () => hapus(wisata),
                                          ),
                                        ),
                                      );
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Image.network(
                                          wisata.gambar,
                                          height: 160,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            height: 160,
                                            color: Colors.teal.shade50,
                                            child: const Icon(
                                              Icons.landscape,
                                              size: 55,
                                            ),
                                          ),
                                        ),
                                        ListTile(
                                          title: Text(
                                            wisata.nama,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          subtitle: Text(wisata.lokasi),
                                          trailing: const Icon(
                                            Icons.arrow_forward_ios,
                                            size: 18,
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
      floatingActionButton: halaman == 0
          ? FloatingActionButton.extended(
              onPressed: () => formWisata(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: halaman,
        onDestinationSelected: (value) {
          setState(() => halaman = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            label: 'Koleksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// HALAMAN 3: DETAIL DATA
class DetailPage extends StatelessWidget {
  final Wisata wisata;
  final VoidCallback edit;
  final VoidCallback hapus;

  const DetailPage({
    super.key,
    required this.wisata,
    required this.edit,
    required this.hapus,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Destinasi'),
        actions: [
          IconButton(
            onPressed: edit,
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final yakin = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Hapus Destinasi?'),
                  content: const Text(
                    'Apakah kamu yakin ingin menghapus data ini?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Hapus'),
                    ),
                  ],
                ),
              );

              if (yakin == true) {
                hapus();
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          Image.network(
            wisata.gambar,
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 250,
              color: Colors.teal.shade50,
              child: const Icon(Icons.landscape, size: 70),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wisata.nama,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text('📍 ${wisata.lokasi}'),
                const SizedBox(height: 15),
                Text(
                  wisata.harga,
                  style: const TextStyle(
                    color: Colors.teal,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Tentang Destinasi',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  wisata.deskripsi,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// HALAMAN 4: TAMBAH DAN EDIT DATA
class FormWisata extends StatefulWidget {
  final Wisata? wisata;

  const FormWisata({super.key, this.wisata});

  @override
  State<FormWisata> createState() => _FormWisataState();
}

class _FormWisataState extends State<FormWisata> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nama;
  late TextEditingController lokasi;
  late TextEditingController deskripsi;
  late TextEditingController gambar;
  late TextEditingController harga;

  @override
  void initState() {
    super.initState();

    nama = TextEditingController(text: widget.wisata?.nama ?? '');
    lokasi = TextEditingController(text: widget.wisata?.lokasi ?? '');
    deskripsi = TextEditingController(
      text: widget.wisata?.deskripsi ?? '',
    );
    gambar = TextEditingController(text: widget.wisata?.gambar ?? '');
    harga = TextEditingController(text: widget.wisata?.harga ?? '');
  }

  @override
  void dispose() {
    nama.dispose();
    lokasi.dispose();
    deskripsi.dispose();
    gambar.dispose();
    harga.dispose();
    super.dispose();
  }

  Widget input(TextEditingController controller, String label,
      {int baris = 1, bool wajib = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: baris,
        validator: (value) {
          if (wajib && (value == null || value.trim().isEmpty)) {
            return '$label harus diisi';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Future<void> simpan() async {
    if (!formKey.currentState!.validate()) return;

    final data = await Penyimpanan.ambil();

    final baru = Wisata(
      id: widget.wisata?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      nama: nama.text.trim(),
      lokasi: lokasi.text.trim(),
      deskripsi: deskripsi.text.trim(),
      gambar: gambar.text.trim().isEmpty
          ? 'https://images.unsplash.com/photo-1501785888041-af3ef285b470'
          : gambar.text.trim(),
      harga: harga.text.trim(),
    );

    final index = data.indexWhere((e) => e.id == baru.id);

    if (index == -1) {
      data.insert(0, baru);
    } else {
      data[index] = baru;
    }

    await Penyimpanan.simpan(data);

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.wisata == null ? 'Tambah Wisata' : 'Edit Wisata',
        ),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            input(nama, 'Nama Destinasi'),
            input(lokasi, 'Lokasi'),
            input(deskripsi, 'Deskripsi', baris: 4),
            input(gambar, 'URL Gambar', wajib: false),
            input(harga, 'Harga Tiket'),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: simpan,
                child: const Text('SIMPAN DATA'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// HALAMAN 5: PROFIL
class ProfilPage extends StatelessWidget {
  final String user;
  final VoidCallback keluar;

  const ProfilPage({
    super.key,
    required this.user,
    required this.keluar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 50,
              child: Icon(Icons.person, size: 55),
            ),
            const SizedBox(height: 20),
            const Text(
              'Profil Pengguna',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(user),
            const SizedBox(height: 25),
            const ListTile(
              leading: Icon(Icons.travel_explore),
              title: Text('Jelajah Nusantara'),
              subtitle: Text('Katalog Destinasi Wisata Indonesia'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: keluar,
                icon: const Icon(Icons.logout),
                label: const Text('KELUAR'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
