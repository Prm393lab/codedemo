import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/gun_model.dart';
import '../utils/constants.dart';
import '../utils/exceptions.dart';
import 'gun_repository.dart';

/// Triển khai cụ thể của GunRepository
class GunRepositoryImpl implements GunRepository {
  final http.Client _httpClient;

  /// Constructor với dependency injection
  GunRepositoryImpl({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  @override
  Future<List<Gun>> getAllGuns() async {
    try {
      final uri = Uri.parse(ApiConstants.gunsUrl);
      print('Gửi HTTP request tới: ${uri.toString()}');

      final response = await _httpClient
          .get(uri)
          .timeout(ApiConstants.requestTimeout);

      print('Status code: ${response.statusCode}');

      if (response.statusCode == 200) {
        print('Nhận response thành công, độ dài: ${response.body.length} ký tự');

        final List<dynamic> jsonData = jsonDecode(response.body);
        print('Đã parse ${jsonData.length} items từ JSON');

        // Dùng mock data vì không có real gun API
        return _convertMockDataToGuns(jsonData);

      } else if (response.statusCode >= 400 && response.statusCode < 500) {
        // Lỗi 4xx client
        print('Lỗi client: ${response.statusCode}');
        throw ClientException(
          'Client error occurred',
          response.statusCode,
          response.body,
        );
      } else if (response.statusCode >= 500) {
        // Lỗi 5xx server
        print('Lỗi server: ${response.statusCode}');
        throw ServerException(
          'Server error occurred',
          response.statusCode,
          response.body,
        );
      } else {
        print('Status code không xác định: ${response.statusCode}');
        throw UnknownException(
          'Unexpected status code: ${response.statusCode}',
          response.body,
        );
      }
    } on SocketException catch (e) {
      print('Lỗi mạng: ${e.message}');
      throw const NetworkException(
        'Không có kết nối internet',
        'Vui lòng kiểm tra kết nối mạng và thử lại',
      );
    } on TimeoutException catch (e) {
      print('Timeout: ${e.message}');
      throw const NetworkException(
        'Kết nối bị timeout',
        'Server không phản hồi trong thời gian quy định',
      );
    } on FormatException catch (e) {
      print('Lỗi parse JSON: ${e.message}');
      throw ParseException(
        'Lỗi xử lý dữ liệu từ server',
        e.toString(),
      );
    } on HttpException catch (e) {
      print('Lỗi HTTP: ${e.message}');
      throw NetworkException(
        'Lỗi HTTP protocol',
        e.message,
      );
    } catch (e) {
      print('Lỗi không xác định: $e');
      throw UnknownException(
        'Đã xảy ra lỗi không xác định',
        e.toString(),
      );
    }
  }

  @override
  Future<Gun?> getGunById(String id) async {
    try {
      final uri = Uri.parse('${ApiConstants.gunsUrl}/$id');
      print('Tải gun theo ID: $id');

      final response = await _httpClient
          .get(uri)
          .timeout(ApiConstants.connectTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = jsonDecode(response.body);
        return _convertSingleMockToGun(jsonData, id);
      } else if (response.statusCode == 404) {
        print('Không tìm thấy gun với ID: $id');
        return null;
      } else {
        throw ExceptionFactory.fromStatusCode(
          response.statusCode,
          'Failed to fetch gun with ID: $id',
        );
      }
    } catch (e) {
      if (e is AppException) {
        rethrow;
      }
      throw ExceptionFactory.fromError(e);
    }
  }

  @override
  Future<List<Gun>> refreshGuns() async {
    print('Đang làm mới dữ liệu guns...');
    await Future.delayed(const Duration(milliseconds: 500));
    return getAllGuns();
  }

  /// Chuyển đổi mock data thành danh sách Gun
  List<Gun> _convertMockDataToGuns(List<dynamic> mockData) {
    final List<Gun> guns = [];

    for (int i = 0; i < MockDataConstants.mockGuns.length && i < 5; i++) {
      try {
        final gunData = MockDataConstants.mockGuns[i];
        final gun = Gun.fromJson(gunData);
        guns.add(gun);
        print('Đã chuyển đổi: ${gun.name}');
      } catch (e) {
        print('Lỗi khi chuyển đổi dữ liệu gun: $e');
      }
    }

    return guns;
  }

  /// Chuyển đổi một bản ghi mock thành Gun
  Gun? _convertSingleMockToGun(Map<String, dynamic> mockData, String id) {
    try {
      final gunData = MockDataConstants.mockGuns
          .firstWhere((gun) => gun['id'] == id, orElse: () => <String, dynamic>{});

      if (gunData.isNotEmpty) {
        return Gun.fromJson(gunData);
      }
      return null;
    } catch (e) {
      throw ParseException('Lỗi khi chuyển đổi dữ liệu gun', e.toString());
    }
  }

  /// Giải phóng tài nguyên
  void dispose() {
    _httpClient.close();
  }
}