# Gabarito comentado: Capítulo 5 (Planta antes da obra)

> Tente o desafio **antes** de ler. Há mais de um desenho certo: o importante é que cada decisão tenha uma razão. O que segue é **uma** boa resposta.

## O pedido do Otávio (aluguel de bicicletas por hora)

> "Quero que o cliente reserve uma bicicleta, escolha o horário de retirada e o de devolução, e pague no ato. Cada bicicleta só pode ser reservada por **uma pessoa por vez**. Preciso saber, no fim do mês, quanto cada bicicleta rendeu. Precisa funcionar bem no celular, e o pagamento tem que ser **seguro**. Se a bicicleta voltar com defeito, quero registrar quem a devolveu e qual foi o problema."

### 1. Separando o texto

| Tipo | Frases |
|---|---|
| **Requisitos funcionais** | Reservar uma bicicleta · escolher o horário de retirada e o de devolução · pagar no ato · saber, no fim do mês, quanto cada bicicleta rendeu · registrar, na devolução com defeito, quem devolveu e qual foi o problema |
| **Requisitos não funcionais** | Funcionar bem no celular (usabilidade) · pagamento seguro (segurança) |
| **Regras de negócio** | Cada bicicleta só pode ser reservada por uma pessoa por vez (sem sobreposição de horários) |

Repare que "no ato" também tem uma regra escondida: **a reserva só vale depois do pagamento confirmado** (ou o horário fica bloqueado por um tempo curto). É o tipo de detalhe que se descobre **perguntando ao Otávio**, e não adivinhando.

### 2. Entidades e modelo conceitual

**Entidades:** Cliente, Bicicleta, Reserva, Pagamento, Devolução.

| Relacionamento | Cardinalidade | Por quê |
|---|---|---|
| Cliente **faz** Reserva | 1 : N | Um cliente faz muitas reservas ao longo do tempo; cada reserva é de um cliente |
| Bicicleta **é reservada em** Reserva | 1 : N | Uma bicicleta tem muitas reservas **ao longo do tempo**; cada reserva é de **uma** bicicleta (o pedido diz "reserve *uma* bicicleta") |
| Reserva **é paga por** Pagamento | 1 : 1 (ou 1 : N, se aceitar pagar em partes ou refazer uma cobrança recusada) | Cada reserva tem seu pagamento |
| Reserva **termina em** Devolução | 1 : 0..1 | A devolução só existe depois que a bicicleta volta |

> Pergunta do enunciado: "uma bicicleta pode ter muitas reservas? E uma reserva, quantas bicicletas?" Muitas reservas, sim (no tempo); e **uma** bicicleta por reserva, neste desenho. Se o Otávio quisesse reservar duas bicicletas de uma vez, a relação viraria N : N e pediria uma tabela no meio, como a `itens_ordem` do capítulo.

### 3. Modelo lógico (e físico, em MySQL)

```sql
CREATE TABLE bicicletas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(20) NOT NULL UNIQUE,          -- a etiqueta colada na bicicleta
  modelo VARCHAR(60) NOT NULL,
  valor_hora DECIMAL(8,2) NOT NULL CHECK (valor_hora > 0)
);

CREATE TABLE clientes_aluguel (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  telefone VARCHAR(20)
);

CREATE TABLE reservas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cliente_id INT NOT NULL,
  bicicleta_id INT NOT NULL,
  retirada DATETIME NOT NULL,                  -- dia e hora da retirada
  devolucao_prevista DATETIME NOT NULL,        -- dia e hora combinados para devolver
  valor DECIMAL(8,2) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'aguardando pagamento',
  CHECK (devolucao_prevista > retirada),       -- regra de validade: a devolução vem depois da retirada
  FOREIGN KEY (cliente_id) REFERENCES clientes_aluguel(id),
  FOREIGN KEY (bicicleta_id) REFERENCES bicicletas(id)
);

CREATE TABLE pagamentos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  reserva_id INT NOT NULL,
  valor DECIMAL(8,2) NOT NULL,
  pago_em DATETIME,
  referencia_operadora VARCHAR(60),            -- só o código da transação devolvido pela operadora de pagamento
  FOREIGN KEY (reserva_id) REFERENCES reservas(id)
);

CREATE TABLE devolucoes (
  reserva_id INT PRIMARY KEY,                  -- 1 : 0..1 com a reserva (a chave é a própria chave estrangeira)
  devolvida_em DATETIME NOT NULL,
  devolvida_por VARCHAR(100) NOT NULL,         -- quem devolveu (pode não ser o cliente)
  defeito VARCHAR(200),                        -- vazio quando voltou sem problema
  FOREIGN KEY (reserva_id) REFERENCES reservas(id)
);
```

