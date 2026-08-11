import 'package:intl/intl.dart';

/// Quantidade de estoque (ingrediente/preparação) — nunca `double` puro para
/// evitar erro de arredondamento acumulado, mesmo raciocínio do `Money`
/// (`lib/core/utils/money.dart`), mas sem semântica monetária: guarda
/// milésimos da unidade-base do item (`g`/`ml`/`un` — CLAUDE.md seção 6,
/// decisão da Fase 6). Sem conversão implícita de unidade — 1kg vira 1000g
/// antes de virar `Quantity`, na camada que sabe qual unidade está em jogo.
final class Quantity {
  const Quantity.fromMilliunits(this.milliunits);

  /// Usado ao ler uma coluna `numeric` do Postgres (chega como `num`) ou um
  /// valor já validado como decimal.
  Quantity.fromDecimal(num value) : milliunits = (value * 1000).round();

  static const Quantity zero = Quantity.fromMilliunits(0);

  final int milliunits;

  /// Aceita vírgula ou ponto como separador decimal ("2,5", "2.5").
  /// Retorna `null` se `input` não for um valor válido.
  static Quantity? tryParse(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    if (normalized.isEmpty) return null;
    final value = double.tryParse(normalized);
    if (value == null) return null;
    return Quantity.fromDecimal(value);
  }

  double get asDecimal => milliunits / 1000;

  Quantity get negated => Quantity.fromMilliunits(-milliunits);

  /// Representação decimal para escrever numa coluna `numeric(12,3)` do
  /// Postgres, montada a partir dos milésimos inteiros — não depende da
  /// formatação de `double` no caminho de escrita.
  String toPostgresNumeric() {
    final negative = milliunits < 0;
    final absMilli = milliunits.abs();
    final whole = absMilli ~/ 1000;
    final frac = absMilli % 1000;
    return '${negative ? '-' : ''}$whole.${frac.toString().padLeft(3, '0')}';
  }

  /// "500 g", "2,5 un" — mostra o valor cru na unidade-base do item, sem
  /// converter para kg/L.
  String format(String unit) {
    final formatted = NumberFormat.decimalPattern('pt_BR').format(asDecimal);
    return '$formatted $unit';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Quantity && other.milliunits == milliunits);

  @override
  int get hashCode => milliunits.hashCode;

  @override
  String toString() => toPostgresNumeric();
}
