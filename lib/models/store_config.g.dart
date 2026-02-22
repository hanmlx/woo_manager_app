// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'store_config.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StoreConfigAdapter extends TypeAdapter<StoreConfig> {
  @override
  final int typeId = 5;

  @override
  StoreConfig read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StoreConfig(
      id: fields[0] as String,
      name: fields[1] as String,
      url: fields[2] as String,
      consumerKey: fields[3] as String,
      consumerSecret: fields[4] as String,
      createdAt: fields[5] as DateTime?,
      lastUsed: fields[6] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, StoreConfig obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.url)
      ..writeByte(3)
      ..write(obj.consumerKey)
      ..writeByte(4)
      ..write(obj.consumerSecret)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.lastUsed);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StoreConfigAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
