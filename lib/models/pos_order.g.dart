// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pos_order.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PosOrderAdapter extends TypeAdapter<PosOrder> {
  @override
  final int typeId = 6;

  @override
  PosOrder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PosOrder(
      id: fields[0] as String,
      createdAt: fields[1] as DateTime,
      total: fields[2] as String,
      subtotal: fields[3] as String,
      tax: fields[4] as String,
      items: (fields[5] as List).cast<PosOrderItem>(),
      paymentMethod: fields[6] as String,
      synced: fields[7] as bool,
      storeId: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PosOrder obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.createdAt)
      ..writeByte(2)
      ..write(obj.total)
      ..writeByte(3)
      ..write(obj.subtotal)
      ..writeByte(4)
      ..write(obj.tax)
      ..writeByte(5)
      ..write(obj.items)
      ..writeByte(6)
      ..write(obj.paymentMethod)
      ..writeByte(7)
      ..write(obj.synced)
      ..writeByte(8)
      ..write(obj.storeId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PosOrderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PosOrderItemAdapter extends TypeAdapter<PosOrderItem> {
  @override
  final int typeId = 7;

  @override
  PosOrderItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PosOrderItem(
      name: fields[0] as String,
      sku: fields[1] as String,
      quantity: fields[2] as int,
      price: fields[3] as String,
      total: fields[4] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PosOrderItem obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.sku)
      ..writeByte(2)
      ..write(obj.quantity)
      ..writeByte(3)
      ..write(obj.price)
      ..writeByte(4)
      ..write(obj.total);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PosOrderItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
