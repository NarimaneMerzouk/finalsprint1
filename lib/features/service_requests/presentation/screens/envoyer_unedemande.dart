import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/demandes_service_cubit.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/core/widgets/appbar.dart';
import 'package:mool_e_task/core/widgets/bottomBar.dart';
import 'package:mool_e_task/features/service_requests/presentation/screens/Mesdemandes.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';

class EnvoyerDemandeScreen extends StatefulWidget {
  final String serviceId;
  final String providerId;
  final String providerName;
  final String serviceTitle;
  final double price;

  const EnvoyerDemandeScreen({
    super.key,
    required this.serviceId,
    required this.providerId,
    required this.providerName,
    required this.serviceTitle,
    required this.price,
  });

  @override
  State<EnvoyerDemandeScreen> createState() => _EnvoyerDemandeScreenState();
}

class _EnvoyerDemandeScreenState extends State<EnvoyerDemandeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();
  DateTime? _wantedDate;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _wantedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date != null && mounted) setState(() => _wantedDate = date);
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final authState = context.read<AuthCubit>().state;
    if (authState is! Authenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connectez-vous pour envoyer une demande.')),
      );
      return;
    }

    setState(() => _sending = true);
    final created = await context.read<DemandesServiceCubit>().sendDemande(
          serviceId: widget.serviceId,
          demandeurId: authState.user.id,
          prestataireId: widget.providerId,
          message: _message.text.trim(),
          dateSouhaitee: _wantedDate,
        );
    if (!mounted) return;
    if (!created) {
      final state = context.read<DemandesServiceCubit>().state;
      final message = state is DemandesServiceError
          ? state.message
          : 'La demande n’a pas pu être envoyée.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade600,
        ),
      );
      setState(() => _sending = false);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Votre demande a été envoyée.')),
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MesDemandesScreen()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: styling.cardSurface,
      appBar: const CustomAppBar(),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: -1),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Demander un devis',
              style: styling.title_large.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: styling.background_white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.serviceTitle, style: styling.title_medium),
                  const SizedBox(height: 6),
                  Text(widget.providerName, style: styling.caption_small),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.price.toStringAsFixed(0)} ${t.currencyDa}',
                    style: styling.orange_text,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _message,
              minLines: 4,
              maxLines: 6,
              maxLength: 2000,
              decoration: InputDecoration(
                labelText: 'Décrivez votre besoin',
                hintText: 'Précisez les détails utiles au prestataire.',
                filled: true,
                fillColor: styling.background_white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
              validator: (value) => value == null || value.trim().length < 5
                  ? t.requiredField
                  : null,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text(
                _wantedDate == null
                    ? t.datePlaceholder
                    : '${_wantedDate!.day.toString().padLeft(2, '0')}/'
                        '${_wantedDate!.month.toString().padLeft(2, '0')}/'
                        '${_wantedDate!.year}',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: _sending ? null : _send,
                style: FilledButton.styleFrom(
                  backgroundColor: styling.orange,
                ),
                child: _sending
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Envoyer la demande'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
