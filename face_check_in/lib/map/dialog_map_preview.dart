import 'package:face_checkin_library/config/style/app_colors.dart';
import 'package:face_checkin_library/model/location/attendance_location.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class DialogMapPreview extends StatefulWidget {
  Position currentPosition;
  final List listCompanyPosition;
  final Position pos;

  DialogMapPreview({super.key, required this.currentPosition, required this.listCompanyPosition, required this.pos});

  @override
  State<DialogMapPreview> createState() => _MapDialogState();
}

class _MapDialogState extends State<DialogMapPreview> with SingleTickerProviderStateMixin {
  late final MapController _mapController;
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  bool _isRefreshing = false;
  String? _errorMessage;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    _animationController = AnimationController(duration: const Duration(milliseconds: 400), vsync: this);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic));

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final companyPoints = widget.listCompanyPosition.whereType<AttendanceLocation>().toList();
    final screenHeight = MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: () => _closeDialog(),
      child: Container(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: () {}, // Prevent closing when tapping on dialog
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: _slideAnimation,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                height: _isExpanded ? screenHeight * 0.9 : screenHeight * 0.65,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, -5)),
                  ],
                ),
                child: Column(
                  children: [
                    _buildHeader(),
                    if (_errorMessage != null) _buildErrorBanner(),
                    Expanded(child: _buildMapContent(companyPoints)),
                    _buildBottomInfo(companyPoints),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          GestureDetector(
            onVerticalDragUpdate: (details) {
              if (details.primaryDelta! > 10) {
                _closeDialog();
              } else if (details.primaryDelta! < -10) {
                setState(() => _isExpanded = true);
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
          // Title and close button
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 16),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bản đồ vị trí',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 2),
                      Text('Vị trí hiện tại và điểm chấm công', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _closeDialog(),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 24),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: Colors.orange.shade50,
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700),
          const SizedBox(width: 12),
          Expanded(child: Text(_errorMessage!, style: TextStyle(color: Colors.orange.shade900, fontSize: 13))),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            color: Colors.orange.shade700,
            onPressed: () => setState(() => _errorMessage = null),
          ),
        ],
      ),
    );
  }

  Widget _buildMapContent(List<AttendanceLocation> companyPoints) {
    return Stack(
      children: [
        // Map
        ClipRRect(
          borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
          child: FlutterMap(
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
              // Circle Layer
              CircleLayer(
                circles:
                    companyPoints
                        .map(
                          (e) => CircleMarker(
                            point: LatLng(e.lat, e.long),
                            radius: e.epsilon.toDouble(),
                            useRadiusInMeter: true,
                            color: Colors.blue.withOpacity(0.15),
                            borderStrokeWidth: 2,
                            borderColor: Colors.blue.withOpacity(0.6),
                          ),
                        )
                        .toList(),
              ),
              // Marker Layer
              MarkerLayer(
                markers: [
                  // Current position marker
                  Marker(
                    point: LatLng(widget.pos.latitude, widget.pos.longitude),
                    width: 50,
                    height: 70,
                    alignment: Alignment.topCenter,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Text(
                            'Bạn',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.person, color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  ),
                  // Company markers
                  ...companyPoints.asMap().entries.map((entry) {
                    final index = entry.key;
                    final e = entry.value;
                    return Marker(
                      point: LatLng(e.lat, e.long),
                      width: 50,
                      height: 70,
                      alignment: Alignment.topCenter,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              'VP ${index + 1}',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.business, color: Colors.white, size: 18),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),
        ),

        // Control buttons
        Positioned(
          top: 16,
          right: 16,
          child: Column(
            children: [
              _buildControlButton(
                icon: _isRefreshing ? null : Icons.my_location_rounded,
                onTap: _refreshCurrentLocation,
                isLoading: _isRefreshing,
                tooltip: 'Vị trí hiện tại',
              ),
              const SizedBox(height: 8),
              _buildControlButton(icon: Icons.fit_screen_rounded, onTap: _zoomToFitAll, tooltip: 'Xem tất cả'),
              const SizedBox(height: 8),
              _buildControlButton(
                icon: _isExpanded ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                tooltip: _isExpanded ? 'Thu nhỏ' : 'Toàn màn hình',
              ),
            ],
          ),
        ),

        // Legend
        Positioned(
          bottom: 16,
          left: 16,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildLegendItem(color: Colors.red, icon: Icons.person, label: 'Vị trí của bạn'),
                const SizedBox(height: 8),
                _buildLegendItem(color: Colors.blue, icon: Icons.business, label: 'Văn phòng'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({IconData? icon, required VoidCallback onTap, bool isLoading = false, String? tooltip}) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.2),
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            child:
                isLoading
                    ? const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                        ),
                      ),
                    )
                    : Icon(icon, color: Colors.black87, size: 24),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required IconData icon, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
      ],
    );
  }

  Widget _buildBottomInfo(List<AttendanceLocation> companyPoints) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(top: BorderSide(color: Colors.grey.shade200, width: 1)),
      ),
      child: Row(
        children: [
          _buildInfoChip(
            icon: Icons.location_on_outlined,
            label: 'Văn phòng',
            value: '${companyPoints.length}',
            color: Colors.blue,
          ),
          const SizedBox(width: 12),
          _buildInfoChip(
            icon: Icons.my_location_outlined,
            label: 'Tọa độ',
            value: '${widget.pos.latitude.toStringAsFixed(4)}, ${widget.pos.longitude.toStringAsFixed(4)}',
            color: Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label, required String value, required Color color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _closeDialog() async {
    await _animationController.reverse();
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _refreshCurrentLocation() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
      _errorMessage = null;
    });

    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final newPermission = await Geolocator.requestPermission();
        if (newPermission == LocationPermission.denied || newPermission == LocationPermission.deniedForever) {
          throw Exception('Quyền truy cập vị trí bị từ chối');
        }
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      widget.currentPosition = position;

      _mapController.move(LatLng(position.latitude, position.longitude), 15.0);

      // Show success feedback
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [Icon(Icons.check_circle, color: Colors.white), SizedBox(width: 8), Text('Đã cập nhật vị trí')],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Không thể cập nhật vị trí: ${e.toString()}';
      });
    } finally {
      setState(() => _isRefreshing = false);
    }
  }

  void _zoomToFitAll() {
    final companyPoints = widget.listCompanyPosition.whereType<AttendanceLocation>().toList();

    if (companyPoints.isEmpty) {
      _mapController.move(LatLng(widget.pos.latitude, widget.pos.longitude), 15.0);
      return;
    }

    List<LatLng> points = [
      LatLng(widget.pos.latitude, widget.pos.longitude),
      ...companyPoints.map((e) => LatLng(e.lat, e.long)),
    ];

    if (points.length == 1) {
      _mapController.move(points.first, 15.0);
      return;
    }

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (var point in points) {
      minLat = minLat > point.latitude ? point.latitude : minLat;
      maxLat = maxLat < point.latitude ? point.latitude : maxLat;
      minLng = minLng > point.longitude ? point.longitude : minLng;
      maxLng = maxLng < point.longitude ? point.longitude : maxLng;
    }

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(LatLng(minLat, minLng), LatLng(maxLat, maxLng)),
        padding: const EdgeInsets.all(80),
      ),
    );
  }
}

// Function to show dialog
void showMapDialog(
  BuildContext context, {
  required Position currentPosition,
  required List listCompanyPosition,
  required Position pos,
}) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withOpacity(0.6),
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, animation, secondaryAnimation) {
      return DialogMapPreview(currentPosition: currentPosition, listCompanyPosition: listCompanyPosition, pos: pos);
    },
  );
}
