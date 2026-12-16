import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:immich_mobile/constants/constants.dart';
import 'package:immich_mobile/repositories/widget.repository.dart';
import 'package:logging/logging.dart';

final widgetServiceProvider = Provider((ref) {
  return WidgetService(ref.watch(widgetRepositoryProvider));
});

class WidgetService {
  static final _log = Logger('WidgetService');
  final WidgetRepository _repository;

  const WidgetService(this._repository);

  // Home Screen widget credentials are best effort. A sideloaded build without
  // the App Group entitlement can't write them, and that must never log the
  // user out (startup treats any error from saveAuthInfo as a failed login).
  Future<void> writeCredentials(String serverURL, String sessionKey, String? customHeaders) async {
    try {
      await _writeCredentials(serverURL, sessionKey, customHeaders);
    } catch (error) {
      _log.warning('Could not share credentials with the Home Screen widget: $error');
    }
  }

  Future<void> _writeCredentials(String serverURL, String sessionKey, String? customHeaders) async {
    await _repository.setAppGroupId();
    await _repository.saveData(kWidgetServerEndpoint, serverURL);
    await _repository.saveData(kWidgetAuthToken, sessionKey);

    if (customHeaders != null && customHeaders.isNotEmpty) {
      await _repository.saveData(kWidgetCustomHeaders, customHeaders);
    }

    // wait 3 seconds to ensure the widget is updated, dont block
    Future.delayed(const Duration(seconds: 3), refreshWidgets);
  }

  Future<void> clearCredentials() async {
    try {
      await _clearCredentials();
    } catch (error) {
      _log.warning('Could not clear Home Screen widget credentials: $error');
    }
  }

  Future<void> _clearCredentials() async {
    await _repository.setAppGroupId();
    await _repository.saveData(kWidgetServerEndpoint, "");
    await _repository.saveData(kWidgetAuthToken, "");
    await _repository.saveData(kWidgetCustomHeaders, "");

    // wait 3 seconds to ensure the widget is updated, dont block
    Future.delayed(const Duration(seconds: 3), refreshWidgets);
  }

  Future<void> refreshWidgets() async {
    for (final (iOSName, androidName) in kWidgetNames) {
      await _repository.refresh(iOSName, androidName);
    }
  }
}
