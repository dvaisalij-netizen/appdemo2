import 'package:url_launcher/url_launcher.dart';

abstract class LaunchService {
  Future<bool> launch(Uri uri);
}

class UrlLaunchService implements LaunchService {
  @override
  Future<bool> launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
