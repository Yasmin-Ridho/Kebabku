import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../theme.dart';
import 'kebab_image.dart';

class MenuCard extends StatelessWidget {
  final MenuItemModel menu;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  const MenuCard({Key? key, required this.menu, required this.onTap, this.onAdd}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width < 420;
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        child: isNarrow
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                    child: KebabImage(height: 160, borderRadius: const BorderRadius.vertical(top: Radius.circular(8))),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(menu.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.deepRed)),
                      const SizedBox(height: 6),
                      Text(menu.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black87)),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('Rp ${menu.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.deepRed)),
                        if (onAdd != null)
                          OutlinedButton(
                            onPressed: onAdd,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: AppTheme.mustard,
                              foregroundColor: AppTheme.deepRed,
                              side: const BorderSide(color: AppTheme.deepRed, width: 1.6),
                            ),
                            child: const Text('Add'),
                          )
                      ])
                    ]),
                  )
                ],
              )
            : Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
                    child: KebabImage(width: 120, height: 100, borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8))),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(menu.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppTheme.deepRed)),
                          const SizedBox(height: 6),
                          Text(menu.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black87)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Rp ${menu.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.deepRed)),
                              if (onAdd != null)
                                OutlinedButton(
                                  onPressed: onAdd,
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: AppTheme.mustard,
                                    foregroundColor: AppTheme.deepRed,
                                    side: const BorderSide(color: AppTheme.deepRed, width: 1.6),
                                  ),
                                  child: const Text('Add'),
                                )
                            ],
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
      ),
    );
  }
}
