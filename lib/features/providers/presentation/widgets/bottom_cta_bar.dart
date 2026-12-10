import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';

class BottomCtaBar extends StatelessWidget {
  final Map<String, dynamic> data;
  final VoidCallback onPressed;

  const BottomCtaBar({super.key, required this.data, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final String startingPrice = data['startingPrice'] ?? '1 500 DA';
    final String priceUnit = data['startingPriceUnit'] ?? '/ pers.';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: styling.background_white,
        border: Border(top: BorderSide(color: styling.border)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('À partir de', style: styling.caption_small),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      startingPrice,
                      style: styling.orange_text.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(priceUnit, style: styling.caption_small),
                  ],
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: onPressed,
              icon: const Icon(
                Icons.assignment_outlined,
                size: 18,
                color: styling.text_on_button,
              ),
              label: Text('Demander', style: styling.button_text),
              style: ElevatedButton.styleFrom(
                backgroundColor: styling.orange,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
