import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPS Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const GpsTrackerPage(),
    );
  }
}

class GpsTrackerPage extends StatefulWidget {
  const GpsTrackerPage({super.key});

  @override
  State<GpsTrackerPage> createState() => _GpsTrackerPageState();
}

class _GpsTrackerPageState extends State<GpsTrackerPage> {
  Position? _position;
  StreamSubscription<Position>? _stream;

  @override
  void initState() {
    super.initState();
    _startLiveTracking();
  }

  Future<void> _startLiveTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) return;

    const settings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 1, // updates every 1 meter movement
    );

    _stream = Geolocator.getPositionStream(
      locationSettings: settings,
    ).listen((Position pos) {
      setState(() {
        _position = pos;
      });
    });
  }

  Future<void> _manualRefresh() async {
    Position pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.bestForNavigation,
    );

    setState(() {
      _position = pos;
    });
  }

  @override
  void dispose() {
    _stream?.cancel();
    super.dispose();
  }

  Widget infoTile(String label, String value) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pos = _position;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live GPS Tracker'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _manualRefresh,
          )
        ],
      ),

      body: RefreshIndicator(
        onRefresh: _manualRefresh,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (pos == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(50),
                  child: CircularProgressIndicator(),
                ),
              )
            else ...[
              infoTile('Latitude', pos.latitude.toStringAsFixed(6)),
              infoTile('Longitude', pos.longitude.toStringAsFixed(6)),
              infoTile('Accuracy', '${pos.accuracy.toStringAsFixed(2)} m'),
              infoTile('Altitude', '${pos.altitude.toStringAsFixed(2)} m'),
              infoTile('Speed', '${(pos.speed * 3.6).toStringAsFixed(2)} km/h'),
              infoTile('Heading', '${pos.heading.toStringAsFixed(2)}°'),
              infoTile(
                'Timestamp',
                pos.timestamp?.toLocal().toString() ?? 'N/A',
              ),
            ]
          ],
        ),
      ),
    );
  }
}