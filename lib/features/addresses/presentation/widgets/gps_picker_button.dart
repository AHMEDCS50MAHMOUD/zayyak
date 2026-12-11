import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/addresses/presentation/screens/map_picker_screen.dart';

/// Opens the map picker and reports the chosen point.
class GpsPickerButton extends StatelessWidget {
  const GpsPickerButton({
    required this.lat,
    required this.lng,
    required this.onLocationPicked,
    required this.onCleared,
    super.key,
  });

  final double? lat;
  final double? lng;
  final void Function(double lat, double lng) onLocationPicked;
  final VoidCallback onCleared;

  bool get _hasLocation => lat != null && lng != null;

  Future<void> _open(BuildContext context) async {
    final result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => MapPickerScreen(initialLat: lat, initialLng: lng),
      ),
    );
    if (result != null) onLocationPicked(result.latitude, result.longitude);
  }

  @override
  Widget build(BuildContext context) {
    final color = _hasLocation ? AppColors.success : AppColors.mutedText;

    return InkWell(
      onTap: () => _open(context),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: _hasLocation
              ? AppColors.success.withValues(alpha: 0.08)
              : AppColors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: _hasLocation ? AppColors.success : AppColors.border,
            width: _hasLocation ? 1.5 : .8,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _hasLocation
                  ? Icons.location_on_rounded
                  : Icons.add_location_alt_outlined,
              color: color,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _hasLocation
                        ? 'تم تحديد الموقع على الخريطة'
                        : 'حدّد موقعك على الخريطة',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _hasLocation
                          ? AppColors.success
                          : AppColors.charcoal,
                    ),
                  ),
                  Text(
                    _hasLocation
                        ? '${lat!.toStringAsFixed(5)}, ${lng!.toStringAsFixed(5)}'
                        : 'اختياري، ويساعد المندوب يوصلك أسرع',
                    textDirection:
                        _hasLocation ? TextDirection.ltr : null,
                    style: const TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 11,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
            if (_hasLocation)
              IconButton(
                tooltip: 'إزالة الموقع',
                icon: const Icon(Icons.close_rounded, size: 18),
                color: AppColors.mutedText,
                onPressed: onCleared,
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
