import 'money_cents.dart';

/// Resultado do cálculo determinístico de preço/desconto de um item ou venda.
class DiscountEvaluation {
  const DiscountEvaluation({
    required this.baseUnitPrice,
    required this.finalUnitPrice,
    required this.promotionDiscount,
    required this.cashDiscount,
    required this.couponDiscount,
    required this.manualDiscount,
    required this.appliedTier,
    this.requiresApproval = false,
    this.validationError,
  });

  final MoneyCents baseUnitPrice;
  final MoneyCents finalUnitPrice;
  final MoneyCents promotionDiscount;
  final MoneyCents cashDiscount;
  final MoneyCents couponDiscount;
  final MoneyCents manualDiscount;
  final String appliedTier;
  final bool requiresApproval;
  final String? validationError;

  MoneyCents get totalDiscount =>
      promotionDiscount + cashDiscount + couponDiscount + manualDiscount;
}

/// Motor puro da hierarquia determinística de descontos do PDV:
/// 1. Promoção vigente (`precoPromocional` dentro de `promocaoAte`)
/// 2. Preço à vista/PIX (`precoAvista` quando `paymentType == 'a_vista'`)
/// 3. Cupom opcional (fixo ou percentual em basis points)
/// 4. Desconto manual sujeito à alçada (`maxManualDiscountBps`, padrão 10%)
class DiscountCalculator {
  static const int defaultMaxManualDiscountBps = 1000; // 10%

  static DiscountEvaluation evaluateUnitPrice({
    required MoneyCents regularPrice,
    required String paymentType,
    required DateTime now,
    MoneyCents? promotionalPrice,
    DateTime? promotionEndsAt,
    MoneyCents? cashPrice,
    MoneyCents couponFixedDiscount = MoneyCents.zero,
    int couponBps = 0,
    MoneyCents manualDiscount = MoneyCents.zero,
    int maxManualDiscountBps = defaultMaxManualDiscountBps,
  }) {
    var current = regularPrice;
    var promoDiscount = MoneyCents.zero;
    var cashDiscount = MoneyCents.zero;
    var appliedTier = 'tabela';

    final promotionActive = promotionalPrice != null &&
        promotionalPrice.cents > 0 &&
        promotionalPrice.cents < current.cents &&
        (promotionEndsAt == null || !now.isAfter(promotionEndsAt));

    if (promotionActive) {
      promoDiscount = current - promotionalPrice;
      current = promotionalPrice;
      appliedTier = 'promocao';
    } else if (paymentType == 'a_vista' &&
        cashPrice != null &&
        cashPrice.cents > 0 &&
        cashPrice.cents < current.cents) {
      cashDiscount = current - cashPrice;
      current = cashPrice;
      appliedTier = 'a_vista';
    }

    var couponDiscount = MoneyCents.zero;
    if (couponBps > 0 && current.cents > 0) {
      couponDiscount = current.applyBps(couponBps);
    } else if (couponFixedDiscount.cents > 0) {
      couponDiscount = couponFixedDiscount;
    }
    if (couponDiscount.cents > current.cents) {
      couponDiscount = current;
    }
    if (couponDiscount.cents > 0) {
      current = current - couponDiscount;
      appliedTier = 'cupom';
    }

    final maxAllowedManual = current.applyBps(maxManualDiscountBps);
    final sanitizedManual = manualDiscount.cents < 0
        ? MoneyCents.zero
        : (manualDiscount.cents > current.cents ? current : manualDiscount);

    final exceedsAuthority = sanitizedManual.cents > maxAllowedManual.cents;
    if (exceedsAuthority) {
      return DiscountEvaluation(
        baseUnitPrice: regularPrice,
        finalUnitPrice: current,
        promotionDiscount: promoDiscount,
        cashDiscount: cashDiscount,
        couponDiscount: couponDiscount,
        manualDiscount: MoneyCents.zero,
        appliedTier: appliedTier,
        requiresApproval: true,
        validationError:
            'Desconto manual excede a alçada permitida (${maxManualDiscountBps / 100}%).',
      );
    }

    if (sanitizedManual.cents > 0) {
      current = current - sanitizedManual;
      appliedTier = 'manual';
    }

    return DiscountEvaluation(
      baseUnitPrice: regularPrice,
      finalUnitPrice: current,
      promotionDiscount: promoDiscount,
      cashDiscount: cashDiscount,
      couponDiscount: couponDiscount,
      manualDiscount: sanitizedManual,
      appliedTier: appliedTier,
    );
  }
}

/// Cálculo informativo de multa moratória conforme CDC art. 52 §1º (máx. 2%).
///
/// Compara datas civis (`YYYY-MM-DD`) sem converter para instante UTC.
/// Não altera `parcelas.valor`; serve apenas para exibição/cobrança.
class InstallmentPenaltyCalculator {
  static const int maxLegalPenaltyBps = 200; // 2,00%

  static bool isOverdue({
    required DateTime dueDate,
    required DateTime referenceDate,
  }) {
    final dueCivil = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final refCivil = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    return refCivil.isAfter(dueCivil);
  }

  static MoneyCents calculateLatePenalty({
    required MoneyCents principal,
    required DateTime dueDate,
    required DateTime referenceDate,
    int requestedPenaltyBps = maxLegalPenaltyBps,
  }) {
    if (principal.cents <= 0 ||
        !isOverdue(dueDate: dueDate, referenceDate: referenceDate)) {
      return MoneyCents.zero;
    }
    final cappedBps = requestedPenaltyBps.clamp(0, maxLegalPenaltyBps);
    return principal.applyBps(cappedBps);
  }
}
