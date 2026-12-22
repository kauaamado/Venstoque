# AGENTS.md

Este arquivo orienta agentes de IA que trabalham no Venstoque. Use o código do
repositório como fonte de verdade. `README.md`, `context.md`,
`CONTEXTO-CODEX.md` e `MEMORY.md` documentam decisões e contexto, mas podem
ficar desatualizados; confirme o estado no código e no Git antes de agir.

## Rigor factual (regra obrigatória)

- **Nunca invente, suponha ou preencha lacunas** com informações não verificadas
  (valores, datas, nomes, IDs, status de banco, comportamento de API, resultados
  de testes, linhas de código ou causas de erro).
- **Toda afirmação deve ter base e fundamento verificáveis** no código real,
  saída de comando/consulta executada nesta sessão, log ou fonte oficial.
- Quando uma informação não puder ser confirmada, declare explicitamente que
  não foi verificada ou que é desconhecida, explique o que falta para confirmar
  e pergunte ao usuário em vez de estimar ou deduzir como fato.
- Nunca afirme que um comando, teste, migration ou correção funcionou sem ler e
  confirmar a saída real da execução.

## Contexto de retomada

O usuário retomou o projeto em 27/10/2026 após aproximadamente dois meses sem
trabalhar nele. O snapshot verificado nessa data foi:

- diretório: `/home/kwamado/Development/Projects/Flutter/Venstoque`;
- branch: `main`;
- HEAD: `f9a85e43699e4e0b1a24649d4a95c0a1498fe330`;
- HEAD e `origin/main` estavam alinhados;
- último commit: `feat: implementa Sync V2 e previsão mensal` (06/08/2026).

O worktree tinha alterações locais do usuário. Foram observados modificados em
`.gitignore`, `pubspec.yaml` e `pubspec.lock`, além de `DESIGN.md`,
`DESIGN-FAV.md`, ferramentas/testes de auditoria legada e uma migration/teste
SQL de catálogo bruto ainda não commitados. Preserve tudo isso; não use reset,
checkout destrutivo ou formatação em massa para limpar o estado.

`.env`, `.env.migration` e `lib/data/db.json` existem localmente e são ignorados
pelo Git. Nunca imprima, copie ou faça commit de seus conteúdos, credenciais,
chaves, dados pessoais ou relatórios derivados com dados sensíveis.

`CONTEXTO-CODEX.md` guarda a transcrição operacional resumida desta retomada e
`MEMORY.md` guarda a memória de longo prazo do projeto. Em caso de divergência,
confira `git status`, o código e as migrations atuais.

## Projeto

Venstoque é um aplicativo Flutter, em português do Brasil, para gestão de
clientes, produtos, estoque, vendas e contas a receber de um pequeno negócio.

- Package Dart: `venstoque`.
- SDK declarado: Dart `>=3.0.0 <4.0.0`.
- Backend: Supabase Auth, PostgREST e RPCs PostgreSQL.
- Estado de tela: `provider` com `ChangeNotifier`.
- Persistência da UI: Isar Community local.
- UI: Material 3, tema escuro e orientação retrato.
- Locale: `pt_BR` para datas e moeda.
- Plataformas Flutter presentes: Android, iOS, web, Linux, macOS e Windows.
- A camada Isar/offline atual é destinada a Android, iOS e desktop; web não faz
  parte desse escopo.

## Arquitetura e fluxo de dados

O fluxo real é:

`Screen/Widget -> Provider -> Isar -> SyncService -> Supabase`

- `AuthGate` exige sessão e resolve `app_metadata.empresa_id` com
  `TenantResolver`.
- Cada tenant recebe providers e dados locais isolados por `empresa_id`.
- Widgets leem e escrevem por providers; não adicione novas queries Supabase em
  widgets.
- Providers controlam estado, carregamento, notificações e regras de domínio.
- `SyncService` concentra push/pull, RPCs, outbox e reconciliação.
- `SupabaseService` e gateways encapsulam o cliente Supabase quando o fluxo
  existente já usa essa abstração.
- Modelos Dart usam `camelCase`; mapas e colunas Supabase usam `snake_case`.
- Use constantes de `AppTables` para tabelas já mapeadas.

Existem acessos legados ao Supabase em alguns providers/telas. Ao alterar um
acesso legado, considere extraí-lo para um service quando isso couber no escopo,
sem reescrever o fluxo inteiro sem necessidade.

## Estrutura real

- `lib/main.dart`: locale, dotenv, Supabase, Isar, AuthGate, providers, tema e
  navegação.
