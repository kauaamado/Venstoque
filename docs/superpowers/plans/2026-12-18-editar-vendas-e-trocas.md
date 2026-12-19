# Editar Vendas, Trocas e Cancelamento Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Permitir editar metadados de vendas finalizadas, cancelar vendas com estorno integral e registrar trocas de produtos vinculadas à venda original (ex.: Maleta Frozen R$ 160 → Meninas Superpoderosas R$ 200, com diferença de R$ 40 à vista ou parcelada, ou abatimento/crédito quando a diferença for negativa), com sincronização offline-first no app Venstoque, ledger imutável no Supabase e visualização no Painel Web.

**Architecture:** A venda original permanece imutável como registro histórico principal (`vendas` + `itens_venda` com `custo_unitario_snapshot`). Trocas são modeladas em `public.trocas_venda` e `public.troca_itens` vinculadas à `venda_id`, gerando movimentos idempotentes no Stock Ledger (`public.movimentacoes_estoque`), ajuste financeiro da diferença (pagamento avulso, nova parcela, abatimento em parcelas em aberto ou crédito em `public.clientes_credito`) e trilha append-only em `public.audit_logs`.

**Tech Stack:** Flutter (Provider, Isar, `MoneyCents` em centavos), PostgreSQL / Supabase (Migrations, RLS, RPCs idempotentes Sync V2), Next.js 16 (Painel Web somente leitura/auditoria na fase inicial).

**Spec:** Decisões definidas via `/grill-me` em 2026-12-18 (Escopo: Venstoque Flutter + Supabase primeiro, depois Painel Web; Modelo: Troca vinculada à venda original; Diferença positiva à vista ou crediário / negativa abate parcelas em aberto ou gera crédito/estorno; Edição de metadados + cancelamento com motivo obrigatório; Condição do item devolvido: bom estado retorna ao estoque pelo `custo_unitario_snapshot` original vs. avaria vai para `quebra_perda`; RBAC: Proprietário/Gerente sempre, Vendedor configurável).

## Global Constraints

- Todos os valores monetários são calculados exclusivamente em `int` (centavos) via `MoneyCents` + `roundHalfEven` / `roundHalfEvenRatio` no Flutter e persistidos como `numeric(14,2)` no PostgreSQL.
- Toda alteração de estoque passa obrigatoriamente pelo ledger append-only `public.movimentacoes_estoque` com `idempotency_key` único (nunca sobrescrever `quantidade_estoque` com saldo absoluto vindo do cliente).
- Toda troca, edição ou cancelamento exige `motivo` não vazio e grava registro append-only em `public.audit_logs` com `valor_anterior`, `valor_novo` e `usuario_id`.
- Migrations devem ser aplicadas e validadas primeiro no Supabase **Dev (`lztaijxiywgsgazyhtiq`)** e só depois em **Main (`xssqoimebokpzfeqsrek`)** após aprovação explícita.
- Comparação de vencimento de parcelas usa sempre data civil `YYYY-MM-DD`.

## Review Focus

- **Troca com diferença positiva em venda já quitada vs. parcelada:** garantir que `R$ 160 -> R$ 200` (`+ R$ 40`) permita pagar os `R$ 40` no PIX/dinheiro/cartão sem alterar parcelas antigas já pagas, ou criar nova(s) parcela(s) se o cliente optar por crediário.
- **Troca com diferença negativa abatendo parcelas em aberto:** se a venda tem 2 parcelas em aberto de `R$ 80` e o cliente troca um item de `R$ 200` por um de `R$ 140` (`- R$ 60`), abater primeiro das últimas parcelas em aberto (`parcelas` com `pago = false`) sem gerar valor negativo de parcela.
- **Devolução com avaria (`condicao = 'avaria'`):** registrar `quebra_perda` no ledger e **não** incrementar `produtos.quantidade_estoque` vendável.
- **Replay idempotente offline-first:** reenviar a mesma troca ou cancelamento com o mesmo `operation_id` não pode duplicar movimentação de estoque, parcela, crédito ou registro em `trocas_venda`.
- **Devolução acima da quantidade vendida ou item já trocado:** a RPC e o cálculo local devem impedir devolver mais unidades do que `itens_venda.quantidade - quantidade_ja_devolvida`.

