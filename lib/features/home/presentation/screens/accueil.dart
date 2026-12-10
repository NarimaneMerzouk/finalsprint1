import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/categories_cubit.dart';
import 'package:mool_e_task/core/cubits/chat_cubit.dart';
import 'package:mool_e_task/core/cubits/location_cubit.dart';
import 'package:mool_e_task/core/cubits/placements_cubit.dart';
import 'package:mool_e_task/core/cubits/services_cubit.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';
import 'package:mool_e_task/core/widgets/appbar.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/core/widgets/discussion_button.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

import 'package:mool_e_task/features/providers/data/models/prestataire.dart';
import 'package:mool_e_task/features/home/presentation/widgets/engagement_banner.dart';
import 'package:mool_e_task/features/home/presentation/widgets/home_search_bar.dart';
import 'package:mool_e_task/features/home/presentation/widgets/prestataire_card.dart';
import 'package:mool_e_task/features/home/presentation/widgets/prestataire_filter_panel.dart';
import 'package:mool_e_task/features/chat/presentation/screens/chat_screen.dart';
import 'package:mool_e_task/features/service_requests/presentation/screens/envoyer_unedemande.dart';
import 'package:mool_e_task/features/service_requests/presentation/screens/Mesdemandes.dart';
import 'package:mool_e_task/features/chat/presentation/screens/chats_screen.dart';
import 'package:mool_e_task/features/providers/presentation/screens/fiche_prestataire.dart';
import 'package:mool_e_task/features/profiles/presentation/screens/profile.dart';

class accueil extends StatefulWidget {
  final bool showSearchAndFilters;

  const accueil({super.key, this.showSearchAndFilters = true});

  @override
  State<accueil> createState() => _AccueilState();
}

class _AccueilState extends State<accueil> {
  final TextEditingController _searchController = TextEditingController();

