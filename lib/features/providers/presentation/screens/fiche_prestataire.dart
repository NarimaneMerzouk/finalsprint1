import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/avis_cubit.dart';
import 'package:mool_e_task/core/cubits/chat_cubit.dart';
import 'package:mool_e_task/core/models/avis_model.dart';
import 'package:mool_e_task/core/widgets/appbar.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/core/theme/styling.dart';

import 'package:mool_e_task/features/providers/data/models/prestataire.dart';
import 'package:mool_e_task/features/providers/presentation/widgets/about_card.dart';
import 'package:mool_e_task/features/providers/presentation/widgets/bottom_cta_bar.dart';
import 'package:mool_e_task/features/providers/presentation/widgets/hero_banner.dart';
import 'package:mool_e_task/features/providers/presentation/widgets/identity_card.dart';
import 'package:mool_e_task/features/providers/presentation/widgets/prestations_card.dart';
import 'package:mool_e_task/features/providers/presentation/widgets/realisations_card.dart';
import 'package:mool_e_task/features/providers/presentation/widgets/reviews_card.dart';
import 'package:mool_e_task/features/chat/presentation/screens/chat_screen.dart';
import 'package:mool_e_task/features/service_requests/presentation/screens/envoyer_unedemande.dart';

class Fiche_Prestataire extends StatefulWidget {
  const Fiche_Prestataire({super.key});

  @override
  State<Fiche_Prestataire> createState() => _Fiche_PrestataireState();
}

class _Fiche_PrestataireState extends State<Fiche_Prestataire> {
  final int _currentIndex = 1; // "Explorer" tab
  String? _loadedAvisFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final selectedPrestataire = ModalRoute.of(context)?.settings.arguments;
    if (selectedPrestataire is Prestataire &&
        selectedPrestataire.userId != null &&
        selectedPrestataire.userId != _loadedAvisFor) {
      _loadedAvisFor = selectedPrestataire.userId;
      context.read<AvisCubit>().loadAvis(selectedPrestataire.userId!);
    }
  }

  Future<void> _startConversation(Prestataire prestataire) async {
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
      demandeurId: authState.user.id,
      prestataireId: prestataire.userId!,
      message:
          'Bonjour, je souhaite obtenir un devis pour ${prestataire.service}.',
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
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            chat(conversation: conversation, currentUserId: authState.user.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedPrestataire = ModalRoute.of(context)?.settings.arguments;
    if (selectedPrestataire is! Prestataire) {
      return Scaffold(
        backgroundColor: styling.background_pink,
        appBar: const CustomAppBar(),
        body: const Center(child: Text('Profil prestataire indisponible.')),
      );
    }

    return BlocConsumer<AvisCubit, AvisState>(
      listener: (context, state) {
        if (state is AvisError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        final avis = state is AvisLoaded ? state.avisList : <AvisPgModel>[];
        final data = _profileDataFor(selectedPrestataire, avis);
        final authState = context.watch<AuthCubit>().state;
        final isOwnListing =
            authState is Authenticated &&
            selectedPrestataire.userId == authState.user.id;
        return Scaffold(
          backgroundColor: styling.background_pink,
          appBar: const CustomAppBar(),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              HeroBanner(data: data),
              IdentityCard(data: data),
              AboutCard(data: data),
              RealisationsCard(data: data),
              PrestationsCard(data: data),
              ReviewsCard(data: data),
            ],
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isOwnListing)
                  BottomCtaBar(
                    data: data,
                    onPressed: () => _startConversation(selectedPrestataire),
                  ),
                CustomBottomNavBar(currentIndex: _currentIndex),
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, dynamic> _profileDataFor(
    Prestataire prestataire,
    List<AvisPgModel> avis,
  ) {
    final service = prestataire.service;
    final formattedReviews = avis.map((review) {
      return <String, Object>{
        'author': '${review.demandeurPrenom ?? ''} ${review.demandeurNom ?? ''}'
            .trim(),
        'subtitle':
            '${review.creeLe.year}-${review.creeLe.month.toString().padLeft(2, '0')}-${review.creeLe.day.toString().padLeft(2, '0')}',
        'rating': review.note,
        'text': review.commentaire,
      };
    }).toList();
    final averageRating = avis.isEmpty
        ? 0.0
        : avis.fold<int>(0, (total, review) => total + review.note) /
              avis.length;
    final distribution = <int, int>{
      for (var stars = 1; stars <= 5; stars++) stars: 0,
    };
    for (final review in avis) {
      distribution.update(review.note, (count) => count + 1, ifAbsent: () => 1);
    }

    return {
      'category': service.toUpperCase(),
      'name': prestataire.nom,
      'location': '${prestataire.commune}, ${prestataire.wilaya}',
      'verifiedBadge': 'Profil prestataire',
      'heroImage': '',
      'rating': averageRating,
      'totalReviews': avis.length,
      'stats': {'missions': '—', 'responseRate': '—', 'avgDelay': '—'},
      'about': prestataire.description,
      'tags': [prestataire.commune, prestataire.wilaya],
      'realisationsCount': 0,
      'realisations': <Map<String, String>>[],
      'prestations': [
        {
          'title': service,
          'desc': prestataire.description,
          'price': prestataire.prixLabel,
          'unit': '',
        },
      ],
      'ratingDistribution': distribution,
      'reviews': formattedReviews,
      'startingPrice': prestataire.prixLabel,
      'startingPriceUnit': '',
    };
  }
}
