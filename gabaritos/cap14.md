# Gabarito comentado: Capítulo 14 (De ponta a ponta)

> O desafio deste capítulo é **o dossiê do aluno**: não existe uma resposta única. Este gabarito dá (1) a leitura esperada das consultas de auditoria, (2) um roteiro de correção e (3) a estrutura de um dossiê-modelo. Um exemplo completo e comentado fica no material do professor. As consultas de auditoria foram executadas em banco limpo (MariaDB 10.11).

## Leitura esperada das consultas de auditoria

| Parte | O que deve aparecer (banco ao fim do Cap. 13) | Como ler |
|---|---|---|
| 1. Inventário | As tabelas `clientes`, `fornecedores`, `itens_ordem`, `ordens_servico`, `pecas`, `pecas_compativeis`, `tecnicos`, `veiculos`, com **estimativas** de linhas | `table_rows` é aproximado; para contagem exata, `COUNT(*)` |
| 2. Sem chave primária | **Vazio** | Silêncio é boa notícia. Se aparecer tabela, é problema de projeto |
| 3. Chaves estrangeiras | **Sete** relacionamentos: `itens_ordem` → `ordens_servico` e `pecas`; `ordens_servico` → `tecnicos` e `veiculos`; `pecas` → `fornecedores`; `pecas_compativeis` → `pecas`; `veiculos` → `clientes` | **O banco real é a verdade**: se o desenho no papel discorda, o diagrama é que está desatualizado (ou o banco foi alterado sem registro) |
| 4a. Ordens sem peça | Traz linhas (serviços de mão de obra) | **Fato do negócio**, não erro |
| 4b. Peças nunca usadas | Traz linhas | **Fato do negócio** (estoque parado) |
| 4c. Estoque negativo | **Vazio** | O `CHECK estoque_nao_negativo` (Cap. 5) já impede |
| 4d. Saída antes da entrada | **Vazio** | Erro de dado, se aparecesse |
| 5. Dinheiro por cliente | Cada cliente com `ordens` e `total` (0 para quem não tem ordem com valor) | O banco **não registra pagamentos**: é valor lançado, não valor recebido |
| 6. Contas do servidor | Só as que você espera | Conta de teste esquecida é porta aberta: de quem é, para que serve, o que pode, tem senha forte? |

**Pode-se impedir 4c e 4d no banco?** Sim, com `CHECK` (Capítulo 5). A 4c já está impedida. Para a 4d:

```sql
ALTER TABLE ordens_servico
  ADD CONSTRAINT saida_depois_da_entrada
  CHECK (data_saida IS NULL OR data_saida >= data_entrada);
```

Depois disso, um `UPDATE` que ponha a saída antes da entrada é recusado (erro 4025 no MariaDB, 3819 no MySQL 8). **Impedir a 4a?** Não faz sentido: uma ordem de mão de obra pura é **legítima**. Obrigar peça em toda ordem seria uma regra de negócio **errada**. (Regras do tipo "toda ordem entregue precisa de pelo menos um item" exigiriam outro tipo de mecanismo, e só se o negócio realmente quisesse.)

## Parte 7: o teste do pendrive de novo

Meta: fazer **sem consultar o capítulo**, em até dez minutos: `mysqldump` do `e_letrica` sem `CREATE DATABASE`, `CREATE DATABASE e_letrica_teste;`, `source` da cópia, conferência das contagens de `clientes`, `pecas` e `itens_ordem`. O que travou vira lista de treino.

## Estrutura do dossiê-modelo (dez títulos)

1. **Resumo do negócio:** quem é a e-létrica, que problema tinha (o caderno e a planilha), o que mudou.
2. **Requisitos e regras:** funcionais, não funcionais e regras (ex.: estoque nunca negativo; uma ordem pertence a um veículo).
3. **Modelo de dados:** os diagramas conceitual e lógico (figuras 5.1 a 5.3 e 6.1) e a lista final de tabelas.
4. **Integridade e transações:** chaves, `CHECK`, `NOT NULL`; a venda de bateria numa transação (Cap. 7).
5. **Desempenho:** índices criados e **por quê**, com o antes e depois (tipo, `rows`, tempo) do Cap. 8.
6. **Segurança e LGPD:** usuários de menor privilégio, visão mascarada, inventário de dados pessoais, procedimento de eliminação.
7. **Backup e recuperação:** RPO, RTO, regra 3-2-1, **resultado cronometrado** da última restauração.
8. **Decisão SQL × NoSQL:** a ficha, a escolha (MySQL como fonte da verdade; leituras brutas à parte, se medidas como necessárias) e **dois gatilhos mensuráveis**.
9. **Riscos e limites:** o que não foi coberto (sem replicação, sem monitoramento, sem pagamentos, backup só lógico, a restauração depende de uma pessoa); o que pode dar errado.
10. **Próximos passos:** o que o volume 2 trata (replicação, alta disponibilidade, nuvem, monitoramento).

## Rubrica sugerida, com o que observar

| Critério | Peso | O que um bom trabalho mostra |
|---|---|---|
| Clareza do problema | 10% | Quem é o negócio e qual dor ele tem, em poucas linhas |
| Qualidade do modelo | 20% | Entidades e relacionamentos coerentes; tabelas normalizadas; chaves e restrições |
| Script que roda sem erros | 20% | Roda **do zero**, em banco limpo, na ordem; carrega dados de exemplo; traz as três consultas |
| Segurança e LGPD | 15% | Dois usuários com privilégios diferentes e mínimos; dados pessoais identificados; finalidade e retenção |
| Backup testado | 15% | Tempo medido e contagens conferidas após a restauração |
| Decisão SQL × NoSQL | 10% | Ficha preenchida, escolha **justificada**, dois gatilhos **mensuráveis** |
| Honestidade dos limites | 10% | Pelo menos cinco itens reais, sem enfeite |

**Erros frequentes a observar na correção:** dossiê que descreve comandos em vez de **evidências** (faltam números e resultados); script que só roda no computador do aluno (depende de dados já existentes); "gatilhos" sem número ("se ficar lento"); seção de limites com itens genéricos ("o sistema pode falhar").
