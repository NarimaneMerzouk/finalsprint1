import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mool_e_task/core/cubits/categories_cubit.dart';
import 'package:mool_e_task/core/cubits/location_cubit.dart';
import 'package:flutter/services.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/service_proposals/presentation/screens/addDemand.dart';
import 'package:mool_e_task/features/service_proposals/presentation/screens/addService.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

const int kNoTab = -1;

Widget buildPublishBottomBar({
  ValueChanged<int>? onTabSelected,
  VoidCallback? onAddPressed,
}) => CustomBottomNavBar(
  currentIndex: kNoTab,
  onTabSelected: onTabSelected,
  onAddPressed: onAddPressed,
);

/// Called by the tab switch of the two form pages: 0 = service, 1 = demande.
void goToPublishTab(
  BuildContext context,
  int index, {
  ValueChanged<int>? onTabSelected,
  VoidCallback? onAddPressed,
}) {
  final Widget page = index == 0
      ? PublishServicePage(
          onTabSelected: onTabSelected,
          onAddPressed: onAddPressed,
        )
      : PublishDemandPage(
          onTabSelected: onTabSelected,
          onAddPressed: onAddPressed,
        );
  Navigator.of(context).pushReplacement(
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );
}

/// Tab switch shown at the top of the 2 form pages.
class PublishTabs extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const PublishTabs({super.key, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final labels = [t.addServiceTab, t.addDemandTab];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: styling.border.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = i == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? styling.background_white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  labels[i],
                  style: (selected ? styling.title_medium : styling.body_medium)
                      .copyWith(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

const List<String> kCategories = [
  'Cuisine & Traiteur',
  'Peinture',
  'Plomberie',
  'Menuiserie',
  'Électricité',
  'Autres métiers',
];

const Map<String, List<String>> kSubCategories = {
  'Cuisine & Traiteur': [
    'Cuisine traditionnelle & traiteur',
    'Pâtisserie & gâteaux',
    'Cuisine à domicile',
  ],
  'Peinture': [
    'Peinture intérieure',
    'Peinture extérieure',
    'Décoration murale',
  ],
  'Plomberie': ['Dépannage fuite', 'Installation sanitaire', 'Chauffe-eau'],
  'Menuiserie': ['Meubles sur mesure', 'Portes & fenêtres', 'Réparation bois'],
  'Électricité': ['Installation électrique', 'Dépannage', 'Climatisation'],
  'Autres métiers': ['Maçonnerie', 'Carrelage', 'Jardinage', 'Autre'],
};

const List<String> kWilayas = [
  '06 - Béjaïa',
  '09 - Blida',
  '10 - Bouira',
  '15 - Tizi Ouzou',
  '16 - Alger',
  '19 - Sétif',
  '25 - Constantine',
  '31 - Oran',
  '35 - Boumerdès',
  '42 - Tipaza',
];

const List<String> kUnits = [
  '/ personne',
  '/ heure',
  '/ jour',
  '/ plateau',
  '/ m²',
  '/ projet',
];

String localizeCatalogItem(AppLocalizations t, String value) {
  switch (value) {
    // Categories
    case 'Cuisine & Traiteur':
      return t.catCookingCatering;
    case 'Peinture':
      return t.catPainting;
    case 'Plomberie':
      return t.catPlumbing;
    case 'Menuiserie':
      return t.catCarpentry;
    case 'Électricité':
      return t.catElectricity;
    case 'Autres métiers':
      return t.catOtherTrades;
    // Subcategories
    case 'Cuisine traditionnelle & traiteur':
      return t.subTraditionalCatering;
    case 'Pâtisserie & gâteaux':
      return t.subPastryCakes;
    case 'Cuisine à domicile':
      return t.subHomeCooking;
    case 'Peinture intérieure':
      return t.subInteriorPainting;
    case 'Peinture extérieure':
      return t.subExteriorPainting;
    case 'Décoration murale':
      return t.subWallDecoration;
    case 'Dépannage fuite':
      return t.subLeakRepair;
    case 'Installation sanitaire':
      return t.subSanitaryInstall;
    case 'Chauffe-eau':
      return t.subWaterHeater;
    case 'Meubles sur mesure':
      return t.subCustomFurniture;
    case 'Portes & fenêtres':
      return t.subDoorsWindows;
    case 'Réparation bois':
      return t.subWoodRepair;
    case 'Installation électrique':
      return t.subElectricalInstall;
    case 'Dépannage':
      return t.subTroubleshooting;
    case 'Climatisation':
      return t.subAirConditioning;
    case 'Maçonnerie':
      return t.subMasonry;
    case 'Carrelage':
      return t.subTiling;
    case 'Jardinage':
      return t.subGardening;
    case 'Autre':
      return t.subOther;
    // Units
    case '/ personne':
      return t.unitPerPerson;
    case '/ heure':
      return t.unitPerHour;
    case '/ jour':
      return t.unitPerDay;
    case '/ plateau':
      return t.unitPerTray;
    case '/ m²':
      return t.unitPerSqm;
    case '/ projet':
      return t.unitPerProject;
    default:
      return value;
  }
}

class FormCard extends StatelessWidget {
  final List<Widget> children;
  const FormCard({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String text;
  final String? trailing;
  const FieldLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              text,
              style: styling.title_medium.copyWith(fontSize: 14),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: styling.caption_small.copyWith(fontSize: 11),
            ),
        ],
      ),
    );
  }
}