  bool _filtersVisible = false;
  late int _currentIndex;
  String _query = '';
  String _wilaya = 'Toutes';
  String _commune = 'Toutes';
  String _service = 'Tous';
  String _typeAnnonce = 'Tous';
  double _minimumRating = 0;
  RangeValues _priceRange = const RangeValues(0, 30000);

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.showSearchAndFilters ? 1 : 0;
    context.read<CategoriesCubit>().loadCategories();
    context.read<LocationCubit>().loadWilayas();
    context.read<PlacementsCubit>().loadPlacements(emplacement: 'accueil');
    context.read<ServicesCubit>().loadServices();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _wilaya = 'Toutes';
      _commune = 'Toutes';
      _service = 'Tous';
      _typeAnnonce = 'Tous';
      _minimumRating = 0;
      _priceRange = const RangeValues(0, 30000);
      _query = '';
      _searchController.clear();
    });
  }

  List<Prestataire> _filteredPrestataires(List<Prestataire> prestataires) {
    final query = _query.trim().toLowerCase();
    return prestataires.where((prestataire) {
      final matchesQuery =
          query.isEmpty ||
          prestataire.nom.toLowerCase().contains(query) ||
          prestataire.service.toLowerCase().contains(query) ||
          prestataire.description.toLowerCase().contains(query);
      final matchesWilaya =
          _wilaya == 'Toutes' || prestataire.wilaya == _wilaya;
      final matchesCommune =
          _commune == 'Toutes' || prestataire.commune == _commune;
      final matchesService =
          _service == 'Tous' || prestataire.service == _service;
      final matchesTypeAnnonce =
          _typeAnnonce == 'Tous' || prestataire.typeAnnonce == _typeAnnonce;
      final matchesRating = prestataire.note >= _minimumRating;
      final matchesPrice =
          prestataire.prix >= _priceRange.start &&
          prestataire.prix <= _priceRange.end;

      return matchesQuery &&
          matchesWilaya &&
          matchesCommune &&
          matchesService &&
          matchesTypeAnnonce &&
          matchesRating &&
          matchesPrice;
    }).toList();
  }

  void _onTabSelected(int index) {
    if (index == 0 || index == 1) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => accueil(showSearchAndFilters: index == 1),
        ),
      );
      return;
    }

    final Widget destination;
    if (index == 3) {
      destination = const MesDemandesScreen();
    } else if (index == 4) {
      destination = const ProfilPage();
    } else {
      return;
    }

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<void>(builder: (_) => destination));
  }

  void _openProfile(Prestataire prestataire) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const Fiche_Prestataire(),
        settings: RouteSettings(arguments: prestataire),
      ),
    );
  }

  Future<void> _requestQuote(Prestataire prestataire) async {
    final authState = context.read<AuthCubit>().state;
    if (authState is! Authenticated ||
        prestataire.serviceId == null ||
        prestataire.userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de créer cette demande.')),
      );
      return;
    }

    if (prestataire.typeAnnonce == 'Service') {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EnvoyerDemandeScreen(
            serviceId: prestataire.serviceId!,
            providerId: prestataire.userId!,
            providerName: prestataire.nom,
            serviceTitle: prestataire.service,
            price: prestataire.prix.toDouble(),
          ),
        ),
      );
      return;
    }

    final conversation = await context.read<ChatCubit>().startConversation(
      serviceId: prestataire.serviceId!,
      demandeurId: prestataire.typeAnnonce == 'Demande'
          ? prestataire.userId!
          : authState.user.id,
      prestataireId: prestataire.typeAnnonce == 'Demande'
          ? authState.user.id
          : prestataire.userId!,
      message: prestataire.typeAnnonce == 'Demande'
          ? 'Bonjour, je souhaite répondre à votre demande pour ${prestataire.service}.'
          : 'Bonjour, je souhaite obtenir un devis pour ${prestataire.service}.',
    );
    if (!mounted) return;
    if (conversation == null) {
      final state = context.read<ChatCubit>().state;
      if (state is ChatError) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.message)));
      }
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            chat(conversation: conversation, currentUserId: authState.user.id),
      ),
    );
  }

  List<Prestataire> _prestatairesFor(List<ServiceModel> services) {
    final authState = context.read<AuthCubit>().state;
    final currentUserId = authState is Authenticated ? authState.user.id : null;
    return services
        .where(
          (service) =>
              currentUserId == null || service.utilisateurId != currentUserId,
        )
        .map((service) {
          final category = service.categorieNom ?? service.titre;
          final typeAnnonce = service.type == 'demande' ? 'Demande' : 'Service';
          final price = service.prixMin.toInt();
          return Prestataire(
            serviceId: service.id,
            userId: service.utilisateurId,
            nom: service.authorName.isEmpty
                ? 'Prestataire'
                : service.authorName,
            typeAnnonce: typeAnnonce,
            service: category,
            description: service.description,
            wilaya: service.wilayaNom ?? '',
            commune: service.communeNom ?? '',
            note: 0,
            nombreAvis: 0,
            prix: price,
            prixLabel: typeAnnonce == 'Demande'
                ? 'Budget : $price DA'
                : 'Dès $price DA',
            delai: service.creeLe.toLocal().toString().split(' ').first,
            accentColor: styling.orange,
            illustration: _illustrationForService(category),
          );
        })
        .toList(growable: false);
  }

  IconData _illustrationForService(String service) {
    final lower = service.toLowerCase();
    if (lower.contains('traiteur') || lower.contains('cuisine')) {
      return Icons.restaurant;
    }
    if (lower.contains('menuisier') || lower.contains('meuble')) {
      return Icons.chair_alt;
    }
    return Icons.handyman;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final categoriesState = context.watch<CategoriesCubit>().state;
    final locationState = context.watch<LocationCubit>().state;
    final categoryOptions = [
      'Tous',
      if (categoriesState is CategoriesLoaded)
        ...categoriesState.categories.map((item) => item.nomFr),
    ];
    final wilayaOptions = [
      'Toutes',
      if (locationState is LocationLoaded)
        ...locationState.wilayas.map((item) => item.nomFr),
    ];
    final communeOptions = [
      'Toutes',
      if (locationState is LocationLoaded)
        ...locationState.communes.map((item) => item.nomFr),
    ];
    return Scaffold(
      backgroundColor: styling.cardSurface,
      appBar: const CustomAppBar(),
      body: Column(
        children: [
          if (widget.showSearchAndFilters)
            HomeSearchBar(
              controller: _searchController,
              filtersVisible: _filtersVisible,
              onQueryChanged: (value) => setState(() => _query = value),
              onFiltersPressed: () =>
                  setState(() => _filtersVisible = !_filtersVisible),
            ),
          Expanded(
            child: BlocBuilder<ServicesCubit, ServicesState>(
              builder: (context, snapshot) {
                if (snapshot is ServicesLoading ||
                    snapshot is ServicesInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: styling.green),
                  );
                }
                if (snapshot is ServicesError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        t.loadError(snapshot.message),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (snapshot is! ServicesLoaded) {
                  return const SizedBox.shrink();
                }
                final prestataires = _filteredPrestataires(
                  _prestatairesFor(snapshot.services),
                );
                return ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 20),
                  children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeInOut,
                      child: widget.showSearchAndFilters && _filtersVisible
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: PrestataireFilterPanel(
                                wilaya: _wilaya,
                                commune: _commune,
                                service: _service,
                                wilayaOptions: wilayaOptions,
                                communeOptions: communeOptions,
                                serviceOptions: categoryOptions,
                                typeAnnonce: _typeAnnonce,
                                minimumRating: _minimumRating,
                                priceRange: _priceRange,
                                onWilayaChanged: (value) {
                                  setState(() {
                                    _wilaya = value;
                                    _commune = 'Toutes';
                                  });
                                  if (locationState is LocationLoaded) {
                                    final selected = locationState.wilayas
                                        .where((item) => item.nomFr == value);
                                    if (selected.isNotEmpty) {
                                      context
                                          .read<LocationCubit>()
                                          .selectWilaya(selected.first.id);
                                    }
                                  }
                                },
                                onCommuneChanged: (value) =>
                                    setState(() => _commune = value),
                                onServiceChanged: (value) =>
                                    setState(() => _service = value),
                                onTypeAnnonceChanged: (value) =>
                                    setState(() => _typeAnnonce = value),
                                onMinimumRatingChanged: (value) =>
                                    setState(() => _minimumRating = value),
                                onPriceRangeChanged: (value) =>
                                    setState(() => _priceRange = value),
                                onReset: _resetFilters,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.nearby,
                                  style: styling.caption_small.copyWith(
                                    color: styling.green,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  t.discoverProviders,
                                  style: styling.title_medium,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            t.resultsCount(prestataires.length),
                            style: styling.caption_small,
                          ),
                        ],
                      ),
                    ),
                    if (prestataires.isEmpty)
                      const _EmptyResults()
                    else
                      ...prestataires.map(
                        (prestataire) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: PrestataireCard(
                            prestataire: prestataire,
                            onViewProfile: () {
                              if (prestataire.typeAnnonce == 'Service') {
                                _openProfile(prestataire);
                              }
                            },
                            onRequestQuote: () => _requestQuote(prestataire),
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    const EngagementBanner(),
                    const SizedBox(height: 12),
                    const _PlacementsSection(),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTabSelected: _onTabSelected,
      ),
      floatingActionButton: DiscussionButton(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => const ChatsScreen()));
        },
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 38, color: styling.text_secondary),
          const SizedBox(height: 10),
          Text(t.noResults, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _PlacementsSection extends StatelessWidget {
  const _PlacementsSection();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlacementsCubit, PlacementsState>(
      builder: (context, state) {
        if (state is PlacementsError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              state.message,
              style: styling.caption_small,
              textAlign: TextAlign.center,
            ),
          );
        }
        if (state is! PlacementsLoaded || state.placements.isEmpty) {
          return const SizedBox.shrink();
        }
        return Column(
          children: [
            for (final placement in state.placements)
              if (placement['format'] == 'banniere' &&
                  placement['urlimage'] is String)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      placement['urlimage'] as String,
                      width: double.infinity,
                      height: 110,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}
