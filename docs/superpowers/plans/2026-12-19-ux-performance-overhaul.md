# UX, Performance & Responsividade (Venstoque) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Corrigir todas as inconsistências de UX relatadas nas 6 telas principais (Clientes, Receber, Vender, Estoque, Dashboard e Histórico de Vendas) e eliminar os gargalos reais de desempenho em dispositivos Android modestos, aplicando heurísticas de Nielsen, Lei de Jakob, Lei de Fitts, virtualização de listas e layout responsivo.

**Architecture:** Manter a arquitetura em camadas existente (`Screen -> Provider -> Isar -> SyncService -> Supabase`) sem alterações de schema Supabase, isolando cálculos derivados/memoização fora de loops de `build()`, padronizando formatadores cacheados (`AppFormatters`) e busca com debounce (`CustomSearchBar`), e substituindo widgets não-virtualizados (`ExpansionTile` com `.map().toList()`, `Stepper` + `shrinkWrap: true`) por `ListView.builder` virtualizado com rodapé fixo (`SafeArea`) e alvos táteis mínimos de 48×48dp.

**Tech Stack:** Flutter (Material 3, dark theme, `pt_BR`), `provider`, `intl`, `fl_chart`, `flutter_test`.

**Spec:** Solicitação direta do usuário em 19/12/2026 (diagnóstico de causas raízes validado no código real via `systematic-debugging`).

## Global Constraints

- Textos de UI estritamente em português do Brasil (`pt_BR`), preservando tema escuro e `AppColors`.
- Nenhuma alteração de schema Supabase, tabelas, colunas ou regras de persistência.
- Preservar todos os arquivos já modificados/não commitados no worktree (Tasks 1–5 de edição/troca/cancelamento).
- Alvos táteis interativos (especialmente setinha de expansão, botões de ação e rodapé) com área mínima de `48×48dp` (Lei de Fitts / WCAG).
- Listas com 50+ itens nunca podem usar `shrinkWrap: true` com `NeverScrollableScrollPhysics()` nem `.map().toList()` dentro de `ExpansionTile`; usar sempre `ListView.builder` / `ListView.separated` virtualizado.
- Imagens de rede em listas devem definir `cacheWidth` / `cacheHeight` proporcionais à miniatura para evitar picos de RAM em aparelhos modestos.
- Verificação obrigatória ao final de cada task e da entrega: `fvm dart format --output=none --set-exit-if-changed lib test tool`, `fvm flutter analyze`, `fvm flutter test -j 1`.

## Review Focus

- **Lista vazia vs. lista aguardando filtro (Clientes e Estoque):** usuário sem busca e sem filtro vê mensagem orientativa clara (não "Nenhum item encontrado"), enquanto busca sem resultado mostra "Nenhum cliente/produto encontrado" — ambos os estados distintos testados.
- **Lista grande de clientes na Nova Venda (50+ resultados):** o botão "Continuar" no rodapé fixo permanece visível e clicável imediatamente após selecionar o cliente, sem precisar rolar a lista.
- **Toque acidental no Histórico de Vendas:** tocar no nome do mês ou nos totais NÃO expande o mês; somente tocar no botão da setinha (≥ 48×48dp) expande/recolhe, e todos os meses iniciam recolhidos.
- **Parcela vencida na tela de detalhe (`ReceivableDetailScreen`):** abrir card na lista de Receber exibe nome, descrição, vencimento, multa informativa CDC (2%) se atrasada, e botões de Cobrar e Quitar funcionando com atualização da lista após quitar.
- **Digitação rápida + limpeza da busca com debounce:** limpar no botão `X` ou confirmar no teclado (`onSubmitted`) dispara imediatamente sem esperar o timer de debounce, e dar `dispose()` durante um timer pendente não lança erro.

---

## Mapa de Arquivos

