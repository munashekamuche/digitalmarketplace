import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';

class AppMapPoint {
  const AppMapPoint({
    required this.latitude,
    required this.longitude,
    this.label,
    this.color = AppColors.primary,
    this.icon = Icons.location_on,
  });

  final double latitude;
  final double longitude;
  final String? label;
  final Color color;
  final IconData icon;
}

class AppMap extends StatelessWidget {
  const AppMap({
    super.key,
    this.centerLat = AppConstants.defaultLatitude,
    this.centerLng = AppConstants.defaultLongitude,
    this.points = const [],
    this.label,
    this.height = 220,
    this.zoom = 11,
  });

  final double centerLat;
  final double centerLng;
  final List<AppMapPoint> points;
  final String? label;
  final double height;
  final double zoom;

  Future<void> _openExternal() async {
    final uri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=$centerLat&mlon=$centerLng#map=14/$centerLat/$centerLng',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = LatLng(centerLat, centerLng);

    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: zoom,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.agrimarket.agrimarket',
                ),
                MarkerLayer(
                  markers: points.map((p) {
                    return Marker(
                      point: LatLng(p.latitude, p.longitude),
                      width: 48,
                      height: 48,
                      child: Icon(p.icon, color: p.color, size: 36),
                    );
                  }).toList(),
                ),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                child: IconButton(
                  tooltip: 'Open in maps',
                  icon: const Icon(Icons.open_in_new, size: 18),
                  onPressed: _openExternal,
                ),
              ),
            ),
            if (label != null)
              Positioned(
                bottom: 10,
                left: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.gps_fixed, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          label!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
