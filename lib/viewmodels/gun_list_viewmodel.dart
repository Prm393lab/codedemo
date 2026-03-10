import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/gun_model.dart';
import '../repositories/gun_repository.dart';
import '../utils/exceptions.dart';

/// Các state class cho GunList

/// State base
sealed class GunListState {
  const GunListState();
}

/// Trạng thái đang tải
class GunListLoading extends GunListState {
  const GunListLoading();

  @override
  String toString() => 'GunListLoading()';
}

/// Trạng thái tải thành công
class GunListLoaded extends GunListState {
  final List<Gun> guns;
  final bool isRefreshing;

  const GunListLoaded(this.guns, {this.isRefreshing = false});

  GunListLoaded copyWith({
    List<Gun>? guns,
    bool? isRefreshing,
  }) {
    return GunListLoaded(
      guns ?? this.guns,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  String toString() => 'GunListLoaded(guns: ${guns.length}, refreshing: $isRefreshing)';
}

/// Trạng thái lỗi
class GunListError extends GunListState {
  final String message;
  final String? details;
  final AppException? exception;

  const GunListError(this.message, {this.details, this.exception});

  @override
  String toString() => 'GunListError(message: $message, details: $details)';
}

/// ViewModel cho màn hình danh sách guns
class GunListViewModel extends StateNotifier<GunListState> {
  final GunRepository _gunRepository;

  /// Tự động tải dữ liệu khi khởi tạo
  GunListViewModel(this._gunRepository) : super(const GunListLoading()) {
    loadGuns();
  }

  /// Tải danh sách guns từ repository
  Future<void> loadGuns() async {
    try {
      if (state is! GunListLoaded) {
        state = const GunListLoading();
      }

      print('ViewModel: Bắt đầu tải guns...');
      final List<Gun> guns = await _gunRepository.getAllGuns();
      print('ViewModel: Tải thành công ${guns.length} guns');

      state = GunListLoaded(guns);

    } on NetworkException catch (e) {
      print('ViewModel: Lỗi mạng: ${e.message}');
      state = GunListError(
        e.message,
        details: e.details,
        exception: e,
      );
    } on ServerException catch (e) {
      print('ViewModel: Lỗi server: ${e.message}');
      state = GunListError(
        'Server error: ${e.message}',
        details: 'Status code: ${e.statusCode}',
        exception: e,
      );
    } on ClientException catch (e) {
      print('ViewModel: Lỗi client: ${e.message}');
      state = GunListError(
        'Request error: ${e.message}',
        details: 'Status code: ${e.statusCode}',
        exception: e,
      );
    } on ParseException catch (e) {
      print('ViewModel: Lỗi parse: ${e.message}');
      state = GunListError(
        'Data processing error',
        details: e.details,
        exception: e,
      );
    } on AppException catch (e) {
      print('ViewModel: Lỗi app: ${e.message}');
      state = GunListError(
        e.message,
        details: e.details,
        exception: e,
      );
    } catch (e) {
      print('ViewModel: Lỗi không xác định: $e');
      state = const GunListError(
        'Đã xảy ra lỗi không xác định',
        details: 'Vui lòng thử lại sau',
      );
    }
  }

  /// Làm mới dữ liệu (pull-to-refresh)
  Future<void> refreshGuns() async {
    try {
      final currentState = state;

      if (currentState is GunListLoaded) {
        state = currentState.copyWith(isRefreshing: true);
      } else {
        state = const GunListLoading();
      }

      print('ViewModel: Đang refresh guns...');
      final List<Gun> guns = await _gunRepository.refreshGuns();
      print('ViewModel: Refresh xong, ${guns.length} guns');

      state = GunListLoaded(guns, isRefreshing: false);

    } catch (e) {
      print('ViewModel: Lỗi refresh: $e');

      final currentState = state;
      if (currentState is GunListLoaded) {
        // Giữ nguyên data cũ nếu refresh thất bại
        state = currentState.copyWith(isRefreshing: false);
      } else {
        state = GunListError(
          'Refresh failed',
          details: e.toString(),
        );
      }
    }
  }

  /// Tải gun theo ID
  Future<Gun?> loadGunById(String id) async {
    try {
      print('ViewModel: Tải gun theo ID: $id');
      final Gun? gun = await _gunRepository.getGunById(id);

      if (gun != null) {
        print('ViewModel: Tìm thấy gun: ${gun.name}');
      } else {
        print('ViewModel: Không tìm thấy gun với ID: $id');
      }

      return gun;
    } catch (e) {
      print('ViewModel: Lỗi khi tải gun theo ID: $e');
      return null;
    }
  }

  /// Thử lại sau khi có lỗi
  void retry() {
    print('ViewModel: Thử lại tải guns...');
    loadGuns();
  }

  bool get isLoading => state is GunListLoading;
  bool get isLoaded => state is GunListLoaded;
  bool get hasError => state is GunListError;

  /// Danh sách guns hiện tại (rỗng nếu chưa tải)
  List<Gun> get guns {
    final currentState = state;
    return currentState is GunListLoaded ? currentState.guns : [];
  }

  /// Thông báo lỗi hiện tại
  String? get errorMessage {
    final currentState = state;
    return currentState is GunListError ? currentState.message : null;
  }
}
