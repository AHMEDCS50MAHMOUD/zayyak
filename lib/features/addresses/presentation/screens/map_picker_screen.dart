import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:zayyak/core/services/location_service.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/shared/widgets/primary_button.dart';

/// Full-screen map: the pin stays in the middle and the customer moves the
/// map under it. Pops with the chosen [LatLng] (or null when cancelled).
///
/// Map tiles: OpenStreetMap (no API key). Fine for development and light use;
/// heavy production traffic needs a paid tile provider (OSM usage policy).
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({this.initialLat, this.initialLng, super.key});

  final double? initialLat;
  final double? initialLng;

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  // Zagazig, Sharqia: only used when there is no saved point and no GPS yet.
  static const _fallbackCenter = LatLng(30.5877, 31.5020);

  final _controller = MapController();
  late final ValueNotifier<LatLng> _center;
  bool _locating = false;

  bool get _hasInitial => widget.initialLat != null && widget.initialLng != null;

  @override
  void initState() {
    super.initState();
    _center = ValueNotifier(
      _hasInitial
          ? LatLng(widget.initialLat!, widget.initialLng!)
          : _fallbackCenter,
    );
    // No saved point: try to start from where the customer actually is.
    if (!_hasInitial) {
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _goToMyLocation(silent: true));
    }
  }

  @override
  void dispose() {
    _center.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _goToMyLocation({bool silent = false}) async {
    setState(() => _locating = true);
    try {
      final position = await LocationService.currentPosition();
      final target = LatLng(position.latitude, position.longitude);
      _controller.move(target, 17);
      _center.value = target;
    } on LocationException catch (e) {
      if (!silent && mounted) _toast(e.message);
    } catch (_) {
      if (!silent && mounted) _toast('تعذر تحديد موقعك. حاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('اختر موقع التوصيل'),
        backgroundColor: AppColors.cream,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: MapOptions(
              initialCenter: _center.value,
              initialZoom: _hasInitial ? 17 : 14,
              minZoom: 5,
              maxZoom: 19,
              onPositionChanged: (camera, hasGesture) {
                _center.value = camera.center;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.zayyak.zayyak',
              ),
              const SimpleAttributionWidget(
                source: Text('© OpenStreetMap contributors'),
              ),
            ],
          ),

          // The pin: its tip sits exactly on the centre of the map.
          const IgnorePointer(
            child: Center(
              child: Padding(
                padding: EdgeInsets.only(bottom: 48),
                child: Icon(
                  Icons.location_on_rounded,
                  size: 48,
                  color: AppColors.error,
                ),
              ),
            ),
          ),

          // My location
          Positioned(
            right: AppSpacing.md,
            bottom: 150,
            child: FloatingActionButton.small(
              heroTag: 'my_location',
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.charcoal,
              onPressed: _locating ? null : () => _goToMyLocation(),
              child: _locating
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.taupe,
                      ),
                    )
                  : const Icon(Icons.my_location_rounded),
            ),
          ),

          // Confirm
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                MediaQuery.of(context).padding.bottom + AppSpacing.md,
              ),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(
                  top: BorderSide(color: AppColors.divider, width: .8),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'حرّك الخريطة لتضع الدبوس على باب المكان بالظبط',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 13,
                      color: AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ValueListenableBuilder<LatLng>(
                    valueListenable: _center,
                    builder: (context, point, _) => Text(
                      '${point.latitude.toStringAsFixed(5)}, '
                      '${point.longitude.toStringAsFixed(5)}',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontFamily: AppFonts.family,
                        fontSize: 12,
                        color: AppColors.lightText,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'تأكيد الموقع',
                    onPressed: () => Navigator.pop(context, _center.value),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
