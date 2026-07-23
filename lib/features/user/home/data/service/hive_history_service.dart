import 'package:hive/hive.dart';
import 'package:uber_eats/features/user/home/data/entities/address_search_result.dart';

class HiveHistoryService {
  static const String _boxName = 'search_history';

  static Future<void> saveRecentSearch(AddressSearchResult result) async {
    final box = Hive.box<AddressSearchResult>(_boxName);

    final currentHistory = box.values.toList();

    final duplicateIndex = currentHistory.indexWhere((item) => item.placeId == result.placeId);
    if (duplicateIndex != -1) {
      await box.deleteAt(duplicateIndex);
    }

    await box.add(result);

    if (box.length > 5) {
      final excessCount = box.length - 5;
      for (int i = 0; i < excessCount; i++) {
        await box.deleteAt(0); // Hive appends to the end, so index 0 is oldest
      }
    }
  }

  static List<AddressSearchResult> getRecentSearches() {
    final box = Hive.box<AddressSearchResult>(_boxName);

    return box.values.toList().reversed.toList();
  }

  static Future<void> clearAll() async {
    final box = Hive.box<AddressSearchResult>(_boxName);
    await box.clear();
  }
}