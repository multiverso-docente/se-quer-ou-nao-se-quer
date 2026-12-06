-- Capitulo 13 - Os dois mundos juntos (lado MySQL)
-- Pre-requisito: banco e_letrica como no fim do Capitulo 9 (clientes preenchida).
-- Como usar: no cliente do MySQL:   source 01_dois_bancos.sql   (barras normais no Windows)
-- Atencao: a Parte 4 usa os valores do resumo que o MongoDB devolve (veja 02_mongodb.js).
-- No fim, o script APAGA as tabelas criadas neste capitulo.

USE e_letrica;                                                   -- o banco da oficina

CREATE TABLE baterias_vendidas (                                 -- cada bateria vendida, e para quem
  codigo VARCHAR(10) PRIMARY KEY,                                -- o código que o sensor também envia
  cliente_id INT NOT NULL,                                       -- quem comprou
  modelo VARCHAR(10) NOT NULL,                                   -- 'antigo' ou 'novo'
  vendida_em DATE NOT NULL,                                      -- data da venda
  CONSTRAINT fk_bateria_cliente FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

INSERT INTO baterias_vendidas (codigo, cliente_id, modelo, vendida_em) VALUES
  ('B-0101', (SELECT id FROM clientes WHERE nome = 'Maurício Peixoto'), 'novo',   '2026-09-15'),
  ('B-0102', (SELECT id FROM clientes WHERE nome = 'Maurício Peixoto'), 'novo',   '2026-09-15'),
  ('B-0103', (SELECT id FROM clientes WHERE nome = 'Helena Duarte'),    'novo',   '2026-09-20'),
  ('B-0104', (SELECT id FROM clientes WHERE nome = 'Sandra Lima'),      'novo',   '2026-09-22'),
  ('B-0105', (SELECT id FROM clientes WHERE nome = 'Rogério Matos'),    'antigo', '2026-09-25'),
  ('B-0106', (SELECT id FROM clientes WHERE nome = 'Tânia Bastos'),     'antigo', '2026-09-30');
                                                                 -- (os nomes vêm do que você cadastrou nos capítulos 3 e 4)

SELECT b.codigo, c.nome, b.modelo                                -- quem tem qual bateria?
FROM baterias_vendidas b
JOIN clientes c ON c.id = b.cliente_id
ORDER BY b.codigo;

SELECT JSON_OBJECT('codigo', b.codigo, 'modelo', b.modelo, 'cliente_id', b.cliente_id) AS documento
FROM baterias_vendidas b                                         -- JSON_OBJECT monta um documento com pares "nome: valor"
ORDER BY b.codigo;

SELECT JSON_OBJECT('cliente_id', c.id, 'nome', c.nome,
                   'baterias', JSON_ARRAYAGG(b.codigo)) AS documento   -- JSON_ARRAYAGG junta vários valores numa lista
FROM clientes c
JOIN baterias_vendidas b ON b.cliente_id = c.id
GROUP BY c.id, c.nome
ORDER BY c.id;

CREATE TABLE resumo_leituras (                                   -- o resumo diário de cada bateria
  bateria VARCHAR(10) NOT NULL,
  dia DATE NOT NULL,
  temp_maxima DECIMAL(4,1) NOT NULL,
  carga_minima INT NOT NULL,
  PRIMARY KEY (bateria, dia),                                    -- uma linha por bateria por dia
  CONSTRAINT fk_resumo_bateria FOREIGN KEY (bateria) REFERENCES baterias_vendidas(codigo)
);

INSERT INTO resumo_leituras (bateria, dia, temp_maxima, carga_minima) VALUES   -- os valores que o MongoDB devolveu
  ('B-0101', '2026-10-20', 47.2, 9),
  ('B-0102', '2026-10-20', 33.0, 94),
  ('B-0103', '2026-10-20', 46.1, 60),
  ('B-0104', '2026-10-20', 29.5, 12),
  ('B-0105', '2026-10-20', 31.0, 80),
  ('B-0106', '2026-10-20', 35.2, 77);

SELECT c.nome, c.telefone, r.bateria, r.temp_maxima, r.carga_minima,
       CASE WHEN r.temp_maxima > 45 THEN 'esquentou demais'      -- regra de negócio 1
            WHEN r.carga_minima < 15 THEN 'carga muito baixa'    -- regra de negócio 2
       END AS motivo
FROM resumo_leituras r
JOIN baterias_vendidas b ON b.codigo = r.bateria                 -- a bateria...
JOIN clientes c ON c.id = b.cliente_id                           -- ...de quem?
WHERE r.dia = '2026-10-20'
  AND (r.temp_maxima > 45 OR r.carga_minima < 15)
ORDER BY c.nome, r.bateria;

CREATE TABLE leituras_json (                                     -- uma tabela com UMA coluna de documento
  id INT AUTO_INCREMENT PRIMARY KEY,
  doc JSON NOT NULL                                              -- o tipo JSON só aceita documentos válidos
);

INSERT INTO leituras_json (doc) VALUES
  ('{"bateria":"B-0101","modelo":"novo","temperatura":42.8,"carga":12,"posicao":{"latitude":-20.46,"longitude":-54.62}}'),
  ('{"bateria":"B-0105","modelo":"antigo","temperatura":31.0,"carga":80}');   -- este não tem "posicao": e tudo bem

SELECT id,
       JSON_UNQUOTE(JSON_EXTRACT(doc, '$.bateria')) AS bateria,        -- tira um campo de dentro do documento
       JSON_EXTRACT(doc, '$.temperatura') AS temperatura,
       JSON_EXTRACT(doc, '$.posicao.latitude') AS latitude             -- campo interno; vem NULL onde não existe
FROM leituras_json;

SELECT id FROM leituras_json                                     -- filtrando pelo conteúdo do documento
WHERE JSON_EXTRACT(doc, '$.temperatura') > 40;

-- ERRO PROPOSITAL do livro (tire os '-- ' para ver o erro acontecer):
-- INSERT INTO leituras_json (doc) VALUES ('{bateria: B-0999');     -- ERRO PROPOSITAL: JSON malformado (faltam aspas e a chave final)

DROP TABLE leituras_json;                                        -- a de documentos
DROP TABLE resumo_leituras;                                      -- a do resumo (ela depende de baterias_vendidas, por isso vem antes)
DROP TABLE baterias_vendidas;                                    -- por último, a que era referenciada
