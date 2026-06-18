import 'package:cloud_firestore/cloud_firestore.dart';

class JavaCityUnitSeed {
  static const Map<String, List<String>> javaAreas = {
    'Banten': [
      'Kab. Pandeglang',
      'Kab. Lebak',
      'Kab. Tangerang',
      'Kab. Serang',
      'Kota Tangerang',
      'Kota Cilegon',
      'Kota Serang',
      'Kota Tangerang Selatan',
    ],
    'DKI Jakarta': [
      'Kab. Kepulauan Seribu',
      'Kota Jakarta Pusat',
      'Kota Jakarta Utara',
      'Kota Jakarta Barat',
      'Kota Jakarta Selatan',
      'Kota Jakarta Timur',
    ],
    'Jawa Barat': [
      'Kab. Bogor',
      'Kab. Sukabumi',
      'Kab. Cianjur',
      'Kab. Bandung',
      'Kab. Garut',
      'Kab. Tasikmalaya',
      'Kab. Ciamis',
      'Kab. Kuningan',
      'Kab. Cirebon',
      'Kab. Majalengka',
      'Kab. Sumedang',
      'Kab. Indramayu',
      'Kab. Subang',
      'Kab. Purwakarta',
      'Kab. Karawang',
      'Kab. Bekasi',
      'Kab. Bandung Barat',
      'Kab. Pangandaran',
      'Kota Bogor',
      'Kota Sukabumi',
      'Kota Bandung',
      'Kota Cirebon',
      'Kota Bekasi',
      'Kota Depok',
      'Kota Cimahi',
      'Kota Tasikmalaya',
      'Kota Banjar',
    ],
    'Jawa Tengah': [
      'Kab. Cilacap',
      'Kab. Banyumas',
      'Kab. Purbalingga',
      'Kab. Banjarnegara',
      'Kab. Kebumen',
      'Kab. Purworejo',
      'Kab. Wonosobo',
      'Kab. Magelang',
      'Kab. Boyolali',
      'Kab. Klaten',
      'Kab. Sukoharjo',
      'Kab. Wonogiri',
      'Kab. Karanganyar',
      'Kab. Sragen',
      'Kab. Grobogan',
      'Kab. Blora',
      'Kab. Rembang',
      'Kab. Pati',
      'Kab. Kudus',
      'Kab. Jepara',
      'Kab. Demak',
      'Kab. Semarang',
      'Kab. Temanggung',
      'Kab. Kendal',
      'Kab. Batang',
      'Kab. Pekalongan',
      'Kab. Pemalang',
      'Kab. Tegal',
      'Kab. Brebes',
      'Kota Magelang',
      'Kota Surakarta',
      'Kota Salatiga',
      'Kota Semarang',
      'Kota Pekalongan',
      'Kota Tegal',
    ],
    'DI Yogyakarta': [
      'Kab. Kulon Progo',
      'Kab. Bantul',
      'Kab. Gunungkidul',
      'Kab. Sleman',
      'Kota Yogyakarta',
    ],
    'Jawa Timur': [
      'Kab. Pacitan',
      'Kab. Ponorogo',
      'Kab. Trenggalek',
      'Kab. Tulungagung',
      'Kab. Blitar',
      'Kab. Kediri',
      'Kab. Malang',
      'Kab. Lumajang',
      'Kab. Jember',
      'Kab. Banyuwangi',
      'Kab. Bondowoso',
      'Kab. Situbondo',
      'Kab. Probolinggo',
      'Kab. Pasuruan',
      'Kab. Sidoarjo',
      'Kab. Mojokerto',
      'Kab. Jombang',
      'Kab. Nganjuk',
      'Kab. Madiun',
      'Kab. Magetan',
      'Kab. Ngawi',
      'Kab. Bojonegoro',
      'Kab. Tuban',
      'Kab. Lamongan',
      'Kab. Gresik',
      'Kab. Bangkalan',
      'Kab. Sampang',
      'Kab. Pamekasan',
      'Kab. Sumenep',
      'Kota Kediri',
      'Kota Blitar',
      'Kota Malang',
      'Kota Probolinggo',
      'Kota Pasuruan',
      'Kota Mojokerto',
      'Kota Madiun',
      'Kota Surabaya',
      'Kota Batu',
    ],
  };

  static const List<String> driverNames = [
    'Andi Wijaya',
    'Budi Santoso',
    'Agus Prasetyo',
    'Rizky Aditya',
    'Deni Kurniawan',
    'Fajar Nugroho',
    'Raka Maulana',
    'Yusuf Ramadhan',
    'Bayu Saputra',
    'Arif Setiawan',
    'Dimas Firmansyah',
    'Hendra Pratama',
  ];

  static const List<String> unitTypes = [
    'Blind Van',
    'Engkel Box',
    'CDD Box',
    'Pickup Box',
  ];

