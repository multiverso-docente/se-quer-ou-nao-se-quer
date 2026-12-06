# Gabarito comentado: Capítulo 11 (Mil baterias, um segundo)

> Tente sozinho antes de ler. **Aviso:** os comandos do `mongosh` deste gabarito **não foram executados num MongoDB real** por quem o escreveu (o ambiente de preparação não tinha MongoDB). Eles seguem a sintaxe do capítulo e devem ser conferidos na sua máquina. Nas escolhas de família (itens 1 a 6) **não existe resposta única**: vale a justificativa.

## Itens 1 a 6: quatro famílias, quatro decisões (modelo de resposta)

| # | Primeira opção | Por quê | O que se perde |
|---|---|---|---|
| 1. Clientes, ordens e peças | **Relacional** | Dados com forma fixa, relações claras (cliente → veículo → ordem → itens), integridade e transações | Flexibilidade de formato, e um servidor único tem limite de escala (que a e-létrica está longe de alcançar) |
| 2. Última carga de cada bateria, para o painel | **Chave-valor** (Redis ou Valkey): chave `carga:B-0101`, valor `12` | Pergunta única e simples ("qual a carga de X agora?"), resposta imediata e atualização a cada segundo | Consultas variadas (não dá para perguntar "quais estão abaixo de 20%?" sem manter outra estrutura); persistência e consistência exigem cuidado |
| 3. Catálogo com produtos de características diferentes | **Documentos** (MongoDB) | Cada tipo de produto carrega os seus campos, sem colunas vazias | Menos garantias de forma; o esquema "foge" para o programa; cuidado com repetição de dados |
| 4. Histórico de leituras dos últimos 5 anos | **Colunas largas** (Cassandra, HBase) ou **documentos** com particionamento por bateria e por mês | Volume enorme, quase só escrita e leitura por bateria e período | Consultas avulsas (cruzamentos) ficam difíceis; exige planejar as consultas antes. Para um volume menor, um relacional bem indexado e particionado ainda resolve |
| 5. "Quem comprou isto também comprou..." | **Grafos** (Neo4j) | A pergunta é sobre caminhos de relacionamento | Banco a mais para cuidar; para recomendações simples, uma consulta SQL com `JOIN` pode bastar |
| 6. Dados fiscais e financeiros | **Relacional** | Exigem integridade, transações ACID e rastreabilidade (Capítulo 7) | Pouco: é onde o relacional é mais forte |

## 7. Cinco leituras com `vibracao` acima de 0,5

```js
db.leituras.insertMany([
  { bateria: "B-0201", modelo: "novo", temperatura: 38.0, carga: 70, vibracao: 0.6, momento: new Date("2026-10-22T08:00:00Z") },
  { bateria: "B-0202", modelo: "novo", temperatura: 36.5, carga: 55, vibracao: 0.9, momento: new Date("2026-10-22T08:00:00Z") },
  { bateria: "B-0203", modelo: "novo", temperatura: 41.2, carga: 40, vibracao: 0.7, momento: new Date("2026-10-22T08:00:00Z") },
  { bateria: "B-0204", modelo: "novo", temperatura: 33.3, carga: 88, vibracao: 1.2, momento: new Date("2026-10-22T08:00:00Z") },
  { bateria: "B-0205", modelo: "novo", temperatura: 29.9, carga: 91, vibracao: 0.8, momento: new Date("2026-10-22T08:00:00Z") }
])

db.leituras.find({ vibracao: { $gt: 0.5 } },        // o filtro: vibração maior que 0,5
                 { bateria: 1, vibracao: 1, _id: 0 }) // a projeção: só estes dois campos
```

## 8. O `aggregate` por modelo

Em português: "agrupe as leituras pelo modelo da bateria e, para cada modelo, calcule a **média das temperaturas**". Em SQL:

```sql
SELECT modelo, AVG(temperatura) AS media
FROM leituras
GROUP BY modelo;
```

(O `$group` é o `GROUP BY`, e o `$avg` é o `AVG`.)

## 9. O cliente muda de nome

- **Baterias dentro do documento do cliente** (Parte 7): o nome aparece **uma vez só**, e mudar o nome altera **1 documento**. As cópias só surgem se o nome for **copiado** para outros lugares (por exemplo, para dentro de cada leitura): aí seriam necessários muitos `updateMany`.
- **A bateria carregando só o `id` do cliente**: o nome fica só no documento do cliente, e também se altera **1 documento**. O preço está na **leitura**: para mostrar "de quem é esta bateria, com o nome", o programa precisa fazer **duas buscas** (ou usar o `$lookup`, uma espécie de `JOIN` do MongoDB), perdendo a vantagem de "uma leitura traz tudo". É o mesmo equilíbrio do Capítulo 6, de outra roupa: **repetir** acelera a leitura e complica a alteração; **referenciar** simplifica a alteração e encarece a leitura.
