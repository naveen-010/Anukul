import 'package:flutter/widgets.dart';

class AnukulState extends ChangeNotifier {
  bool _sessionSaved = false;
  bool _notificationsEnabled = true;

  bool get sessionSaved => _sessionSaved;
  bool get notificationsEnabled => _notificationsEnabled;

  void saveSession() {
    if (_sessionSaved) return;
    _sessionSaved = true;
    notifyListeners();
  }

  void setNotifications(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }
}

class AnukulScope extends InheritedNotifier<AnukulState> {
  const AnukulScope({
    required AnukulState state,
    required super.child,
    super.key,
  }) : super(notifier: state);

  static AnukulState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AnukulScope>();
    assert(scope != null, 'AnukulScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
