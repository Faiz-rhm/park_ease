// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ticket.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TicketAdapter extends TypeAdapter<Ticket> {
  @override
  final int typeId = 0;

  @override
  Ticket read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Ticket(
      bookingId: fields[0] as String,
      visitorName: fields[1] as String,
      visitorEmail: fields[2] as String,
      visitDate: fields[3] as DateTime,
      timeSlot: fields[4] as String,
      numberOfTickets: fields[5] as int,
      totalPrice: fields[6] as double,
      qrCodeData: fields[7] as String,
      createdAt: fields[8] as DateTime,
      isUsed: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Ticket obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.bookingId)
      ..writeByte(1)
      ..write(obj.visitorName)
      ..writeByte(2)
      ..write(obj.visitorEmail)
      ..writeByte(3)
      ..write(obj.visitDate)
      ..writeByte(4)
      ..write(obj.timeSlot)
      ..writeByte(5)
      ..write(obj.numberOfTickets)
      ..writeByte(6)
      ..write(obj.totalPrice)
      ..writeByte(7)
      ..write(obj.qrCodeData)
      ..writeByte(8)
      ..write(obj.createdAt)
      ..writeByte(9)
      ..write(obj.isUsed);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TicketAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
