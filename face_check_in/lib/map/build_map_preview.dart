// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:face_checkin_library/map/dialog_map_preview.dart';
import 'package:face_checkin_library/model/location/attendance_location.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class BuildMapPreview extends StatefulWidget {
  final Position currentPosition;
  final listCompanyPosition;
  final pos;

  const BuildMapPreview({
    super.key,
    required this.currentPosition,
    required this.listCompanyPosition,
    required this.pos,
  });

  @override
  State<BuildMapPreview> createState() => _BuildMapPreviewState();
}

class _BuildMapPreviewState extends State<BuildMapPreview> {
  late final MapController _mapController;
  late Position _currentPosition;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  Widget build(BuildContext context) {
    final companyPoints = widget.listCompanyPosition.whereType<AttendanceLocation>().toList();

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(widget.pos.latitude, widget.pos.longitude),
            initialZoom: 15.0,
            minZoom: 8,
            maxZoom: 18,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://mt1.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
              userAgentPackageName: 'com.thinhcuong.mythinhcuong',
            ),
            // Vòng tròn khu vực công ty
            CircleLayer(
              circles:
                  companyPoints
                      .map<CircleMarker>(
                        (e) => CircleMarker(
                          point: LatLng(e.lat, e.long),
                          radius: (e.epsilon).toDouble(),
                          useRadiusInMeter: true,
                          color: Colors.blue.withOpacity(0.15),
                          borderStrokeWidth: 2,
                          borderColor: Colors.blue.withOpacity(0.5),
                        ),
                      )
                      .toList(),
            ),
            // Marker Layer
            MarkerLayer(
              markers: [
                // Vị trí hiện tại (màu đỏ nổi bật)
                Marker(
                  point: LatLng(widget.pos.latitude, widget.pos.longitude),
                  width: 30,
                  height: 30,
                  alignment: Alignment.center,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [Colors.red.shade400, Colors.red.shade700]),
                      boxShadow: [
                        BoxShadow(color: Colors.red.withOpacity(0.5), blurRadius: 8, offset: const Offset(0, 3)),
                      ],
                    ),
                    child: const Icon(Icons.my_location, color: Colors.white, size: 18),
                  ),
                ),

                // Các vị trí công ty (màu xanh blue)
                ...companyPoints.map((e) {
                  return Marker(
                    point: LatLng(e.lat, e.long),
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Vòng tròn ngoài
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.withOpacity(0.2),
                            border: Border.all(color: Colors.blue.withOpacity(0.4), width: 2),
                          ),
                        ),
                        // Vòng tròn giữa
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.withOpacity(0.3),
                            border: Border.all(color: Colors.blue.withOpacity(0.6), width: 1),
                          ),
                        ),
                        // Icon chính ở giữa
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.blue.shade700]),
                            boxShadow: [
                              BoxShadow(color: Colors.blue.withOpacity(0.5), blurRadius: 8, offset: const Offset(0, 2)),
                            ],
                          ),
                          child: const Icon(Icons.business, color: Colors.white, size: 12),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ],
        ),

        // Nút refresh (màu xanh blue)
        Positioned(
          top: 8,
          right: 8,
          child: GestureDetector(
            onTap: _refreshCurrentLocation,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.blue.shade600]),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: const Icon(Icons.my_location, size: 18, color: Colors.white),
            ),
          ),
        ),

        // Nút mở dialog map (màu xanh blue)
        Positioned(
          top: 56,
          right: 8,
          child: GestureDetector(
            onTap: () => _openMapDialog(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.blue.shade600]),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: const Icon(Icons.zoom_out_map, size: 18, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  void _refreshCurrentLocation() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

      setState(() {
        _currentPosition = position;
      });

      _mapController.move(LatLng(position.latitude, position.longitude), 15.0);
    } catch (e) {
      print('Error refreshing location: $e');
    }
  }

  void _openMapDialog(BuildContext context) {
    showMapDialog(
      context,
      currentPosition: widget.currentPosition,
      listCompanyPosition: widget.listCompanyPosition,
      pos: widget.pos,
    );
  }
}
