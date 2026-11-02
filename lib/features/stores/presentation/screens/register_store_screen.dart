import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/utils/validators.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/stores/presentation/providers/my_store_controller.dart';

class RegisterStoreScreen extends ConsumerStatefulWidget {
  const RegisterStoreScreen({super.key});

  @override
  ConsumerState<RegisterStoreScreen> createState() =>
      _RegisterStoreScreenState();
}

class _RegisterStoreScreenState extends ConsumerState<RegisterStoreScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _description = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _phone.dispose();
    _whatsapp.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final error = await ref.read(myStoreProvider.notifier).register(
          name: _name.text,
          city: _city.text,
          phone: _phone.text,
          whatsappNumber: _whatsapp.text,
          description: _description.text,
        );
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
    // On success the router moves the user to the "under review" screen.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سجّل متجرك'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward),
          onPressed: () => context.go(AppRoutes.home),
        ),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'أدخل بيانات متجرك وسنراجع طلبك قبل التفعيل.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'اسم المتجر'),
                    validator: (v) => Validators.required(v, 'اسم المتجر'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _city,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'المدينة'),
                    validator: (v) => Validators.required(v, 'المدينة'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    textInputAction: TextInputAction.next,
                    decoration:
                        const InputDecoration(labelText: 'رقم موبايل المتجر'),
                    validator: Validators.egyptianPhone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _whatsapp,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'رقم واتساب (اختياري)',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? null
                        : Validators.egyptianPhone(v),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _description,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'نبذة عن المتجر (اختياري)',
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _loading ? null : _submit,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('إرسال الطلب'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
