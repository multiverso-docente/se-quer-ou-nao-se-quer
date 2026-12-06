# Gabarito comentado: Capítulo 8 (As etiquetas do armário)

> Tente sozinho antes de ler. Os comandos abaixo foram executados em banco limpo (MariaDB 10.11), com 100.000 linhas em `historico_ordens`. Os números exatos mudam de máquina para máquina, e a saída do `EXPLAIN` varia um pouco entre MySQL e MariaDB. O que vale é a **proporção** e o **raciocínio**.

## 1. Cliente + período

```sql
CREATE INDEX idx_hist_cliente_data ON historico_ordens (cliente_id, data_entrada);

EXPLAIN SELECT * FROM historico_ordens
WHERE cliente_id = 1234
  AND data_entrada BETWEEN '2025-01-01' AND '2025-06-30';
```

A **ordem** é `cliente_id` primeiro (igualdade) e `data_entrada` depois (intervalo). A regra: colunas comparadas por **igualdade** vêm antes da coluna usada em **intervalo**. Com o índice, o `EXPLAIN` mostra `type: range` e `rows` muito pequeno. Com a ordem invertida (`data_entrada, cliente_id`), o banco teria de percorrer todo o intervalo de datas e só depois filtrar o cliente.

## 2. Valor total de uma data

Sem índice sobre `data_entrada`, o `EXPLAIN` mostra `type: ALL`. Depois de criar `CREATE INDEX idx_hist_data ON historico_ordens (data_entrada);`, passa a `ref` e `rows` cai de quase 100 mil para algumas dezenas (cerca de cem, com a massa sorteada: 100.000 ordens em 1.000 dias). O índice composto do exercício 1 **não** ajuda aqui, porque a primeira coluna dele é `cliente_id` e a consulta não a usa (regra do prefixo mais à esquerda).

## 3. Reescrever o `YEAR`/`MONTH`

```sql
-- em vez de WHERE YEAR(data_entrada) = 2025 AND MONTH(data_entrada) = 3
SELECT * FROM historico_ordens
WHERE data_entrada >= '2025-03-01'
  AND data_entrada <  '2025-04-01';
```

A coluna fica "pura" e o índice sobre `data_entrada` pode ser usado (`type: range`). Usar `< '2025-04-01'` evita escrever o último dia de cada mês e funciona também com colunas `DATETIME`.

## 4. O índice sobre `status`

Com quatro valores distribuídos de modo parecido, cada valor devolve cerca de **25%** da tabela. Ir ao índice e depois buscar cada linha na tabela sai mais caro do que simplesmente ler tudo em sequência: o banco prefere a varredura total. A palavra é **seletividade**. Se 99% das ordens fossem `'entregue'` e você procurasse as poucas `'em andamento'`, o índice separaria bem as linhas e **ajudaria muito**.

## 5. Interpretando o `EXPLAIN`

`type = ref`, `key = idx_hist_cliente`, `rows = 17`: o banco usou o índice e estima olhar cerca de 17 linhas, ótimo. `Using where` indica um filtro adicional aplicado depois. `Using filesort` indica que ele precisou **ordenar à parte** as linhas achadas (há um `ORDER BY` que o índice não atende). Melhoria: um índice composto `(cliente_id, <coluna do ORDER BY>)`, como o da Parte 5 do capítulo.

## 6. Sensores enviando uma leitura por segundo

Uma tabela que **só recebe dados** sofre com cada índice: cada `INSERT` precisa atualizar **todos** eles (no teste de referência, a carga ficou quase cinco vezes mais lenta com três índices). Também crescem o espaço em disco e o tempo de manutenção. Preocupações: criar só os índices que as consultas realmente usam (por exemplo, por bateria e por data), medir a taxa de gravação, apagar ou arquivar leituras antigas, e considerar, para volumes muito grandes, outras soluções que veremos adiante (é um dos motivos do capítulo 11).