class HintText extends StatelessWidget {
  final String text;
  const HintText(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(text, style: styling.caption_small.copyWith(fontSize: 11)),
    );
  }
}

OutlineInputBorder _border(Color c) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(12),
  borderSide: BorderSide(color: c),
);

class SoftTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  final int maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;
  final String? Function(String?)? validator;
  final Widget? suffix;
  final TextStyle? style;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  const SoftTextField({
    super.key,
    required this.controller,
    this.hint,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.formatters,
    this.validator,
    this.suffix,
    this.style,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      minLines: minLines,
      keyboardType: keyboardType,
      inputFormatters: formatters,
      validator: validator,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      style:
          style ?? styling.title_medium.copyWith(fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: styling.body_medium,
        filled: true,
        fillColor: styling.cardSurface,
        suffix: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: _border(Colors.transparent),
        enabledBorder: _border(Colors.transparent),
        focusedBorder: _border(styling.orange),
        errorBorder: _border(Colors.red.shade400),
        focusedErrorBorder: _border(Colors.red.shade400),
      ),
    );
  }
}

class SoftDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  const SoftDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: styling.cardSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : null,
          isExpanded: true,
          dropdownColor: styling.background_white,
          borderRadius: BorderRadius.circular(12),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: styling.text_secondary,
          ),
          style: styling.title_medium.copyWith(fontWeight: FontWeight.w500),
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    localizeCatalogItem(t, e),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class CategoryChips extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const CategoryChips({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<CategoriesCubit, CategoriesState>(
      builder: (context, state) {
        if (state is CategoriesLoading || state is CategoriesInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is CategoriesError) {
          return Text(state.message);
        }
        if (state is! CategoriesLoaded || state.categories.isEmpty) {
          return const SizedBox.shrink();
        }
        return GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.0,
          children: state.categories.map((category) {
            final name = category.nomFr;
            final isSelected = name == selected;
            return GestureDetector(
              onTap: () => onChanged(name),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: isSelected ? styling.orange : styling.cardSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? styling.orange
                        : styling.border.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  localizeCatalogItem(t, name),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: styling.button_text.copyWith(
                    fontSize: 11.5,
                    color: isSelected
                        ? styling.text_on_button
                        : styling.text_primary,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class ServicePhotoPicker extends StatelessWidget {
  final List<XFile> photos;
  final ValueChanged<List<XFile>> onChanged;

  const ServicePhotoPicker({
    super.key,
    required this.photos,
    required this.onChanged,
  });

  Future<void> _addPhotos(BuildContext context) async {
    try {
      final selected = await ImagePicker().pickMultiImage();
      if (selected.isEmpty) return;
      final remaining = 5 - photos.length;
      final additions = selected.take(remaining);
      onChanged([...photos, ...additions]);
      if (selected.length > remaining && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Maximum 5 photos par annonce.')),
        );
      }
    } on PlatformException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Impossible de sélectionner les photos : $error'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Photos (maximum 5)'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ...List.generate(photos.length, (index) {
            final photo = photos[index];
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(photo.path),
                    width: 82,
                    height: 82,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 82,
                      height: 82,
                      color: styling.cardSurface,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      final updated = [...photos]..removeAt(index);
                      onChanged(updated);
                    },
                    icon: const Icon(Icons.cancel, color: Colors.red),
                  ),
                ),
              ],
            );
          }),
          if (photos.length < 5)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _addPhotos(context),
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  color: styling.cardSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.add_photo_alternate_outlined),
              ),
            ),
        ],
      ),
    ],
  );
}

