import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/demandes_service_cubit.dart';
import 'package:mool_e_task/core/models/demande_service_model.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/core/widgets/appbar.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/features/chat/presentation/screens/chats_screen.dart';
import 'package:mool_e_task/features/reviews/presentation/screens/review.dart';
import 'package:mool_e_task/features/service_requests/presentation/screens/cloture_montanfinal.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

class MesDemandesScreen extends StatefulWidget {
  const MesDemandesScreen({super.key});

  @override
  State<MesDemandesScreen> createState() => _MesDemandesScreenState();
}

class _MesDemandesScreenState extends State<MesDemandesScreen> {
  int _topTab = 0;
  int _statusTab = 0;
  String? _loadedFor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final authState = context.read<AuthCubit>().state;
    if (authState is! Authenticated) return;
    _loadedFor = authState.user.id;
    await context.read<DemandesServiceCubit>().loadDemandes(authState.user.id);
  }

  int _status(DemandeServiceModel demande) => switch (demande.statut) {
        'acceptee' || 'en_cours' => 0,
        'en_attente' || 'attente' => 1,
        _ => 2,
      };

  String _statusLabel(AppLocalizations t, int status) => switch (status) {
        0 => t.statusInProgress,
        1 => t.statusPending,
        _ => t.statusArchived,
      };

  String _formatPrice(double? value, String currency) {
    if (value == null) return '—';
    final amount = value.round().toString();
    final result = StringBuffer();
    for (var index = 0; index < amount.length; index++) {
      if (index > 0 && (amount.length - index) % 3 == 0) result.write(' ');
      result.write(amount[index]);
    }
    return '$result $currency';
  }

  Future<void> _updateStatus(
    DemandeServiceModel demande,
    String status,
    String successMessage,
  ) async {
    final userId = _loadedFor;
    if (userId == null) return;
    await context
        .read<DemandesServiceCubit>()
        .updateStatut(demande.id, status, userId);
    if (!mounted) return;
    final state = context.read<DemandesServiceCubit>().state;
    final message = state is DemandesServiceError
        ? state.message
        : successMessage;
    if (state is! DemandesServiceError) {
      if (status == 'acceptee') {
        setState(() => _statusTab = 0);
      } else if (status == 'terminee' || status == 'refusee') {
        setState(() => _statusTab = 2);
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            state is DemandesServiceError ? Colors.red.shade600 : null,
      ),
    );
  }

  void _openClosure(DemandeServiceModel demande) {
    final missionId = demande.missionId;
    final userId = _loadedFor;
    if (missionId == null || userId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClotureScreen(
          missionId: missionId,
          demandeurId: demande.demandeurId,
          prestataireId: demande.prestataireId,
          personName:
              '${demande.prestatairePrenom ?? ''} ${demande.prestataireNom ?? ''}'
                  .trim(),
          serviceTitle: demande.serviceTitre ?? 'Service',
          dateText: demande.dateSouhaitee?.toLocal().toString().split(' ').first ??
              demande.creeLe.toLocal().toString().split(' ').first,
          amount: demande.servicePrixMin?.round() ?? 0,
        ),
      ),
    ).then((_) => _load());
  }

  void _openReview(DemandeServiceModel demande) {
    final missionId = demande.missionId;
    if (missionId == null) return;
    final providerName =
        '${demande.prestatairePrenom ?? ''} ${demande.prestataireNom ?? ''}'
            .trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LeaveReviewPage(
          missionId: missionId,
          demandeurId: demande.demandeurId,
          prestataireId: demande.prestataireId,
          providerName: providerName.isEmpty ? 'Prestataire' : providerName,
          serviceTitle: demande.serviceTitre ?? 'Service',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final authState = context.watch<AuthCubit>().state;
    final requestsState = context.watch<DemandesServiceCubit>().state;
    final userId = authState is Authenticated ? authState.user.id : null;
    final allRequests = requestsState is DemandesServiceLoaded
        ? requestsState.demandes
        : const <DemandeServiceModel>[];
    final isOffline =
        requestsState is DemandesServiceLoaded && requestsState.isOffline;
    final isProviderTab = _topTab == 1;
    final filtered = allRequests.where((request) {
      final belongsToUser = isProviderTab
          ? request.prestataireId == userId
          : request.demandeurId == userId;
      return belongsToUser && _status(request) == _statusTab;
    }).toList();

    return Scaffold(
      backgroundColor: styling.cardSurface,
      appBar: const CustomAppBar(),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 32),
          children: [
            _buildTopTabs(t),
            const SizedBox(height: 12),
            if (isOffline) ...[
              Text(
                t.offlineRequestsSavedLocally,
                style: styling.caption_small.copyWith(
                  color: styling.text_secondary,
                ),
              ),
              const SizedBox(height: 12),
            ],
            _buildStatusTabs(t, allRequests, userId),
            const SizedBox(height: 16),
            if (requestsState is DemandesServiceLoading ||
                requestsState is DemandesServiceInitial)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 60),
                child: Center(
                  child: CircularProgressIndicator(color: styling.orange),
                ),
              )
            else if (requestsState is DemandesServiceError)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  requestsState.message,
                  textAlign: TextAlign.center,
                  style: styling.body_medium,
                ),
              )
            else if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  t.noRequestsHereYet,
                  textAlign: TextAlign.center,
                  style: styling.body_medium,
                ),
              )
            else
              for (final request in filtered) ...[
                _requestCard(t, request, isProviderTab, isOffline),
                const SizedBox(height: 14),
              ],
          ],
        ),
      ),
    );
  }

  Widget _buildTopTabs(AppLocalizations t) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: styling.border),
      ),
      child: Row(
        children: [
          _tabButton(t.demandTab, 0),
          _tabButton(t.serviceTab, 1),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _topTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _topTab = index;
          _statusTab = 0;
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: selected ? styling.orange : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: styling.button_text.copyWith(
              color: selected ? Colors.white : styling.text_primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusTabs(
    AppLocalizations t,
    List<DemandeServiceModel> requests,
    String? userId,
  ) {
    final labels = [
      t.statusInProgress,
      t.statusPending,
      t.statusArchived,
    ];
    return Row(
      children: List.generate(labels.length, (index) {
        final count = requests.where((request) {
          final isMine = _topTab == 1
              ? request.prestataireId == userId
              : request.demandeurId == userId;
          return isMine && _status(request) == index;
        }).length;
        final selected = _statusTab == index;
        return Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: TextButton(
              onPressed: () => setState(() => _statusTab = index),
              style: TextButton.styleFrom(
                backgroundColor:
                    selected ? styling.green : styling.background_white,
                foregroundColor:
                    selected ? Colors.white : styling.text_secondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: styling.border),
                ),
              ),
              child: FittedBox(
                child: Text('${labels[index]} ($count)'),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _requestCard(
    AppLocalizations t,
    DemandeServiceModel request,
    bool isProvider,
    bool isOffline,
  ) {
    final status = _status(request);
    final otherName = isProvider
        ? '${request.demandeurPrenom ?? ''} ${request.demandeurNom ?? ''}'.trim()
        : '${request.prestatairePrenom ?? ''} ${request.prestataireNom ?? ''}'.trim();
    final created = request.dateSouhaitee ?? request.creeLe;
    final canConfirm = !isProvider &&
        request.missionId != null &&
        request.missionStatut == 'en_attente_de_confirmation';
    final canReview = !isProvider && request.missionStatut == 'confirmee';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: styling.background_white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: styling.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: styling.green_background,
                child: Icon(Icons.work_outline, color: styling.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.serviceTitre ?? 'Service',
                      style: styling.title_medium,
                    ),
                    Text(
                      otherName.isEmpty ? request.message : otherName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: styling.caption_small,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _statusChip(t, status),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 15, color: styling.text_secondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${created.day.toString().padLeft(2, '0')}/'
                  '${created.month.toString().padLeft(2, '0')}/${created.year}',
                  style: styling.caption_small,
                ),
              ),
              Text(
                _formatPrice(request.servicePrixMin, t.currencyDa),
                style: styling.orange_text,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isProvider && status == 1)
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _updateStatus(
                      request,
                      'acceptee',
                      t.requestAcceptedSnack,
                    ),
                    icon: const Icon(Icons.check),
                    label: Text(t.acceptButton),
                    style: FilledButton.styleFrom(
                      backgroundColor: styling.green,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _updateStatus(
                      request,
                      'refusee',
                      t.requestDeclinedSnack,
                    ),
                    child: Text(t.declineButton),
                  ),
                ),
              ],
            )
          else if (canConfirm)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isOffline ? null : () => _openClosure(request),
                icon: const Icon(Icons.check_circle_outline),
                label: Text(t.seeDetailsButton),
                style: FilledButton.styleFrom(
                  backgroundColor: styling.orange,
                ),
              ),
            )
          else if (canReview)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isOffline ? null : () => _openReview(request),
                icon: const Icon(Icons.star_outline_rounded),
                label: Text(t.leaveReviewTitle),
              ),
            )
          else if (status == 0 && isProvider)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ChatsScreen()),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: Text(t.chatWithClientButton),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () =>
                        _updateStatus(request, 'terminee', t.missionCompleted),
                    style: FilledButton.styleFrom(
                      backgroundColor: styling.green,
                    ),
                    child: Text(t.missionCompleted),
                  ),
                ),
                IconButton(
                  tooltip: t.declineButton,
                  onPressed: () =>
                      _updateStatus(request, 'refusee', t.requestDeclinedSnack),
                  icon: const Icon(Icons.close, color: Colors.red),
                ),
              ],
            )
          else if (status == 0)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatsScreen()),
                ),
                icon: const Icon(Icons.chat_bubble_outline),
                label: Text(
                  isProvider
                      ? t.chatWithClientButton
                      : t.chatWithProviderButton,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statusChip(AppLocalizations t, int status) {
    final color = switch (status) {
      0 => styling.green,
      1 => styling.star_gold,
      _ => styling.text_secondary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _statusLabel(t, status),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
