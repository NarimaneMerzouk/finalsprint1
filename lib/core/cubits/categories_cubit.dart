import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mool_e_task/core/database/app_repositories.dart';

abstract class CategoriesState {
  const CategoriesState();
}

class CategoriesInitial extends CategoriesState {
  const CategoriesInitial();
}

class CategoriesLoading extends CategoriesState {
  const CategoriesLoading();
}

class CategoriesLoaded extends CategoriesState {
  final List<CategorieModel> categories;
  const CategoriesLoaded(this.categories);
}

class CategoriesError extends CategoriesState {
  final String message;
  const CategoriesError(this.message);
}

class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepository _repository;

  CategoriesCubit({CategoriesRepository? repository})
      : _repository = repository ?? CategoriesRepository(),
        super(const CategoriesInitial());

  Future<void> loadCategories() async {
    emit(const CategoriesLoading());
    try {
      final categories = await _repository.getActiveCategories();
      emit(CategoriesLoaded(categories));
    } catch (e) {
      emit(CategoriesError('Erreur de chargement des catégories: $e'));
    }
  }
}