| Arquivo | Ação | Responsabilidade |
| :--- | :--- | :--- |
| `lib/utils/formatters.dart` | Modify | Cachear instâncias `NumberFormat`/`DateFormat` (`static final`) e adicionar `formatMonthYear(DateTime)`. |
| `lib/widgets/custom_search_bar.dart` | Modify | Adicionar suporte a `debounceDuration` opcional com cancelamento no `dispose()` e bypass imediato ao limpar/`onSubmitted`. |
| `lib/main.dart` | Modify | Evitar rebuilds globais de `BootstrapGate` após `_ready == true`. |
| `lib/screens/customers/customer_list_screen.dart` | Modify | Exibir lista apenas com busca ou filtro ativo, adicionar opção de limpar filtro, debounce na busca e memoização da filtragem/ordenação. |
| `lib/screens/sales/receivables_screen.dart` | Modify | Simplificar card para nome + descrição + vencimento + valor + chevron; pré-parsear datas fora do `sort()`; navegar para `ReceivableDetailScreen` ao tocar no card. |
| `lib/screens/sales/receivable_detail_screen.dart` | Create | Tela dedicada de detalhes da parcela com botões grandes (≥ 48dp) para Cobrar (WhatsApp) e Quitar (parcial, parcela, compra). |
| `lib/screens/sales/new_sale_screen.dart` | Modify | Substituir `Stepper` + `shrinkWrap` por cabeçalho de etapas + corpo `Expanded` com `ListView.builder` virtualizado + rodapé fixo (`SafeArea`) sempre visível. |
| `lib/screens/stock/stock_management_screen.dart` | Modify | Exibir lista apenas com busca/categoria/ordenação ativa; card compacto com miniatura (`48×48`, `cacheWidth: 96`), nome, fornecedor, custo e quantidade. |
| `lib/screens/dashboard/dashboard_screen.dart` | Modify | Renomear card para `'Total vendido (últimos 12 meses)'`, remover lookup O(K²) na legenda/gráfico e tornar grid responsivo via `LayoutBuilder`. |
| `lib/screens/sales/sale_history_screen.dart` | Modify | Substituir `ExpansionTile` por lista achatada virtualizada em `ListView.builder`; meses recolhidos por padrão; expansão exclusiva na setinha (`48×48dp`); memoização do agrupamento. |
| `test/formatters_and_search_bar_test.dart` | Create | Testes de `AppFormatters` (incluindo `formatMonthYear`) e `CustomSearchBar` (debounce, clear imediato, dispose seguro). |
| `test/customer_list_screen_test.dart` | Create | Testes da tela de Clientes (estado inicial sem lista solta, busca, filtros, estado vazio). |
| `test/receivables_screen_test.dart` | Create | Testes da tela de Receber (cards limpos sem botões inline) + navegação para `ReceivableDetailScreen` (botões Cobrar/Quitar e multa CDC). |
| `test/new_sale_screen_test.dart` | Create | Testes da Nova Venda com 50+ clientes verificando rodapé fixo visível sem scroll e navegação entre passos. |
| `test/stock_management_screen_test.dart` | Create | Testes da tela de Estoque (estado inicial sob demanda, filtro por categoria/busca, card compacto com miniatura/fornecedor/custo/quantidade). |
| `test/dashboard_screen_test.dart` | Create | Testes da tela de Dashboard verificando copy `'Total vendido (últimos 12 meses)'` e renderização responsiva. |
| `test/sales_history_screen_test.dart` | Create | Testes do Histórico de Vendas (meses recolhidos, toque no título não expande, toque na setinha ≥ 48dp expande/recolhe). |

---

### Task 1: Núcleo de Performance (`AppFormatters` cacheado, `CustomSearchBar` com debounce e `BootstrapGate`)

**Files:**
- Modify: `lib/utils/formatters.dart:1-17`
- Modify: `lib/widgets/custom_search_bar.dart:1-66`
- Modify: `lib/main.dart:269-277`
- Test: `test/formatters_and_search_bar_test.dart`

**Interfaces:**
- Produces:
  - `AppFormatters.formatCurrency(double value) -> String` (usando `static final NumberFormat`)
  - `AppFormatters.formatDate(DateTime date) -> String` (usando `static final DateFormat`)
  - `AppFormatters.formatDateTime(DateTime date) -> String` (usando `static final DateFormat`)
  - `AppFormatters.formatMonthYear(DateTime date) -> String` (formato `'MMMM / yyyy'` em `pt_BR`, em maiúsculas ou capitalizado conforme uso)
  - `CustomSearchBar({Key? key, required String hintText, ValueChanged<String>? onChanged, ValueChanged<String>? onSubmitted, Duration? debounceDuration})`

