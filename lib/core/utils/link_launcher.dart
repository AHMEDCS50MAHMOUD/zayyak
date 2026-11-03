import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] in an external app. Returns false when nothing could handle it.
Future<bool> openExternal(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
