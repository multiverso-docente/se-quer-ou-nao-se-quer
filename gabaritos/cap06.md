# Gabarito comentado: Capítulo 6 (Cada coisa no seu lugar, de novo)

> Tente o desafio **antes** de ler. Há mais de um desenho certo: o que importa é que cada coisa fique em um lugar só.

## A planilha da Iara

`data | hora | tecnico | tecnico_telefone | cliente | cliente_telefone | veiculo | servicos`

Linha de exemplo: `2026-10-22 | 09:00 | Rafael Nunes | 00 99999-0001 | Sandra Lima | 00977773333 | Moto elétrica 48V | Troca de bateria, revisão de freios`

### 1. Uma violação de cada forma normal

Suponha que a chave da planilha seja (`data`, `hora`, `tecnico`): um técnico não atende dois clientes no mesmo horário.

| Forma | Violação | Por quê |
|---|---|---|
| **1FN** (um valor por célula) | A coluna `servicos`: "Troca de bateria, revisão de freios" são **dois** serviços numa célula | Não dá para contar quantas trocas de bateria houve, nem buscar com segurança; um erro de digitação quebra a busca |
| **2FN** (a chave inteira) | `tecnico_telefone` | Depende **só do técnico**, que é um pedaço da chave composta (`data`, `hora`, `tecnico`), e não da dupla inteira |
| **3FN** (nada além da chave) | `cliente_telefone` (e `veiculo`) | Dependem do **cliente**, que por sua vez depende da chave: dependência "de segunda mão" (transitiva). O telefone é do cliente, e não do agendamento |

### 2. Uma anomalia de cada tipo

| Anomalia | Exemplo concreto |
|---|---|
| **Atualização** | O Rafael muda de telefone. Como o número está em cada linha dele na agenda, é preciso mudá-lo em todas. Se esquecer uma, o telefone dele passa a ser dois |
| **Inclusão** | Contratamos um técnico novo que ainda não tem nenhum agendamento: não há linha em que registrar o nome e o telefone dele |
| **Exclusão** | A Sandra cancela o único agendamento dela e a linha é apagada: **some também o telefone da Sandra** (e o registro de que ela tem uma moto) |

### 3. As tabelas normalizadas

Há **vários assuntos** misturados na planilha: técnicos, clientes, veículos, serviços e os próprios agendamentos.

```text
tecnicos (id PK, nome, telefone)
clientes (id PK, nome, telefone)
veiculos (id PK, cliente_id FK, tipo, modelo, placa)
servicos (id PK, nome)                                   -- o catálogo: "Troca de bateria", "Revisão de freios"
agendamentos (id PK, tecnico_id FK, veiculo_id FK, inicio)
agendamento_servicos (agendamento_id PK/FK, servico_id PK/FK)   -- N:N entre agendamento e serviço
```

O cliente não aparece em `agendamentos`: ele já é conhecido pelo **veículo** (`veiculos.cliente_id`). Guardar `cliente_id` também em `agendamentos` repetiria o fato.

### 4. O modelo físico

```sql
CREATE TABLE tecnicos_agenda (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  telefone VARCHAR(20)                        -- texto, e não número: pode ter zero à esquerda, espaço, traço, +55
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE clientes_agenda (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  telefone VARCHAR(20)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE veiculos_agenda (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cliente_id INT NOT NULL,
  tipo VARCHAR(20) NOT NULL,
  modelo VARCHAR(60) NOT NULL,
  placa VARCHAR(10),
  FOREIGN KEY (cliente_id) REFERENCES clientes_agenda(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE servicos_catalogo (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE agendamentos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  tecnico_id INT NOT NULL,
  veiculo_id INT NOT NULL,
  inicio DATETIME NOT NULL,                   -- data e hora juntas, numa só coluna
  UNIQUE (tecnico_id, inicio),                -- regra: um técnico não atende dois clientes no mesmo horário
  FOREIGN KEY (tecnico_id) REFERENCES tecnicos_agenda(id),
  FOREIGN KEY (veiculo_id) REFERENCES veiculos_agenda(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE agendamento_servicos (
  agendamento_id INT NOT NULL,
  servico_id INT NOT NULL,
  PRIMARY KEY (agendamento_id, servico_id),
  FOREIGN KEY (agendamento_id) REFERENCES agendamentos(id),
  FOREIGN KEY (servico_id) REFERENCES servicos_catalogo(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
```

Escolhas: **data e hora** num `DATETIME` só (ou em `DATE` e `TIME`, se você precisar filtrar por dia com frequência); **telefone** como `VARCHAR`, porque não se faz conta com ele e porque zeros à esquerda e símbolos fazem parte do número; nomes das tabelas com sufixo (`_agenda`, `_catalogo`) apenas para não colidir com as tabelas do capítulo anterior no mesmo banco.

### 5. Onde desnormalizar de propósito

Um relatório que mostra a **agenda do dia inteiro** com o nome do técnico e do cliente de cada linha precisa juntar cinco tabelas. Se for consultado centenas de vezes por dia, vale **montar o relatório uma vez** (uma *view*, ou uma tabela de resumo atualizada à noite) em vez de refazer o `JOIN` a cada acesso. Aí a repetição é **consciente**: sabe-se o que foi copiado, onde, e quando é atualizado. A diferença entre desnormalizar e ser desleixado, como diz o capítulo, é a consciência.

> **Cuidado:** só desnormalize **depois de medir**. Para uma oficina pequena, o `JOIN` de cinco tabelas é instantâneo, e a cópia só traria o risco de contradição de volta.