class ZoneFields extends StatelessWidget {
  final int? wilayaId;
  final int? communeId;
  final ValueChanged<int> onWilayaChanged;
  final ValueChanged<int?> onCommuneChanged;

  const ZoneFields({
    super.key,
    required this.wilayaId,
    required this.communeId,
    required this.onWilayaChanged,
    required this.onCommuneChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return BlocBuilder<LocationCubit, LocationState>(
      builder: (context, state) {
        if (state is LocationLoading || state is LocationInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is LocationError) return Text(state.message);
        if (state is! LocationLoaded) return const SizedBox.shrink();

        final selectedWilaya = state.wilayas.any((item) => item.id == wilayaId)
            ? wilayaId
            : null;
        final selectedCommune =
            state.communes.any((item) => item.id == communeId)
            ? communeId
            : null;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.wilayaLabel,
                    style: styling.caption_small.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    initialValue: selectedWilaya,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: styling.cardSurface,
                    ),
                    items: state.wilayas
                        .map(
                          (item) => DropdownMenuItem<int>(
                            value: item.id,
                            child: Text(
                              item.nomFr,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      onWilayaChanged(value);
                      context.read<LocationCubit>().selectWilaya(value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.communeLabel,
                    style: styling.caption_small.copyWith(fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int?>(
                    initialValue: selectedCommune,
                    decoration: const InputDecoration(
                      filled: true,
                      fillColor: styling.cardSurface,
                    ),
                    items: [
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(t.communeLabel),
                      ),
                      ...state.communes.map(
                        (item) => DropdownMenuItem<int?>(
                          value: item.id,
                          child: Text(
                            item.nomFr,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: state.communes.isEmpty ? null : onCommuneChanged,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class CheckTile extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String title;
  final String subtitle;

  const CheckTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: styling.green_background.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 24,
              width: 24,
              child: Checkbox(
                value: value,
                activeColor: styling.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                onChanged: (v) => onChanged(v ?? false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: styling.title_medium.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: styling.caption_small.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// switch
class SwitchTile extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String title;
  final String subtitle;

  const SwitchTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: styling.cardSurface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: styling.title_medium.copyWith(fontSize: 13)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: styling.caption_small.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Switch(
            value: value,
            onChanged: onChanged,
            thumbColor: const WidgetStatePropertyAll(Colors.white),
            trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
                  ? styling.green
                  : styling.border,
            ),
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
          ),
        ],
      ),
    );
  }
}

class PublishButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  const PublishButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (s.contains(WidgetState.disabled)) {
              return styling.orange.withValues(alpha: 0.6);
            }
            if (s.contains(WidgetState.pressed) ||
                s.contains(WidgetState.hovered)) {
              return styling.orange_hover;
            }
            return styling.orange;
          }),
        ),
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: styling.text_on_button,
                ),
              )
            : Text(
                '✓  $label',
                style: styling.button_text.copyWith(fontSize: 15),
              ),
      ),
    );
  }
}

class DraftButton extends StatelessWidget {
  final VoidCallback onPressed;
  const DraftButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Center(
      child: TextButton(
        onPressed: onPressed,
        child: Text(
          t.saveAsDraftButton,
          style: styling.orange_text.copyWith(
            color: styling.green,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
