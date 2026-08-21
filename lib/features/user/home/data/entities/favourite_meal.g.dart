// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favourite_meal.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FavouriteMealAdapter extends TypeAdapter<FavouriteMeal> {
  @override
  final int typeId = 1;

  @override
  FavouriteMeal read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavouriteMeal(
      id: fields[0] as String,
      name: fields[1] as String,
      restaurantName: fields[2] as String,
      imageUrl: fields[3] as String?,
      price: fields[4] as double,
      originalPrice: fields[5] as double,
      rating: fields[6] as double,
    );
  }

  @override
  void write(BinaryWriter writer, FavouriteMeal obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.restaurantName)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.price)
      ..writeByte(5)
      ..write(obj.originalPrice)
      ..writeByte(6)
      ..write(obj.rating);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavouriteMealAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
