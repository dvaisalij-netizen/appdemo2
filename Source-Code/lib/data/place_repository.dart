import '../models/place.dart';

abstract class PlaceRepository {
  Future<List<SafePlace>> getAllPlaces();
  Future<int> insertPlace(SafePlace place);
  Future<void> updatePlace(SafePlace place);
  Future<void> deletePlace(int id);
  Future<void> setSaved(int id, bool isSaved);
  Future<void> updateNotes(int id, String notes);
  Future<bool> getOnboardingDone();
  Future<void> setOnboardingDone(bool done);
  Future<String?> getSetting(String key);
  Future<void> setSetting(String key, String value);
  Future<void> close();
}
