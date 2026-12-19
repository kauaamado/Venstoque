import 'money_cents.dart';

/// Item devolvido ou substituto em uma operação de troca.
class ExchangeLine {
  const ExchangeLine({
    required this.produtoId,
    required this.quantidade,
    required this.valorUnitarioCents,
    required this.custoUnitarioSnapshotCents,
    this.condicao = 'bom_estado',
    this.maxReturnableQuantity,
  });

  final String produtoId;
  final int quantidade;
  final MoneyCents valorUnitarioCents;
  final MoneyCents custoUnitarioSnapshotCents;
  final String condicao; // 'bom_estado' | 'avaria'
  final int? maxReturnableQuantity;

  MoneyCents get totalCents => valorUnitarioCents.multiplyQuantity(quantidade);
}

/// Parcela pendente elegível para abatimento em trocas com diferença negativa.
class OpenInstallment {
  const OpenInstallment({
    required this.id,
    required this.numeroParcela,
    required this.valorCents,
  });

  final String id;
  final int numeroParcela;
  final MoneyCents valorCents;
}

/// Abatimento calculado para uma parcela específica.
class InstallmentAbatement {
  const InstallmentAbatement({
    required this.installmentId,
    required this.numeroParcela,
    required this.abatedCents,
    required this.remainingCents,
  });

  final String installmentId;
  final int numeroParcela;
  final MoneyCents abatedCents;
  final MoneyCents remainingCents;
}

/// Resumo financeiro imutável de uma troca, inteiramente em centavos.
class ExchangeSummary {
  const ExchangeSummary({
    required this.returnedTotalCents,
    required this.newTotalCents,
    required this.differenceCents,
    required this.installmentAbatements,
    required this.remainingCreditOrRefundCents,
  });

  final MoneyCents returnedTotalCents;
  final MoneyCents newTotalCents;

  /// `newTotalCents - returnedTotalCents`.
  /// Positivo = cliente paga diferença; negativo = crédito/abatimento/estorno.
  final MoneyCents differenceCents;
  final List<InstallmentAbatement> installmentAbatements;
  final MoneyCents remainingCreditOrRefundCents;
}

/// Motor financeiro puro para trocas de produtos vinculadas à venda original.
class ExchangeCalculator {
  static ExchangeSummary evaluate({
    required List<ExchangeLine> returnedItems,
    required List<ExchangeLine> newItems,
    required List<OpenInstallment> openInstallments,
    required String negativePreference,
  }) {
    var returnedTotal = MoneyCents.zero;
    for (final line in returnedItems) {
      if (line.quantidade <= 0) {
        throw ArgumentError.value(
          line.quantidade,
          'quantidade',
          'A quantidade devolvida deve ser maior que zero.',
        );
      }
      if (line.maxReturnableQuantity != null &&
          line.quantidade > line.maxReturnableQuantity!) {
        throw ArgumentError.value(
          line.quantidade,
          'quantidade',
          'A quantidade devolvida excede o saldo disponível na venda.',
        );
      }
      returnedTotal += line.totalCents;
    }

    var newTotal = MoneyCents.zero;
    for (final line in newItems) {
      if (line.quantidade <= 0) {
        throw ArgumentError.value(
          line.quantidade,
          'quantidade',
          'A quantidade do novo item deve ser maior que zero.',
        );
      }
      newTotal += line.totalCents;
    }

    final difference = newTotal - returnedTotal;
    final abatements = <InstallmentAbatement>[];
    var remainingCredit = MoneyCents.zero;

    if (difference.cents < 0) {
      var remainingToSettle = -difference;

      if (negativePreference == 'abatimento_parcelas') {
        final ordered = List<OpenInstallment>.from(openInstallments)
          ..sort((a, b) => b.numeroParcela.compareTo(a.numeroParcela));

        for (final installment in ordered) {
          if (remainingToSettle.cents <= 0) break;
          if (installment.valorCents.cents <= 0) continue;

          final abateCents =
              installment.valorCents.cents <= remainingToSettle.cents
                  ? installment.valorCents
                  : remainingToSettle;
          final remainingInstallment = installment.valorCents - abateCents;

          abatements.add(
            InstallmentAbatement(
              installmentId: installment.id,
              numeroParcela: installment.numeroParcela,
              abatedCents: abateCents,
              remainingCents: remainingInstallment,
            ),
          );
          remainingToSettle -= abateCents;
        }
      }

      if (remainingToSettle.cents > 0) {
        remainingCredit = remainingToSettle;
      }
    }

    return ExchangeSummary(
      returnedTotalCents: returnedTotal,
      newTotalCents: newTotal,
      differenceCents: difference,
      installmentAbatements: List.unmodifiable(abatements),
      remainingCreditOrRefundCents: remainingCredit,
    );
  }
}
