import 'generation_types.dart';

abstract interface class PhotoRepository {
  Future<SelectedPhoto?> choosePhoto();
}
