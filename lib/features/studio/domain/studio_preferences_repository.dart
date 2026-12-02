import '../../settings/domain/model_selection.dart';

abstract interface class StudioPreferencesRepository {
  Future<ModelSelection?> readLastSelectedModel();

  Future<void> saveLastSelectedModel(ModelSelection selection);
}
