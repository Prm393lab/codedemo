// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gun_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Gun _$GunFromJson(Map<String, dynamic> json) => Gun(
  id: json['id'] as String,
  name: json['name'] as String,
  type: json['type'] as String,
  caliber: json['caliber'] as String,
  imageUrl: json['imageUrl'] as String,
  description: json['description'] as String,
);

Map<String, dynamic> _$GunToJson(Gun instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'type': instance.type,
  'caliber': instance.caliber,
  'imageUrl': instance.imageUrl,
  'description': instance.description,
};
