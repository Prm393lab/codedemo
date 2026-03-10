import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/gun_model.dart';
import '../providers/gun_providers.dart';
import '../utils/constants.dart';
import '../viewmodels/gun_list_viewmodel.dart';
import 'widgets/gun_item_widget.dart';

/// Màn hình danh sách guns
class GunListScreen extends ConsumerWidget {
  const GunListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gunListState = ref.watch(gunListViewModelProvider);
    final gunCount = ref.watch(gunsCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gun Collection Demo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueGrey[800],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (gunCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '$gunCount guns',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

          IconButton(
            onPressed: () => _refreshData(ref),
            icon: const Icon(Icons.refresh),
            tooltip: 'Làm mới dữ liệu',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDemoInfoBanner(context),
          Expanded(child: _buildMainContent(context, ref, gunListState)),
        ],
      ),
    );
  }

  /// Banner thông tin demo
  Widget _buildDemoInfoBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[50]!, Colors.blue[100]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border(bottom: BorderSide(color: Colors.blue[200]!, width: 1)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Demo',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.blue[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Build nội dung chính theo state
  Widget _buildMainContent(
    BuildContext context,
    WidgetRef ref,
    GunListState state,
  ) {
    return switch (state) {
      GunListLoading() => _buildLoadingState(context),
      GunListLoaded(guns: final guns, isRefreshing: final isRefreshing) =>
        _buildLoadedState(context, ref, guns, isRefreshing),
      GunListError(message: final message, details: final details) =>
        _buildErrorState(context, ref, message, details),
    };
  }

  /// Giao diện trạng thái đang tải
  Widget _buildLoadingState(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppConstants.defaultPadding),
          Text(
            'Đang tải dữ liệu...',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          SizedBox(height: AppConstants.smallPadding),
          Text(
            'Demo: HTTP GET request đang được thực hiện',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  /// Giao diện trạng thái tải xong
  Widget _buildLoadedState(
    BuildContext context,
    WidgetRef ref,
    List<Gun> guns,
    bool isRefreshing,
  ) {
    if (guns.isEmpty) {
      return _buildEmptyState(context, ref);
    }

    return RefreshIndicator(
      onRefresh: () => _refreshData(ref),
      child: Stack(
        children: [
          ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(
              top: AppConstants.smallPadding,
              bottom: AppConstants.largePadding,
            ),
            itemCount: guns.length,
            itemBuilder: (context, index) {
              final gun = guns[index];
              return GunItemWidget(
                gun: gun,
                onTap: () => _showGunDetails(context, gun),
              );
            },
          ),

          if (isRefreshing)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(AppConstants.smallPadding),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  border: Border(
                    bottom: BorderSide(color: Colors.blue[200]!, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.blue[700],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Đang refresh dữ liệu...',
                      style: TextStyle(
                        color: Colors.blue[700],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Giao diện trạng thái danh sách rỗng
  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            'Không có dữ liệu',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'Kéo xuống để refresh hoặc nhấn nút refresh',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.largePadding),
          ElevatedButton.icon(
            onPressed: () => _refreshData(ref),
            icon: const Icon(Icons.refresh),
            label: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  /// Giao diện trạng thái lỗi
  Widget _buildErrorState(
    BuildContext context,
    WidgetRef ref,
    String message,
    String? details,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Colors.red[400]),
            const SizedBox(height: AppConstants.defaultPadding),
            Text(
              'Có lỗi xảy ra',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.red[700],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
            if (details != null) ...[
              const SizedBox(height: AppConstants.smallPadding),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppConstants.defaultPadding),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Text(
                  'Chi tiết: $details',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppConstants.largePadding),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _retryData(ref),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _showErrorDetails(context, message, details),
                  icon: const Icon(Icons.info_outline),
                  label: const Text('Chi tiết'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshData(WidgetRef ref) async {
    final viewModel = ref.read(gunListViewModelProvider.notifier);
    await viewModel.refreshGuns();
  }

  void _retryData(WidgetRef ref) {
    final viewModel = ref.read(gunListViewModelProvider.notifier);
    viewModel.retry();
  }

  /// Hiển thị dialog chi tiết gun
  void _showGunDetails(BuildContext context, Gun gun) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(gun.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              gun.imageUrl,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 150,
                color: Colors.grey[200],
                child: const Icon(Icons.image_not_supported),
              ),
            ),
            const SizedBox(height: AppConstants.defaultPadding),
            Text('Loại: ${gun.type}'),
            Text('Cỡ đạn: ${gun.caliber}'),
            const SizedBox(height: AppConstants.smallPadding),
            Text(gun.description),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  /// Hiển thị dialog chi tiết lỗi
  void _showErrorDetails(
    BuildContext context,
    String message,
    String? details,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Chi tiết lỗi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Message: $message'),
            if (details != null) ...[
              const SizedBox(height: AppConstants.smallPadding),
              Text('Details: $details'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
