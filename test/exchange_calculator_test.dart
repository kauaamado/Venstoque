import 'package:flutter_test/flutter_test.dart';
import 'package:venstoque/utils/exchange_calculator.dart';
import 'package:venstoque/utils/money_cents.dart';

void main() {
  group('ExchangeCalculator', () {
    test('Frozen R\$ 160 -> Superpoderosas R\$ 200 gera diferença +R\$ 40', () {
      final summary = ExchangeCalculator.evaluate(
        returnedItems: const [
          ExchangeLine(
            produtoId: 'frozen',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(16000),
            custoUnitarioSnapshotCents: MoneyCents(9000),
            condicao: 'bom_estado',
            maxReturnableQuantity: 1,
          ),
        ],
        newItems: const [
          ExchangeLine(
            produtoId: 'superpoderosas',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(20000),
            custoUnitarioSnapshotCents: MoneyCents(11000),
          ),
        ],
        openInstallments: const [],
        negativePreference: 'abatimento_parcelas',
      );

      expect(summary.returnedTotalCents, const MoneyCents(16000));
      expect(summary.newTotalCents, const MoneyCents(20000));
      expect(summary.differenceCents, const MoneyCents(4000));
      expect(summary.installmentAbatements, isEmpty);
      expect(summary.remainingCreditOrRefundCents, MoneyCents.zero);
    });

    test('mesmo valor (R\$ 160 -> R\$ 160) gera diferença zero', () {
      final summary = ExchangeCalculator.evaluate(
        returnedItems: const [
          ExchangeLine(
            produtoId: 'frozen',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(16000),
            custoUnitarioSnapshotCents: MoneyCents(9000),
            maxReturnableQuantity: 1,
          ),
        ],
        newItems: const [
          ExchangeLine(
            produtoId: 'outro',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(16000),
            custoUnitarioSnapshotCents: MoneyCents(9500),
          ),
        ],
        openInstallments: const [],
        negativePreference: 'abatimento_parcelas',
      );

      expect(summary.differenceCents, MoneyCents.zero);
      expect(summary.remainingCreditOrRefundCents, MoneyCents.zero);
      expect(summary.installmentAbatements, isEmpty);
    });

    test(
        'diferença negativa abate das últimas parcelas em aberto sem ficar negativa',
        () {
      final summary = ExchangeCalculator.evaluate(
        returnedItems: const [
          ExchangeLine(
            produtoId: 'p1',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(20000),
            custoUnitarioSnapshotCents: MoneyCents(10000),
            maxReturnableQuantity: 1,
          ),
        ],
        newItems: const [
          ExchangeLine(
            produtoId: 'p2',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(14000),
            custoUnitarioSnapshotCents: MoneyCents(7000),
          ),
        ],
        openInstallments: const [
          OpenInstallment(
            id: 'parc-1',
            numeroParcela: 1,
            valorCents: MoneyCents(8000),
          ),
          OpenInstallment(
            id: 'parc-2',
            numeroParcela: 2,
            valorCents: MoneyCents(8000),
          ),
        ],
        negativePreference: 'abatimento_parcelas',
      );

      expect(summary.differenceCents, const MoneyCents(-6000));
      expect(summary.installmentAbatements, hasLength(1));
      expect(summary.installmentAbatements.single.installmentId, 'parc-2');
      expect(
        summary.installmentAbatements.single.abatedCents,
        const MoneyCents(6000),
      );
      expect(
        summary.installmentAbatements.single.remainingCents,
        const MoneyCents(2000),
      );
      expect(summary.remainingCreditOrRefundCents, MoneyCents.zero);
    });

    test('diferença negativa sem parcelas em aberto gera crédito/estorno', () {
      final summary = ExchangeCalculator.evaluate(
        returnedItems: const [
          ExchangeLine(
            produtoId: 'p1',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(20000),
            custoUnitarioSnapshotCents: MoneyCents(10000),
            maxReturnableQuantity: 1,
          ),
        ],
        newItems: const [
          ExchangeLine(
            produtoId: 'p2',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(14000),
            custoUnitarioSnapshotCents: MoneyCents(7000),
          ),
        ],
        openInstallments: const [],
        negativePreference: 'credito_loja',
      );

      expect(summary.differenceCents, const MoneyCents(-6000));
      expect(summary.installmentAbatements, isEmpty);
      expect(summary.remainingCreditOrRefundCents, const MoneyCents(6000));
    });

    test(
        'diferença negativa maior que parcelas em aberto gera crédito do resto',
        () {
      final summary = ExchangeCalculator.evaluate(
        returnedItems: const [
          ExchangeLine(
            produtoId: 'p1',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(20000),
            custoUnitarioSnapshotCents: MoneyCents(10000),
            maxReturnableQuantity: 1,
          ),
        ],
        newItems: const [
          ExchangeLine(
            produtoId: 'p2',
            quantidade: 1,
            valorUnitarioCents: MoneyCents(10000),
            custoUnitarioSnapshotCents: MoneyCents(5000),
          ),
        ],
        openInstallments: const [
          OpenInstallment(
            id: 'parc-1',
            numeroParcela: 1,
            valorCents: MoneyCents(6000),
          ),
        ],
        negativePreference: 'abatimento_parcelas',
      );

      expect(summary.differenceCents, const MoneyCents(-10000));
      expect(summary.installmentAbatements.single.abatedCents,
          const MoneyCents(6000));
      expect(
          summary.installmentAbatements.single.remainingCents, MoneyCents.zero);
      expect(summary.remainingCreditOrRefundCents, const MoneyCents(4000));
    });

    test('rejeita devolução com quantidade <= 0 ou acima da vendida', () {
      expect(
        () => ExchangeCalculator.evaluate(
          returnedItems: const [
            ExchangeLine(
              produtoId: 'p1',
              quantidade: 0,
              valorUnitarioCents: MoneyCents(10000),
              custoUnitarioSnapshotCents: MoneyCents(5000),
              maxReturnableQuantity: 1,
            ),
          ],
          newItems: const [],
          openInstallments: const [],
          negativePreference: 'credito_loja',
        ),
        throwsArgumentError,
      );

      expect(
        () => ExchangeCalculator.evaluate(
          returnedItems: const [
            ExchangeLine(
              produtoId: 'p1',
              quantidade: 3,
              valorUnitarioCents: MoneyCents(10000),
              custoUnitarioSnapshotCents: MoneyCents(5000),
              maxReturnableQuantity: 2,
            ),
          ],
          newItems: const [],
          openInstallments: const [],
          negativePreference: 'credito_loja',
        ),
        throwsArgumentError,
      );
    });
  });
}
