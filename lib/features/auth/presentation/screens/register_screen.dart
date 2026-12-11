import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zayyak/core/router/app_router.dart';
import 'package:zayyak/core/theme/app_colors.dart';
import 'package:zayyak/core/theme/app_fonts.dart';
import 'package:zayyak/core/theme/app_spacing.dart';
import 'package:zayyak/core/utils/validators.dart';
import 'package:zayyak/features/auth/presentation/providers/auth_controller.dart';
import 'package:zayyak/features/auth/presentation/widgets/auth_input.dart';
import 'package:zayyak/features/auth/presentation/widgets/auth_layout.dart';
import 'package:zayyak/shared/widgets/primary_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({this.asMerchant = false, super.key});
  final bool asMerchant;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _name     = TextEditingController();
  final _phone    = TextEditingController();
  final _email    = TextEditingController();
  final _password = TextEditingController();
  bool _loading  = false;
  bool _obscure  = true;

  @override
  void dispose() {
    _name.dispose(); _phone.dispose();
    _email.dispose(); _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final router = ref.read(routerProvider);
    final error = await ref.read(authControllerProvider.notifier).signUp(
          email: _email.text,
          password: _password.text,
          fullName: _name.text,
          phone: _phone.text,
        );
    if (error == null && widget.asMerchant) {
      router.go(AppRoutes.storeRegister);
      return;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: widget.asMerchant ? 'افتح متجرك' : 'إنشاء حساب جديد',
      subtitle: widget.asMerchant
          ? 'أنشئ حسابك وابدأ ببيع منتجاتك على Zayyak'
          : 'انضم إلى Zayyak واستمتع بتجربة تسوق مميزة',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthInput(
              controller: _name,
              label: 'الاسم الكامل',
              textInputAction: TextInputAction.next,
              validator: (v) => Validators.required(v, 'الاسم'),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthInput(
              controller: _phone,
              label: 'رقم الموبايل',
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              validator: Validators.egyptianPhone,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthInput(
              controller: _email,
              label: 'البريد الإلكتروني',
              keyboardType: TextInputType.emailAddress,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.md),
            AuthInput(
              controller: _password,
              label: 'كلمة المرور',
              obscureText: _obscure,
              textDirection: TextDirection.ltr,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              validator: Validators.password,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: AppColors.mutedText,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: widget.asMerchant ? 'متابعة' : 'إنشاء الحساب',
              onPressed: _submit,
              loading: _loading,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'لديك حساب؟ ',
                  style: TextStyle(fontFamily: AppFonts.family, fontSize: 14,
                      color: AppColors.mutedText),
                ),
                GestureDetector(
                  onTap: () => context.go(AppRoutes.login),
                  child: const Text(
                    'سجّل الدخول',
                    style: TextStyle(fontFamily: AppFonts.family, fontSize: 14,
                        fontWeight: FontWeight.w700, color: AppColors.taupe),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
