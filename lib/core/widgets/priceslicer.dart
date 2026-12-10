import 'package:flutter/material.dart';
import 'package:mool_e_task/core/theme/styling.dart';

Widget buildPriceSlider({
  required BuildContext context,
  required String label,
  required double value,
  required ValueChanged<double> onChanged,
  double min = 2000,
  double max = 20000,
}) {
  const primaryGreen = styling.green_hover;
  const inactiveTrack = Color(0xFFD5D2CB);
  const mutedText = styling.text_secondary;

  String formatDinar(double val) {
    final formatted = val.round().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]} ',
        );
    return '$formatted DA';
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: mutedText,
            ),
          ),
          Text(
            formatDinar(value),
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: primaryGreen,
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      SliderTheme(
        data: SliderTheme.of(context).copyWith(
          activeTrackColor: primaryGreen,
          inactiveTrackColor: inactiveTrack,
          thumbColor: primaryGreen,
          overlayColor: primaryGreen.withValues(alpha: 0.15),
          trackHeight: 4.0,
          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8.0),
          overlayShape: SliderComponentShape.noOverlay,
          trackShape: const RectangularSliderTrackShape(),
        ),
        child: Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          divisions: ((max - min) / 500).round(),
          onChanged: onChanged,
        ),
      ),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            formatDinar(min),
            style: const TextStyle(fontSize: 12, color: mutedText),
          ),
          Text(
            formatDinar(max),
            style: const TextStyle(fontSize: 12, color: mutedText),
          ),
        ],
      ),
    ],
  );
}
