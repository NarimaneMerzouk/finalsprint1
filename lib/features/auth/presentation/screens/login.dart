import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/home/presentation/screens/accueil.dart';
import 'package:mool_e_task/features/auth/presentation/screens/sharedPreference.dart';
import 'package:mool_e_task/features/auth/presentation/screens/sign_up.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await context.read<AuthCubit>().login(_email.text.trim(), _password.text);
    if (!mounted) return;
    final state = context.read<AuthCubit>().state;
    if (state is Authenticated) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const accueil(showSearchAndFilters: false),
        ), //dhoha page
        (_) => false,
      );
    } else if (state is AuthError) {
      showError(context, state.message);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Bon retour !',
      subtitle: 'Connectez-vous pour retrouver les artisans près de chez vous.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              AuthTextField(
                label: 'Votre adresse e-mail',
                hint: 'vous@exemple.com',
                icon: Icons.mail_outline,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.email,
              ),
              const SizedBox(height: 18),
              AuthTextField(
                label: 'Mot de passe',
                hint: '••••••••',
                icon: Icons.lock_outline,
                controller: _password,
                isPassword: true,
                validator: Validators.password,
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        AuthButton(
          label: 'Se connecter',
          loading: _loading,
          onPressed: _submit,
        ),
        const SizedBox(height: 24),
        const Divider(color: styling.border),
        const SizedBox(height: 16),
        Center(
          child: Column(
            children: [
              Text('Nouveau sur MoulèTask ?', style: styling.body_medium),
              TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const SignUpPage())),
                child: Text(
                  'Créer un compte',
                  style: styling.orange_text.copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
