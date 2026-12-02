import 'model_routing_preferences.dart';

abstract interface class ModelRoutingRepository {
  Future<ModelRoutingPreferences> load();
  Future<void> save(ModelRoutingPreferences preferences);
}
