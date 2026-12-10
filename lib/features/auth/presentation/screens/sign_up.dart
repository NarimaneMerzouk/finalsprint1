import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/location_cubit.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/auth/presentation/screens/login.dart';
import 'package:mool_e_task/features/home/presentation/screens/accueil.dart';
import 'package:mool_e_task/features/auth/presentation/screens/sharedPreference.dart';
import 'package:mool_e_task/l10n/app_localizations.dart';
import 'package:mool_e_task/main.dart';

//whe the y=user enter the app o=fior the first name and create an account
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  int? _selectedWilayaId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LocationCubit>().loadWilayas();
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final wilayaId = _selectedWilayaId;
    if (wilayaId == null) return;
    setState(() => _loading = true);

    final nameParts = _name.text.trim().split(RegExp(r'\s+'));
    await context.read<AuthCubit>().register(
      prenom: nameParts.first,
      nom: nameParts.skip(1).join(' '),
      courriel: _email.text.trim(),
      password: _password.text,
      numeroTelephone: _phone.text.trim(),
      wilayaId: wilayaId,
    );
    if (!mounted) return;
    final state = context.read<AuthCubit>().state;
    if (state is Authenticated) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const accueil(showSearchAndFilters: false),
        ),
        (_) => false,
      );
    } else if (state is AuthError) {
      showError(context, state.message);
    }
    if (mounted) setState(() => _loading = false);
  }

  Widget _buildWilayaSelector(LocationState state, AppLocalizations t) {
    if (state is LocationLoaded && state.wilayas.isNotEmpty) {
      final selectedWilayaId =
          state.wilayas.any((wilaya) => wilaya.id == _selectedWilayaId)
          ? _selectedWilayaId
          : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.wilayaLabel,
            style: styling.title_medium.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: selectedWilayaId,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: styling.background_white,
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: styling.green,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: styling.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: styling.orange),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.red.shade400),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.red.shade400),
              ),
            ),
            items: state.wilayas
                .map(
                  (wilaya) => DropdownMenuItem<int>(
                    value: wilaya.id,
                    child: Text(
                      '${wilaya.code.toString().padLeft(2, '0')} - ${wilaya.nomFr}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: _loading
                ? null
                : (value) => setState(() => _selectedWilayaId = value),
            validator: (value) => value == null ? t.requiredField : null,
          ),
        ],
      );
    }

    if (state is LocationError ||
        (state is LocationLoaded && state.wilayas.isEmpty)) {
      final message = state is LocationError
          ? state.message
          : t.wilayasUnavailable;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.wilayaLabel,
            style: styling.title_medium.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(message, style: styling.body_medium),
          TextButton.icon(
            onPressed: _loading
                ? null
                : () => context.read<LocationCubit>().loadWilayas(),
            icon: const Icon(Icons.refresh),
            label: Text(t.retryButton),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.wilayaLabel, style: styling.title_medium.copyWith(fontSize: 14)),
        const SizedBox(height: 8),
        InputDecorator(
          decoration: InputDecoration(
            filled: true,
            fillColor: styling.background_white,
            prefixIcon: const Icon(
              Icons.location_on_outlined,
              color: styling.green,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: styling.border),
            ),
          ),
          child: const Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final locationState = context.watch<LocationCubit>().state;
    final canSubmit =
        locationState is LocationLoaded && locationState.wilayas.isNotEmpty;

    return AuthScaffold(
      showBack: Navigator.of(context).canPop(),
      title: t.signUpTitle,
      subtitle: t.signUpSubtitle,
      children: [
        // Language switch
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: () => setLanguage('fr'),
              child: const Text('Français'),
            ),
            TextButton(
              onPressed: () => setLanguage('ar'),
              child: const Text('العربية'),
            ),
          ],
        ),
        Form(
          key: _formKey,
          child: Column(
            children: [
              AuthTextField(
                label: t.fullNameLabel,
                hint: t.fullNameHint,
                icon: Icons.person_outline,
                controller: _name,
                validator: (v) {
                  final parts = v?.trim().split(RegExp(r'\s+')) ?? [];
                  return parts.length < 2 ? t.nameRequired : null;
                },
              ),
              const SizedBox(height: 18),
              AuthTextField(
                label: t.emailLabel,
                hint: t.emailHint,
                icon: Icons.mail_outline,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 18),
              AuthTextField(
                label: 'Téléphone',
                hint: '+213 ...',
                icon: Icons.phone_outlined,
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Veuillez saisir votre numéro de téléphone'
                    : null,
              ),
              const SizedBox(height: 18),
              _buildWilayaSelector(locationState, t),
              const SizedBox(height: 18),
              AuthTextField(
                label: t.passwordLabel,
                hint: '••••••••',
                icon: Icons.lock_outline,
                controller: _password,
                isPassword: true,
                validator: Validators.password,
              ),
              const SizedBox(height: 18),
              AuthTextField(
                label: t.confirmPasswordLabel,
                hint: '••••••••',
                icon: Icons.lock_outline,
                controller: _confirm,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (v) =>
                    v != _password.text ? t.passwordsMismatch : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        AuthButton(
          label: t.createAccount,
          loading: _loading,
          onPressed: canSubmit ? _submit : null,
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            t.termsNotice,
            textAlign: TextAlign.center,
            style: styling.caption_small.copyWith(fontSize: 11),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: TextButton(
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              }
            },
            child: Text(
              t.alreadyHaveAccount,
              style: styling.orange_text.copyWith(fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}
