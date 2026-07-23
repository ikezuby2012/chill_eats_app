import 'package:hive/hive.dart';

part 'address_search_result.g.dart';

@HiveType(typeId: 0)
class AddressSearchResult extends HiveObject {
  @HiveField(0)
  final String placeId;
  @HiveField(1)
  final String streetAddress;
  @HiveField(2)
  final String cityStateZip;

  AddressSearchResult({
    required this.placeId,
    required this.streetAddress,
    required this.cityStateZip,
  });
}