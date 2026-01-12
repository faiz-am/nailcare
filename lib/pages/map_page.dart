import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/salon.dart';
import '../services/location_service.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final Completer<GoogleMapController> _controller = Completer();
  LatLng? userLocation;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initMap();
  }

  Future<void> _initMap() async {
    try {
      final position = await LocationService.getCurrentPosition();

      userLocation = LatLng(position.latitude, position.longitude);

      _addUserMarker();
      _addSalonMarkers();

      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void _addUserMarker() {
    _markers.add(
      Marker(
        markerId: const MarkerId("user"),
        position: userLocation!,
        infoWindow: const InfoWindow(title: "Lokasi Anda"),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueAzure,
        ),
      ),
    );
  }

  void _addSalonMarkers() {
    final List<Salon> salons = [
      Salon(
        name: "Pink Nail Studio",
        lat: userLocation!.latitude + 0.002,
        lng: userLocation!.longitude + 0.001,
      ),
      Salon(
        name: "Luxury Nail Bar",
        lat: userLocation!.latitude - 0.001,
        lng: userLocation!.longitude - 0.002,
      ),
    ];

    for (final salon in salons) {
      _markers.add(
        Marker(
          markerId: MarkerId(salon.name),
          position: LatLng(salon.lat, salon.lng),
          infoWindow: InfoWindow(
            title: salon.name,
            snippet: "Salon Kecantikan Kuku",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Salon Terdekat"),
        centerTitle: true,
      ),
      body: userLocation == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: userLocation!,
                zoom: 15,
              ),
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              markers: _markers,
              onMapCreated: (controller) {
                _controller.complete(controller);
              },
            ),
    );
  }
}
