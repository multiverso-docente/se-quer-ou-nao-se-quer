# Gabarito comentado: Capítulo 12 (Dois relógios, duas verdades)

> Tente sozinho antes de ler. Os comandos SQL foram executados em banco limpo (MariaDB 10.11). Nos itens 1 a 6 não existe resposta única; vale a justificativa. O que muda entre as escolhas é **o pior que pode acontecer**.

## Itens 1 a 6: recusar (C) ou responder com o que tem (A)?

| # | Escolha | Por quê | O pior que pode acontecer |
|---|---|---|---|
| 1. Painel da parede | **A** (responder, avisando a idade do dado) | Um painel que fica mudo é pior que um painel um pouco atrasado | Alguém decidir com base num valor velho (por isso o aviso "DESATUALIZADO") |
| 2. Última bateria em estoque, duas lojas vendendo | **C** (recusar enquanto não houver certeza) | Vender a mesma unidade duas vezes é pior que adiar a venda | Perder uma venda por instantes (ou, se escolhesse A, vender o que não existe e ter de se desculpar) |
| 3. Contador de visualizações | **A** | Uma diferença de poucas unidades não faz mal a ninguém | O número exibido ficar um pouco desatualizado |
| 4. Transferência entre duas contas | **C** | Dinheiro exige o "tudo ou nada" e valores corretos | A transferência falhar temporariamente. Aceitar com dado velho poderia gerar saldo negativo ou duplicidade |
| 5. Carrinho de compras | **A** | Melhor aceitar o item e conferir no fechamento; o carrinho pode ser "juntado" depois | Um item aparecer em duplicidade ou com preço antigo, corrigido no pagamento |
| 6. Aviso automático de bateria para falhar | **A** (avisar com o que se tem) | Melhor um alerta a mais que o silêncio | Alarme falso ou aviso repetido (convém tornar o envio **idempotente**, sem duplicar) |

## 7. "Vence a menor quantidade" na Parte 5

```sql
UPDATE estoque_loja_a a
JOIN estoque_loja_b b ON b.peca = a.peca
SET a.quantidade = LEAST(a.quantidade, b.quantidade);
```

Resultado: continua **4** nas duas. Como cada loja, sozinha, já tinha ficado em 4, escolher o menor dos dois **não revela** a venda perdida (o correto seria 3). **Não resolve.** Pior: em outra situação, essa regra descarta informação legítima. Por exemplo, se uma loja **recebesse reposição** e a outra não, o menor valor apagaria a reposição. A regra "otimista" e a "pessimista" olham só o resultado; a saída é guardar os **fatos** (Parte 6).

## 8. Terceira venda (`B-002`) na loja B

```sql
INSERT INTO vendas_loja_b VALUES ('B-002', 'Bateria 60Ah', -1);
INSERT IGNORE INTO vendas_loja_a SELECT * FROM vendas_loja_b;
INSERT IGNORE INTO vendas_loja_b SELECT * FROM vendas_loja_a;

SELECT 5 + SUM(delta) AS estoque_loja_a FROM vendas_loja_a WHERE peca = 'Bateria 60Ah';
SELECT 5 + SUM(delta) AS estoque_loja_b FROM vendas_loja_b WHERE peca = 'Bateria 60Ah';
```

Nas duas lojas, o estoque é **2** (cinco menos três vendas: `A-001`, `B-001`, `B-002`). Repetir o `INSERT IGNORE` não muda nada, porque os movimentos têm identificador único: a operação é **idempotente**.

## 9. Limite de 40 minutos na Parte 4

Com 40 minutos, nenhuma linha passa do limite (a mais antiga tem 25 minutos), e o painel passa a mostrar `ok` para tudo, mesmo com a B-0101 parada há 25 minutos. Uma **tolerância grande demais** faz o aviso calar justamente quando o dado já está velho, e alguém pode decidir (por exemplo, prometer ao cliente que a bateria está carregada) com base em informação defasada. O limite deve refletir **o que o negócio tolera**, e não o que deixa o painel "bonito".

## 10. Para o Seu Otávio, em cinco linhas

"Seu Otávio, o painel guarda uma **cópia** das informações da central, para responder rápido. Quando a bateria carrega, a central fica sabendo primeiro, e só depois avisa o painel. Se esse aviso demora, ou o wi-fi cai, os dois mostram valores diferentes por um tempo, e **os dois estão certos** para o seu relógio. Não é defeito: é o preço de ter uma cópia que responde depressa. Por isso o painel mostra há quanto tempo recebeu o dado, e, para coisas que não admitem erro, como vender a última peça, a gente consulta a central."
