import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';

class HomeSearchBar extends StatelessWidget {
  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.filtersVisible,
    required this.onQueryChanged,
    required this.onFiltersPressed,
  });

  final TextEditingController controller;
  final bool filtersVisible;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onFiltersPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: styling.background_white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: styling.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: styling.text_secondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onQueryChanged,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'Que recherchez-vous ?',
                        hintStyle: styling.caption_small,
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (controller.text.isNotEmpty)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Effacer la recherche',
                      onPressed: () {
                        controller.clear();
                        onQueryChanged('');
                      },
                      icon: const Icon(Icons.close, size: 18),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: filtersVisible ? styling.green_hover : styling.green,
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: onFiltersPressed,
              tooltip: filtersVisible
                  ? 'Masquer les filtres'
                  : 'Afficher les filtres',
              icon: Icon(
                filtersVisible ? Icons.close : Icons.tune,
                color: styling.background_white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
