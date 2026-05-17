// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'education_article.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EducationArticleAdapter extends TypeAdapter<EducationArticle> {
  @override
  final int typeId = 2;

  @override
  EducationArticle read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EducationArticle(
      title: fields[0] as String,
      content: fields[1] as String,
      dpCost: fields[2] as int,
      isUnlocked: fields[3] as bool,
      order: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, EducationArticle obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.dpCost)
      ..writeByte(3)
      ..write(obj.isUnlocked)
      ..writeByte(4)
      ..write(obj.order);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EducationArticleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