- `lib/models/local/`: collections Isar e arquivos gerados.
- `lib/models/`: DTOs, relatórios e conversões Supabase.
- `lib/providers/`: clientes, estoque, vendas, autenticação e sincronização.
- `lib/services/`: banco local, autenticação, vendas, estoque, sessão, sync e
  worker em isolate.
- `lib/screens/`: autenticação, dashboard, clientes, estoque, vendas e
  histórico remoto.
- `lib/widgets/`: componentes visuais reutilizáveis.
- `lib/utils/`: cores, formatadores, busca e feedback.
- `supabase/migrations/`: schema, RPCs, RLS e funções do Sync V2.
- `supabase/tests/database/`: testes pgTAP com fixtures determinísticas.
- `tool/`: migração legada, auditoria e relatórios locais.

## Domínio e persistência

As tabelas de domínio são `empresas`, `clientes`, `produtos`, `vendas`,
`itens_venda`, `parcelas`, `estoque` e possíveis objetos históricos. As
collections locais correspondentes incluem clientes, produtos, vendas, itens,
parcelas, estado de sync, mutations da outbox e conflitos.

Regras persistentes:

- tipos de pagamento: `a_vista`, `parcelado` e `fiado`;
- status de venda/parcela: `pendente` e `pago`;
- datas são persistidas em ISO 8601; `parcelas.data_vencimento` é data civil
  PostgreSQL e deve ser comparada sem convertê-la para um instante UTC;
- valores Supabase podem chegar como subtipos diferentes de `num`; converta
  defensivamente para `double`/`int`;
- `ItemVendaModel.produtoNome` é somente UI e não é persistido;
- `EstoqueModel.toMap()` não envia `complemento` nem `novoValorVenda`; o novo
  preço é atualizado em `produtos` pelo fluxo de estoque;
- não renomeie tabelas, colunas ou valores persistidos sem migration coordenada
  e compatibilidade com dados existentes.

`SyncStateLocal` mantém fase/cursor do bootstrap, cutoff, geração e últimas
tentativas. `SyncMutationLocal` mantém `operationId`, entidade, operação,
payload, versão base, tentativas e estado. `SyncConflictLocal` guarda o
snapshot local/remoto e a resolução.

`SyncWorker` executa migração/pruning em isolate; atravesse a fronteira somente
com strings, números, IDs e mapas serializáveis. `SessionCoordinator` tenta
sincronizar mutations antes de logout, exige confirmação se ainda houver
pendências e limpa os dados locais do tenant após o logout.

## Sincronização

`SyncController.start()` é chamado no bootstrap. Ele agenda uma sincronização
após o primeiro frame e no retorno ao foreground quando passaram pelo menos 60
segundos desde a última tentativa. `BootstrapGate` também tenta preparar o
banco local quando ainda não há clientes ou produtos. O botão de sync e o
pull-to-refresh usam os métodos manuais do controller.

O Sync V2 usa outbox Isar, cursores e RPCs idempotentes. O push respeita a
dependência de clientes, produtos, vendas, itens e parcelas; vendas podem usar
`create_sale_graph`, e movimentos de estoque usam
`sync_apply_stock_batch`. O histórico recente é local; o histórico remoto é
consultado paginado.

## Backend Supabase

Migrations commitadas no HEAD:

- `20260805110000_snapshot_existing_domain.sql`;
- `20260805120000_add_sync_v2_backend.sql`;
- `20260806015327_sync_v2_stock_history.sql`.

Elas definem `row_version`, `updated_at`, `deleted_at`, tenant em
`itens_venda`, change log e mutations no schema privado `app_private`,
bootstrap/pull/histórico por cursor, lotes idempotentes, venda atômica e
estoque/histórico.

Autorização de tenant deve usar somente
`auth.jwt()->'app_metadata'->>'empresa_id'`, exigir `auth.uid()` e manter RLS.
Nunca use `user_metadata` para autorização. Policies de `UPDATE` precisam de
`USING` e `WITH CHECK`. Funções `SECURITY DEFINER` só devem existir quando
indispensáveis, em schema privado, com `search_path` fixo, validação interna e
grants mínimos.

O vínculo local observado era o projeto **Venstoque Dev**, ref
`lztaijxiywgsgazyhtiq`, em `supabase/.temp/linked-project.json`. Isso não prova
que o schema remoto esteja igual às migrations locais. A migration
`20260819224334_add_legacy_sales_raw_catalog.sql` ainda estava no worktree e
não foi confirmada como aplicada no remoto.

Para qualquer tarefa Supabase:

- leia a skill oficial de Supabase antes de editar schema, RLS ou RPC;
- confira changelog/documentação atuais quando a funcionalidade depender de
  comportamento que possa ter mudado;
