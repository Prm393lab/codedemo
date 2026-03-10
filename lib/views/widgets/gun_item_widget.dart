import 'package:flutter/material.dart';

import '../../models/gun_model.dart';
import '../../utils/constants.dart';

/// Widget hiển thị một gun trong danh sách
class GunItemWidget extends StatelessWidget {
  final Gun gun;
  final VoidCallback? onTap;

  const GunItemWidget({
    Key? key,
    required this.gun,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.defaultPadding,
        vertical: AppConstants.smallPadding,
      ),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGunImage(),
              const SizedBox(width: AppConstants.defaultPadding),
              Expanded(
                child: _buildGunInfo(context),
              ),
              _buildTypeBadge(context),
            ],
          ),
        ),
      ),
    );
  }

  /// Ảnh gun với placeholder khi tải
  Widget _buildGunImage() {
    return Container(
      width: 80,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[200],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          gun.imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;

            return Container(
              alignment: Alignment.center,
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                strokeWidth: 2,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              alignment: Alignment.center,
              color: Colors.grey[300],
              child: Icon(
                Icons.image_not_supported,
                color: Colors.grey[600],
                size: 24,
              ),
            );
          },
        ),
      ),
    );
  }

  /// Thông tin gun
  Widget _buildGunInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          gun.name,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 4),

        Row(
          children: [
            Icon(
              Icons.album,
              size: 16,
              color: Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Text(
              gun.caliber,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Text(
          gun.description,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Badge loại súng
  Widget _buildTypeBadge(BuildContext context) {
    Color badgeColor;
    IconData badgeIcon;

    switch (gun.type.toLowerCase()) {
      case 'assault rifle':
        badgeColor = Colors.red;
        badgeIcon = Icons.whatshot;
        break;
      case 'sniper rifle':
        badgeColor = Colors.blue;
        badgeIcon = Icons.gps_fixed;
        break;
      case 'pistol':
        badgeColor = Colors.orange;
        badgeIcon = Icons.radio_button_checked;
        break;
      default:
        badgeColor = Colors.grey;
        badgeIcon = Icons.device_unknown;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.smallPadding,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: badgeColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeIcon,
            size: 14,
            color: badgeColor,
          ),
          const SizedBox(width: 4),
          Text(
            gun.type,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}