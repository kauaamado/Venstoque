import 'package:flutter_test/flutter_test.dart';
import 'package:venstoque/utils/money_cents.dart';
import 'package:venstoque/utils/pricing_rules.dart';

void main() {
  final now = DateTime(2026, 12, 18, 12, 0);

  group('DiscountCalculator', () {
    test('promoção vigente tem prioridade sobre preço à vista', () {
      final result = DiscountCalculator.evaluateUnitPrice(
        regularPrice: const MoneyCents(10000),
        paymentType: 'a_vista',
        now: now,
        promotionalPrice: const MoneyCents(8000),
        promotionEndsAt: now.add(const Duration(days: 1)),
        cashPrice: const MoneyCents(9000),
      );

      expect(result.appliedTier, 'promocao');
      expect(result.finalUnitPrice, const MoneyCents(8000));
      expect(result.promotionDiscount, const MoneyCents(2000));
      expect(result.cashDiscount, MoneyCents.zero);
    });

    test('promoção expirada cai para preço à vista', () {
      final result = DiscountCalculator.evaluateUnitPrice(
        regularPrice: const MoneyCents(10000),
        paymentType: 'a_vista',
        now: now,
        promotionalPrice: const MoneyCents(8000),
        promotionEndsAt: now.subtract(const Duration(minutes: 1)),
        cashPrice: const MoneyCents(9000),
      );

      expect(result.appliedTier, 'a_vista');
      expect(result.finalUnitPrice, const MoneyCents(9000));
      expect(result.cashDiscount, const MoneyCents(1000));
    });

    test('aplica cupom e desconto manual dentro da alçada em cascata', () {
      final result = DiscountCalculator.evaluateUnitPrice(
        regularPrice: const MoneyCents(10000),
        paymentType: 'a_vista',
        now: now,
        cashPrice: const MoneyCents(9000),
        couponBps: 1000, // 10% sobre R$ 90,00 = R$ 9,00 -> R$ 81,00
        manualDiscount: const MoneyCents(500), // <= 10% de R$ 81,00 (R$ 8,10)
      );

      expect(result.requiresApproval, isFalse);
      expect(result.validationError, isNull);
      expect(result.couponDiscount, const MoneyCents(900));
      expect(result.manualDiscount, const MoneyCents(500));
      expect(result.finalUnitPrice, const MoneyCents(7600));
      expect(result.appliedTier, 'manual');
    });

    test('bloqueia desconto manual acima da alçada de 10%', () {
      final result = DiscountCalculator.evaluateUnitPrice(
        regularPrice: const MoneyCents(10000),
        paymentType: 'parcelado',
        now: now,
        manualDiscount: const MoneyCents(1001),
      );

      expect(result.requiresApproval, isTrue);
      expect(result.validationError, isNotNull);
      expect(result.finalUnitPrice, const MoneyCents(10000));
      expect(result.manualDiscount, MoneyCents.zero);
    });
  });

  group('InstallmentPenaltyCalculator (CDC art. 52 §1º)', () {
    test('não aplica multa antes ou no dia do vencimento', () {
      final due = DateTime(2026, 12, 18);
      expect(
        InstallmentPenaltyCalculator.calculateLatePenalty(
          principal: const MoneyCents(10000),
          dueDate: due,
          referenceDate: DateTime(2026, 12, 17, 23, 59),
        ),
        MoneyCents.zero,
      );
      expect(
        InstallmentPenaltyCalculator.calculateLatePenalty(
          principal: const MoneyCents(10000),
          dueDate: due,
          referenceDate: DateTime(2026, 12, 18, 23, 59),
        ),
        MoneyCents.zero,
      );
    });

    test('aplica multa máxima de 2% quando vencida e respeita teto legal', () {
      final due = DateTime(2026, 12, 17);
      final ref = DateTime(2026, 12, 18);

      // Mesmo solicitando 10% (1000 bps), trava em 2% (200 bps)
      final penalty = InstallmentPenaltyCalculator.calculateLatePenalty(
        principal: const MoneyCents(10000),
        dueDate: due,
        referenceDate: ref,
        requestedPenaltyBps: 1000,
      );
      expect(penalty, const MoneyCents(200));
    });
  });
}
