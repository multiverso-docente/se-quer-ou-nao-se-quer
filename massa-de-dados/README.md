# Massa de dados do livro "Se quer ou não se quer? SQL ou NoSQL"

> **TUDO AQUI É FICTÍCIO.** Nomes sorteados de listas, telefones inventados (com DDD "00"), placas sorteadas. Qualquer semelhança com pessoas ou veículos reais é pura casualidade. **Não coloque dados reais nesta pasta**, nem nas suas cópias (veja o Apêndice A do livro).

Estes arquivos servem para você **treinar com volume**, sem digitar nada: consultas, índices, medições, o MongoDB e a comparação entre os dois mundos. *(Os scripts de MySQL foram testados em MariaDB 10.11 e conferem com os valores esperados; os itens de MongoDB marcados "a testar" dependem de conferência numa máquina com `mongosh`.)*

## O que há aqui

| Pasta/arquivo | O que é | Tamanho aproximado |
|---|---|---|
| `mysql/00_estrutura_massa.sql` | Cria o banco **`e_letrica_massa`** (não toca no seu `e_letrica`) | pequeno |
| `mysql/01_massa_media.sql` | **Massa média**: 2.000 clientes, 2.824 veículos, 12.000 ordens, 17.984 itens, 200 peças, 1.000 baterias vendidas e 20.000 leituras de sensores | ~3 MB |
| `mysql/02_massa_grande_gerador.sql` | **Massa grande**: expande para **500.000 ordens** e **1.000.000 de leituras** (gerado na sua máquina) | ~15 s a poucos minutos |
| `mysql/03_conferencia.sql` | Confere se a carga ficou certa (com os valores esperados) | pequeno |
| `mysql/04_carregar_csv.sql` | Carrega os CSVs com `LOAD DATA` *(testado: as contagens e a soma conferem)* | pequeno |
| `csv/` | Os dados em CSV (clientes, veículos, peças, ordens, itens), para o Excel, o Planilhas Google ou o `LOAD DATA` | ~1,3 MB |
| `mongodb/leituras_amostra_20k.jsonl` | 20.000 leituras no formato de **documentos** | ~3 MB |
| `mongodb/clientes_baterias.jsonl` | 685 clientes, cada um com a lista das suas baterias **dentro** do documento | ~130 KB |
| `mongodb/gerar_leituras.js` | Gerador para o `mongosh` (de 20 mil a milhões de leituras) *(a testar)* | n/a |
| `mongodb/carregar_mongodb.txt` | Passo a passo para carregar no MongoDB *(a testar)* | n/a |
| `ferramentas/gerar_massa.py` | O programa que gerou tudo (só Python 3, sem instalar nada), com **semente fixa**: rodar de novo gera os **mesmos** arquivos | n/a |

## Como carregar (MySQL), em quatro comandos

No cliente do MySQL (como nos capítulos; barras normais no Windows), na pasta `mysql`:

```sql
source 00_estrutura_massa.sql
source 01_massa_media.sql
source 03_conferencia.sql
-- opcional, quando quiser o volume grande:
source 02_massa_grande_gerador.sql
```

Depois da massa **média**, a conferência deve mostrar, por exemplo: `clientes` 2000, `ordens_servico` 12000, `leituras_sensores` 20000, soma dos valores das ordens **15101498.83**. Se bater, está tudo certo.

Depois da massa **grande**: `ordens_servico` = 500000 e `leituras_sensores` = 1000000.

## Para que usar, capítulo por capítulo

| Cap. | O que treinar com a massa | O que observar |
|---|---|---|
| 4 | Consultas, `JOIN`, `GROUP BY` em volume realista | Totais por cliente, por técnico, por mês |
| 6 | Conferir a normalização | Peças e fornecedores sem repetição |
| 8 | **Índices**: use a massa **grande**. Sem índice, procure leituras de uma bateria; crie `CREATE INDEX` em `leituras_sensores(bateria)` e repita com `EXPLAIN` | O `type: ALL` virando `ref`; o tempo antes e depois (**anote**) |
| 9 | Criar usuários com permissão só de leitura sobre `e_letrica_massa` | O que cada usuário consegue ou não |
| 10 | **Backup e restauração** de um banco com volume | Tempo do `mysqldump` e da restauração (anote) |
| 11 | Carregar as leituras no **MongoDB** (`mongodb/`) e repetir `explain`, índice e `aggregate` | `COLLSCAN` contra `IXSCAN` |
| 13 | **Comparar**: a mesma pergunta ("a temperatura máxima de cada bateria") em SQL (`leituras_sensores`) e no MongoDB (`aggregate`) | O tempo de cada um, com e sem índice. **Qual venceu? Por quê?** |
| 14 | Rodar a **auditoria** do capítulo 14 contra `e_letrica_massa` (troque o nome do banco) | Tabelas sem chave, ordens sem itens |

## Dicas e cuidados

- **Não rode a massa grande no seu banco `e_letrica`.** Use sempre `e_letrica_massa`: ele pode ser apagado e recriado a qualquer momento com `00_estrutura_massa.sql`.
- **Meça antes de concluir.** Rode cada consulta **duas vezes** (a primeira pode estar "fria") e anote os tempos. Máquinas diferentes dão números diferentes, e tudo bem.
- **Espaço em disco:** a massa grande ocupa algumas centenas de MB no MySQL. Se faltar espaço, apague com `DROP DATABASE e_letrica_massa;`.
- **Quer outro tamanho ou outra semente?** Edite os números no topo de `ferramentas/gerar_massa.py` (a semente é a constante `SEMENTE`) e rode `python3 gerar_massa.py`. Os valores de conferência mudarão: o programa grava os novos em `valores_de_conferencia.json`.
- **Mexeu e se arrependeu?** Rode `00_estrutura_massa.sql` e `01_massa_media.sql` de novo: tudo volta ao começo.

## Licença

Mesmo que o restante do repositório (veja o arquivo `LICENSE`). Os dados são fictícios e podem ser usados livremente para estudo.
