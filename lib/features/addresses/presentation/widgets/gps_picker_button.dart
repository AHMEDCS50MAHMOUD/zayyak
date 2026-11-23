import 'package:flutter/material.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_spacing.dart';

/// Button that triggers GPS location fetch.
/// Uses geolocator package. Add to pubspec:
///   geolocator: ^13.0.0
class GpsPickerButton extends StatefulWidget {
  const GpsPickerButton({
    required this.lat,
    required this.lng,
    required this.onLocationPicked,
    super.key,
  });

  final double? lat;
  final double? lng;
  final void Function(double lat, double lng) onLocationPicked;

  @override
  State<GpsPickerButton> createState() => _GpsPickerButtonState();
}

class _GpsPickerButtonState extends State<GpsPickerButton> {
  bool _loading = false;

  Future<void> _pick() async {
    setState(() => _loading = true);
    try {
      // Dynamic import to avoid hard dependency at compile-time
      // Replace with: import 'package:geolocator/geolocator.dart';
      // when the package is added.
      final pos = await _getCurrentPosition();
      widget.onLocationPicked(pos.$1, pos.$2);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تحديد الموقع: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Returns (lat, lng) using geolocator.
  /// If geolocator is not yet added, this throws clearly.
  Future<(double, double)> _getCurrentPosition() async {
    // --- REAL IMPLEMENTATION (uncomment after adding geolocator) ---
    // bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    // if (!serviceEnabled) throw Exception('خدمة الموقع معطّلة');
    //
    // LocationPermission permission = await Geolocator.checkPermission();
    // if (permission == LocationPermission.denied) {
    //   permission = await Geolocator.requestPermission();
    //   if (permission == LocationPermission.denied) {
    //     throw Exception('لم يتم منح إذن الموقع');
    //   }
    // }
    // if (permission == LocationPermission.deniedForever) {
    //   throw Exception('إذن الموقع محظور. افتح الإعدادات لتفعيله');
    // }
    // final position = await Geolocator.getCurrentPosition(
    //   desiredAccuracy: LocationAccuracy.high,
    // );
    // return (position.latitude, position.longitude);
    // ----------------------------------------------------------------
    throw UnimplementedError(
      'أضف حزمة geolocator في pubspec.yaml ثم فكّ تعليق الكود أعلاه',
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasLocation = widget.lat != null && widget.lng != null;

    return GestureDetector(
      onTap: _loading ? null : _pick,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: hasLocation
              ? AppColors.success.withValues(alpha: 0.08)
              : AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: hasLocation ? AppColors.success : AppColors.border,
            width: hasLocation ? 1.5 : .8,
          ),
        ),
        child: Row(
          children: [
            Icon(
              hasLocation
                  ? Icons.my_location_rounded
                  : Icons.location_searching_rounded,
              color: hasLocation ? AppColors.success : AppColors.mutedText,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hasLocation ? 'تم تحديد الموقع GPS' : 'تحديد موقعي تلقائياً',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: hasLocation
                          ? AppColors.success
                          : AppColors.charcoal,
                    ),
                  ),
                  Text(
                    hasLocation
                        ? '${widget.lat!.toStringAsFixed(5)}, '
                            '${widget.lng!.toStringAsFixed(5)}'
                        : 'اختياري — يساعد في توصيل أدق',
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            if (_loading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.taupe,
                ),
              )
            else if (hasLocation)
              GestureDetector(
                onTap: () => widget.onLocationPicked(0, 0),
                child: const Icon(
                  Icons.close_rounded,
                  color: AppColors.mutedText,
                  size: 18,
                ),
              )
            else
              const Icon(
                Icons.chevron_left_rounded,
                color: AppColors.mutedText,
              ),
          ],
        ),
      ),
    );
  }
}
