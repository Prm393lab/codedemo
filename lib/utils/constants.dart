/// Hằng số cấu hình ứng dụng

class ApiConstants {
  /// Base URL API (mock API cho demo)
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  /// Endpoint danh sách guns (dùng mock posts)
  static const String gunsEndpoint = '/posts';

  /// URL đầy đủ cho guns API
  static String get gunsUrl => '$baseUrl$gunsEndpoint';

  static const Duration requestTimeout = Duration(seconds: 10);
  static const Duration connectTimeout = Duration(seconds: 5);
}

class AppConstants {
  static const String appName = 'Gun Demo App';
  static const String defaultImageUrl =
      'https://via.placeholder.com/150x100/333333/FFFFFF?text=Gun';

  /// Thông báo lỗi
  static const String networkErrorMessage = 'Không có kết nối mạng';
  static const String serverErrorMessage = 'Lỗi server, vui lòng thử lại sau';
  static const String clientErrorMessage = 'Yêu cầu không hợp lệ';
  static const String timeoutErrorMessage = 'Kết nối bị timeout';
  static const String unknownErrorMessage = 'Đã xảy ra lỗi không xác định';
  static const String parseErrorMessage = 'Lỗi xử lý dữ liệu';

  /// Kích thước padding
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;

  /// Thời gian animation
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 300);
  static const Duration longAnimation = Duration(milliseconds: 500);
}

class MockDataConstants {
  /// Dữ liệu mock cho demo
  static const List<Map<String, dynamic>> mockGuns = [
    {
      'id': '1',
      'name': 'AK-47',
      'type': 'Assault Rifle',
      'caliber': '7.62×39mm',
      'imageUrl':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTV7N0cZn8N_ljihk0kBtWHQL7S-fBlHjxksg&s',
      'description':
          'Soviet-designed gas-operated assault rifle, widely used around the world.',
    },
    {
      'id': '2',
      'name': 'M4A1',
      'type': 'Assault Rifle',
      'caliber': '5.56×45mm NATO',
      'imageUrl':
          'https://i0.wp.com/blog.cheaperthandirt.com/wp-content/uploads/2018/04/ColtM4A1_c1.jpg?fit=1266%2C375&ssl=1',
      'description':
          'American selective-fire carbine used by the United States Armed Forces.',
    },
    {
      'id': '3',
      'name': 'AWP',
      'type': 'Sniper Rifle',
      'caliber': '.338 Lapua Magnum',
      'imageUrl':
          'https://external-preview.redd.it/cs-go-dragon-lore-awp-skin-sells-for-more-than-61-000-v0-MJdwA6LghGlTOBsFuZHH_HGPM3qZgYM_NubwvcKuINk.jpg?auto=webp&s=77a8b419a51e94f8c020229a4400ba8ed6239b23',
      'description':
          'British bolt-action sniper rifle known for its accuracy and power.',
    },
    {
      'id': '4',
      'name': 'Glock 17',
      'type': 'Pistol',
      'caliber': '9×19mm Parabellum',
      'imageUrl':
          'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTUnMIL5LFbXacJI-zIPeu_WEf-RjFl5ruqRA&s',
      'description':
          'Austrian striker-fired handgun widely used by law enforcement.',
    },
    {
      'id': '5',
      'name': 'Barrett M82',
      'type': 'Sniper Rifle',
      'caliber': '.50 BMG',
      'imageUrl':
          'https://upload.wikimedia.org/wikipedia/commons/5/5a/Barrett-M82A1-Independence-Day-2017-IZE-048-white.jpg',
      'description':
          'American semi-automatic anti-materiel rifle chambered for .50 BMG.',
    },
  ];
}
