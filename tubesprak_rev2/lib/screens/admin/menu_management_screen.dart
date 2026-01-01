import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/mock_repository.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/kebab_image.dart';
import '../../theme.dart';

class MenuManagement extends StatefulWidget {
  static const routeName = '/admin/menu';
  final MockRepository repo;

  const MenuManagement({Key? key, required this.repo}) : super(key: key);

  @override
  State<MenuManagement> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagement> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    // 🚫 BUKAN ADMIN
    if (!auth.isLoggedIn || !auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Manajemen Menu'),
          backgroundColor: AppTheme.deepRed,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Akses ditolak',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Login'),
              ),
            ],
          ),
        ),
      );
    }

    final menu = widget.repo.getMenu();

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        title: const Text('Manajemen Menu (Admin)'),
        backgroundColor: AppTheme.deepRed,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/admin/dashboard');
          },
        ),
      ),

      // ✅ BODY
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: menu.isEmpty
                  ? const Center(child: Text('Menu masih kosong'))
                  : ListView.builder(
                      itemCount: menu.length,
                      itemBuilder: (ctx, i) {
                        final m = menu[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: KebabImage(
                              width: 56,
                              height: 56,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            title: Text(
                              m.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text('Rp ${m.price.toStringAsFixed(0)}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _editMenu(context, m),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      widget.repo.deleteMenu(m.id);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Tambah Menu'),
                onPressed: () => _addMenu(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================
  // ✏️ EDIT MENU
  // ==========================
  void _editMenu(BuildContext context, dynamic m) {
    final nameC = TextEditingController(text: m.name);
    final descC = TextEditingController(text: m.description);
    final priceC = TextEditingController(text: m.price.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Menu'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameC,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: descC,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              TextField(
                controller: priceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              widget.repo.addMenu(
                nameC.text,
                descC.text,
                double.tryParse(priceC.text) ?? m.price,
                m.imageUrl,
              );
              widget.repo.deleteMenu(m.id);
              Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ==========================
  // ➕ TAMBAH MENU
  // ==========================
  void _addMenu(BuildContext context) {
    final nameC = TextEditingController();
    final descC = TextEditingController();
    final priceC = TextEditingController();
    final imgC = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tambah Menu'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameC,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              TextField(
                controller: descC,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
              ),
              TextField(
                controller: priceC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga'),
              ),
              TextField(
                controller: imgC,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              widget.repo.addMenu(
                nameC.text,
                descC.text,
                double.tryParse(priceC.text) ?? 0,
                imgC.text,
              );
              Navigator.pop(ctx);
              setState(() {});
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }
}
