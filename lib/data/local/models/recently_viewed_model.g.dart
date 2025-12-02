// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recently_viewed_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecentlyViewedModelAdapter extends TypeAdapter<RecentlyViewedModel> {
  @override
  final int typeId = 1;

  @override
  RecentlyViewedModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecentlyViewedModel(
      placeId: fields[0] as String,
      placeName: fields[1] as String,
      placeImage: fields[2] as String?,
      placeAddress: fields[3] as String?,
      avgRating: fields[4] as double,
      viewedAt: fields[5] as DateTime,
      category: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, RecentlyViewedModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.placeId)
      ..writeByte(1)
      ..write(obj.placeName)
      ..writeByte(2)
      ..write(obj.placeImage)
      ..writeByte(3)
      ..write(obj.placeAddress)
      ..writeByte(4)
      ..write(obj.avgRating)
      ..writeByte(5)
      ..write(obj.viewedAt)
      ..writeByte(6)
      ..write(obj.category);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecentlyViewedModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