- [ ] **Step 1: Escrever testes falhando em `test/formatters_and_search_bar_test.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:venstoque/utils/formatters.dart';
import 'package:venstoque/widgets/custom_search_bar.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  test('AppFormatters formata moeda, data e mês/ano consistentemente', () {
    expect(AppFormatters.formatCurrency(1234.5), contains('1.234,50'));
    expect(AppFormatters.formatDate(DateTime(2026, 12, 19)), '19/12/2026');
    expect(
      AppFormatters.formatMonthYear(DateTime(2026, 12, 1)).toLowerCase(),
      'dezembro / 2026',
    );
  });

  testWidgets('CustomSearchBar aplica debounce em onChanged e limpa imediatamente no X', (tester) async {
    final values = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomSearchBar(
            hintText: 'Buscar...',
            debounceDuration: const Duration(milliseconds: 200),
            onChanged: values.add,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'mar');
    await tester.pump(const Duration(milliseconds: 100));
    expect(values, isEmpty);

    await tester.enterText(find.byType(TextField), 'maria');
    await tester.pump(const Duration(milliseconds: 220));
    expect(values, ['maria']);

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();
    expect(values, ['maria', '']);
  });

  testWidgets('CustomSearchBar cancela timer no dispose sem erro', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomSearchBar(
            hintText: 'Buscar...',
            debounceDuration: const Duration(milliseconds: 300),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 350));
  });
}
```

- [ ] **Step 2: Rodar o teste para confirmar que falha**

Run: `fvm flutter test test/formatters_and_search_bar_test.dart`
Expected: FAIL (`formatMonthYear` e `debounceDuration` ainda não existem).

- [ ] **Step 3: Implementar cache em `AppFormatters`, debounce em `CustomSearchBar` e otimização em `BootstrapGate`**

- Em `lib/utils/formatters.dart`: criar `static final _currencyFormat = NumberFormat.simpleCurrency(locale: 'pt_BR');`, `static final _dateFormat = DateFormat('dd/MM/yyyy');`, `static final _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');`, `static final _monthYearFormat = DateFormat('MMMM / yyyy', 'pt_BR');` e expor `static String formatMonthYear(DateTime date)`.
- Em `lib/widgets/custom_search_bar.dart`: adicionar `final Duration? debounceDuration;`, gerenciar `Timer? _debounce` em `_CustomSearchBarState`, cancelar no `dispose()`, disparar imediatamente ao clicar no `Icons.clear` e no `onSubmitted`.
- Em `lib/main.dart`: em `_BootstrapGateState.build`, retornar `const MainNavigation()` antes de chamar `context.watch<...>()` quando `_ready` já for `true`, evitando rebuilds desnecessários no topo da árvore.

- [ ] **Step 4: Rodar testes e verificar que passam**

Run: `fvm flutter test test/formatters_and_search_bar_test.dart`
Expected: PASS (3/3).

---

### Task 2: Tela de Clientes (`CustomerListScreen`) — Listagem Sob Demanda + Memoização

**Files:**
- Modify: `lib/screens/customers/customer_list_screen.dart:16-307`
- Test: `test/customer_list_screen_test.dart`

**Interfaces:**
- Consumes: `CustomSearchBar(debounceDuration: const Duration(milliseconds: 220))`, `AppFormatters.formatCurrency`
- Produces: `CustomerListScreen` que só exibe cards quando `_searchQuery.trim().isNotEmpty || _selectedFilter != null`, com opção de limpar filtro (`'Todos os clientes (A–Z)'` disponível como filtro explícito + botão `'Limpar'` quando um filtro está ativo).

- [ ] **Step 1: Escrever testes falhando em `test/customer_list_screen_test.dart`**

Testes devem verificar:
1. Estado inicial (sem busca e sem filtro): exibe mensagem orientativa `'Pesquise um cliente pelo nome ou escolha um filtro para listar.'` e **não** renderiza cards soltos de clientes.
2. Ao digitar na busca (após `pump(Duration(milliseconds: 250))`): exibe apenas os clientes correspondentes.
3. Ao selecionar `'Maiores Devedores'` no dropdown: exibe os clientes ordenados pelo maior valor pendente.
4. Busca sem resultado exibe `'Nenhum cliente encontrado.'`.

- [ ] **Step 2: Rodar o teste para confirmar que falha**

Run: `fvm flutter test test/customer_list_screen_test.dart`
Expected: FAIL (atualmente lista todos os clientes logo ao abrir).

- [ ] **Step 3: Atualizar `CustomerListScreen` em `lib/screens/customers/customer_list_screen.dart`**