---

### Task 1: Migration SQL — Tabelas de Troca, Crédito, Status de Venda e RPCs Idempotentes

**Files:**
- Create: `supabase/migrations/<timestamp>_sales_edit_exchange_and_cancel.sql`

**Interfaces:**
- Consumes: `public.vendas`, `public.itens_venda`, `public.parcelas`, `public.produtos`, `public.movimentacoes_estoque`, `public.audit_logs`, `public.empresa_membros`, `public.empresa_parametros_versoes`.
- Produces:
  - `public.trocas_venda`, `public.troca_itens`, `public.clientes_credito` (com RLS por `empresa_id`).
  - Colunas em `public.vendas`: `status varchar not null default 'concluida' check (status in ('concluida','com_troca','cancelada'))`, `editada_em timestamptz`, `cancelada_em timestamptz`, `motivo_cancelamento text`.
  - Novos tipos em `public.movimentacoes_estoque.tipo`: `'entrada_troca'`, `'saida_troca'`, `'estorno_cancelamento'`.
  - RPCs: `public.process_sale_exchange(...)`, `public.edit_sale_metadata(...)`, `public.cancel_sale_graph(...)`.

- [ ] **Step 1: Criar migration com `supabase migration new sales_edit_exchange_and_cancel`**
- [ ] **Step 2: Definir schema, constraints, índices e RLS (revoke anon, policy `authenticated` via `app_metadata->>'empresa_id'`)**
  - `public.trocas_venda`: `id uuid pk`, `empresa_id uuid not null`, `venda_id uuid not null fk vendas`, `usuario_id uuid default auth.uid()`, `valor_devolvido numeric(14,2) not null`, `valor_novo numeric(14,2) not null`, `diferenca numeric(14,2) not null`, `tipo_acerto varchar not null check (tipo_acerto in ('sem_diferenca','pagamento_avista','nova_parcela','abatimento_parcelas','credito_loja','estorno_dinheiro'))`, `forma_pagamento_acerto varchar`, `motivo text not null`, `idempotency_key varchar not null unique`, `created_at timestamptz not null default now()`.
  - `public.troca_itens`: `id uuid pk`, `empresa_id uuid not null`, `troca_id uuid not null fk trocas_venda`, `tipo varchar not null check (tipo in ('devolvido','novo'))`, `produto_id uuid not null fk produtos`, `quantidade integer not null check (quantidade > 0)`, `valor_unitario numeric(14,2) not null`, `custo_unitario_snapshot numeric(14,2) not null`, `condicao varchar not null default 'bom_estado' check (condicao in ('bom_estado','avaria'))`.
  - `public.clientes_credito`: `id uuid pk`, `empresa_id uuid not null`, `cliente_id uuid not null fk clientes`, `troca_id uuid fk trocas_venda`, `saldo_inicial numeric(14,2) not null`, `saldo_disponivel numeric(14,2) not null check (saldo_disponivel >= 0)`, `created_at timestamptz not null default now()`.
- [ ] **Step 3: Implementar RPCs `process_sale_exchange`, `edit_sale_metadata` e `cancel_sale_graph`**
  - Verificar permissão (`proprietario`, `gerente` ou `vendedor` quando `empresa_parametros_versoes.payload->>'vendedor_pode_trocar' = 'true'`).
  - Validar `idempotency_key` antes de mutar dados; retornar sucesso idempotente se já processada.
  - Em `process_sale_exchange`: validar saldo devolvido <= vendido; sob `FOR UPDATE` em `produtos`, registrar `'entrada_troca'` (se `'bom_estado'`) ou `'quebra_perda'` (se `'avaria'`), registrar `'saida_troca'` para novos itens (respeitando `permitir_estoque_negativo`), ajustar `vendas.status = 'com_troca'`, aplicar acerto financeiro (`pagamento_avista`, `nova_parcela`, `abatimento_parcelas`, `credito_loja` ou `estorno_dinheiro`) e inserir em `audit_logs`.
