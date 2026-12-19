/// Arredondamento bancário (ROUND_HALF_EVEN) para número inteiro.
///
/// Empates exatos (`.5`) são arredondados para o inteiro par mais próximo:
/// `2.5 -> 2`, `3.5 -> 4`, `-2.5 -> -2`, `-3.5 -> -4`.
int roundHalfEven(double value) {
  if (!value.isFinite) {
    throw ArgumentError.value(value, 'value', 'Valor numérico inválido.');
  }
  final floorValue = value.floor();
  final fraction = value - floorValue;
  const epsilon = 1e-12;

  if (fraction < 0.5 - epsilon) return floorValue;
  if (fraction > 0.5 + epsilon) return floorValue + 1;
  return floorValue.isEven ? floorValue : floorValue + 1;
}

/// Arredondamento bancário exato para a fração `numerator / denominator`.
///
/// Usa aritmética inteira pura (sem ponto flutuante) para evitar dízimas e
/// desvios IEEE 754.
int roundHalfEvenRatio(int numerator, int denominator) {
  if (denominator == 0) {
    throw ArgumentError.value(
      denominator,
      'denominator',
      'O denominador não pode ser zero.',
    );
  }
  final isNegative = (numerator < 0) ^ (denominator < 0);
  final absNum = numerator.abs();
  final absDen = denominator.abs();

  final quotient = absNum ~/ absDen;
  final remainder = absNum % absDen;
  final twiceRemainder = remainder * 2;

  final rounded = switch (twiceRemainder.compareTo(absDen)) {
    < 0 => quotient,
    > 0 => quotient + 1,
    _ => quotient.isEven ? quotient : quotient + 1,
  };
  return isNegative ? -rounded : rounded;
}

/// Valor monetário imutável representado exclusivamente em centavos (`int`).
class MoneyCents implements Comparable<MoneyCents> {
  const MoneyCents(this.cents);

  static const MoneyCents zero = MoneyCents(0);

  final int cents;

  /// Converte um `double` em reais para centavos usando `roundHalfEven`.
  factory MoneyCents.fromDouble(double value) {
    return MoneyCents(roundHalfEven(value * 100));
  }

  /// Converte texto em reais (`"1.234,56"`, `"1234.56"`, `"R$ 10,50"`) para
  /// centavos sem passar por `double`. Retorna `null` se o formato for inválido.
  static MoneyCents? tryParseReais(String raw) {
    var cleaned = raw.trim().replaceAll(RegExp(r'[R$\s]'), '');
    if (cleaned.isEmpty) return null;

    var negative = false;
    if (cleaned.startsWith('-')) {
      negative = true;
      cleaned = cleaned.substring(1);
    } else if (cleaned.startsWith('+')) {
      cleaned = cleaned.substring(1);
    }
    if (cleaned.isEmpty) return null;

    final lastComma = cleaned.lastIndexOf(',');
    final lastDot = cleaned.lastIndexOf('.');
    String integerPart;
    String fractionPart = '';

    if (lastComma > lastDot) {
      integerPart = cleaned.substring(0, lastComma).replaceAll('.', '');
      fractionPart = cleaned.substring(lastComma + 1);
    } else if (lastDot > lastComma) {
      final afterDot = cleaned.substring(lastDot + 1);
      if (afterDot.length <= 2) {
        integerPart = cleaned.substring(0, lastDot).replaceAll(',', '');
        fractionPart = afterDot;
      } else if (afterDot.length == 3 && !cleaned.contains(',')) {
        // Caso pt-BR sem centavos: ex. "1.200"
        integerPart = cleaned.replaceAll('.', '');
      } else {
        integerPart = cleaned.substring(0, lastDot).replaceAll(',', '');
        fractionPart = afterDot;
      }
    } else {
      integerPart = cleaned;
    }

    if (integerPart.isEmpty) integerPart = '0';
    if (!RegExp(r'^\d+$').hasMatch(integerPart) ||
        (fractionPart.isNotEmpty && !RegExp(r'^\d+$').hasMatch(fractionPart))) {
      return null;
    }

    final intValue = int.parse(integerPart);
    final int centsValue;
    if (fractionPart.isEmpty) {
      centsValue = 0;
    } else if (fractionPart.length == 1) {
      centsValue = int.parse(fractionPart) * 10;
    } else if (fractionPart.length == 2) {
      centsValue = int.parse(fractionPart);
    } else {
      final divisor = _pow10(fractionPart.length - 2);
      centsValue = roundHalfEvenRatio(int.parse(fractionPart), divisor);
    }

    final total = intValue * 100 + centsValue;
    return MoneyCents(negative ? -total : total);
  }

  /// Converte centavos para `double` apenas nas fronteiras de exibição/persistência.
  double toDouble() => cents / 100.0;

  MoneyCents operator +(MoneyCents other) => MoneyCents(cents + other.cents);
  MoneyCents operator -(MoneyCents other) => MoneyCents(cents - other.cents);
  MoneyCents operator -() => MoneyCents(-cents);

  MoneyCents multiplyQuantity(int quantity) => MoneyCents(cents * quantity);

  /// Multiplica pela fração exata `numerator / denominator` com `roundHalfEven`.
  MoneyCents multiplyRatio(int numerator, int denominator) {
    return MoneyCents(roundHalfEvenRatio(cents * numerator, denominator));
  }

  /// Aplica percentual em basis points (ex.: `200` bps = `2%`, `1000` bps = `10%`).
  MoneyCents applyBps(int basisPoints) => multiplyRatio(basisPoints, 10000);

  /// Divide o valor em `count` parcelas inteiras em centavos.
  ///
  /// O resto (centavos indivisíveis) é distribuído de 1 em 1 nas primeiras
  /// parcelas, garantindo que `sum == cents` exatamente.
  List<MoneyCents> splitInstallments(int count) {
    if (count <= 0) {
      throw ArgumentError.value(
        count,
        'count',
        'A quantidade de parcelas deve ser maior que zero.',
      );
    }
    final isNegative = cents < 0;
    final absTotal = cents.abs();
    final base = absTotal ~/ count;
    final remainder = absTotal % count;
    return List<MoneyCents>.generate(count, (index) {
      final magnitude = base + (index < remainder ? 1 : 0);
      return MoneyCents(isNegative ? -magnitude : magnitude);
    });
  }

  /// Custo Médio Ponderado Móvel (CPC 16 / IAS 2) em centavos, usando
  /// `roundHalfEvenRatio` para evitar acúmulo de erro de ponto flutuante.
  static MoneyCents weightedAverageCostCents({
    required int oldQty,
    required MoneyCents oldCost,
    required int entryQty,
    required MoneyCents entryCost,
  }) {
    final updatedStock = oldQty + entryQty;
    if (oldQty > 0 && updatedStock > 0) {
      final totalNumerator =
          (oldQty * oldCost.cents) + (entryQty * entryCost.cents);
      return MoneyCents(roundHalfEvenRatio(totalNumerator, updatedStock));
    }
    return entryCost;
  }

  @override
  int compareTo(MoneyCents other) => cents.compareTo(other.cents);

  @override
  bool operator ==(Object other) => other is MoneyCents && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => 'MoneyCents($cents)';
}

int _pow10(int exponent) {
  var result = 1;
  for (var i = 0; i < exponent; i++) {
    result *= 10;
  }
  return result;
}
