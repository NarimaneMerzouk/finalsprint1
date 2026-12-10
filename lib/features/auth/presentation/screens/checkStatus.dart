import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/cubits/auth_cubit.dart';
import 'package:mool_e_task/core/cubits/notifications_cubit.dart';
import 'package:mool_e_task/core/services/fcm_service.dart';
import 'package:mool_e_task/core/theme/styling.dart';
import 'package:mool_e_task/features/home/presentation/screens/accueil.dart';
import 'package:mool_e_task/features/auth/presentation/screens/login.dart';
import 'package:mool_e_task/features/auth/presentation/screens/sign_up.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Widget? _lastStableScreen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifications = context.read<NotificationsCubit>();
      unawaited(
        FcmService.instance.init(onMessage: notifications.onFcmMessage),
      );
      context.read<AuthCubit>().restoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          (current is Authenticated &&
              (previous is! Authenticated ||
                  previous.user.id != current.user.id)) ||
          (current is Unauthenticated && previous is Authenticated),
      listener: (context, state) {
        if (state is Authenticated) {
          unawaited(
            context.read<NotificationsCubit>().loadNotifications(state.user.id),
          );
        } else if (state is Unauthenticated) {
          context.read<NotificationsCubit>().reset();
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            _lastStableScreen = const accueil();
            return _lastStableScreen!;
          }
          if (state is Unauthenticated) {
            _lastStableScreen = const SignUpPage();
            return _lastStableScreen!;
          }
          if (state is AuthError) {
            _lastStableScreen ??= const LoginPage();
            return _lastStableScreen!;
          }
          if (_lastStableScreen != null) {
            return _lastStableScreen!;
          }
          if (state is AuthInitial || state is AuthLoading) {
            return const Scaffold(
              backgroundColor: styling.cardSurface,
              body: Center(
                child: CircularProgressIndicator(color: styling.orange),
              ),
            );
          }
          return const SignUpPage();
        },
      ),
    );
  }
}
