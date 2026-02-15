import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'UAS Password Manager',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF005F02),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF005F02),
          brightness: Brightness.dark,
          primary: const Color(0xFF005F02),
          secondary: const Color(0xFF017A04),
        ),
        scaffoldBackgroundColor: const Color(0xFF0A1F0A),
        textTheme: GoogleFonts.robotoTextTheme(
          Theme.of(context).textTheme.apply(bodyColor: Colors.white),
        ),
        useMaterial3: true,
      ),
      home: const PasswordHomePage(),
    );
  }
}

class PasswordHomePage extends StatefulWidget {
  const PasswordHomePage({super.key});

  @override
  State<PasswordHomePage> createState() => _PasswordHomePageState();
}

class _PasswordHomePageState extends State<PasswordHomePage> {
  final _storage = const FlutterSecureStorage();
  
  List<Map<String, String>> _passwordList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPasswords();
  }

  Future<void> _loadPasswords() async {
    final allData = await _storage.readAll();
    setState(() {
      _passwordList = allData.entries
          .map((e) => {'account': e.key, 'password': e.value})
          .toList();
      _isLoading = false;
    });
  }

  Future<void> _addPassword(String account, String password) async {
    await _storage.write(key: account, value: password);
    _loadPasswords();
  }

  Future<void> _deletePassword(String account) async {
    await _storage.delete(key: account);
    _loadPasswords();
  }

  void _showAddDialog() {
    final accountController = TextEditingController();
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF152A15),
        title: const Text("Simpan Password Baru"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: accountController,
              decoration: const InputDecoration(
                labelText: "Nama Akun (Cth: Instagram)",
                prefixIcon: Icon(Icons.account_circle),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: passwordController,
              obscureText: false,
              decoration: const InputDecoration(
                labelText: "Password",
                prefixIcon: Icon(Icons.lock),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (accountController.text.isNotEmpty &&
                  passwordController.text.isNotEmpty) {
                _addPassword(accountController.text, passwordController.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Data berhasil disimpan!")),
                );
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text("UAS Password Manager"),
            Text(
              "Akmal Adi Saputra | 230101010046",
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 10,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF005F02),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _passwordList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline, size: 80, color: Colors.grey[700]),
                      const SizedBox(height: 16),
                      const Text("Belum ada password tersimpan",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _passwordList.length,
                  itemBuilder: (context, index) {
                    final item = _passwordList[index];
                    return Card(
                      color: const Color(0xFF152A15),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF005F02).withOpacity(0.2),
                          child: Text(
                            item['account']![0].toUpperCase(),
                            style: const TextStyle(
                                color: const Color(0xFF4CAF50),
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          item['account']!,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        subtitle: Text(
                          "••••••••",
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.copy, size: 20),
                              tooltip: "Salin Password",
                              onPressed: () {
                                Clipboard.setData(
                                    ClipboardData(text: item['password']!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Password disalin ke clipboard!"),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.redAccent, size: 20),
                              onPressed: () => _deletePassword(item['account']!),
                            ),
                          ],
                        ),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(item['account']!),
                              content: Text(
                                item['password']!,
                                style: const TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Tutup"))
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        label: const Text("Tambah Password"),
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFF005F02),
        foregroundColor: Colors.white,
      ),
    );
  }
}