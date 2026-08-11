import 'package:flutter/foundation.dart';

/// `ChangeNotifier` genérico para alimentar o `refreshListenable` do
/// `GoRouter` a partir de um `ref.listen` num provider Riverpod (útil
/// quando a fonte de mudança não é naturalmente um `Stream`).
class ProviderRefreshListenable extends ChangeNotifier {
  void notify() => notifyListeners();
}
