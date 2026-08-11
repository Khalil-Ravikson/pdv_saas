/// Escala de espaçamento usada em toda a UI para manter consistência visual.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Altura mínima de alvos tocáveis (botões, itens de lista de ação),
  /// pensada para uso rápido em ambiente de restaurante.
  static const double minTouchTarget = 48;
}
