import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/gun_model.dart';
import '../repositories/gun_repository.dart';
import '../repositories/gun_repository_impl.dart';
import '../viewmodels/gun_list_viewmodel.dart';

/// Provider cho HTTP Client (singleton)
final httpClientProvider = Provider<http.Client>((ref) {
  print('Khởi tạo HTTP Client');
  return http.Client();
});

/// Provider cho Gun Repository
final gunRepositoryProvider = Provider<GunRepository>((ref) {
  print('Khởi tạo Gun Repository');
  final httpClient = ref.watch(httpClientProvider);
  return GunRepositoryImpl(httpClient: httpClient);
});

/// StateNotifierProvider cho Gun List ViewModel
final gunListViewModelProvider =
    StateNotifierProvider<GunListViewModel, GunListState>((ref) {
  print('Khởi tạo Gun List ViewModel');
  final repository = ref.watch(gunRepositoryProvider);
  return GunListViewModel(repository);
});

/// Provider lấy danh sách guns (computed)
final gunsListProvider = Provider<List<Gun>>((ref) {
  final state = ref.watch(gunListViewModelProvider);
  return state is GunListLoaded ? state.guns : [];
});

/// Provider kiểm tra trạng thái loading
final isLoadingProvider = Provider<bool>((ref) {
  final state = ref.watch(gunListViewModelProvider);
  return state is GunListLoading;
});

/// Provider kiểm tra trạng thái lỗi
final errorMessageProvider = Provider<String?>((ref) {
  final state = ref.watch(gunListViewModelProvider);
  return state is GunListError ? state.message : null;
});

/// Provider đếm số lượng guns
final gunsCountProvider = Provider<int>((ref) {
  final guns = ref.watch(gunsListProvider);
  return guns.length;
});

/// Provider lọc guns theo loại
final gunsByTypeProvider = Provider.family<List<Gun>, String>((ref, type) {
  final guns = ref.watch(gunsListProvider);
  return guns.where((gun) => gun.type.toLowerCase() == type.toLowerCase()).toList();
});

/// Provider cho súng trường tấn công
final assaultRiflesProvider = Provider<List<Gun>>((ref) {
  return ref.watch(gunsByTypeProvider('Assault Rifle'));
});

/// Provider cho súng bắn tỉa
final sniperRiflesProvider = Provider<List<Gun>>((ref) {
  return ref.watch(gunsByTypeProvider('Sniper Rifle'));
});

/// Provider cho súng ngắn
final pistolsProvider = Provider<List<Gun>>((ref) {
  return ref.watch(gunsByTypeProvider('Pistol'));
});

/// FutureProvider tải gun theo ID
final gunByIdProvider = FutureProvider.family<Gun?, String>((ref, id) async {
  final viewModel = ref.read(gunListViewModelProvider.notifier);
  return await viewModel.loadGunById(id);
});

/// Provider thống kê guns
final gunStatisticsProvider = Provider<Map<String, dynamic>>((ref) {
  final guns = ref.watch(gunsListProvider);

  final typeCount = <String, int>{};
  final caliberCount = <String, int>{};

  for (final gun in guns) {
    typeCount[gun.type] = (typeCount[gun.type] ?? 0) + 1;
    caliberCount[gun.caliber] = (caliberCount[gun.caliber] ?? 0) + 1;
  }

  return {
    'totalGuns': guns.length,
    'typeBreakdown': typeCount,
    'caliberBreakdown': caliberCount,
    'uniqueTypes': typeCount.keys.length,
    'uniqueCalibers': caliberCount.keys.length,
  };
});

/// Provider có cleanup khi dispose
final gunRepositoryWithCleanupProvider = Provider<GunRepository>((ref) {
  final repository = GunRepositoryImpl();

  ref.onDispose(() {
    print('Dọn dẹp tài nguyên Gun Repository');
    if (repository is GunRepositoryImpl) {
      repository.dispose();
    }
  });

  return repository;
});

/// AsyncNotifier cho async patterns nâng cao
class GunAsyncNotifier extends AsyncNotifier<List<Gun>> {
  @override
  Future<List<Gun>> build() async {
    final repository = ref.watch(gunRepositoryProvider);
    return await repository.getAllGuns();
  }

  /// Làm mới dữ liệu
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(gunRepositoryProvider);
      return await repository.refreshGuns();
    });
  }
}

/// Provider cho AsyncNotifier
final gunAsyncProvider = AsyncNotifierProvider<GunAsyncNotifier, List<Gun>>(() {
  return GunAsyncNotifier();
});

/// Extension methods tiện ích trong UI
extension GunProvidersExtension on WidgetRef {
  GunListViewModel get gunListViewModel => read(gunListViewModelProvider.notifier);
  List<Gun> get guns => watch(gunsListProvider);
  bool get isLoadingGuns => watch(isLoadingProvider);
  String? get gunError => watch(errorMessageProvider);
  int get gunCount => watch(gunsCountProvider);
}