abstract final class Validators {
  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label مطلوب';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'البريد الإلكتروني مطلوب';
    }
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
    return ok ? null : 'بريد إلكتروني غير صالح';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'كلمة المرور مطلوبة';
    if (value.length < 6) return 'كلمة المرور لا تقل عن 6 أحرف';
    return null;
  }

  static String? egyptianPhone(String? value) {
    if (value == null || value.trim().isEmpty) return 'رقم الموبايل مطلوب';
    final ok = RegExp(r'^01[0125][0-9]{8}$').hasMatch(value.trim());
    return ok ? null : 'رقم موبايل مصري غير صالح';
  }
}
