import 'package:flutter/material.dart';

import '../services/realtime_unit_service.dart';

class SeedRealtimeUnitsScreen extends StatefulWidget {
  const SeedRealtimeUnitsScreen({super.key});

  @override
  State<SeedRealtimeUnitsScreen> createState() =>
      _SeedRealtimeUnitsScreenState();
}

class _SeedRealtimeUnitsScreenState extends State<SeedRealtimeUnitsScreen> {
  bool _isLoading = false;
  String _message = 'Belum ada proses seed.';

  Future<void> _seedUnits({bool overwrite = false}) async {
    setState(() {
      _isLoading = true;
      _message = 'Mengirim data unit ke Realtime Database...';
    });

    try {
      final total = await RealtimeUnitService.seedJavaCityUnits(
        overwrite: overwrite,
      );

      if (!mounted) return;
      setState(() {
        _message = overwrite
            ? 'Seed ulang selesai. $total data unit ditulis.'
            : 'Seed selesai. $total data unit baru ditulis.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _message = 'Seed gagal: $e';
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Seed Unit Realtime')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Gunakan halaman ini sekali saja untuk membuat data unit dan driver per kota/kabupaten Pulau Jawa di Firebase Realtime Database.',
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _isLoading ? null : () => _seedUnits(),
              child: Text(_isLoading ? 'Memproses...' : 'Seed Unit Pulau Jawa'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _isLoading ? null : () => _seedUnits(overwrite: true),
              child: const Text('Seed Ulang / Overwrite'),
            ),
            const SizedBox(height: 18),
            Text(_message),
          ],
        ),
      ),
    );
  }
}
