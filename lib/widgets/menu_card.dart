import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../theme.dart';

class MenuCard extends StatelessWidget {
  final MenuItemModel menu;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  const MenuCard({
    super.key,
    required this.menu,
    required this.onTap,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// IMAGE - dari GoCloud atau placeholder
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: Container(
                height: 100,
                color: Colors.grey[200],
                child: menu.imageUrl.isNotEmpty
                    ? Image.network(
                        menu.imageUrl,
                        height: 100,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (ctx, err, stack) => _placeholder(),
                        loadingBuilder: (ctx, child, progress) {
                          if (progress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: progress.expectedTotalBytes != null
                                  ? progress.cumulativeBytesLoaded /
                                        progress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2,
                            ),
                          );
                        },
                      )
                    : _placeholder(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// NAME
                  Text(
                    menu.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppTheme.deepRed,
                    ),
                  ),

                  const SizedBox(height: 4),

                  /// PRICE
                  Text(
                    'Rp ${menu.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppTheme.deepRed,
                    ),
                  ),

                  const SizedBox(height: 4),

                  /// DESCRIPTION
                  Text(
                    menu.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.black87),
                  ),

                  const SizedBox(height: 6),

                  if (onAdd != null)
                    Align(
                      alignment: Alignment.bottomRight,
                      child: SizedBox(
                        height: 28,
                        child: OutlinedButton(
                          onPressed: onAdd,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppTheme.mustard,
                            foregroundColor: AppTheme.deepRed,
                            side: const BorderSide(
                              color: AppTheme.deepRed,
                              width: 1.2,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text(
                            'Add',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      height: 100,
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.fastfood, size: 40, color: Colors.grey),
      ),
    );
  }
}
