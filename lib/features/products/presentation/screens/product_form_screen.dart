import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:zayyak/core/utils/validators.dart';
import 'package:zayyak/features/products/domain/entities/product.dart';
import 'package:zayyak/features/products/domain/entities/product_draft.dart';
import 'package:zayyak/features/products/domain/usecases/upload_product_image.dart';
import 'package:zayyak/features/products/presentation/controllers/product_form_model.dart';
import 'package:zayyak/features/products/presentation/providers/product_providers.dart';
import 'package:zayyak/features/products/presentation/widgets/color_variant_card.dart';
import 'package:zayyak/features/products/presentation/widgets/option_chip_picker.dart';
import 'package:zayyak/features/products/presentation/widgets/product_options.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

/// Create (product == null) or edit a product with its size x color matrix.
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({this.product, super.key});

  final Product? product;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _uploading = <String>{};

  late final ProductFormModel _model;
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _price;
  String? _categoryId;
  late bool _isActive;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _model = ProductFormModel(initial: p);
    _name = TextEditingController(text: p?.name ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _price = TextEditingController(
      text: p == null ? '' : p.basePrice.toStringAsFixed(2),
    );
    _categoryId = p?.categoryId;
    _isActive = p?.isActive ?? true;
  }

  @override
  void dispose() {
    _model.dispose();
    _name.dispose();
    _description.dispose();
    _price.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImage(String color) async {
    final store = ref.read(myStoreProvider).value;
    if (store == null) return;

    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;

    setState(() => _uploading.add(color));
    final bytes = await picked.readAsBytes();
    final result = await ref.read(uploadProductImageUseCaseProvider)(
      UploadProductImageParams(
        storeId: store.id,
        bytes: bytes,
        fileName: picked.name,
      ),
    );
    if (!mounted) return;
    setState(() => _uploading.remove(color));
    result.match<void>(
      (failure) => _toast(failure.message),
      (url) => _model.setColorImage(color, url),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final problem = _model.validate();
    if (problem != null) {
      _toast(problem);
      return;
    }
    if (_uploading.isNotEmpty) {
      _toast('انتظر حتى ينتهي رفع الصور');
      return;
    }
    final store = ref.read(myStoreProvider).value;
    if (store == null) return;

    final description = _description.text.trim();
    final draft = ProductDraft(
      id: widget.product?.id,
      storeId: store.id,
      categoryId: _categoryId,
      name: _name.text.trim(),
      description: description.isEmpty ? null : description,
      basePrice: double.parse(_price.text.trim().replaceAll(',', '.')),
      isActive: _isActive,
      colorImages: _model.buildColorImages(),
      variants: _model.buildVariants(),
    );

    setState(() => _saving = true);
    final result = await ref.read(saveProductUseCaseProvider)(draft);
    if (!mounted) return;
    setState(() => _saving = false);

    result.match<void>(
      (failure) => _toast(failure.message),
      (_) {
        ref.invalidate(storeProductsProvider);
        _toast('تم حفظ المنتج');
        context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'تعديل المنتج' : 'منتج جديد')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('حفظ المنتج'),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'اسم المنتج'),
                  validator: (v) => Validators.required(v, 'اسم المنتج'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'الوصف (اختياري)',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _price,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'السعر (ج.م)',
                  ),
                  validator: (v) {
                    final value =
                        double.tryParse((v ?? '').trim().replaceAll(',', '.'));
                    if (value == null || value <= 0) return 'أدخل سعراً صحيحاً';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                categories.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (error, _) => Text(error.toString()),
                  data: (items) => DropdownButtonFormField<String?>(
                    initialValue: _categoryId,
                    decoration: const InputDecoration(labelText: 'القسم'),
                    items: [
                      const DropdownMenuItem<String?>(
                        child: Text('بدون قسم'),
                      ),
                      for (final c in items)
                        DropdownMenuItem<String?>(
                          value: c.id,
                          child: Text(c.name),
                        ),
                    ],
                    onChanged: (value) => setState(() => _categoryId = value),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('متاح للبيع'),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
                const Divider(height: 32),
                ListenableBuilder(
                  listenable: _model,
                  builder: (context, _) => _VariantsSection(
                    model: _model,
                    uploading: _uploading,
                    onPickImage: _pickImage,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VariantsSection extends StatelessWidget {
  const _VariantsSection({
    required this.model,
    required this.uploading,
    required this.onPickImage,
  });

  final ProductFormModel model;
  final Set<String> uploading;
  final ValueChanged<String> onPickImage;

  @override
  Widget build(BuildContext context) {
    final sizes = model.orderedSizes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OptionChipPicker(
          title: 'المقاسات',
          options: ProductOptions.allSizes,
          selected: model.sizes,
          onToggle: model.toggleSize,
          onAddCustom: model.addSize,
        ),
        const SizedBox(height: 20),
        OptionChipPicker(
          title: 'الألوان',
          options: ProductOptions.colorNames,
          selected: model.colors,
          onToggle: model.toggleColor,
          onAddCustom: model.addColor,
          swatchOf: (name) => ProductOptions.colorSwatches[name],
        ),
        const SizedBox(height: 20),
        if (model.colors.isEmpty || sizes.isEmpty)
          Text(
            'اختر المقاسات والألوان لتظهر هنا خانات المخزون وصورة كل لون.',
            style: Theme.of(context).textTheme.bodySmall,
          )
        else ...[
          Text(
            'المخزون وصورة كل لون',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          for (final color in model.orderedColors)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ColorVariantCard(
                color: color,
                swatch: ProductOptions.colorSwatches[color],
                imageUrl: model.imageOf(color),
                uploading: uploading.contains(color),
                sizes: sizes,
                stockOf: (size) => model.stockOf(size, color),
                onStockChanged: (size, value) =>
                    model.setStock(size, color, value),
                onPickImage: () => onPickImage(color),
              ),
            ),
        ],
      ],
    );
  }
}
