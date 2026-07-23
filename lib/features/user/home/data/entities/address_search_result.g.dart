// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_search_result.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AddressSearchResultAdapter extends TypeAdapter<AddressSearchResult> {
  @override
  final int typeId = 0;

  @override
  AddressSearchResult read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AddressSearchResult(
      placeId: fields[0] as String,
      streetAddress: fields[1] as String,
      cityStateZip: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AddressSearchResult obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.placeId)
      ..writeByte(1)
      ..write(obj.streetAddress)
      ..writeByte(2)
      ..write(obj.cityStateZip);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AddressSearchResultAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