Duas decisões que merecem justificativa:

- **O pagamento guarda só a referência da operadora**, nunca o número do cartão. Quem trata dados de cartão fica sujeito a regras pesadas de segurança do setor (o padrão **PCI DSS**), e o jeito mais seguro e barato é **não guardá-los**: a operadora de pagamento cuida disso e devolve um código. *(a conferir a regra vigente com a operadora escolhida)*
- **`devolvida_por` é texto**, e não uma chave para `clientes_aluguel`, porque o enunciado diz "quem a devolveu", e quem devolve pode ser outra pessoa. Se o Otávio quiser cadastrar essas pessoas, vira uma tabela própria.

### 4. O que o banco protege e o que exige a aplicação

| Regra | Onde mora |
|---|---|
| Toda reserva tem cliente e bicicleta que existem | **Banco** (chaves estrangeiras) |
| A devolução vem depois da retirada; o valor da hora é positivo | **Banco** (`CHECK`) |
| Uma devolução por reserva | **Banco** (chave primária) |
| **Uma pessoa por vez em cada bicicleta** | **Aplicação**, com ajuda do banco (veja abaixo) |
| A reserva só vale com o pagamento confirmado | **Aplicação** (depende de um evento externo, a operadora) |

**Por que "uma pessoa por vez" é mais difícil do que parece?** Porque a regra compara **linhas entre si**: duas reservas da mesma bicicleta **não podem se sobrepor no tempo**. Uma restrição `UNIQUE (bicicleta_id, retirada)` só impediria duas reservas com a **mesma hora de início exata**; uma reserva das 10h às 12h e outra das 11h às 13h passariam. O MySQL não tem uma restrição declarativa para "intervalos que não se sobrepõem". O jeito é conferir **dentro de uma transação**, travando a bicicleta, para que duas pessoas não consigam reservar ao mesmo tempo (é a **corrida** do Capítulo 7):

```sql
START TRANSACTION;

SELECT id FROM bicicletas WHERE id = 1 FOR UPDATE;      -- tranca a bicicleta: quem chegar junto espera

SELECT COUNT(*) AS conflitos                            -- há alguma reserva que se sobreponha ao horário pedido?
FROM reservas
WHERE bicicleta_id = 1
  AND retirada < '2026-12-20 12:00:00'                  -- começa antes de o novo horário terminar...
  AND devolucao_prevista > '2026-12-20 10:00:00'        -- ...e termina depois de o novo horário começar
  AND status <> 'cancelada';

-- Se conflitos = 0, a aplicação grava a reserva; senão, desiste e avisa o cliente.
INSERT INTO reservas (cliente_id, bicicleta_id, retirada, devolucao_prevista, valor)
VALUES (1, 1, '2026-12-20 10:00:00', '2026-12-20 12:00:00', 40.00);

COMMIT;
```

### 5. O requisito não funcional que mais pesa

O **pagamento seguro**. Ele pesa na escolha da tecnologia, porque a decisão certa é **não construir** a parte de cartão, e sim contratar uma **operadora de pagamento** e guardar só a referência. O "funcionar bem no celular" pesa na aplicação (telas e rede), mas **não muda** o modelo de dados.

### Relatório do fim do mês (rendimento por bicicleta)

```sql
SELECT bicicletas.codigo,
       COUNT(*) AS reservas,
       SUM(reservas.valor) AS rendimento
FROM reservas
JOIN bicicletas ON bicicletas.id = reservas.bicicleta_id
WHERE reservas.status = 'paga'
  AND reservas.retirada >= '2026-12-01' AND reservas.retirada < '2027-01-01'
GROUP BY bicicletas.id, bicicletas.codigo;
```
