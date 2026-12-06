# Gabarito comentado: Capítulo 9 (Quem tem a chave)

> Tente sozinho antes de ler. Os comandos foram executados em banco limpo (MariaDB 10.11). **As senhas são de exemplo.** Em banco de verdade, use senhas longas e guardadas em gerenciador de senhas. Para a parte jurídica (LGPD), este gabarito é uma orientação para estudo, não substitui um profissional do Direito. Os pontos "a conferir" devem ser verificados no texto oficial.

## 1. Usuário `relatorios`

```sql
CREATE USER 'relatorios'@'localhost' IDENTIFIED BY 'Senha-de-Exemplo-4';
GRANT SELECT ON e_letrica.ordens_servico TO 'relatorios'@'localhost';
GRANT SELECT ON e_letrica.itens_ordem    TO 'relatorios'@'localhost';
GRANT SELECT ON e_letrica.pecas          TO 'relatorios'@'localhost';
SHOW GRANTS FOR 'relatorios'@'localhost';
```

Teste: entre como `relatorios` (`mysql -u relatorios -p`) e rode `SELECT COUNT(*) FROM ordens_servico;` (funciona) e `SELECT * FROM clientes;` (deve dar `SELECT command denied`, erro 1142). Para ficar limpo, `DROP USER 'relatorios'@'localhost';` depois.

## 2. O técnico altera `status` e `data_saida`, lê as peças, não apaga nada

```sql
CREATE USER 'tecnico'@'localhost' IDENTIFIED BY 'Senha-de-Exemplo-5';
GRANT SELECT ON e_letrica.pecas TO 'tecnico'@'localhost';
GRANT SELECT (id, status, data_saida),
      UPDATE (status, data_saida)
   ON e_letrica.ordens_servico TO 'tecnico'@'localhost';
```

Dois detalhes: (a) o `UPDATE` é dado **coluna por coluna**, entre parênteses; (b) como o comando usa `WHERE id = ...`, o técnico também precisa de `SELECT` sobre as colunas que o `WHERE` e o `SET` leem (aqui, `id`, `status` e `data_saida`). Teste: `UPDATE ordens_servico SET status = 'pronta' WHERE id = 1;` funciona; `UPDATE ordens_servico SET valor = 1 WHERE id = 1;` dá erro 1143 (`UPDATE command denied ... for column 'valor'`); e o `DELETE` é negado, porque nunca foi concedido.

## 3. Root contra `loja_virtual`

**Com o root**, se o site for invadido (ou tiver o erro do exercício 4): (1) o invasor pode **ler** tudo, inclusive telefone de todo cliente; (2) pode **apagar** tabelas ou o banco inteiro (`DROP DATABASE`); (3) pode **criar usuários, trocar senhas** e abrir uma porta permanente para si, e ainda tocar nos outros bancos do servidor.

**Com `loja_virtual`** (só `SELECT` no catálogo): (1) o que vaza é, no máximo, o catálogo de peças e compatibilidades, que já é público na loja; (2) ele não consegue apagar nem alterar nada; (3) o estrago fica limitado, e o incidente é bem mais simples de conter e de explicar (importante também pela LGPD, que fala em segurança e em limitar o dano).

## 4. Versão parametrizada (pseudocódigo)

```text
texto = ler_campo("nome")                               // o que a pessoa digitou
comando = "SELECT nome, telefone FROM clientes WHERE nome = ?"
resultado = banco.executar(comando, [texto])            // o valor viaja SEPARADO do comando
```

O texto `x' OR '1'='1` agora é tratado **inteiro, como um nome** (um nome esquisito, que não existe), e nunca como pedaço de comando. O banco procura um cliente chamado literalmente `x' OR '1'='1`, não acha ninguém e devolve zero linhas. É a defesa principal contra a injeção de SQL. A segunda camada é o menor privilégio (exercício 3).

## 5. Inventário de dados pessoais (modelo de resposta)

| Coluna | Dado pessoal? | Finalidade | Quem precisa ver | Guardar por |
|---|---|---|---|---|
| `clientes.nome` | Sim | Identificar o cliente na ordem | Atendimento, técnico, gerência | Enquanto houver relação com o cliente, mais o prazo legal (a conferir) |
| `clientes.telefone` | Sim | Avisar que o veículo ficou pronto | Atendimento (mascarado, se possível) | Idem; apagar se o cliente pedir e não houver obrigação de guardar |
| `veiculos.placa` | Sim, quando ligada ao dono | Identificar o veículo | Atendimento, técnico | Enquanto o veículo for atendido |
| `veiculos.modelo`, `ano` | Em geral não, isoladamente | Escolher peças compatíveis | Todos | Pode acompanhar o histórico |
| `fornecedores` (nome, contato) | Depende: pessoa jurídica, em geral não; pessoa física ou contato nominal, sim | Comprar peças | Compras, gerência | Enquanto houver relação comercial |

O que deixar de coletar: o necessário é só **nome e telefone** para a finalidade declarada. Qualquer outro dado (CPF, data de nascimento, endereço) só entra se houver uma finalidade clara. Respostas diferentes são aceitáveis, desde que justificadas com **finalidade** e **necessidade**. *(Prazos de guarda: a conferir com o orientador jurídico.)*

## 6. A planilha enviada à pessoa errada

Sim, é provável que seja um **incidente de segurança**: dados pessoais chegaram a quem não devia. Levantar **imediatamente**: (a) **o que** foi enviado (quais colunas e quantos clientes); (b) **quando** e **para quem**; (c) se a pessoa errada **abriu** ou repassou, e se dá para recolher (pedir exclusão por escrito); (d) se há dado sensível; (e) se havia senha ou proteção no arquivo. Comunicar: primeiro, **internamente** ao responsável (o dono, o encarregado, se houver); depois, avaliar com apoio jurídico se há **risco ou dano relevante** aos titulares, caso em que a lei prevê comunicação à ANPD e aos titulares, em prazo definido pela regulamentação *(a conferir o prazo e o procedimento vigentes)*. Registrar tudo por escrito: a **responsabilização** exige poder provar o que foi feito. Prevenção: enviar por canal com acesso restrito em vez de e-mail, e mandar só as colunas necessárias.
