/// Unidade-base de um ingrediente/preparação (CLAUDE.md seção 6, decisão da
/// Fase 6). Toda quantidade gravada já está nessa unidade — sem conversão
/// implícita de kg/L.
enum StockUnit {
  gram,
  milliliter,
  unit;

  static StockUnit fromDb(String value) => switch (value) {
    'g' => StockUnit.gram,
    'ml' => StockUnit.milliliter,
    'un' => StockUnit.unit,
    _ => throw ArgumentError('StockUnit desconhecido: $value'),
  };

  String toDb() => switch (this) {
    StockUnit.gram => 'g',
    StockUnit.milliliter => 'ml',
    StockUnit.unit => 'un',
  };

  /// Sigla exibida na UI ("g", "ml", "un").
  String get label => toDb();
}
