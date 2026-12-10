import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';
import 'package:mool_e_task/core/services/fcm_service.dart';

abstract class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class Authenticated extends AuthState {
  final UtilisateurModel user;
  const Authenticated(this.user);
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

class AuthCubit extends Cubit<AuthState> {
  final UserRepository _repository;

  AuthCubit({UserRepository? repository})
    : _repository = repository ?? UserRepository(),
      super(const AuthInitial());

  Future<void> restoreSession() async {
    emit(const AuthLoading());
    try {
      final user = await _repository.restoreSession();
      emit(user == null ? const Unauthenticated() : Authenticated(user));
      if (user != null) {
        await FcmService.instance.saveTokenForCurrentUser();
      }
    } catch (e) {
      emit(AuthError('Erreur de restauration de session : $e'));
    }
  }

  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.login(email, password);
      if (user != null) {
        emit(Authenticated(user));
        await FcmService.instance.saveTokenForCurrentUser();
      } else {
        emit(const AuthError('Identifiants incorrects ou compte inexistant.'));
      }
    } catch (e) {
      emit(AuthError('Erreur de connexion : $e'));
    }
  }

  Future<void> register({
    required String nom,
    required String prenom,
    required String courriel,
    required String password,
    required String numeroTelephone,
    required int wilayaId,
    int? communeId,
    String? biographie,
    bool estPrestataire = false,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.register(
        nom: nom,
        prenom: prenom,
        courriel: courriel,
        password: password,
        numeroTelephone: numeroTelephone,
        wilayaId: wilayaId,
        communeId: communeId,
        biographie: biographie,
        estPrestataire: estPrestataire,
      );
      emit(Authenticated(user));
      await FcmService.instance.saveTokenForCurrentUser();
    } catch (e) {
      emit(AuthError('Erreur d\'inscription : $e'));
    }
  }

  Future<String?> updateProfile({
    required String prenom,
    required String nom,
    required String numeroTelephone,
    required int wilayaId,
    int? communeId,
  }) async {
    try {
      final user = await _repository.updateProfile(
        prenom: prenom,
        nom: nom,
        numeroTelephone: numeroTelephone,
        wilayaId: wilayaId,
        communeId: communeId,
      );
      emit(Authenticated(user));
      return null;
    } catch (e) {
      return 'Erreur de mise à jour du profil : $e';
    }
  }

  Future<void> logout() async {
    // Avant la déconnexion : cet appareil ne doit plus recevoir les
    // notifications de cet utilisateur.
    await FcmService.instance.removeTokenForCurrentUser();
    await _repository.logout();
    emit(const Unauthenticated());
  }
}
