import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

void main() {
  runApp(const GudangApp());
}
// ================= DATABASE =================
class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = p.join(await getDatabasesPath(), 'gudang_final.db');
    return openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT,
          password TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE barang(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT,
          stok INTEGER,
          tanggal_masuk TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE transaksi(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT,
          jenis TEXT,
          jumlah INTEGER,
          tanggal TEXT
        )
      ''');

      await db.insert('users', {'username': 'admin', 'password': '123'});
    });
  }
}

// ================= APP =================
class GudangApp extends StatelessWidget {
  const GudangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginPage(),
    );
  }
}

// ================= LOGIN =================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final user = TextEditingController();
  final pass = TextEditingController();

  void login() async {
    final db = await DBHelper.db;
    final res = await db.query(
      'users',
      where: 'username=? AND password=?',
      whereArgs: [user.text, pass.text],
    );

    if (res.isNotEmpty) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login gagal')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade800, Colors.blue.shade400],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.warehouse, size: 60, color: Colors.blue),
                  const SizedBox(height: 8),
                  const Text('LOGIN GUDANG', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: user,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: pass,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: login,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade800),
                      child: const Text('LOGIN'),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================= HOME =================
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aplikasi Gudang'),
        backgroundColor: Colors.blue.shade800,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => logout(context),
          ),
        ],
      ),
      backgroundColor: Colors.grey.shade100,
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          menu(context, 'Input Barang', Icons.add_box, Colors.blue, const InputBarang()),
          menu(context, 'Barang Keluar', Icons.remove_circle, Colors.red, const BarangKeluar()),
          menu(context, 'Stok Barang', Icons.inventory, Colors.green, const StokBarang()),
          menu(context, 'Riwayat', Icons.history, Colors.orange, const Riwayat()),
        ],
      ),
    );
  }

  Widget menu(BuildContext c, String t, IconData i, Color color, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => page)),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(.4)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(i, size: 46, color: color),
            const SizedBox(height: 10),
            Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}


// ================= INPUT BARANG =================
class InputBarang extends StatelessWidget {
  const InputBarang({super.key});

  @override
  Widget build(BuildContext context) {
    final nama = TextEditingController();
    final stok = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Input Barang')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: nama, decoration: const InputDecoration(labelText: 'Nama Barang')),
          TextField(controller: stok, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok')),
          ElevatedButton(
            onPressed: () async {
              final db = await DBHelper.db;
              final now = DateTime.now().toString();
              await db.insert('barang', {'nama': nama.text, 'stok': int.parse(stok.text), 'tanggal_masuk': now});
              await db.insert('transaksi', {'nama': nama.text, 'jenis': 'MASUK', 'jumlah': stok.text, 'tanggal': now});
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          )
        ]),
      ),
    );
  }
}

// ================= BARANG KELUAR =================
class BarangKeluar extends StatelessWidget {
  const BarangKeluar({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Barang Keluar')),
      body: FutureBuilder(
        future: DBHelper.db.then((db) => db.query('barang')),
        builder: (c, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final data = s.data as List<Map<String, dynamic>>;
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (c, i) => ListTile(
              title: Text(data[i]['nama']),
              subtitle: Text('Stok: ${data[i]['stok']}'),
              onTap: () => keluar(context, data[i]),
            ),
          );
        },
      ),
    );
  }

  void keluar(BuildContext context, Map barang) {
    final jumlah = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Jumlah Keluar'),
        content: TextField(
          controller: jumlah,
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final j = int.parse(jumlah.text);
              final db = await DBHelper.db;
              final now = DateTime.now().toString();
              await db.update('barang', {'stok': barang['stok'] - j}, where: 'id=?', whereArgs: [barang['id']]);
              await db.insert('transaksi', {'nama': barang['nama'], 'jenis': 'KELUAR', 'jumlah': j, 'tanggal': now});
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// ================= STOK =================
class StokBarang extends StatelessWidget {
  const StokBarang({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stok Barang')),
      body: FutureBuilder(
        future: DBHelper.db.then((db) => db.query('barang')),
        builder: (c, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final data = s.data as List<Map<String, dynamic>>;
          return ListView(
            children: data.map((e) => ListTile(
              title: Text(e['nama']),
              subtitle: Text('Stok: ${e['stok']} | Masuk: ${e['tanggal_masuk']}'),
            )).toList(),
          );
        },
      ),
    );
  }
}

// ================= RIWAYAT =================
class Riwayat extends StatelessWidget {
  const Riwayat({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: FutureBuilder(
        future: DBHelper.db.then((db) => db.query('transaksi', orderBy: 'tanggal DESC')),
        builder: (c, s) {
          if (!s.hasData) return const Center(child: CircularProgressIndicator());
          final data = s.data as List<Map<String, dynamic>>;
          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (c, i) => ListTile(
              title: Text('${data[i]['nama']} (${data[i]['jenis']})'),
              subtitle: Text('Jumlah: ${data[i]['jumlah']} | ${data[i]['tanggal']}'),
            ),
          );
        },
      ),
    );
  }
}