- [ ] **Step 4: Aplicar no Supabase Dev (`lztaijxiywgsgazyhtiq`) e validar com `execute_sql` + `get_advisors(type: 'security')`**

---

### Task 2: Modelos Flutter & Isar para Troca e Status de Venda

**Files:**
- Modify: `lib/models/venda_model.dart`
- Modify: `lib/models/local/venda_model.dart`
- Create: `lib/models/troca_venda_model.dart`
- Create: `lib/models/local/troca_venda_model.dart`
- Modify: `lib/utils/constants.dart` (adicionar `trocasVenda`, `trocaItens`, `clientesCredito` em `AppTables`)

**Interfaces:**
- Produces: `VendaModel.status` (`'concluida' | 'com_troca' | 'cancelada'`), `VendaModel.editadaEm`, `TrocaVendaModel` / `TrocaVendaLocal` com coleções Isar regeradas.

- [ ] **Step 1: Atualizar `VendaModel` e `VendaLocal` com `status`, `editadaEm`, `canceladaEm` e `motivoCancelamento`**
- [ ] **Step 2: Criar `TrocaVendaModel` e `TrocaVendaLocal`**
- [ ] **Step 3: Rodar `fvm dart run build_runner build --delete-conflicting-outputs` e verificar `fvm flutter analyze`**
- [ ] **Step 4: Commit**

---

### Task 3: Motor Financeiro Puro de Troca (`ExchangeCalculator`)

**Files:**
- Create: `lib/utils/exchange_calculator.dart`
- Test: `test/exchange_calculator_test.dart`

**Interfaces:**
- Consumes: `MoneyCents` (`lib/utils/money_cents.dart`).
- Produces: `ExchangeSummary ExchangeCalculator.evaluate({required List<ExchangeLine> returnedItems, required List<ExchangeLine> newItems, required List<OpenInstallment> openInstallments, required String negativePreference})` retornando `returnedTotalCents`, `newTotalCents`, `differenceCents`, `installmentAbatements`, `remainingCreditOrRefundCents`.

- [ ] **Step 1: Escrever testes falhando em `test/exchange_calculator_test.dart`**
  - Caso 1: Maleta Frozen `R$ 160,00` (16000) → Meninas Superpoderosas `R$ 200,00` (20000) ⇒ `differenceCents == 4000` (`+R$ 40,00`).
  - Caso 2: Mesmo valor (`16000 -> 16000`) ⇒ `differenceCents == 0`.
  - Caso 3: Diferença negativa (`20000 -> 14000`, `-6000`) com duas parcelas em aberto de `8000` e `8000` ⇒ abate `6000` da última parcela (ficando `8000` e `2000`), `remainingCreditOrRefundCents == 0`.
  - Caso 4: Diferença negativa sem parcelas em aberto (`-6000`) ⇒ `remainingCreditOrRefundCents == 6000`.
  - Caso 5: Impedir devolução com quantidade `<= 0` ou maior que a vendida.
- [ ] **Step 2: Rodar `fvm flutter test test/exchange_calculator_test.dart` (esperado: FAIL)**
- [ ] **Step 3: Implementar `lib/utils/exchange_calculator.dart` usando `MoneyCents`**
- [ ] **Step 4: Rodar `fvm flutter test test/exchange_calculator_test.dart` (esperado: PASS)**
- [ ] **Step 5: Commit**

---

### Task 4: `SaleProvider` + Sync V2 Offline-First (`registerSaleExchange`, `editSaleMetadata`, `cancelSale`)

