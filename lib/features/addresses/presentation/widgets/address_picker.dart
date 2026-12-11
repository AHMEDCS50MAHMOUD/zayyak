import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/addresses/domain/entities/customer_address.dart';
import 'package:zayyak/features/addresses/presentation/providers/addresses_providers.dart';
import 'package:zayyak/features/addresses/presentation/widgets/address_tile.dart';

/// Used in Checkout to let the customer pick a saved address.
/// Returns the selected address via [onSelected].
class AddressPicker extends ConsumerStatefulWidget {
  const AddressPicker({required this.onSelected, this.selectedId, super.key});

  final String? selectedId;
  final ValueChanged<CustomerAddress?> onSelected;

  @override
  ConsumerState<AddressPicker> createState() => _AddressPickerState();
}

class _AddressPickerState extends ConsumerState<AddressPicker> {
  late String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.selectedId;
  }

  @override
  Widget build(BuildContext context) {
    final addresses = ref.watch(myAddressesProvider).value ?? const [];

    // Auto-select default address if nothing is selected yet
    if (_selectedId == null && addresses.isNotEmpty) {
      var def = addresses.first;
      for (final address in addresses) {
        if (address.isDefault) {
          def = address;
          break;
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _selectedId = def.id);
          widget.onSelected(def);
        }
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'عنوان التوصيل',
              style: TextStyle(
                fontFamily: AppFonts.family,
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.charcoal,
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                await context.push(AppRoutes.addressForm);
                if (!mounted) return;
                ref.invalidate(myAddressesProvider);
              },
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text(
                'إضافة',
                style: TextStyle(
                  fontFamily: AppFonts.family,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              style: TextButton.styleFrom(foregroundColor: AppColors.taupe),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (addresses.isEmpty)
          GestureDetector(
            onTap: () async {
              await context.push(AppRoutes.addressForm);
              if (!mounted) return;
              ref.invalidate(myAddressesProvider);
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                border: Border.all(color: AppColors.border, width: .8),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.add_location_alt_outlined,
                    color: AppColors.taupe,
                    size: 22,
                  ),
                  SizedBox(width: 10),
                  Text(
                    'أضف عنواناً للتوصيل',
                    style: TextStyle(
                      fontFamily: AppFonts.family,
                      fontSize: 14,
                      color: AppColors.taupe,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...addresses.map(
            (addr) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AddressTile(
                address: addr,
                isSelected: _selectedId == addr.id,
                onTap: () {
                  setState(() => _selectedId = addr.id);
                  widget.onSelected(addr);
                },
              ),
            ),
          ),
      ],
    );
  }
}
