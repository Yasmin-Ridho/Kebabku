import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_service.dart';
import '../../theme.dart';

class MenuManagementScreen extends StatefulWidget {
  static const routeName = '/admin/menu';
  final bool showAppBar;

  const MenuManagementScreen({Key? key, this.showAppBar = true})
    : super(key: key);

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  final AdminService _adminService = AdminService();
  List<Map<String, dynamic>> _menuItems = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
  }

  Future<void> _loadMenuItems() async {
    setState(() => _loading = true);
    final items = await _adminService.getAllMenuItems();
    setState(() {
      _menuItems = items;
      _loading = false;
    });
  }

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
              const Icon(Icons.lock, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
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

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text('Manajemen Menu'),
              backgroundColor: AppTheme.deepRed,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/dashboard_admin');
                },
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadMenuItems,
                  tooltip: 'Refresh',
                ),
              ],
            )
          : AppBar(
              title: const Text('Manajemen Menu'),
              backgroundColor: AppTheme.deepRed,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadMenuItems,
                  tooltip: 'Refresh',
                ),
              ],
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadMenuItems,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    // Info Card
                    Card(
                      color: AppTheme.deepRed.withOpacity(0.1),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.restaurant_menu,
                              color: AppTheme.deepRed,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Total: ${_menuItems.length} menu',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.deepRed,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Menu List
                    Expanded(
                      child: _menuItems.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.restaurant_menu,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  const Text(
                                    'Menu masih kosong',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Klik tombol + untuk menambah menu',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: _menuItems.length,
                              itemBuilder: (ctx, i) {
                                final m = _menuItems[i];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: ListTile(
                                    leading: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        width: 56,
                                        height: 56,
                                        color: Colors.grey[200],
                                        child:
                                            m['imageUrl'] != null &&
                                                m['imageUrl']
                                                    .toString()
                                                    .isNotEmpty
                                            ? Image.network(
                                                m['imageUrl'],
                                                fit: BoxFit.cover,
                                                errorBuilder:
                                                    (ctx, err, stack) =>
                                                        const Icon(
                                                          Icons.fastfood,
                                                          color: Colors.grey,
                                                        ),
                                              )
                                            : const Icon(
                                                Icons.fastfood,
                                                color: Colors.grey,
                                              ),
                                      ),
                                    ),
                                    title: Text(
                                      m['name'] ?? 'Tanpa Nama',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          m['description'] ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Rp ${m['price'] ?? 0}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.deepRed,
                                          ),
                                        ),
                                      ],
                                    ),
                                    isThreeLine: true,
                                    trailing: PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _editMenu(context, m);
                                        } else if (value == 'delete') {
                                          _deleteMenu(m);
                                        }
                                      },
                                      itemBuilder: (ctx) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.edit,
                                                color: Colors.blue,
                                              ),
                                              SizedBox(width: 8),
                                              Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                              SizedBox(width: 8),
                                              Text('Hapus'),
                                            ],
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
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addMenu(context),
        backgroundColor: AppTheme.deepRed,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Tambah Menu', style: TextStyle(color: Colors.white)),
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
    bool isLoading = false;
    bool isPickingImage = false;
    XFile? selectedImage;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.add_circle, color: AppTheme.deepRed),
              SizedBox(width: 8),
              Text('Tambah Menu'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image Preview (hanya tampilan, gunakan URL)
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[400]!),
                  ),
                  child: selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              kIsWeb
                                  ? Image.network(
                                      selectedImage!.path,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.file(
                                      File(selectedImage!.path),
                                      fit: BoxFit.cover,
                                    ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    setDialogState(() => selectedImage = null);
                                  },
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : imgC.text.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            imgC.text,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) =>
                                _buildPlaceholder(),
                          ),
                        )
                      : _buildPlaceholder(),
                ),
                const SizedBox(height: 8),
                // Pick Image Button
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isPickingImage
                            ? null
                            : () async {
                                setDialogState(() => isPickingImage = true);
                                try {
                                  final ImagePicker picker = ImagePicker();
                                  final XFile? image = await picker.pickImage(
                                    source: ImageSource.gallery,
                                    maxWidth: 400,
                                    maxHeight: 400,
                                    imageQuality: 50,
                                  );
                                  if (image != null) {
                                    setDialogState(() {
                                      selectedImage = image;
                                    });
                                  }
                                } finally {
                                  setDialogState(() => isPickingImage = false);
                                }
                              },
                        icon: isPickingImage
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.photo_library, size: 18),
                        label: Text(
                          isPickingImage ? 'Memilih...' : 'Pilih Foto',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // URL Input (RECOMMENDED)
                TextField(
                  controller: imgC,
                  decoration: InputDecoration(
                    labelText: 'URL Gambar (Recommended)',
                    prefixIcon: const Icon(Icons.link),
                    border: const OutlineInputBorder(),
                    hintText: 'https://...',
                    helperText: '💡 Gunakan URL dari Google/Web',
                    helperStyle: TextStyle(color: Colors.green[700]),
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(
                    labelText: 'Nama Menu *',
                    prefixIcon: Icon(Icons.fastfood),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descC,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    prefixIcon: Icon(Icons.description),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp) *',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.deepRed,
              ),
              onPressed: isLoading
                  ? null
                  : () async {
                      if (nameC.text.isEmpty || priceC.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nama dan harga wajib diisi'),
                          ),
                        );
                        return;
                      }

                      setDialogState(() => isLoading = true);

                      // Prioritas: URL > Local Image
                      String imageData = imgC.text.trim();

                      // Jika tidak ada URL tapi ada selected image, encode ke base64
                      if (imageData.isEmpty && selectedImage != null) {
                        try {
                          final bytes = await selectedImage!.readAsBytes();
                          imageData =
                              'data:image/jpeg;base64,${base64Encode(bytes)}';
                        } catch (e) {
                          print('Error encoding image: $e');
                        }
                      }

                      final success = await _adminService.addMenuItem(
                        name: nameC.text,
                        description: descC.text,
                        price: double.tryParse(priceC.text) ?? 0,
                        imageUrl: imageData,
                      );

                      setDialogState(() => isLoading = false);
                      Navigator.pop(ctx);

                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Menu berhasil ditambahkan'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _loadMenuItems();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Gagal menambahkan menu'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Tambah', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image, size: 40, color: Colors.grey[400]),
        const SizedBox(height: 4),
        Text(
          'Preview Gambar',
          style: TextStyle(color: Colors.grey[600], fontSize: 12),
        ),
      ],
    );
  }

  // ==========================
  // ✏️ EDIT MENU
  // ==========================
  void _editMenu(BuildContext context, Map<String, dynamic> m) {
    final nameC = TextEditingController(text: m['name'] ?? '');
    final descC = TextEditingController(text: m['description'] ?? '');
    final priceC = TextEditingController(text: m['price']?.toString() ?? '');
    final imgC = TextEditingController(text: m['imageUrl'] ?? '');
    bool isLoading = false;
    bool isPickingImage = false;
    XFile? selectedImage;
    String currentImageUrl = m['imageUrl'] ?? '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.edit, color: Colors.blue),
              SizedBox(width: 8),
              Text('Edit Menu'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Image Preview
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[400]!),
                  ),
                  child: selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              kIsWeb
                                  ? Image.network(
                                      selectedImage!.path,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.file(
                                      File(selectedImage!.path),
                                      fit: BoxFit.cover,
                                    ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    setDialogState(() => selectedImage = null);
                                  },
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.black54,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : currentImageUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            currentImageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) =>
                                _buildPlaceholder(),
                          ),
                        )
                      : _buildPlaceholder(),
                ),
                const SizedBox(height: 8),
                // Pick Image Button
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isPickingImage
                            ? null
                            : () async {
                                setDialogState(() => isPickingImage = true);
                                try {
                                  final ImagePicker picker = ImagePicker();
                                  final XFile? image = await picker.pickImage(
                                    source: ImageSource.gallery,
                                    maxWidth: 400,
                                    maxHeight: 400,
                                    imageQuality: 50,
                                  );
                                  if (image != null) {
                                    setDialogState(() {
                                      selectedImage = image;
                                    });
                                  }
                                } finally {
                                  setDialogState(() => isPickingImage = false);
                                }
                              },
                        icon: isPickingImage
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.photo_library, size: 18),
                        label: Text(
                          isPickingImage ? 'Memilih...' : 'Ganti Foto',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // URL Input
                TextField(
                  controller: imgC,
                  decoration: InputDecoration(
                    labelText: 'URL Gambar (Recommended)',
                    prefixIcon: const Icon(Icons.link),
                    border: const OutlineInputBorder(),
                    hintText: 'https://...',
                    helperText: '💡 Gunakan URL dari Google/Web',
                    helperStyle: TextStyle(color: Colors.green[700]),
                  ),
                  onChanged: (val) =>
                      setDialogState(() => currentImageUrl = val),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameC,
                  decoration: const InputDecoration(
                    labelText: 'Nama Menu *',
                    prefixIcon: Icon(Icons.fastfood),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descC,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    prefixIcon: Icon(Icons.description),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga (Rp) *',
                    prefixIcon: Icon(Icons.attach_money),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              onPressed: isLoading
                  ? null
                  : () async {
                      setDialogState(() => isLoading = true);

                      // GoCloud uses _id as primary key
                      final id = m['_id'] ?? m['id'];
                      bool success = true;

                      if (nameC.text != m['name']) {
                        success &= await _adminService.updateMenuItem(
                          id: id,
                          field: 'name',
                          value: nameC.text,
                        );
                      }
                      if (descC.text != m['description']) {
                        success &= await _adminService.updateMenuItem(
                          id: id,
                          field: 'description',
                          value: descC.text,
                        );
                      }
                      if (priceC.text != m['price']?.toString()) {
                        success &= await _adminService.updateMenuItem(
                          id: id,
                          field: 'price',
                          value: priceC.text,
                        );
                      }

                      // Update image if new image selected or URL changed
                      String? newImageUrl;
                      if (selectedImage != null) {
                        try {
                          final bytes = await selectedImage!.readAsBytes();
                          newImageUrl =
                              'data:image/jpeg;base64,${base64Encode(bytes)}';
                        } catch (e) {
                          print('Error encoding image: $e');
                        }
                      } else if (imgC.text.trim() != m['imageUrl']) {
                        newImageUrl = imgC.text.trim();
                      }

                      if (newImageUrl != null) {
                        success &= await _adminService.updateMenuItem(
                          id: id,
                          field: 'imageUrl',
                          value: newImageUrl,
                        );
                      }

                      setDialogState(() => isLoading = false);
                      Navigator.pop(ctx);

                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Menu berhasil diupdate'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        _loadMenuItems();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Gagal mengupdate menu'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Simpan', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================
  // 🗑️ DELETE MENU
  // ==========================
  void _deleteMenu(Map<String, dynamic> m) {
    // GoCloud uses _id as primary key
    final menuId = m['_id'] ?? m['id'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Hapus Menu'),
          ],
        ),
        content: Text('Yakin ingin menghapus "${m['name']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);

              final success = await _adminService.deleteMenuItem(menuId);

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Menu berhasil dihapus'),
                    backgroundColor: Colors.green,
                  ),
                );
                _loadMenuItems();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Gagal menghapus menu'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