- Incluir `'Todos os clientes (A–Z)'` nas opções de filtro (além de Maiores/Menores Devedores e Compradores) e exibir um `TextButton` `'Limpar filtro'` quando `_selectedFilter != null`.
- Quando `_searchQuery.trim().isEmpty && _selectedFilter == null`, não filtrar nem ordenar a lista; renderizar um estado vazio orientativo leve (ícone de busca + texto claro + total de clientes cadastrados como contexto — Nielsen #1 Visibilidade do Status).
- Usar `debounceDuration: const Duration(milliseconds: 220)` na `CustomSearchBar`.
- Memoizar a lista filtrada/ordenada por identidade de referência `(customers, _searchQuery, _selectedFilter)` e envolver cada card com `RepaintBoundary`.
- Em telas largas (`LayoutBuilder`), limitar largura máxima com `ConstrainedBox(maxWidth: 800)`.

- [ ] **Step 4: Rodar testes e verificar que passam**

Run: `fvm flutter test test/customer_list_screen_test.dart`
Expected: PASS.

---

### Task 3: Tela de Receber (`ReceivablesScreen`) + Tela de Detalhes da Parcela (`ReceivableDetailScreen`)

**Files:**
- Create: `lib/screens/sales/receivable_detail_screen.dart`
- Modify: `lib/screens/sales/receivables_screen.dart:16-301`
- Test: `test/receivables_screen_test.dart`

**Interfaces:**
- Consumes: `SaleProvider`, `StoreNameProvider`, `AppFormatters`, `MoneyCents`, `InstallmentPenaltyCalculator`, `buildCollectionMessage`, `WhatsAppHelper`
- Produces:
  - `ReceivableDetailScreen({super.key, required Map<String, dynamic> installment})` — tela completa com resumo da parcela, multa CDC (2%) quando vencida, total pendente da venda e botões grandes (≥ 48dp) **Cobrar no WhatsApp** e **Quitar** (Quitar parcela, Pagamento parcial, Quitar compra).
  - Card limpo em `ReceivablesScreen`: apenas nome do cliente, descrição (1 linha), data de vencimento, valor e chevron (`Icons.chevron_right`).

- [ ] **Step 1: Escrever testes falhando em `test/receivables_screen_test.dart`**

Testes devem verificar:
1. Na lista de `ReceivablesScreen`, o card exibe nome do cliente, descrição e `'Vence em: dd/MM/yyyy'`, e **NÃO** exibe os botões `'COBRAR'` nem `'QUITAR'`.
2. Ao tocar no card, navega para `ReceivableDetailScreen`, que exibe nome, descrição, vencimento, valor, botão `'Cobrar no WhatsApp'` e botão `'Quitar'` (com altura ≥ 48dp).
3. Para parcela vencida, `ReceivableDetailScreen` exibe a linha informativa `'Multa máx. CDC (2%)'`.

- [ ] **Step 2: Rodar o teste para confirmar que falha**

Run: `fvm flutter test test/receivables_screen_test.dart`
Expected: FAIL (`ReceivableDetailScreen` não existe e botões aparecem inline no card).

- [ ] **Step 3: Criar `lib/screens/sales/receivable_detail_screen.dart` e simplificar `lib/screens/sales/receivables_screen.dart`**

- Extrair os fluxos `_chargeInstallment`, `_showPaymentDialog`, `_showPartialPaymentDialog`, `_payPartial`, `_settleInstallment` e `_settleSale` para `ReceivableDetailScreen` (reutilizando `SaleProvider` e `StoreNameProvider` via `context.read`).
- Em `ReceivablesScreen`:
  - Pré-parsear `DateTime` de `data_vencimento` em um objeto leve `_ReceivableRow` antes de ordenar (evita centenas de `DateTime.parse()` dentro do `sort()`).
  - Usar `debounceDuration: const Duration(milliseconds: 220)` na `CustomSearchBar`.
  - Card compacto com `InkWell` / `ListTile(onTap: ...)` mostrando: nome, descrição (1 linha com ellipsis), `Vence em: dd/MM/yyyy` (cor `AppColors.warning` se vencida), valor à direita e `Icons.chevron_right`.
  - Envolver cada item em `RepaintBoundary`.

- [ ] **Step 4: Rodar testes e verificar que passam**

Run: `fvm flutter test test/receivables_screen_test.dart`
Expected: PASS.

---

### Task 4: Tela de Vender (`NewSaleScreen`) — Fluxo com Rodapé Fixo + Lista Virtualizada

**Files:**
- Modify: `lib/screens/sales/new_sale_screen.dart:16-361`
- Test: `test/new_sale_screen_test.dart`

**Interfaces:**
- Consumes: `CustomerProvider`, `StockProvider`, `SaleProvider`, `CustomSearchBar`, `AppFormatters`
- Produces: `NewSaleScreen` com indicador de etapas fixo no topo, conteúdo `Expanded` virtualizado (zero `shrinkWrap: true` em listas de busca!) e barra de ação fixa no rodapé (`SafeArea`) sempre visível.

- [ ] **Step 1: Escrever testes falhando em `test/new_sale_screen_test.dart`**

Testes devem verificar:
1. Com 60 clientes retornados pela busca no Passo 1, selecionar o 1º cliente mantém o botão `'Continuar'` **visível na tela e clicável sem precisar rolar a lista**.
2. Sem cliente selecionado, `'Continuar'` fica desabilitado (prevenção de erro — Nielsen #5).
3. Clicar em `'Continuar'` avança para o Passo 2 (Itens), onde o rodapé fixo exibe o total do carrinho + `'Voltar'` e `'Continuar'`.
4. No Passo 3 (Pagamento), o rodapé exibe `'Voltar'` e `'Finalizar Venda'`.

- [ ] **Step 2: Rodar o teste para confirmar que falha**

Run: `fvm flutter test test/new_sale_screen_test.dart`
Expected: FAIL (no `Stepper` atual, com 60 clientes o botão `'Continuar'` fica fora da viewport no final da lista).

- [ ] **Step 3: Refatorar layout de `NewSaleScreen` em `lib/screens/sales/new_sale_screen.dart`**

- Substituir `Stepper` por:
  - `_buildStepHeader()`: barra compacta horizontal com os 3 passos (`1. Cliente`, `2. Itens`, `3. Pagamento`) permitindo tocar em passos já concluídos para voltar.
  - `Expanded(child: ...)` contendo o conteúdo do passo atual:
    - **Passo 0 (Cliente):** `Column` com título + `CustomSearchBar` + banner compacto do cliente selecionado (se houver) + `Expanded(child: ListView.builder(...))` virtualizado (sem `shrinkWrap: true`!).
    - **Passo 1 (Itens):** `Column` com `CustomSearchBar` (com debounce 200ms) + `Expanded` com lista virtualizada de produtos (e resumo compacto/sheet ou lista rolável do carrinho sem `shrinkWrap` pesado).
    - **Passo 2 (Pagamento):** `SingleChildScrollView` com as opções de pagamento + resumo do cliente e total.
  - `bottomNavigationBar: SafeArea(...)`: barra fixa com altura confortável (`minHeight: 48` nos botões), exibindo `'Voltar'` (passos 1 e 2) e `'Continuar'` / `'Finalizar Venda'` (sempre acessível, independente do tamanho da lista!).
- Preservar integralmente `_finalize()` e `_executeSale()` existentes (incluindo `MoneyCents.splitInstallments`).

- [ ] **Step 4: Rodar testes e verificar que passam**

Run: `fvm flutter test test/new_sale_screen_test.dart`
Expected: PASS.

---

### Task 5: Tela de Estoque (`StockManagementScreen`) — Busca/Categoria Sob Demanda + Cards Compactos com Miniatura

**Files:**
- Modify: `lib/screens/stock/stock_management_screen.dart:21-370`
- Test: `test/stock_management_screen_test.dart`

**Interfaces:**
- Consumes: `StockProvider`, `CustomSearchBar`, `AppFormatters`, `ProdutoModel` (`imagemUrl`, `fotos`, `nome`, `fornecedor`, `precoCusto`, `quantidadeEstoque`)
- Produces: `StockManagementScreen` com listagem sob demanda (só mostra produtos após busca, seleção de categoria ou ordenação) e card compacto (`_ProductCompactCard`) com miniatura `48×48` (`cacheWidth: 96`, `cacheHeight: 96`), nome, fornecedor, custo e quantidade.

- [ ] **Step 1: Escrever testes falhando em `test/stock_management_screen_test.dart`**

Testes devem verificar:
1. Estado inicial (sem busca, sem categoria selecionada e sem ordenação): exibe mensagem orientativa `'Pesquise um produto ou selecione uma categoria para listar.'` e **não** despeja produtos na tela.
2. Ao selecionar uma categoria no dropdown (ou digitar na busca): exibe os produtos correspondentes.
3. Cada card compacto exibe **miniatura** (ícone fallback quando sem foto), **nome**, **fornecedor**, **custo** (`Custo: R$ ...`) e **quantidade** (`Qtd: N`), sem poluir com 4+ linhas de texto.

- [ ] **Step 2: Rodar o teste para confirmar que falha**

Run: `fvm flutter test test/stock_management_screen_test.dart`
Expected: FAIL (hoje `_selectedCategory` inicia em `'Todas'` e exibe todos os produtos de imediato, sem miniatura).

- [ ] **Step 3: Atualizar `StockManagementScreen` em `lib/screens/stock/stock_management_screen.dart`**

- Iniciar `_selectedCategory = null` (hint `'Categoria'`), mantendo `'Todas'` como opção explícita no dropdown para quem quiser listar tudo.
- Só processar/exibir a lista quando `_searchQuery.trim().isNotEmpty || _selectedCategory != null || _selectedFilter != null`; caso contrário, mostrar estado orientativo limpo + resumo rápido de quantos produtos existem cadastrados.
- Usar `debounceDuration: const Duration(milliseconds: 220)` na `CustomSearchBar`.
- Memoizar `sortedCategories` e `processedProducts` para não reprocessar 1.867 itens em rebuilds sem mudança de entrada.
- Redesenhar o card de produto para layout compacto (~72–80dp de altura):
  - Leading: `ClipRRect(borderRadius: BorderRadius.circular(8))` `48×48` com `Image.network(thumbUrl, width: 48, height: 48, cacheWidth: 96, cacheHeight: 96, fit: BoxFit.cover, errorBuilder: ...)` quando houver `product.imagemUrl` ou `product.fotos.isNotEmpty`, senão container escuro `48×48` com `Icons.inventory_2_outlined`.
  - Centro: `Text(product.nome, maxLines: 1, overflow: TextOverflow.ellipsis)` + linha secundária compacta `'${fornecedor} • Custo: ${custo}'` (`maxLines: 1, overflow: TextOverflow.ellipsis`).
  - Trailing: badge compacto de quantidade (`'Qtd: ${product.quantidadeEstoque}'` com cor semântica) + `PopupMenuButton` (Editar / Remover).
  - `onTap` no card abre `_openProductForm(product)`.
  - Envolver em `RepaintBoundary` e adicionar `padding: const EdgeInsets.fromLTRB(16, 0, 16, 140)` na lista para os 2 FABs não tamparem o último item.

- [ ] **Step 4: Rodar testes e verificar que passam**

Run: `fvm flutter test test/stock_management_screen_test.dart`
Expected: PASS.

---

### Task 6: Tela do Dashboard (`DashboardScreen`) — Terminologia "Total vendido" + Memoização + Responsividade

**Files:**
- Modify: `lib/screens/dashboard/dashboard_screen.dart:51-271`
- Test: `test/dashboard_screen_test.dart`

**Interfaces:**
- Consumes: `SaleProvider`, `StockProvider`, `AppFormatters`, `SummaryCard`
- Produces: `DashboardScreen` exibindo `'Total vendido (últimos 12 meses)'`, cálculo memoizado e sem lookup O(K²) na legenda do gráfico.

- [ ] **Step 1: Escrever teste falhando em `test/dashboard_screen_test.dart`**

Teste deve verificar:
1. Renderiza `'Total vendido (últimos 12 meses)'` e **NÃO** renderiza `'Total comprado (últimos 12 meses)'`.
2. Renderiza `'Total a receber'` com o valor formatado corretamente.

- [ ] **Step 2: Rodar o teste para confirmar que falha**

Run: `fvm flutter test test/dashboard_screen_test.dart`
Expected: FAIL (ainda exibe `'Total comprado (últimos 12 meses)'`).

- [ ] **Step 3: Atualizar `DashboardScreen` em `lib/screens/dashboard/dashboard_screen.dart`**

- Trocar `'Total comprado (últimos 12 meses)'` por `'Total vendido (últimos 12 meses)'`.
- Substituir `topCategories.keys.toList().indexOf(e.key)` por iteração indexada (`entries.indexed` ou `List.generate`) — O(K) em vez de O(K²).
- Memoizar os agregados (`monthlySales`, `receivables`, `topCategories`, `totalItensEstoque`) no estado da tela comparando as referências das listas `(sales.sales, sales.receivables, stock.products)`.
- Usar `LayoutBuilder` para adaptar o grid de `SummaryCard` (`crossAxisCount: constraints.maxWidth >= 600 ? 4 : 2`, `childAspectRatio` ajustado para evitar overflow vertical).

- [ ] **Step 4: Rodar testes e verificar que passam**

Run: `fvm flutter test test/dashboard_screen_test.dart`
Expected: PASS.

---

### Task 7: Histórico de Vendas (`SalesHistoryScreen`) — Expansão Exclusiva na Setinha (≥ 48dp) + Virtualização

**Files:**
- Modify: `lib/screens/sales/sale_history_screen.dart:21-352`
- Test: `test/sales_history_screen_test.dart`

**Interfaces:**
- Consumes: `SaleProvider`, `AppFormatters.formatMonthYear`, `AppFormatters.formatCurrency`, `AppFormatters.formatDate`
- Produces: `SalesHistoryScreen` com `ListView.builder` virtualizado de linhas achatadas (cabeçalho de mês + eventos somente dos meses expandidos), meses inicialmente recolhidos, e botão de setinha (`Key('month_toggle_YYYY-MM')`, `minWidth: 48`, `minHeight: 48`) como único gatilho de expansão.

- [ ] **Step 1: Escrever testes falhando em `test/sales_history_screen_test.dart`**

Testes devem verificar:
1. Todos os meses iniciam **recolhidos** (nenhum card de venda visível ao abrir a tela).
2. Tocar no nome do mês (ex.: `'DEZEMBRO / 2026'`) **NÃO** expande a lista de vendas.
3. Tocar no botão da setinha (`IconButton` com tooltip `'Expandir mês'`) expande as vendas daquele mês; tocar novamente (`'Recolher mês'`) recolhe.
4. O botão da setinha possui tamanho renderizado `width >= 48` e `height >= 48`.

- [ ] **Step 2: Rodar o teste para confirmar que falha**

Run: `fvm flutter test test/sales_history_screen_test.dart`
Expected: FAIL (hoje usa `ExpansionTile` com `initiallyExpanded: index == 0` e toque em toda a linha expande).

- [ ] **Step 3: Refatorar `SalesHistoryScreen` em `lib/screens/sales/sale_history_screen.dart`**

- Manter `final Set<DateTime> _expandedMonths = <DateTime>{};` (inicia vazio).
- Memoizar o resultado de `_groupHistory` e a ordenação dos eventos por mês quando `provider.salesHistory` não mudou (por referência `identical`).
- Montar uma lista achatada `_HistoryRow` (`_MonthHeaderRow` + `_SaleEventRow` somente para meses presentes em `_expandedMonths`) e renderizar com um único `ListView.builder` (100% virtualizado — mesmo um mês com 300 vendas só instancia os ~8 itens visíveis na tela!).
- No cabeçalho do mês (`_buildMonthHeader`): layout `Row` sem `InkWell`/`GestureDetector` no texto do mês; à direita, `IconButton` dedicado com `constraints: const BoxConstraints(minWidth: 48, minHeight: 48)`, `icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more)`, `tooltip: isExpanded ? 'Recolher mês' : 'Expandir mês'`, `onPressed: () => setState(...)`.
- Usar `AppFormatters.formatMonthYear(monthKey)` cacheado e envolver linhas em `RepaintBoundary`.

- [ ] **Step 4: Rodar testes e verificar que passam**

Run: `fvm flutter test test/sales_history_screen_test.dart`
Expected: PASS.

---

### Task 8: Verificação Final Completa

**Files:**
- Test: toda a suíte (`test/`)

- [ ] **Step 1: Verificar formatação**

Run: `fvm dart format --output=none --set-exit-if-changed lib test tool`
Expected: saída vazia, exit code `0`.

- [ ] **Step 2: Rodar análise estática**

Run: `fvm flutter analyze`
Expected: `No issues found!`.

- [ ] **Step 3: Rodar toda a suíte de testes**

Run: `fvm flutter test -j 1`
Expected: todos os testes passando (187 existentes + novos testes das Tasks 1–7).