- descubra comandos e flags com `supabase --help`;
- valide primeiro em banco local ou no projeto Dev;
- não aplique migration remota sem autorização explícita do usuário;
- execute advisors e testes pgTAP quando o ambiente estiver disponível;
- nunca teste mutações contra produção por padrão.

## Auditoria e migração de dados legados

`tool/migrate_legacy.dart` importa dados para o ambiente de desenvolvimento e
deve ser executado primeiro em `--dry-run`. `tool/audit_legacy_sales.dart`
compara o export `lib/data/db.json` com o snapshot remoto, gera relatórios
privados e não escreve por padrão.

`tool/legacy_sales_audit_core.dart` valida a projeção normalizada; o módulo de
pagamentos reconstrói valores em centavos e bloqueia ambiguidades para revisão
humana. Anotações assistidas precisam de hashes, evidências presentes na origem
e validação determinística.

`--catalog-raw` exige `--confirm-sha256 <hash-exato>` e a migration de catálogo
bruto guarda origem e registros em `app_private`, com acesso administrativo
mínimo. Revise divergências e relatórios antes de qualquer escrita.

## Consistência de vendas e estoque

As operações locais Isar são transacionais. Qualquer fluxo remoto antigo que
faça várias chamadas sequenciais pode falhar parcialmente; `try/catch` não é
rollback. Preserve a ordem, considere repetição/concorrência/estoque negativo
e prefira RPC quando a tarefa exigir atomicidade real.

## Configuração e segredos

`lib/main.dart` carrega `.env` com `SUPABASE_URL` e `SUPABASE_ANON_KEY`.
`.env` e `.env.migration` são locais e ignorados pelo Git.

- Nunca faça commit de URL, anon/publishable key, service-role/secret key ou
  outras credenciais.
- Nunca use service-role/secret key no aplicativo cliente.
- Use somente valores fictícios em exemplos e documentação.
- A anon/publishable key não substitui políticas RLS adequadas.

## Convenções de código

- Mantenha textos de interface em português do Brasil.
- Siga `flutter_lints` e o estilo dos arquivos próximos.
- Classes: `PascalCase`; membros: `camelCase`; arquivos: `snake_case`.
- Preserve null safety e evite `!` quando uma validação explícita for possível.
- Prefira widgets pequenos e reutilizáveis para padrões visuais repetidos.
- Preserve o tema escuro e reutilize `AppColors`.
- Use `AppFormatters` para moeda e datas exibidas ao usuário.
- Em providers assíncronos, restaure flags em `finally` e notifique listeners.
- Não silencie erros novos; mensagens visíveis devem ser claras e em português.
- Antes de usar `BuildContext` depois de `await`, verifique `mounted`.
- Não edite `.dart_tool/`, `build/`, APKs ou artefatos gerados.

## Dependências

Dependências principais: `supabase_flutter`, `provider`, `intl`, `fl_chart`,
`google_fonts`, `isar_community`, `url_launcher`, `flutter_dotenv` e `uuid`.
`crypto` é dependência de desenvolvimento usada na auditoria.

Antes de adicionar dependência, verifique se o SDK ou pacotes atuais resolvem o
problema. Ao alterar `pubspec.yaml`, execute `flutter pub get` e mantenha o
lockfile coerente.

## Verificação

Para mudanças Dart/Flutter comuns:

```sh
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test -j 1
git diff --check
```

Se o projeto usa FVM, prefixe com `fvm`. Se o Flutter tentar escrever no SDK
fora do workspace e o ambiente bloquear, informe o erro; não modifique o SDK.

Para migrations locais, quando o CLI e Docker estiverem disponíveis:

```sh
supabase db reset --local --no-seed
supabase test db
supabase db advisors --local
```

`test/widget_test.dart` é o teste legado do contador do template e não
representa o `VenstoqueApp`; sua falha isolada é preexistente. Ao alterar
bootstrap/navegação, prefira testes úteis e isole a dependência Supabase.

## Git e entrega

- Preserve alterações do usuário que não pertençam à tarefa.
- Revise `git diff` e `git status` antes de concluir.
- Não inclua credenciais, dados legados, relatórios privados ou artefatos.
- Não crie branch, commit, push ou pull request sem solicitação do usuário.
- Quando um commit for solicitado, use Conventional Commits (`feat:`, `fix:`,
  `chore:`, `docs:` ou `test:`), em português quando fizer sentido.

Checklist final:

1. Confirme a implementação no código real, não apenas na documentação.
2. Revise impactos em telas, providers, services, models e Supabase.
3. Considere estados de carregamento, vazio, erro e sucesso.
4. Formate e execute análise/testes proporcionais ao risco.
5. Informe falhas preexistentes ou verificações bloqueadas pelo ambiente.
