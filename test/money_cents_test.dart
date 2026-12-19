import 'package:flutter_test/flutter_test.dart';
import 'package:venstoque/utils/money_cents.dart';

void main() {
  group('roundHalfEven', () {
    test('arredonda empates .5 para o par mais próximo', () {
      expect(roundHalfEven(2.5), 2);
      expect(roundHalfEven(3.5), 4);
      expect(roundHalfEven(0.5), 0);
      expect(roundHalfEven(1.5), 2);
      expect(roundHalfEven(-2.5), -2);
      expect(roundHalfEven(-3.5), -4);
    });

    test('arredonda valores fora de empate normalmente', () {
      expect(roundHalfEven(2.4), 2);
      expect(roundHalfEven(2.6), 3);
      expect(roundHalfEven(-2.4), -2);
      expect(roundHalfEven(-2.6), -3);
    });
  });

  group('roundHalfEvenRatio', () {
    test('resolve empates exatos sem ponto flutuante', () {
      expect(roundHalfEvenRatio(5, 2), 2);
      expect(roundHalfEvenRatio(7, 2), 4);
      expect(roundHalfEvenRatio(-5, 2), -2);
      expect(roundHalfEvenRatio(-7, 2), -4);
    });

    test('rejeita denominador zero', () {
      expect(() => roundHalfEvenRatio(10, 0), throwsArgumentError);
    });
  });

  group('MoneyCents', () {
    test('evita erro clássico de ponto flutuante (0.1 + 0.2 == 0.3)', () {
      final sum = MoneyCents.fromDouble(0.1) + MoneyCents.fromDouble(0.2);
      expect(sum, const MoneyCents(30));
      expect(sum.toDouble(), 0.3);
    });

    test('faz parse seguro de formatos pt-BR e US', () {
      expect(MoneyCents.tryParseReais('1.234,56'), const MoneyCents(123456));
      expect(MoneyCents.tryParseReais('R\$ 10,50'), const MoneyCents(1050));
      expect(MoneyCents.tryParseReais('19.99'), const MoneyCents(1999));
      expect(MoneyCents.tryParseReais('0,1'), const MoneyCents(10));
      expect(MoneyCents.tryParseReais('1.200'), const MoneyCents(120000));
      expect(MoneyCents.tryParseReais(''), isNull);
      expect(MoneyCents.tryParseReais('abc'), isNull);
    });

    test('splitInstallments preserva soma exata em centavos para dízimas', () {
      final parts3 = const MoneyCents(10000).splitInstallments(3);
      expect(parts3.map((p) => p.cents), [3334, 3333, 3333]);
      expect(parts3.fold<int>(0, (s, p) => s + p.cents), 10000);

      final parts10 = const MoneyCents(1000).splitInstallments(3);
      expect(parts10.map((p) => p.cents), [334, 333, 333]);
      expect(parts10.fold<int>(0, (s, p) => s + p.cents), 1000);

      final parts2 = const MoneyCents(5).splitInstallments(2);
      expect(parts2.map((p) => p.cents), [3, 2]);
      expect(parts2.fold<int>(0, (s, p) => s + p.cents), 5);
    });

    test('weightedAverageCostCents aplica ROUND_HALF_EVEN sem erro acumulado',
        () {
      // (1 * 1000 + 2 * 1001) / 3 = 3002 / 3 = 1000.666... -> 1001 centavos
      final cmp = MoneyCents.weightedAverageCostCents(
        oldQty: 1,
        oldCost: const MoneyCents(1000),
        entryQty: 2,
        entryCost: const MoneyCents(1001),
      );
      expect(cmp, const MoneyCents(1001));

      // Empate exato: (1 * 100 + 1 * 105) / 2 = 205 / 2 = 102.5 -> 102 (par)
      final tieEven = MoneyCents.weightedAverageCostCents(
        oldQty: 1,
        oldCost: const MoneyCents(100),
        entryQty: 1,
        entryCost: const MoneyCents(105),
      );
      expect(tieEven, const MoneyCents(102));

      // Estoque anterior zerado adota o custo da entrada
      final fromZero = MoneyCents.weightedAverageCostCents(
        oldQty: 0,
        oldCost: const MoneyCents(5000),
        entryQty: 4,
        entryCost: const MoneyCents(3500),
      );
      expect(fromZero, const MoneyCents(3500));
    });
  });
}
