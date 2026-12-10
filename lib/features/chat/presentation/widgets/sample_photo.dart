import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';

class SamplePhoto extends StatelessWidget {
  const SamplePhoto({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 145,
        width: 220,
        color: styling.background_pink,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 12,
              left: 18,
              child: Container(
                width: 184,
                height: 120,
                decoration: BoxDecoration(
                  color: styling.orange_light,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: styling.border,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 30,
              left: 38,
              child: Container(
                width: 142,
                height: 86,
                decoration: BoxDecoration(
                  color: styling.cardSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: styling.border),
                ),
                child: const Icon(
                  Icons.handyman_outlined,
                  size: 36,
                  color: styling.text_secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
