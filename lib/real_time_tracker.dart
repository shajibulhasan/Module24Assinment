import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class RealTimeTracker extends StatefulWidget {
  const RealTimeTracker({super.key});

  @override
  State<RealTimeTracker> createState() => _RealTimeTrackerState();
}

class _RealTimeTrackerState extends State<RealTimeTracker> {
  GoogleMapController? mapController;

  LatLng? currentLatLng;
  LatLng? previousLatLng;

  Set<Marker> markers = {};
  Set<Polyline> polylines = {};

  List<LatLng> polylinePoints = [];

  Timer? locationTimer;

  @override
  void initState() {
    super.initState();
    requestPermission();
  }

  Future<void> requestPermission() async {
    var status = await Permission.location.request();

    if (status.isGranted) {
      getInitialLocation();

      locationTimer = Timer.periodic(
        const Duration(seconds: 10),
            (timer) => updateLocation(),
      );
    }
  }

  Future<void> getInitialLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    currentLatLng = LatLng(position.latitude, position.longitude);

    polylinePoints.add(currentLatLng!);

    updateMarker();
    animateCamera();
  }

  Future<void> updateLocation() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    previousLatLng = currentLatLng;
    currentLatLng = LatLng(position.latitude, position.longitude);

    polylinePoints.add(currentLatLng!);

    updateMarker();
    updatePolyline();
    animateCamera();
  }

  void animateCamera() {
    if (mapController != null && currentLatLng != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: currentLatLng!,
            zoom: 17,
          ),
        ),
      );
    }
  }

  void updateMarker() {
    if (currentLatLng == null) return;

    markers.clear();

    markers.add(
      Marker(
        markerId: const MarkerId("currentLocation"),
        position: currentLatLng!,
        infoWindow: InfoWindow(
          title: "My current location",
          snippet:
          "${currentLatLng!.latitude}, ${currentLatLng!.longitude}",
        ),
      ),
    );

    setState(() {});
  }

  void updatePolyline() {
    polylines.clear();

    polylines.add(
      Polyline(
        polylineId: const PolylineId("tracking"),
        points: polylinePoints,
        width: 5,
        color: Colors.blue,
      ),
    );

    setState(() {});
  }

  @override
  void dispose() {
    locationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Real-Time Location Tracker"),
      ),
      body: currentLatLng == null
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        initialCameraPosition: CameraPosition(
          target: currentLatLng!,
          zoom: 17,
        ),
        onMapCreated: (controller) {
          mapController = controller;
        },
        markers: markers,
        polylines: polylines,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
      ),
    );
  }
}