**Files:**
- Modify: `lib/providers/sale_provider.dart`
- Modify: `lib/services/sync_mutation_queue.dart`
- Modify: `lib/services/sync_service.dart`
- Test: `test/sale_exchange_provider_test.dart`

**Interfaces:**
- Consumes: `ExchangeCalculator`, `MoneyCents`, RPCs `process_sale_exchange`, `edit_sale_metadata`, `cancel_sale_graph`.
- Produces: métodos `registerSaleExchange(...)`, `editSaleMetadata(...)`, `cancelSale(...)` no `SaleProvider` gravando localmente no Isar e enfileirando mutação idempotente (`operation_id`) no `SyncMutationQueue`.

- [ ] **Step 1: Escrever testes unitários de troca (bom estado vs. avaria), edição de metadados e cancelamento com replay idempotente**
- [ ] **Step 2: Rodar testes para verificar falha inicial**
- [ ] **Step 3: Implementar ações no `SaleProvider` e handlers no `SyncMutationQueue` / `SyncService`**
- [ ] **Step 4: Rodar `fvm flutter test -j 1` e `fvm flutter analyze`**
- [ ] **Step 5: Commit**

---

### Task 5: Interface do Usuário no App Venstoque (Histórico + Tela de Troca/Edição)

**Files:**
- Modify: `lib/screens/sales/sale_history_screen.dart`
- Create: `lib/screens/sales/sale_exchange_screen.dart`

**Interfaces:**
- Consumes: `SaleProvider.registerSaleExchange`, `SaleProvider.editSaleMetadata`, `SaleProvider.cancelSale`, `StockProvider.products`, `ExchangeCalculator`.

- [ ] **Step 1: Adicionar menu de ações no card/detalhe da venda em `sale_history_screen.dart` ("Trocar item", "Editar dados", "Cancelar venda") respeitando RBAC**
- [ ] **Step 2: Construir `SaleExchangeScreen` com:**
  - Seleção dos itens devolvidos (quantidade + condição: *Bom estado* ou *Avaria/Defeito*).
  - Seleção dos novos itens do catálogo (mostrando estoque disponível).
  - Resumo financeiro em tempo real (`MoneyCents`): valor devolvido, novo valor e diferença (`+ R$ 40,00` à vista ou crediário / `- R$ ...` abatimento em parcelas, crédito na loja ou estorno).
  - Campo obrigatório de motivo.
- [ ] **Step 3: Construir diálogos de Edição de Metadados (cliente, forma de pagamento, observações + motivo) e Cancelamento (confirmação explícita + motivo)**
- [ ] **Step 4: Rodar `fvm dart format`, `fvm flutter analyze`, `fvm flutter test -j 1` e testar manualmente no emulador/dispositivo conectado ao Dev**
- [ ] **Step 5: Commit**

---

### Task 6: Visualização e Auditoria de Vendas e Trocas no Painel Web (Fase 2)

**Files:**
- Create: `painel/src/app/(panel)/vendas/page.tsx`
- Create: `painel/src/components/SalesHistoryWorkspace.tsx`
- Modify: `painel/src/components/AppShell.tsx` (link para `/vendas` na navegação)

**Interfaces:**
- Consumes: `public.vendas`, `public.trocas_venda`, `public.audit_logs` via `createSupabaseServerClient()` + `resolveStoreContext()`.

- [ ] **Step 1: Adicionar item `Vendas & Trocas` (`/vendas`) na sidebar do `AppShell.tsx`**
- [ ] **Step 2: Criar página server-side `/vendas` listando vendas com status (`concluida`, `com_troca`, `cancelada`), detalhe das trocas vinculadas e trilha de `audit_logs`**
- [ ] **Step 3: Rodar `npx vitest run && npx tsc --noEmit && npm run build` em `painel/`**
- [ ] **Step 4: Commit**
