import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/categories_cubit.dart';
import 'package:mool_e_task/core/cubits/location_cubit.dart';
import 'package:mool_e_task/core/cubits/services_cubit.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/core/widgets/appbar.dart';
import 'package:mool_e_task/features/service_proposals/presentation/widgets/sharedWidget.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

class PublishDemandPage extends StatefulWidget {
  final ValueChanged<int>? onTabSelected;
  final VoidCallback? onAddPressed;

  const PublishDemandPage({super.key, this.onTabSelected, this.onAddPressed});

  @override
  State<PublishDemandPage> createState() => _PublishDemandPageState();
}

class _PublishDemandPageState extends State<PublishDemandPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _budget = TextEditingController();
  final List<XFile> _photos = [];

  String _category = '';
  late String _subCategory = '';
  int? _wilayaId;
  int? _communeId;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    final categoriesCubit = context.read<CategoriesCubit>();
    final locationCubit = context.read<LocationCubit>();
    await Future.wait([
      categoriesCubit.loadCategories(),
      locationCubit.loadWilayas(),
    ]);
    if (!mounted) return;
    final categories = categoriesCubit.state;
    if (categories is CategoriesLoaded && categories.categories.isNotEmpty) {
      setState(() {
        _category = categories.categories.first.nomFr;
        _subCategory =
            kSubCategories[_category]?.first ??
            categories.categories.first.nomFr;
      });
    }
    final locations = locationCubit.state;
    if (locations is LocationLoaded && locations.wilayas.isNotEmpty) {
      final selected = locations.wilayas.where((item) => item.code == 16);
      final wilayaId = selected.isNotEmpty
          ? selected.first.id
          : locations.wilayas.first.id;
      setState(() => _wilayaId = wilayaId);
      await locationCubit.selectWilaya(wilayaId);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final t = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final authState = context.read<AuthCubit>().state;
      final categoriesState = context.read<CategoriesCubit>().state;
      if (authState is! Authenticated ||
          categoriesState is! CategoriesLoaded ||
          _wilayaId == null) {
        throw StateError(
          'Les informations du profil ou de localisation ne sont pas disponibles.',
        );
      }
      final category = categoriesState.categories.where(
        (item) => item.nomFr == _category,
      );
      if (category.isEmpty) {
        throw StateError('Sélectionnez une catégorie valide.');
      }
      final service = await context.read<ServicesCubit>().publishService(
        utilisateurId: authState.user.id,
        categorieId: category.first.id,
        wilayaId: _wilayaId!,
        communeId: _communeId,
        titre: _title.text.trim(),
        description: _description.text.trim(),
        type: 'demande',
        prixMin: 0,
        prixMax: double.tryParse(_budget.text),
        photoPaths: _photos.map((photo) => photo.path).toList(),
      );
      if (!mounted) return;
      if (service == null) {
        final state = context.read<ServicesCubit>().state;
        final message = state is ServicesError
            ? state.message
            : 'La publication de la demande a échoué.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red.shade600,
          ),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t.demandPublished),
          backgroundColor: styling.green,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final form = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FormCard(
            children: [
              FieldLabel(t.whichTradeLookingFor),
              CategoryChips(
                selected: _category,
                onChanged: (c) => setState(() {
                  _category = c;
                  _subCategory = kSubCategories[c]!.first;
                }),
              ),
              const SizedBox(height: 12),
              SoftDropdown(
                value: _subCategory,
                items: kSubCategories[_category] ?? [_category],
                onChanged: (v) => setState(() => _subCategory = v),
              ),
              const SizedBox(height: 20),
              FieldLabel(t.demandTitleLabel),
              SoftTextField(
                controller: _title,
                hint: t.demandTitleHint,
                validator: (v) => (v == null || v.trim().length < 5)
                    ? t.demandTitleError
                    : null,
              ),
              const SizedBox(height: 20),
              FieldLabel(t.needDescriptionLabel, trailing: t.min50Chars),
              SoftTextField(
                controller: _description,
                minLines: 4,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
                hint: t.needDescriptionHint,
                validator: (v) =>
                    (v == null || v.trim().length < 50) ? t.min50Chars : null,
              ),
              HintText(t.needDescriptionHelper),
              const SizedBox(height: 12),
              ServicePhotoPicker(
                photos: _photos,
                onChanged: (photos) => setState(() {
                  _photos
                    ..clear()
                    ..addAll(photos);
                }),
              ),
              const SizedBox(height: 20),
              FieldLabel(t.maxBudgetHint),
              SoftTextField(
                controller: _budget,
                keyboardType: TextInputType.number,
                formatters: [FilteringTextInputFormatter.digitsOnly],
                hint: '0',
                style: styling.title_large.copyWith(fontSize: 20),
                suffix: Text(
                  t.currencyDa,
                  style: styling.title_medium.copyWith(fontSize: 12),
                ),
              ),
              HintText(t.maxBudgetHint),
              const SizedBox(height: 20),
              FieldLabel(t.serviceLocationLabel),
              ZoneFields(
                wilayaId: _wilayaId,
                communeId: _communeId,
                onWilayaChanged: (v) => setState(() {
                  _wilayaId = v;
                  _communeId = null;
                }),
                onCommuneChanged: (v) => setState(() => _communeId = v),
              ),
              const SizedBox(height: 12),
            ],
          ),
          const SizedBox(height: 16),
          PublishButton(
            label: t.publishDemandButton,
            loading: _loading,
            onPressed: _submit,
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: styling.cardSurface,
      appBar: const CustomAppBar(),
      bottomNavigationBar: buildPublishBottomBar(
        onTabSelected: widget.onTabSelected,
        onAddPressed: widget.onAddPressed,
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.publishTitle,
              style: styling.title_large.copyWith(fontSize: 30),
            ),
            const SizedBox(height: 16),
            PublishTabs(
              index: 1,
              onChanged: (i) {
                if (i == 1) return;
                goToPublishTab(
                  context,
                  i,
                  onTabSelected: widget.onTabSelected,
                  onAddPressed: widget.onAddPressed,
                );
              },
            ),
            const SizedBox(height: 14),
            form,
          ],
        ),
      ),
    );
  }
}