  static const Map<String, GeoPoint> provinceCenters = {
    'Banten': GeoPoint(-6.405817, 106.064018),
    'DKI Jakarta': GeoPoint(-6.208763, 106.845599),
    'Jawa Barat': GeoPoint(-6.917464, 107.619123),
    'Jawa Tengah': GeoPoint(-7.150975, 110.140259),
    'DI Yogyakarta': GeoPoint(-7.795580, 110.369490),
    'Jawa Timur': GeoPoint(-7.536064, 112.238402),
  };

  static List<Map<String, dynamic>> buildAllUnits() {
    final units = <Map<String, dynamic>>[];
    var index = 0;

    for (final provinceEntry in javaAreas.entries) {
      for (final city in provinceEntry.value) {
        units.add(
          buildUnit(
            province: provinceEntry.key,
            city: city,
            index: index,
          ),
        );
        index++;
      }
    }

    return units;
  }

  static Map<String, dynamic> buildUnit({
    required String province,
    required String city,
    required int index,
  }) {
    final center = provinceCenters[province] ?? const GeoPoint(-7.25, 112.75);
    final latOffset = ((index % 9) - 4) * 0.018;
    final lngOffset = (((index ~/ 9) % 9) - 4) * 0.018;
    final plateCode = plateCodeForCity(city, province);
    final number = 1200 + index;
    final driver = driverNames[index % driverNames.length];
    final unitType = unitTypes[index % unitTypes.length];

    return {
      'id': cityKey(city),
      'province': province,
      'city': city,
      'driver_name': driver,
      'driver_phone': '08${(1200000000 + index * 137).toString()}',
      'unit_type': unitType,
      'plate_number': '$plateCode $number AJP',
      'status': 'available',
      'location_name': '$city Unit',
      'latitude': center.latitude + latOffset,
      'longitude': center.longitude + lngOffset,
      'distance_label': 'Unit standby di $city',
      'updated_at': ServerValuePlaceholder.timestamp,
    };
  }

  static String cityKey(String city) {
    return city
        .toLowerCase()
        .replaceAll('kab.', 'kabupaten')
        .replaceAll('kota ', 'kota_')
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  static String? provinceForCity(String city) {
    final normalizedCity = city.trim();
    for (final entry in javaAreas.entries) {
      if (entry.value.contains(normalizedCity)) return entry.key;
    }
    return null;
  }

  static String plateCodeForCity(String city, String province) {
    final lower = city.toLowerCase();

    if (lower.contains('jakarta') || lower.contains('bekasi')) return 'B';
    if (lower.contains('tangerang') || lower.contains('serang') || lower.contains('cilegon')) return 'A';
    if (lower.contains('bogor') || lower.contains('sukabumi') || lower.contains('cianjur')) return 'F';
    if (lower.contains('bandung') || lower.contains('cimahi')) return 'D';
    if (lower.contains('cirebon') || lower.contains('kuningan') || lower.contains('majalengka') || lower.contains('indramayu')) return 'E';
    if (lower.contains('tasikmalaya') || lower.contains('garut') || lower.contains('ciamis') || lower.contains('banjar') || lower.contains('pangandaran')) return 'Z';
    if (lower.contains('semarang') || lower.contains('salatiga') || lower.contains('kendal') || lower.contains('demak') || lower.contains('jepara') || lower.contains('kudus') || lower.contains('pati') || lower.contains('rembang') || lower.contains('blora') || lower.contains('grobogan')) return 'H';
    if (lower.contains('surakarta') || lower.contains('boyolali') || lower.contains('klaten') || lower.contains('sukoharjo') || lower.contains('wonogiri') || lower.contains('karanganyar') || lower.contains('sragen')) return 'AD';
    if (lower.contains('yogyakarta') || lower.contains('sleman') || lower.contains('bantul') || lower.contains('kulon') || lower.contains('gunungkidul')) return 'AB';
    if (lower.contains('surabaya') || lower.contains('gresik') || lower.contains('sidoarjo') || lower.contains('mojokerto') || lower.contains('jombang') || lower.contains('lamongan')) return 'L';
    if (lower.contains('malang') || lower.contains('pasuruan') || lower.contains('probolinggo') || lower.contains('lumajang')) return 'N';
    if (lower.contains('madiun') || lower.contains('ngawi') || lower.contains('magetan') || lower.contains('ponorogo') || lower.contains('pacitan')) return 'AE';
    if (lower.contains('kediri') || lower.contains('blitar') || lower.contains('tulungagung') || lower.contains('trenggalek') || lower.contains('nganjuk')) return 'AG';
    if (lower.contains('jember') || lower.contains('banyuwangi') || lower.contains('bondowoso') || lower.contains('situbondo')) return 'P';
    if (lower.contains('bangkalan') || lower.contains('sampang') || lower.contains('pamekasan') || lower.contains('sumenep')) return 'M';

    switch (province) {
      case 'Banten':
        return 'A';
      case 'DKI Jakarta':
        return 'B';
      case 'Jawa Barat':
        return 'D';
      case 'Jawa Tengah':
        return 'H';
      case 'DI Yogyakarta':
        return 'AB';
      case 'Jawa Timur':
        return 'L';
      default:
        return 'AJP';
    }
  }
}

class ServerValuePlaceholder {
  static const String timestamp = 'SERVER_TIMESTAMP';
}
