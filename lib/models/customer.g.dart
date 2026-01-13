// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CustomerAdapter extends TypeAdapter<Customer> {
  @override
  final int typeId = 6;

  @override
  Customer read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Customer(
      id: fields[0] as int,
      email: fields[1] as String,
      firstName: fields[2] as String,
      lastName: fields[3] as String,
      phone: fields[4] as String?,
      dateCreated: fields[5] as DateTime,
      dateModified: fields[6] as DateTime,
      role: fields[7] as String,
      totalOrders: fields[8] as int,
      totalSpent: fields[9] as String,
      billing: fields[10] as CustomerAddress,
      shipping: fields[11] as CustomerAddress,
    );
  }

  @override
  void write(BinaryWriter writer, Customer obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.email)
      ..writeByte(2)
      ..write(obj.firstName)
      ..writeByte(3)
      ..write(obj.lastName)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.dateCreated)
      ..writeByte(6)
      ..write(obj.dateModified)
      ..writeByte(7)
      ..write(obj.role)
      ..writeByte(8)
      ..write(obj.totalOrders)
      ..writeByte(9)
      ..write(obj.totalSpent)
      ..writeByte(10)
      ..write(obj.billing)
      ..writeByte(11)
      ..write(obj.shipping);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CustomerAddressAdapter extends TypeAdapter<CustomerAddress> {
  @override
  final int typeId = 9;

  @override
  CustomerAddress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CustomerAddress(
      firstName: fields[0] as String,
      lastName: fields[1] as String,
      email: fields[2] as String,
      phone: fields[3] as String,
      address1: fields[4] as String,
      city: fields[5] as String,
      postcode: fields[6] as String,
      country: fields[7] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CustomerAddress obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.firstName)
      ..writeByte(1)
      ..write(obj.lastName)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.phone)
      ..writeByte(4)
      ..write(obj.address1)
      ..writeByte(5)
      ..write(obj.city)
      ..writeByte(6)
      ..write(obj.postcode)
      ..writeByte(7)
      ..write(obj.country);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerAddressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
