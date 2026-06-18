class LeadTimeCalculator {
  static const group2 = [
    'Jawa Tengah',
    'DI Yogyakarta',
  ];

  static const group1_3 = [
    'Jawa Timur',
    'Jawa Barat',
    'DKI Jakarta',
    'Banten',
  ];

  static int calculate({
    required String origin,
    required String destination,
    required String serviceType,
  }) {
    int baseDays = _routeBaseDays(
      origin: origin,
      destination: destination,
    );

    switch (_normalizeService(serviceType)) {
      case 'Express':
        baseDays -= 1;
        break;
      case 'Economy':
        baseDays += 1;
        break;
      case 'Cargo':
        baseDays += 2;
        break;
      case 'Regular':
      default:
        break;
    }

    if (baseDays < 1) return 1;
    if (baseDays > 7) return 7;

    return baseDays;
  }

  static int calculateByCity({
    required String originCity,
    required String destinationCity,
    required String originProvince,
    required String destinationProvince,
    required String serviceType,
  }) {
    int baseDays = _cityBaseDays(
      originCity: originCity,
      destinationCity: destinationCity,
      originProvince: originProvince,
      destinationProvince: destinationProvince,
    );

    switch (_normalizeService(serviceType)) {
      case 'Express':
        baseDays -= 1;
        break;
      case 'Economy':
        baseDays += 1;
        break;
      case 'Cargo':
        baseDays += 2;
        break;
      case 'Regular':
      default:
        break;
    }

    if (baseDays < 1) return 1;
    if (baseDays > 7) return 7;

    return baseDays;
  }

  static int _routeBaseDays({
    required String origin,
    required String destination,
  }) {
    if (origin == destination) {
      return 1;
    }

    if (group2.contains(origin) && group2.contains(destination)) {
      return 1;
    }

    if ((group1_3.contains(origin) && group2.contains(destination)) ||
        (group2.contains(origin) && group1_3.contains(destination))) {
      return 2;
    }

    return 3;
  }

  static int _cityBaseDays({
    required String originCity,
    required String destinationCity,
    required String originProvince,
    required String destinationProvince,
  }) {
    final origin = originCity.trim().toLowerCase();
    final destination = destinationCity.trim().toLowerCase();

    if (origin == destination) {
      return 1;
    }

    if (_isJabodetabek(origin) && _isJabodetabek(destination)) {
      return 1;
    }

    if (originProvince == destinationProvince) {
      return 1;
    }

    return _routeBaseDays(
      origin: originProvince,
      destination: destinationProvince,
    );
  }

  static bool _isJabodetabek(String city) {
    return city.contains('jakarta') ||
        city.contains('bekasi') ||
        city.contains('bogor') ||
        city.contains('depok') ||
        city.contains('tangerang');
  }

  static String _normalizeService(String serviceType) {
    final value = serviceType.trim().toLowerCase();

    switch (value) {
      case 'express':
        return 'Express';
      case 'hemat':
      case 'economy':
      case 'ekonomi':
        return 'Economy';
      case 'kargo':
      case 'cargo':
        return 'Cargo';
      case 'reguler':
      case 'regular':
      default:
        return 'Regular';
    }
  }

  static String format(int days) {
    return '$days hari';
  }

  static String formatEnglish(int days) {
    return days == 1 ? '1 Day' : '$days Days';
  }
}
