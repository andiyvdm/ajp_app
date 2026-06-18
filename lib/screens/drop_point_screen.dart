import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_fonts.dart';
import '../core/app_notification.dart';

class DropPointScreen extends StatefulWidget {
  final String Function(String) tr;

  const DropPointScreen({
    super.key,
    required this.tr,
  });

  @override
  State<DropPointScreen> createState() => _DropPointScreenState();
}

class _DropPointScreenState extends State<DropPointScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedProvince = 'Semua';

  final List<Map<String, dynamic>> dropPoints = const [
    {
      'name': 'AJP Drop Point Kepulauan Seribu',
      'city': 'Kab. Kepulauan Seribu',
      'province': 'DKI Jakarta',
      'address': 'Jl. Raya Kepulauan Seribu No. 11, Kab. Kepulauan Seribu, DKI Jakarta',
      'phone': '021-AJP-001',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '1.5 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Jakarta Pusat',
      'city': 'Kota Jakarta Pusat',
      'province': 'DKI Jakarta',
      'address': 'Jl. Raya Jakarta Pusat No. 12, Kota Jakarta Pusat, DKI Jakarta',
      'phone': '021-AJP-002',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.2 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Jakarta Utara',
      'city': 'Kota Jakarta Utara',
      'province': 'DKI Jakarta',
      'address': 'Jl. Raya Jakarta Utara No. 13, Kota Jakarta Utara, DKI Jakarta',
      'phone': '021-AJP-003',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.9 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Jakarta Barat',
      'city': 'Kota Jakarta Barat',
      'province': 'DKI Jakarta',
      'address': 'Jl. Raya Jakarta Barat No. 14, Kota Jakarta Barat, DKI Jakarta',
      'phone': '021-AJP-004',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '3.6 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Jakarta Selatan',
      'city': 'Kota Jakarta Selatan',
      'province': 'DKI Jakarta',
      'address': 'Jl. Raya Jakarta Selatan No. 15, Kota Jakarta Selatan, DKI Jakarta',
      'phone': '021-AJP-005',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '4.3 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Jakarta Timur',
      'city': 'Kota Jakarta Timur',
      'province': 'DKI Jakarta',
      'address': 'Jl. Raya Jakarta Timur No. 16, Kota Jakarta Timur, DKI Jakarta',
      'phone': '021-AJP-006',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.0 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pandeglang',
      'city': 'Kab. Pandeglang',
      'province': 'Banten',
      'address': 'Jl. Raya Pandeglang No. 17, Kab. Pandeglang, Banten',
      'phone': '0254-AJP-007',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.7 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Lebak',
      'city': 'Kab. Lebak',
      'province': 'Banten',
      'address': 'Jl. Raya Lebak No. 18, Kab. Lebak, Banten',
      'phone': '0254-AJP-008',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '6.4 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Tangerang',
      'city': 'Kab. Tangerang',
      'province': 'Banten',
      'address': 'Jl. Raya Tangerang No. 19, Kab. Tangerang, Banten',
      'phone': '0254-AJP-009',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.1 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Serang',
      'city': 'Kab. Serang',
      'province': 'Banten',
      'address': 'Jl. Raya Serang No. 20, Kab. Serang, Banten',
      'phone': '0254-AJP-010',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '7.8 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Tangerang',
      'city': 'Kota Tangerang',
      'province': 'Banten',
      'address': 'Jl. Raya Tangerang No. 21, Kota Tangerang, Banten',
      'phone': '0254-AJP-011',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '8.5 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Cilegon',
      'city': 'Kota Cilegon',
      'province': 'Banten',
      'address': 'Jl. Raya Cilegon No. 22, Kota Cilegon, Banten',
      'phone': '0254-AJP-012',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.2 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Serang',
      'city': 'Kota Serang',
      'province': 'Banten',
      'address': 'Jl. Raya Serang No. 23, Kota Serang, Banten',
      'phone': '0254-AJP-013',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.9 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Tangerang Selatan',
      'city': 'Kota Tangerang Selatan',
      'province': 'Banten',
      'address': 'Jl. Raya Tangerang Selatan No. 24, Kota Tangerang Selatan, Banten',
      'phone': '0254-AJP-014',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '10.6 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bogor',
      'city': 'Kab. Bogor',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Bogor No. 25, Kab. Bogor, Jawa Barat',
      'phone': '022-AJP-015',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '11.3 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Sukabumi',
      'city': 'Kab. Sukabumi',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Sukabumi No. 26, Kab. Sukabumi, Jawa Barat',
      'phone': '022-AJP-016',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '12.0 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Cianjur',
      'city': 'Kab. Cianjur',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Cianjur No. 27, Kab. Cianjur, Jawa Barat',
      'phone': '022-AJP-017',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '0.8 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bandung',
      'city': 'Kab. Bandung',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Bandung No. 28, Kab. Bandung, Jawa Barat',
      'phone': '022-AJP-018',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '1.5 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Garut',
      'city': 'Kab. Garut',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Garut No. 29, Kab. Garut, Jawa Barat',
      'phone': '022-AJP-019',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.2 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Tasikmalaya',
      'city': 'Kab. Tasikmalaya',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Tasikmalaya No. 30, Kab. Tasikmalaya, Jawa Barat',
      'phone': '022-AJP-020',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '2.9 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Ciamis',
      'city': 'Kab. Ciamis',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Ciamis No. 31, Kab. Ciamis, Jawa Barat',
      'phone': '022-AJP-021',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '3.6 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Kuningan',
      'city': 'Kab. Kuningan',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Kuningan No. 32, Kab. Kuningan, Jawa Barat',
      'phone': '022-AJP-022',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '4.3 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Cirebon',
      'city': 'Kab. Cirebon',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Cirebon No. 33, Kab. Cirebon, Jawa Barat',
      'phone': '022-AJP-023',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.0 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Majalengka',
      'city': 'Kab. Majalengka',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Majalengka No. 34, Kab. Majalengka, Jawa Barat',
      'phone': '022-AJP-024',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.7 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Sumedang',
      'city': 'Kab. Sumedang',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Sumedang No. 35, Kab. Sumedang, Jawa Barat',
      'phone': '022-AJP-025',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '6.4 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Indramayu',
      'city': 'Kab. Indramayu',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Indramayu No. 36, Kab. Indramayu, Jawa Barat',
      'phone': '022-AJP-026',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.1 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Subang',
      'city': 'Kab. Subang',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Subang No. 37, Kab. Subang, Jawa Barat',
      'phone': '022-AJP-027',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.8 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Purwakarta',
      'city': 'Kab. Purwakarta',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Purwakarta No. 38, Kab. Purwakarta, Jawa Barat',
      'phone': '022-AJP-028',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '8.5 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Karawang',
      'city': 'Kab. Karawang',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Karawang No. 39, Kab. Karawang, Jawa Barat',
      'phone': '022-AJP-029',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.2 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bekasi',
      'city': 'Kab. Bekasi',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Bekasi No. 40, Kab. Bekasi, Jawa Barat',
      'phone': '022-AJP-030',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '9.9 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bandung Barat',
      'city': 'Kab. Bandung Barat',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Bandung Barat No. 41, Kab. Bandung Barat, Jawa Barat',
      'phone': '022-AJP-031',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '10.6 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pangandaran',
      'city': 'Kab. Pangandaran',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Pangandaran No. 42, Kab. Pangandaran, Jawa Barat',
      'phone': '022-AJP-032',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '11.3 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Bogor',
      'city': 'Kota Bogor',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Bogor No. 43, Kota Bogor, Jawa Barat',
      'phone': '022-AJP-033',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '12.0 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Sukabumi',
      'city': 'Kota Sukabumi',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Sukabumi No. 44, Kota Sukabumi, Jawa Barat',
      'phone': '022-AJP-034',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '0.8 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bandung',
      'city': 'Kota Bandung',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Bandung No. 45, Kota Bandung, Jawa Barat',
      'phone': '022-AJP-035',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '1.5 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Cirebon',
      'city': 'Kota Cirebon',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Cirebon No. 46, Kota Cirebon, Jawa Barat',
      'phone': '022-AJP-036',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.2 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Bekasi',
      'city': 'Kota Bekasi',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Bekasi No. 47, Kota Bekasi, Jawa Barat',
      'phone': '022-AJP-037',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.9 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Depok',
      'city': 'Kota Depok',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Depok No. 48, Kota Depok, Jawa Barat',
      'phone': '022-AJP-038',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '3.6 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Cimahi',
      'city': 'Kota Cimahi',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Cimahi No. 49, Kota Cimahi, Jawa Barat',
      'phone': '022-AJP-039',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '4.3 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Tasikmalaya',
      'city': 'Kota Tasikmalaya',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Tasikmalaya No. 50, Kota Tasikmalaya, Jawa Barat',
      'phone': '022-AJP-040',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '5.0 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Banjar',
      'city': 'Kota Banjar',
      'province': 'Jawa Barat',
      'address': 'Jl. Raya Banjar No. 51, Kota Banjar, Jawa Barat',
      'phone': '022-AJP-041',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.7 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Cilacap',
      'city': 'Kab. Cilacap',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Cilacap No. 52, Kab. Cilacap, Jawa Tengah',
      'phone': '024-AJP-042',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '6.4 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Banyumas',
      'city': 'Kab. Banyumas',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Banyumas No. 53, Kab. Banyumas, Jawa Tengah',
      'phone': '024-AJP-043',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.1 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Purbalingga',
      'city': 'Kab. Purbalingga',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Purbalingga No. 54, Kab. Purbalingga, Jawa Tengah',
      'phone': '024-AJP-044',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.8 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Banjarnegara',
      'city': 'Kab. Banjarnegara',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Banjarnegara No. 55, Kab. Banjarnegara, Jawa Tengah',
      'phone': '024-AJP-045',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '8.5 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Kebumen',
      'city': 'Kab. Kebumen',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Kebumen No. 56, Kab. Kebumen, Jawa Tengah',
      'phone': '024-AJP-046',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.2 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Purworejo',
      'city': 'Kab. Purworejo',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Purworejo No. 57, Kab. Purworejo, Jawa Tengah',
      'phone': '024-AJP-047',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.9 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Wonosobo',
      'city': 'Kab. Wonosobo',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Wonosobo No. 58, Kab. Wonosobo, Jawa Tengah',
      'phone': '024-AJP-048',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '10.6 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Magelang',
      'city': 'Kab. Magelang',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Magelang No. 59, Kab. Magelang, Jawa Tengah',
      'phone': '024-AJP-049',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '11.3 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Boyolali',
      'city': 'Kab. Boyolali',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Boyolali No. 60, Kab. Boyolali, Jawa Tengah',
      'phone': '024-AJP-050',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '12.0 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Klaten',
      'city': 'Kab. Klaten',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Klaten No. 61, Kab. Klaten, Jawa Tengah',
      'phone': '024-AJP-051',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '0.8 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Sukoharjo',
      'city': 'Kab. Sukoharjo',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Sukoharjo No. 62, Kab. Sukoharjo, Jawa Tengah',
      'phone': '024-AJP-052',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '1.5 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Wonogiri',
      'city': 'Kab. Wonogiri',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Wonogiri No. 63, Kab. Wonogiri, Jawa Tengah',
      'phone': '024-AJP-053',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.2 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Karanganyar',
      'city': 'Kab. Karanganyar',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Karanganyar No. 64, Kab. Karanganyar, Jawa Tengah',
      'phone': '024-AJP-054',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.9 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Sragen',
      'city': 'Kab. Sragen',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Sragen No. 65, Kab. Sragen, Jawa Tengah',
      'phone': '024-AJP-055',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '3.6 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Grobogan',
      'city': 'Kab. Grobogan',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Grobogan No. 66, Kab. Grobogan, Jawa Tengah',
      'phone': '024-AJP-056',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '4.3 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Blora',
      'city': 'Kab. Blora',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Blora No. 67, Kab. Blora, Jawa Tengah',
      'phone': '024-AJP-057',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.0 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Rembang',
      'city': 'Kab. Rembang',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Rembang No. 68, Kab. Rembang, Jawa Tengah',
      'phone': '024-AJP-058',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.7 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pati',
      'city': 'Kab. Pati',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Pati No. 69, Kab. Pati, Jawa Tengah',
      'phone': '024-AJP-059',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '6.4 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Kudus',
      'city': 'Kab. Kudus',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Kudus No. 70, Kab. Kudus, Jawa Tengah',
      'phone': '024-AJP-060',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '7.1 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Jepara',
      'city': 'Kab. Jepara',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Jepara No. 71, Kab. Jepara, Jawa Tengah',
      'phone': '024-AJP-061',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.8 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Demak',
      'city': 'Kab. Demak',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Demak No. 72, Kab. Demak, Jawa Tengah',
      'phone': '024-AJP-062',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '8.5 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Semarang',
      'city': 'Kab. Semarang',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Semarang No. 73, Kab. Semarang, Jawa Tengah',
      'phone': '024-AJP-063',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.2 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Temanggung',
      'city': 'Kab. Temanggung',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Temanggung No. 74, Kab. Temanggung, Jawa Tengah',
      'phone': '024-AJP-064',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.9 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Kendal',
      'city': 'Kab. Kendal',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Kendal No. 75, Kab. Kendal, Jawa Tengah',
      'phone': '024-AJP-065',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '10.6 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Batang',
      'city': 'Kab. Batang',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Batang No. 76, Kab. Batang, Jawa Tengah',
      'phone': '024-AJP-066',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '11.3 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pekalongan',
      'city': 'Kab. Pekalongan',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Pekalongan No. 77, Kab. Pekalongan, Jawa Tengah',
      'phone': '024-AJP-067',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '12.0 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pemalang',
      'city': 'Kab. Pemalang',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Pemalang No. 78, Kab. Pemalang, Jawa Tengah',
      'phone': '024-AJP-068',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '0.8 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Tegal',
      'city': 'Kab. Tegal',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Tegal No. 79, Kab. Tegal, Jawa Tengah',
      'phone': '024-AJP-069',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '1.5 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Brebes',
      'city': 'Kab. Brebes',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Brebes No. 80, Kab. Brebes, Jawa Tengah',
      'phone': '024-AJP-070',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '2.2 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Magelang',
      'city': 'Kota Magelang',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Magelang No. 81, Kota Magelang, Jawa Tengah',
      'phone': '024-AJP-071',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.9 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Surakarta',
      'city': 'Kota Surakarta',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Surakarta No. 82, Kota Surakarta, Jawa Tengah',
      'phone': '024-AJP-072',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '3.6 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Salatiga',
      'city': 'Kota Salatiga',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Salatiga No. 83, Kota Salatiga, Jawa Tengah',
      'phone': '024-AJP-073',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '4.3 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Semarang',
      'city': 'Kota Semarang',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Semarang No. 84, Kota Semarang, Jawa Tengah',
      'phone': '024-AJP-074',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.0 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pekalongan',
      'city': 'Kota Pekalongan',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Pekalongan No. 85, Kota Pekalongan, Jawa Tengah',
      'phone': '024-AJP-075',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '5.7 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Tegal',
      'city': 'Kota Tegal',
      'province': 'Jawa Tengah',
      'address': 'Jl. Raya Tegal No. 86, Kota Tegal, Jawa Tengah',
      'phone': '024-AJP-076',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '6.4 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Kulon Progo',
      'city': 'Kab. Kulon Progo',
      'province': 'DI Yogyakarta',
      'address': 'Jl. Raya Kulon Progo No. 87, Kab. Kulon Progo, DI Yogyakarta',
      'phone': '0274-AJP-077',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.1 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bantul',
      'city': 'Kab. Bantul',
      'province': 'DI Yogyakarta',
      'address': 'Jl. Raya Bantul No. 88, Kab. Bantul, DI Yogyakarta',
      'phone': '0274-AJP-078',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.8 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Gunungkidul',
      'city': 'Kab. Gunungkidul',
      'province': 'DI Yogyakarta',
      'address': 'Jl. Raya Gunungkidul No. 89, Kab. Gunungkidul, DI Yogyakarta',
      'phone': '0274-AJP-079',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '8.5 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Sleman',
      'city': 'Kab. Sleman',
      'province': 'DI Yogyakarta',
      'address': 'Jl. Raya Sleman No. 10, Kab. Sleman, DI Yogyakarta',
      'phone': '0274-AJP-080',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '9.2 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Yogyakarta',
      'city': 'Kota Yogyakarta',
      'province': 'DI Yogyakarta',
      'address': 'Jl. Raya Yogyakarta No. 11, Kota Yogyakarta, DI Yogyakarta',
      'phone': '0274-AJP-081',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.9 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pacitan',
      'city': 'Kab. Pacitan',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Pacitan No. 12, Kab. Pacitan, Jawa Timur',
      'phone': '031-AJP-082',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '10.6 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Ponorogo',
      'city': 'Kab. Ponorogo',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Ponorogo No. 13, Kab. Ponorogo, Jawa Timur',
      'phone': '031-AJP-083',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '11.3 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Trenggalek',
      'city': 'Kab. Trenggalek',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Trenggalek No. 14, Kab. Trenggalek, Jawa Timur',
      'phone': '031-AJP-084',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '12.0 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Tulungagung',
      'city': 'Kab. Tulungagung',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Tulungagung No. 15, Kab. Tulungagung, Jawa Timur',
      'phone': '031-AJP-085',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '0.8 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Blitar',
      'city': 'Kab. Blitar',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Blitar No. 16, Kab. Blitar, Jawa Timur',
      'phone': '031-AJP-086',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '1.5 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Kediri',
      'city': 'Kab. Kediri',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Kediri No. 17, Kab. Kediri, Jawa Timur',
      'phone': '031-AJP-087',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.2 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Malang',
      'city': 'Kab. Malang',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Malang No. 18, Kab. Malang, Jawa Timur',
      'phone': '031-AJP-088',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.9 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Lumajang',
      'city': 'Kab. Lumajang',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Lumajang No. 19, Kab. Lumajang, Jawa Timur',
      'phone': '031-AJP-089',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '3.6 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Jember',
      'city': 'Kab. Jember',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Jember No. 20, Kab. Jember, Jawa Timur',
      'phone': '031-AJP-090',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '4.3 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Banyuwangi',
      'city': 'Kab. Banyuwangi',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Banyuwangi No. 21, Kab. Banyuwangi, Jawa Timur',
      'phone': '031-AJP-091',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.0 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bondowoso',
      'city': 'Kab. Bondowoso',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Bondowoso No. 22, Kab. Bondowoso, Jawa Timur',
      'phone': '031-AJP-092',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.7 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Situbondo',
      'city': 'Kab. Situbondo',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Situbondo No. 23, Kab. Situbondo, Jawa Timur',
      'phone': '031-AJP-093',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '6.4 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Probolinggo',
      'city': 'Kab. Probolinggo',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Probolinggo No. 24, Kab. Probolinggo, Jawa Timur',
      'phone': '031-AJP-094',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.1 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pasuruan',
      'city': 'Kab. Pasuruan',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Pasuruan No. 25, Kab. Pasuruan, Jawa Timur',
      'phone': '031-AJP-095',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '7.8 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Sidoarjo',
      'city': 'Kab. Sidoarjo',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Sidoarjo No. 26, Kab. Sidoarjo, Jawa Timur',
      'phone': '031-AJP-096',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '8.5 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Mojokerto',
      'city': 'Kab. Mojokerto',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Mojokerto No. 27, Kab. Mojokerto, Jawa Timur',
      'phone': '031-AJP-097',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.2 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Jombang',
      'city': 'Kab. Jombang',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Jombang No. 28, Kab. Jombang, Jawa Timur',
      'phone': '031-AJP-098',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.9 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Nganjuk',
      'city': 'Kab. Nganjuk',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Nganjuk No. 29, Kab. Nganjuk, Jawa Timur',
      'phone': '031-AJP-099',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '10.6 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Madiun',
      'city': 'Kab. Madiun',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Madiun No. 30, Kab. Madiun, Jawa Timur',
      'phone': '031-AJP-100',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '11.3 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Magetan',
      'city': 'Kab. Magetan',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Magetan No. 31, Kab. Magetan, Jawa Timur',
      'phone': '031-AJP-101',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '12.0 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Ngawi',
      'city': 'Kab. Ngawi',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Ngawi No. 32, Kab. Ngawi, Jawa Timur',
      'phone': '031-AJP-102',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '0.8 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bojonegoro',
      'city': 'Kab. Bojonegoro',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Bojonegoro No. 33, Kab. Bojonegoro, Jawa Timur',
      'phone': '031-AJP-103',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '1.5 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Tuban',
      'city': 'Kab. Tuban',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Tuban No. 34, Kab. Tuban, Jawa Timur',
      'phone': '031-AJP-104',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '2.2 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Lamongan',
      'city': 'Kab. Lamongan',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Lamongan No. 35, Kab. Lamongan, Jawa Timur',
      'phone': '031-AJP-105',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '2.9 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Gresik',
      'city': 'Kab. Gresik',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Gresik No. 36, Kab. Gresik, Jawa Timur',
      'phone': '031-AJP-106',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '3.6 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Bangkalan',
      'city': 'Kab. Bangkalan',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Bangkalan No. 37, Kab. Bangkalan, Jawa Timur',
      'phone': '031-AJP-107',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '4.3 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Sampang',
      'city': 'Kab. Sampang',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Sampang No. 38, Kab. Sampang, Jawa Timur',
      'phone': '031-AJP-108',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.0 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Pamekasan',
      'city': 'Kab. Pamekasan',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Pamekasan No. 39, Kab. Pamekasan, Jawa Timur',
      'phone': '031-AJP-109',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '5.7 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Sumenep',
      'city': 'Kab. Sumenep',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Sumenep No. 40, Kab. Sumenep, Jawa Timur',
      'phone': '031-AJP-110',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '6.4 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Kediri',
      'city': 'Kota Kediri',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Kediri No. 41, Kota Kediri, Jawa Timur',
      'phone': '031-AJP-111',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.1 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Blitar',
      'city': 'Kota Blitar',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Blitar No. 42, Kota Blitar, Jawa Timur',
      'phone': '031-AJP-112',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '7.8 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Malang',
      'city': 'Kota Malang',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Malang No. 43, Kota Malang, Jawa Timur',
      'phone': '031-AJP-113',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '8.5 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Probolinggo',
      'city': 'Kota Probolinggo',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Probolinggo No. 44, Kota Probolinggo, Jawa Timur',
      'phone': '031-AJP-114',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '9.2 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Pasuruan',
      'city': 'Kota Pasuruan',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Pasuruan No. 45, Kota Pasuruan, Jawa Timur',
      'phone': '031-AJP-115',
      'hours': '07.00 - 22.00',
      'status': 'Buka',
      'distance': '9.9 km',
      'services': ['Dropoff', 'Packing'],
    },
    {
      'name': 'AJP Drop Point Mojokerto',
      'city': 'Kota Mojokerto',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Mojokerto No. 46, Kota Mojokerto, Jawa Timur',
      'phone': '031-AJP-116',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '10.6 km',
      'services': ['Pickup', 'Dropoff', 'Return'],
    },
    {
      'name': 'AJP Drop Point Madiun',
      'city': 'Kota Madiun',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Madiun No. 47, Kota Madiun, Jawa Timur',
      'phone': '031-AJP-117',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '11.3 km',
      'services': ['Pickup', 'Dropoff'],
    },
    {
      'name': 'AJP Drop Point Surabaya',
      'city': 'Kota Surabaya',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Surabaya No. 48, Kota Surabaya, Jawa Timur',
      'phone': '031-AJP-118',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '12.0 km',
      'services': ['Dropoff'],
    },
    {
      'name': 'AJP Drop Point Batu',
      'city': 'Kota Batu',
      'province': 'Jawa Timur',
      'address': 'Jl. Raya Batu No. 49, Kota Batu, Jawa Timur',
      'phone': '031-AJP-119',
      'hours': '08.00 - 21.00',
      'status': 'Buka',
      'distance': '0.8 km',
      'services': ['Dropoff'],
    }
  ];

  bool get isDarkMode => Theme.of(context).brightness == Brightness.dark;

  Color get backgroundColor =>
      isDarkMode ? const Color(0xFF0F1115) : const Color(0xFFF5F5F7);

  Color get primaryText =>
      isDarkMode ? Colors.white : const Color(0xFF1D1D1F);

  Color get secondaryText =>
      isDarkMode ? Colors.white70 : const Color(0xFF6E6E73);

  Color get accentColor => const Color(0xFFFF3B30);

  String get currentLanguageCode {
    return widget.tr('home') == 'Home' ? 'en' : 'id';
  }

  String tt(String id, String en) {
    return currentLanguageCode == 'en' ? en : id;
  }

  List<String> get provinces {
    final items = dropPoints
        .map((item) => item['province'] as String)
        .toSet()
        .toList()
      ..sort();

    return ['Semua', ...items];
  }

  List<Map<String, dynamic>> get filteredDropPoints {
    final query = searchController.text.trim().toLowerCase();

    return dropPoints.where((item) {
      final name = (item['name'] as String).toLowerCase();
      final city = (item['city'] as String).toLowerCase();
      final province = (item['province'] as String).toLowerCase();
      final address = (item['address'] as String).toLowerCase();
      final services = (item['services'] as List)
          .map((service) => service.toString().toLowerCase())
          .join(' ');

      final matchQuery = query.isEmpty ||
          name.contains(query) ||
          city.contains(query) ||
          province.contains(query) ||
          address.contains(query) ||
          services.contains(query);

      final matchProvince =
          selectedProvince == 'Semua' || item['province'] == selectedProvince;

      return matchQuery && matchProvince;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    searchController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              color: secondaryText,
              size: 21,
            ),
      suffixIcon: searchController.text.trim().isEmpty
          ? null
          : IconButton(
              onPressed: () => searchController.clear(),
              icon: Icon(
                Icons.close_rounded,
                color: secondaryText,
                size: 20,
              ),
            ),
      hintStyle: AppFonts.style(
        color: secondaryText.withOpacity(0.65),
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      filled: true,
      fillColor: isDarkMode
          ? Colors.white.withOpacity(0.065)
          : Colors.white.withOpacity(0.78),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
          width: 0.8,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: isDarkMode
              ? Colors.white.withOpacity(0.08)
              : Colors.black.withOpacity(0.06),
          width: 0.8,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide(
          color: accentColor.withOpacity(0.55),
          width: 1.1,
        ),
      ),
    );
  }

  Widget _glassCard({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    double radius = 28,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDarkMode
                  ? [
                      Colors.white.withOpacity(0.10),
                      Colors.white.withOpacity(0.045),
                      Colors.black.withOpacity(0.10),
                    ]
                  : [
                      Colors.white.withOpacity(0.86),
                      Colors.white.withOpacity(0.64),
                      Colors.white.withOpacity(0.40),
                    ],
            ),
            border: Border.all(
              color: isDarkMode
                  ? Colors.white.withOpacity(0.11)
                  : Colors.white.withOpacity(0.88),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withOpacity(0.18)
                    : Colors.black.withOpacity(0.045),
                blurRadius: 24,
                spreadRadius: -12,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 16),
      child: Row(
        children: [
          _HoverMiniButton(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(isDarkMode ? 0.16 : 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: accentColor.withOpacity(isDarkMode ? 0.24 : 0.18),
                  width: 0.9,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(isDarkMode ? 0.10 : 0.08),
                    blurRadius: 16,
                    spreadRadius: -8,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: accentColor,
                size: 26,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Drop Point',
              style: AppFonts.style(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.8,
                color: primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(isDarkMode ? 0.22 : 0.13),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: Color(0xFFFF3B30),
              size: 31,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tt('Drop Point Pulau Jawa', 'Java Island Drop Points'),
                  style: AppFonts.style(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.55,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tt(
                    'Cari lokasi dropoff AJP Access di kabupaten/kota Pulau Jawa.',
                    'Search AJP Access dropoff locations across Java.',
                  ),
                  style: AppFonts.style(
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: searchController,
            textInputAction: TextInputAction.search,
            style: AppFonts.style(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: primaryText,
            ),
            decoration: _inputDecoration(
              hint: tt(
                'Cari kota, provinsi, alamat, atau layanan',
                'Search city, province, address, or service',
              ),
              icon: Icons.search_rounded,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              itemCount: provinces.length,
              separatorBuilder: (_, __) => const SizedBox(width: 9),
              itemBuilder: (context, index) {
                final province = provinces[index];
                final selected = selectedProvince == province;

                return _filterChip(
                  label: province,
                  selected: selected,
                  onTap: () {
                    setState(() {
                      selectedProvince = province;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return _HoverMiniButton(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withOpacity(isDarkMode ? 0.24 : 0.13)
              : isDarkMode
                  ? Colors.white.withOpacity(0.055)
                  : Colors.white.withOpacity(0.66),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? accentColor.withOpacity(0.42)
                : isDarkMode
                    ? Colors.white.withOpacity(0.07)
                    : Colors.white.withOpacity(0.82),
          ),
        ),
        child: Text(
          label == 'Semua' ? tt('Semua', 'All') : label,
          style: AppFonts.style(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
            color: selected ? primaryText : secondaryText,
          ),
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: _statItem(
              value: '${filteredDropPoints.length}',
              label: tt('Lokasi ditemukan', 'Locations found'),
              icon: Icons.storefront_rounded,
            ),
          ),
          _statDivider(),
          Expanded(
            child: _statItem(
              value: '${dropPoints.length}',
              label: tt('Total Pulau Jawa', 'Java total'),
              icon: Icons.map_rounded,
            ),
          ),
          _statDivider(),
          Expanded(
            child: _statItem(
              value: '08-21',
              label: tt('Jam layanan', 'Service hours'),
              icon: Icons.schedule_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statDivider() {
    return Container(
      width: 1,
      height: 44,
      color: isDarkMode
          ? Colors.white.withOpacity(0.08)
          : Colors.black.withOpacity(0.05),
    );
  }

  Widget _statItem({
    required String value,
    required String label,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, color: accentColor, size: 21),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppFonts.style(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppFonts.style(
            fontSize: 11.5,
            height: 1.18,
            fontWeight: FontWeight.w600,
            color: secondaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildDropPointList() {
    final items = filteredDropPoints;

    if (items.isEmpty) {
      return _glassCard(
        radius: 30,
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Icon(Icons.search_off_rounded, color: secondaryText, size: 40),
            const SizedBox(height: 12),
            Text(
              tt('Drop point tidak ditemukan', 'Drop point not found'),
              style: AppFonts.style(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              tt(
                'Coba cari nama kota atau provinsi lain.',
                'Try searching another city or province.',
              ),
              textAlign: TextAlign.center,
              style: AppFonts.style(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: secondaryText,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: List.generate(items.length, (index) {
        final item = items[index];

        return Padding(
          padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 12),
          child: _dropPointCard(item),
        );
      }),
    );
  }

  Widget _dropPointCard(Map<String, dynamic> item) {
    final services = (item['services'] as List).cast<String>();

    return _glassCard(
      radius: 30,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(isDarkMode ? 0.20 : 0.11),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Color(0xFFFF3B30),
                  size: 27,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['name'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.style(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.25,
                        color: primaryText,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${item['city']} • ${item['province']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.style(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.06)
                      : Colors.white.withOpacity(0.72),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.07)
                        : Colors.white.withOpacity(0.86),
                  ),
                ),
                child: Text(
                  item['distance'] as String,
                  style: AppFonts.style(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            item['address'] as String,
            style: AppFonts.style(
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w600,
              color: secondaryText,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.circle_rounded, size: 9, color: Color(0xFF34C759)),
              const SizedBox(width: 7),
              Text(
                '${item['status']} • ${item['hours']}',
                style: AppFonts.style(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: secondaryText,
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.phone_outlined, size: 15, color: secondaryText),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  item['phone'] as String,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.style(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: secondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: services.map(_serviceTag).toList(),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _actionButton(
                  label: tt('Salin Alamat', 'Copy Address'),
                  icon: Icons.copy_rounded,
                  filled: false,
                  onTap: () {
                    Clipboard.setData(
                      ClipboardData(text: item['address'] as String),
                    );

                    AppNotification.show(
                      context,
                      message: tt(
                        'Alamat berhasil disalin',
                        'Address copied successfully',
                      ),
                      isSuccess: true,
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _actionButton(
                  label: tt('Pilih Lokasi', 'Select Location'),
                  icon: Icons.check_circle_outline_rounded,
                  filled: true,
                  onTap: () {
                    AppNotification.show(
                      context,
                      message: tt(
                        'Drop point dipilih',
                        'Drop point selected',
                      ),
                      isSuccess: true,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _serviceTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withOpacity(0.055)
            : const Color(0xFFF2F2F7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withOpacity(0.06)
              : Colors.black.withOpacity(0.035),
        ),
      ),
      child: Text(
        label,
        style: AppFonts.style(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: primaryText,
        ),
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required bool filled,
    required VoidCallback onTap,
  }) {
    return _HoverMiniButton(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: filled ? accentColor : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: filled
                ? accentColor
                : isDarkMode
                    ? Colors.white.withOpacity(0.16)
                    : Colors.black.withOpacity(0.10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: filled ? Colors.white : primaryText),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.style(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: filled ? Colors.white : primaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 34),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildHeroCard(),
              const SizedBox(height: 12),
              _buildSearchCard(),
              const SizedBox(height: 12),
              _buildStatsCard(),
              const SizedBox(height: 22),
              Text(
                tt(
                  '${filteredDropPoints.length} lokasi ditemukan',
                  '${filteredDropPoints.length} locations found',
                ),
                style: AppFonts.style(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.35,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 12),
              _buildDropPointList(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HoverMiniButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _HoverMiniButton({
    required this.child,
    required this.onTap,
  });

  @override
  State<_HoverMiniButton> createState() => _HoverMiniButtonState();
}

class _HoverMiniButtonState extends State<_HoverMiniButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final scale = _isPressed
        ? 0.96
        : _isHovered
            ? 1.04
            : 1.0;

    return MouseRegion(
      cursor: widget.onTap == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      onEnter: (_) {
        if (widget.onTap == null) return;
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (widget.onTap == null) return;
        setState(() {
          _isHovered = false;
          _isPressed = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _isPressed = true),
        onTapUp: widget.onTap == null
            ? null
            : (_) => setState(() => _isPressed = false),
        onTapCancel: widget.onTap == null
            ? null
            : () => setState(() => _isPressed = false),
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
