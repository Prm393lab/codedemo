import '../models/gun_model.dart';

/// Interface Repository cho dữ liệu súng
abstract class GunRepository {
  /// Lấy danh sách tất cả guns từ API
  Future<List<Gun>> getAllGuns();

  /// Lấy gun theo ID
  Future<Gun?> getGunById(String id);

  /// Làm mới cache và tải dữ liệu mới
  Future<List<Gun>> refreshGuns();
}