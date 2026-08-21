// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favourite_restaurant.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FavouriteRestaurantAdapter extends TypeAdapter<FavouriteRestaurant> {
  @override
  final int typeId = 2;

  @override
  FavouriteRestaurant read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavouriteRestaurant(
      id: fields[0] as String,
      name: fields[1] as String,
      cuisine: fields[2] as String,
      imageUrl: fields[3] as String?,
      logoUrl: fields[4] as String?,
      rating: fields[5] as double,
      deliveryTime: fields[6] as String,
      deliveryFee: fields[7] as String,
      distance: fields[8] as String,
      isOpen: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, FavouriteRestaurant obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.cuisine)
      ..writeByte(3)
      ..write(obj.imageUrl)
      ..writeByte(4)
      ..write(obj.logoUrl)
      ..writeByte(5)
      ..write(obj.rating)
      ..writeByte(6)
      ..write(obj.deliveryTime)
      ..writeByte(7)
      ..write(obj.deliveryFee)
      ..writeByte(8)
      ..write(obj.distance)
      ..writeByte(9)
      ..write(obj.isOpen);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavouriteRestaurantAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
