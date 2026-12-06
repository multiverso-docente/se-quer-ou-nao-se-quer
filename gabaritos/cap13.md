# Gabarito comentado: Capítulo 13 (Se quer ou não se quer?)

> Tente sozinho antes de ler. Os itens de SQL (9, 10 e 11) foram executados em banco limpo (MariaDB 10.11). Os itens de decisão (1 a 8) não têm resposta única: o que vale é a **ficha** e a **justificativa**.

## Itens 1 a 8: o "Cantinho do Sabor" (modelo de resposta)

**Ficha de cinco perguntas** (forma, perguntas, volume e ritmo, custo do erro, quem cuida):

| Item | Forma | Perguntas | Volume e ritmo | Custo do erro | Quem cuida | Escolha |
|---|---|---|---|---|---|---|
| 1. Clientes e encomendas | Estável, com relacionamentos (cliente → encomenda) | Variadas ("quem deve?", "o que vence esta semana?") | Dezenas por dia | **Alto** (dinheiro, entrega) | Equipe pequena que já sabe SQL | **Relacional** |
| 2. Receitas (ingredientes e modo de preparo variáveis) | Muito variável | Poucas e conhecidas ("mostre esta receita") | Baixo | Baixo/médio | Equipe pequena | Relacional (com coluna de texto ou `JSON`) **ou** documentos |
| 3. Estoque de ingredientes, descontado a cada encomenda | Estável | Contas e conferências | Dezenas por dia | **Alto** (faltar ingrediente, perder venda) | Equipe pequena | **Relacional**, com transação (Cap. 7) |
| 4. Avaliações e comentários do site | Variável, texto livre | Por produto e por data | Baixo/médio | Baixo | Equipe pequena | Relacional (tabela simples) ou documentos |
| 5. Contador de visitas | Número | Uma só ("quantas visitas?") | Alto ritmo, valor pequeno | **Baixíssimo** (uma visita a mais ou a menos não importa) | Equipe pequena | Contador no próprio relacional, ou chave-valor se o ritmo for realmente alto |

**6. A confeitaria precisa de dois bancos?** Quase certamente **não**. Pela ficha, quatro dos cinco itens cabem num relacional bem desenhado (que guarda `JSON` quando preciso, como na Parte 5). O volume é pequeno, e **cada banco a mais** é mais um para instalar, proteger, copiar e manter (a quinta pergunta). Pelo **ônus da prova**, quem quer um segundo banco precisa mostrar o problema concreto, **com números**. Nenhum aparece aqui. A resposta é "um só".

**7. Fonte da verdade e dados pessoais.** Com um só banco, ele é a fonte da verdade de tudo. Os dados pessoais (nome, telefone, endereço de entrega, comentários assinados) ficam em poucas tabelas, o que facilita **localizar e eliminar** a pedido (LGPD), inclusive nos backups, pela política de retenção. *(A conferir com orientação jurídica.)* Se, no futuro, houvesse uma cópia no site ou num cache, **o dono do dado continuaria sendo o banco principal**, e as cópias seriam derivadas e reconstruíveis.

**8. Dois gatilhos mensuráveis (exemplos).** (a) O contador de visitas passar de, digamos, **X gravações por segundo** e começar a atrasar as encomendas (**medido** em milissegundos de espera, com o `EXPLAIN` e o registro de consultas lentas). (b) A tabela de comentários passar de **N milhões de linhas** e a consulta por produto levar **mais de Y segundos**, mesmo com índice. Os valores exatos a confeitaria descobre **medindo**.

## 9. Avisar também quem tem `temp_maxima` acima de 40

Basta trocar `r.temp_maxima > 45` por `r.temp_maxima > 40` (tanto no `CASE` quanto no `WHERE`; pode-se manter o `45` no `CASE` se quiser rótulos diferentes). O resultado continua com **três** clientes (Helena Duarte, Maurício Peixoto e Sandra Lima): nenhuma bateria do dia ficou entre 40 e 45 graus de máxima (as máximas são 47,2; 33,0; 46,1; 29,5; 31,0; 35,2). A lição: **mudar a regra de negócio não exige mexer nos dados**, e cada mudança deve ser **conferida** em vez de presumida.

## 10. Por cliente: quantas baterias e a maior temperatura

```sql
SELECT c.nome,
       COUNT(DISTINCT b.codigo) AS baterias,
       MAX(r.temp_maxima)       AS maior_temperatura
FROM clientes c
JOIN baterias_vendidas b ON b.cliente_id = c.id
LEFT JOIN resumo_leituras r ON r.bateria = b.codigo
GROUP BY c.id, c.nome
ORDER BY c.nome;
```

Com os dados do capítulo: Helena Duarte, 1 e 46,1; Maurício Peixoto, 2 e 47,2; Rogério Matos, 1 e 31,0; Sandra Lima, 1 e 29,5; Tânia Bastos, 1 e 35,2. O `COUNT(DISTINCT ...)` é necessário porque, com o `JOIN` no resumo, uma bateria com vários dias de resumo apareceria várias vezes, e a contagem sairia inflada. O `LEFT JOIN` mantém no resultado a bateria que ainda não tem resumo.

## 11. O documento de cada bateria com o nome do cliente dentro

```sql
SELECT JSON_OBJECT('codigo', b.codigo,
                   'modelo', b.modelo,
                   'cliente', JSON_OBJECT('id', c.id, 'nome', c.nome)) AS documento
FROM baterias_vendidas b
JOIN clientes c ON c.id = b.cliente_id
ORDER BY b.codigo;
```

Cada documento traz um **documento dentro do documento** (`cliente`). É uma cópia do nome: se o cliente mudar de nome, os documentos já gerados ficam **desatualizados**, o preço do Capítulo 11 (Parte 7) e do Capítulo 12. Por isso o nome do cliente continua tendo **um dono só**: a tabela `clientes`.
