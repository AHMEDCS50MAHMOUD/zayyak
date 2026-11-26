/// Builds tel: and WhatsApp links for Egyptian phone numbers.
abstract final class PhoneLinks {
  /// 01012345678 -> 201012345678
  static String _international(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('20')) return digits;
    if (digits.startsWith('0')) return '20${digits.substring(1)}';
    return digits;
  }

  static Uri whatsapp(String phone, {String? message}) => Uri.https(
        'wa.me',
        '/${_international(phone)}',
        message == null ? null : {'text': message},
      );

  static Uri tel(String phone) => Uri(scheme: 'tel', path: phone);

  /// Opens a GPS point in the maps app (or the browser).
  static Uri maps(double lat, double lng) => Uri.https(
        'www.google.com',
        '/maps/search/',
        {'api': '1', 'query': '$lat,$lng'},
      );
}
