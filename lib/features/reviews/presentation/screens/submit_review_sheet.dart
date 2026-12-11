import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:zayyak/features/reviews/domain/usecases/submit_review.dart';
import 'package:zayyak/features/reviews/presentation/providers/reviews_providers.dart';
import 'package:zayyak/features/reviews/presentation/widgets/star_rating.dart';
import 'package:zayyak/shared/widgets/primary_button.dart';

/// Bottom sheet for submitting a review.
/// Usage: showSubmitReviewSheet(context, productId, orderId, productName)
Future<bool> showSubmitReviewSheet(
  BuildContext context, {
  required String productId,
  required String orderId,
  required String productName,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl)),
    ),
    builder: (context) => _SubmitReviewSheet(
      productId: productId,
      orderId: orderId,
      productName: productName,
    ),
  );
  return result ?? false;
}

class _SubmitReviewSheet extends ConsumerStatefulWidget {
  const _SubmitReviewSheet({
    required this.productId,
    required this.orderId,
    required this.productName,
  });

  final String productId;
  final String orderId;
  final String productName;

  @override
  ConsumerState<_SubmitReviewSheet> createState() => _SubmitReviewSheetState();
}

class _SubmitReviewSheetState extends ConsumerState<_SubmitReviewSheet> {
  int _rating = 0;
  final _commentCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر عدد النجوم أولاً')),
      );
      return;
    }
    setState(() => _saving = true);

    final result = await ref.read(submitReviewUseCaseProvider)(
      SubmitReviewParams(
        productId: widget.productId,
        orderId:   widget.orderId,
        rating:    _rating,
        comment:   _commentCtrl.text.trim().isEmpty
            ? null
            : _commentCtrl.text.trim(),
      ),
    );

    if (!mounted) return;
    setState(() => _saving = false);

    result.match(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
      (_) {
        ref.invalidate(productReviewsProvider(widget.productId));
        ref.invalidate(myEligibilityProvider);
        ref.invalidate(catalogProductsProvider);
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('شكراً! تم إرسال تقييمك ✓')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'قيّم ${widget.productName}',
            style: const TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'تقييمك يساعد العملاء الآخرين',
            style: TextStyle(
              fontFamily: AppFonts.family,
              fontSize: 13,
              color: AppColors.mutedText,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: StarPicker(
              value: _rating,
              size: 44,
              onChanged: (v) => setState(() => _rating = v),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextField(
            controller: _commentCtrl,
            maxLines: 3,
            maxLength: 400,
            style: const TextStyle(fontFamily: AppFonts.family, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'أضف تعليقك (اختياري)',
              hintStyle: const TextStyle(
                  fontFamily: AppFonts.family, color: AppColors.mutedText),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                borderSide: const BorderSide(
                    color: AppColors.taupe, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'إرسال التقييم',
            onPressed: _saving ? null : _submit,
            loading: _saving,
          ),
        ],
      ),
    );
  }
}
