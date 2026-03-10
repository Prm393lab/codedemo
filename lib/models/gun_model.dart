import 'package:json_annotation/json_annotation.dart';

// Cần thiết cho code generation
part 'gun_model.g.dart';

/// Model dữ liệu súng với JSON serialization
@JsonSerializable()
class Gun {
  final String id;
  final String name;

  /// Loại súng (Assault Rifle, Sniper, Pistol, ...)
  final String type;

  final String caliber;
  final String imageUrl;
  final String description;

  const Gun({
    required this.id,
    required this.name,
    required this.type,
    required this.caliber,
    required this.imageUrl,
    required this.description,
  });

  factory Gun.fromJson(Map<String, dynamic> json) => _$GunFromJson(json);

  Map<String, dynamic> toJson() => _$GunToJson(this);

  @override
  String toString() {
    return 'Gun(id: $id, name: $name, type: $type, caliber: $caliber)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Gun &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          type == other.type &&
          caliber == other.caliber &&
          imageUrl == other.imageUrl &&
          description == other.description;

  @override
  int get hashCode => Object.hash(id, name, type, caliber, imageUrl, description);
}