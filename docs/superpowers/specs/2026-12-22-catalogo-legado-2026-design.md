# Design: Catálogo Estruturado (Opção A) e Pré-cadastro 2026

**Data:** 2026-12-22  
**Abordagem escolhida:** Opção A — `nome` base limpo no banco + atributos estruturados por categoria (`cor`, `modelo`, `atributos jsonb`) + regra de exibição automática no App Flutter, Painel Web e Vitrine.

## 1. Estrutura no Banco de Dados (`public.produtos`)
Além das colunas já existentes (`nome`, `categoria`, `cor`, `modelo`, `descricao`, `valor_venda`, `preco_custo`, `quantidade_estoque`, `ativo`), adicionar:
- `atributos jsonb not null default '{}'::jsonb` (com índice GIN opcional) para armazenar identificadores variáveis por categoria sem criar dezenas de colunas vazias.

### Campos exibidos no cadastro por categoria
| Categoria | `nome` (base) | `modelo` | `cor` | `atributos` (campos variáveis no formulário) |
| :--- | :--- | :--- | :--- | :--- |
| **Garrafas** | Ex.: `Garrafa Térmica` | Ex.: `Stanley`, `Infantil` | Ex.: `Azul`, `Preta`, `Rosa` | `marca`, `capacidade` (`800ml`, `1.100ml`), `estampa` (`Floral`, `Naruto`, `Farm`) |
| **Copos e Cuias** | Ex.: `Copo Térmico`, `Cuia`, `Caneca` | Ex.: `Stanley`, `Madeira` | Ex.: `Branco`, `Preto`, `Verde` | `marca`, `capacidade` (`450ml`, `1.200ml`), `estampa` (`Vasco`, `Flamengo`, `Stitch`) |
| **Relógios** | Ex.: `Smartwatch`, `Relógio` | Ex.: `S11 Pro`, `5G`, `G-Shock`, `Casio` | Ex.: `Preto` | `marca` (`Casio`, `G-Shock`), `tamanho` |
| **Roupas** | Ex.: `Calça`, `Camisa`, `Short`, `Kit Meia` | Ex.: `Elastano`, `Poliéster`, `Jeans` | Ex.: `Preta`, `Branca` | `tamanho` (`P/M/G/42`), `tecido`, `estampa` (`Portugal`, `Brasil`) |
| **Eletrônicos** | Ex.: `Fone`, `Carregador Portátil`, `Caixa de Som` | Ex.: `A Gold`, `C85`, `16 Pro Max` | Ex.: `Preto` | `marca` (`Apple`, `Poco`, `A Gold`), `capacidade` (`256GB`, `10.000mAh`, `15W`) |
| **Casa e Banho** | Ex.: `Toalha`, `Lâmpada`, `Espelho` | - | Ex.: `Branca` | `tamanho`, `estampa` |
| **Barbearia e Higiene** | Ex.: `Máquina de Barbear`, `Escova Elétrica`, `Desodorante` | Ex.: `Dragão` | - | `marca`, `capacidade` |
| **Beleza e Cosméticos** | Ex.: `Kit Maquiagem`, `Body Splash`, `Hidratante` | Ex.: `Infantil` | - | `marca`, `fragancia` |
| **Bolsas e Acessórios** | Ex.: `Bolsa Térmica`, `Mochila`, `Carteira` | - | Ex.: `Preta` | `tamanho`, `estampa` |

## 2. Regra de Exibição Automática por Categoria
- **Template padrão:** `[nome] [marca] [modelo] [cor] [capacidade/tamanho] [estampa]`, evitando repetir palavras que já constem no `nome` e omitindo campos vazios.
  - Ex.: `nome: "Copo Térmico"`, `marca: "Stanley"`, `cor: "Azul"`, `capacidade: "1.200ml"`, `estampa: "Stitch"` → **`Copo Térmico Stanley Azul 1.200ml Stitch`**.
- **Onde roda:**
  - **Flutter App:** `ProductDisplayFormatter.format(ProdutoModel)` usado nos cards do Estoque, busca da Nova Venda, Troca e Histórico, além de prévia ao vivo no `RegisterProductScreen`.
  - **Supabase / Painel Web:** função SQL `public.format_product_display_name(nome, categoria, cor, modelo, atributos)` e exposição de `nome_exibicao` + `atributos` na RPC `get_public_catalog`.

## 3. Filtros de Produtos no App
Ampliar `StockManagementScreen` para filtrar por:
- **Categoria** (`Garrafas`, `Copos e Cuias`, `Relógios`, `Roupas`, `Eletrônicos`, `Casa e Banho`, `Barbearia e Higiene`, `Beleza e Cosméticos`, `Bolsas e Acessórios`, `Perfumes...`, `Diversos`)
- **Cor** (dinâmico com as cores cadastradas)
- **Marca / Modelo** (dinâmico ou texto)
- **Ordenação** (Custo, Venda, Quantidade, A–Z)

## 4. Limpeza e Cruzamento de Perfumes (Pré-cadastro 2026)
- Cruzar todos os itens extraídos contra os **487 nomes únicos de perfumes ativos** em `public.produtos` usando normalização + correspondência por tokens/subcadeia e apelidos conhecidos (`asad`, `club de nuit`, `yara`, `sabah`, `salvo`, `oud for glory`, `amerratti`, `fakhar`, `the kingdom`, `khamrah`), eliminando duplicatas.
- Eliminar ~10 linhas residuais não-produto (`Data`, `Todo`, `Dia`, `Na`, `Paga`, `Cliente`, `De`).
- Não aplicar no banco até revisão final do catálogo gerado.
