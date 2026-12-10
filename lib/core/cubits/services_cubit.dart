import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';

abstract class ServicesState {
  const ServicesState();
}

class ServicesInitial extends ServicesState {
  const ServicesInitial();
}

class ServicesLoading extends ServicesState {
  const ServicesLoading();
}

class ServicesLoaded extends ServicesState {
  final List<ServiceModel> services;
  final String? typeFilter;
  final int? categoryFilter;
  final int? wilayaFilter;
  final String? searchFilter;

  const ServicesLoaded({
    required this.services,
    this.typeFilter,
    this.categoryFilter,
    this.wilayaFilter,
    this.searchFilter,
  });
}

class ServicePublishing extends ServicesState {
  const ServicePublishing();
}

class ServicePublishedSuccess extends ServicesState {
  final ServiceModel service;
  const ServicePublishedSuccess(this.service);
}

class ServicesError extends ServicesState {
  final String message;
  const ServicesError(this.message);
}

class ServicesCubit extends Cubit<ServicesState> {
  final ServiceRepository _repository;

  ServicesCubit({ServiceRepository? repository})
    : _repository = repository ?? ServiceRepository(),
      super(const ServicesInitial());

  Future<void> loadServices({
    String? type,
    int? categorieId,
    int? wilayaId,
    String? search,
    int limit = 50,
    int offset = 0,
  }) async {
    emit(const ServicesLoading());
    try {
      final list = await _repository.getServices(
        type: type,
        categorieId: categorieId,
        wilayaId: wilayaId,
        search: search,
        limit: limit,
        offset: offset,
      );
      emit(
        ServicesLoaded(
          services: list,
          typeFilter: type,
          categoryFilter: categorieId,
          wilayaFilter: wilayaId,
          searchFilter: search,
        ),
      );
    } catch (e) {
      emit(ServicesError('Erreur de chargement des services: $e'));
    }
  }

  Future<ServiceModel?> publishService({
    required String utilisateurId,
    required int categorieId,
    required int wilayaId,
    int? communeId,
    required String titre,
    required String description,
    String type = 'service',
    required double prixMin,
    double? prixMax,
    List<String> photoPaths = const [],
  }) async {
    emit(const ServicePublishing());
    try {
      final service = await _repository.publishService(
        utilisateurId: utilisateurId,
        categorieId: categorieId,
        wilayaId: wilayaId,
        communeId: communeId,
        titre: titre,
        description: description,
        type: type,
        prixMin: prixMin,
        prixMax: prixMax,
        photoPaths: photoPaths,
      );
      emit(ServicePublishedSuccess(service));
      await loadServices(type: type);
      return service;
    } catch (e) {
      emit(ServicesError('Erreur de publication: $e'));
      return null;
    }
  }
}
