import 'package:flutter/material.dart';

import 'package:mool_e_task/core/theme/styling.dart';

class PrestataireFilterPanel extends StatelessWidget {
  const PrestataireFilterPanel({
    super.key,
    required this.wilaya,
    required this.commune,
    required this.service,
    required this.typeAnnonce,
    required this.minimumRating,
    required this.priceRange,
    required this.wilayaOptions,
    required this.communeOptions,
    required this.serviceOptions,
    required this.onWilayaChanged,
    required this.onCommuneChanged,
    required this.onServiceChanged,
    required this.onTypeAnnonceChanged,
    required this.onMinimumRatingChanged,
    required this.onPriceRangeChanged,
    required this.onReset,
  });

  final String wilaya;
  final String commune;
  final String service;
  final String typeAnnonce;
  final double minimumRating;
  final RangeValues priceRange;
  final List<String> wilayaOptions;
  final List<String> communeOptions;
  final List<String> serviceOptions;
  final ValueChanged<String> onWilayaChanged;
  final ValueChanged<String> onCommuneChanged;
  final ValueChanged<String> onServiceChanged;
  final ValueChanged<String> onTypeAnnonceChanged;
  final ValueChanged<double> onMinimumRatingChanged;
  final ValueChanged<RangeValues> onPriceRangeChanged;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: styling.border),
        boxShadow: [
          BoxShadow(
            color: styling.text_primary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Affiner la recherche',
                  style: styling.title_medium,
                ),
              ),
              TextButton(
                onPressed: onReset,
                child: const Text('Réinitialiser', style: styling.orange_text),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _FilterDropdown(
                  label: 'Wilaya',
                  value: wilaya,
                  options: wilayaOptions,
                  onChanged: onWilayaChanged,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FilterDropdown(
                  label: 'Commune',
                  value: commune,
                  options: communeOptions,
                  onChanged: onCommuneChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _FilterDropdown(
                  label: 'Service',
                  value: service,
                  options: serviceOptions,
                  onChanged: onServiceChanged,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _FilterDropdown(
                  label: 'Type d’annonce',
                  value: typeAnnonce,
                  options: const ['Tous', 'Service', 'Demande'],
                  onChanged: onTypeAnnonceChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _MinimumRatingFilter(
            value: minimumRating,
            onChanged: onMinimumRatingChanged,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text('Budget', style: styling.caption_small),
              ),
              Text(
                '${_formatPrice(priceRange.start)} – '
                '${_formatPrice(priceRange.end)} DA',
                style: styling.caption_small.copyWith(
                  color: styling.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          RangeSlider(
            values: priceRange,
            min: 0,
            max: 30000,
            divisions: 60,
            activeColor: styling.green,
            inactiveColor: styling.border,
            onChanged: onPriceRangeChanged,
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: styling.caption_small),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 10,
            ),
            filled: true,
            fillColor: styling.cardSurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: styling.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: styling.border),
            ),
          ),
          items: options
              .map(
                (option) => DropdownMenuItem(
                  value: option,
                  child: Text(
                    option,
                    overflow: TextOverflow.ellipsis,
                    style: styling.caption_small.copyWith(
                      color: styling.text_primary,
                      fontSize: 12,
                    ),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ],
    );
  }
}

class _MinimumRatingFilter extends StatelessWidget {
  const _MinimumRatingFilter({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Note minimum', style: styling.caption_small),
            ),
            Text(
              value == 0
                  ? 'Toutes les notes'
                  : '${value.toStringAsFixed(1)} / 5',
              style: styling.caption_small.copyWith(
                color: styling.star_gold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: 0,
          max: 5,
          divisions: 10,
          activeColor: styling.green,
          inactiveColor: styling.border,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

String _formatPrice(double value) => value.round().toString();
