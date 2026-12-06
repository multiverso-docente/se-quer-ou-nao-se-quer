-- ============================================================
-- Capítulo 9, Parte 2: testar o "não" (estagiário)
-- JANELA: USUÁRIO. Entre como o estagiário (senha: Senha-de-Exemplo-1):
--   Linux (máquina virtual):  mysql -u estagiario -p
--   Windows: o MySQL Command Line Client só entra como administrador. Abra o
--   Prompt de Comando, vá até a pasta bin do MySQL (algo como
--   cd "C:\Program Files\MySQL\MySQL Server 8.4\bin"; o número da versão muda)
--   e digite  mysql -u estagiario -p
-- Rode as linhas UMA DE CADA VEZ e leia cada mensagem.
-- ============================================================

USE e_letrica;                                              -- entra no banco
SELECT nome, telefone FROM clientes;                        -- LER clientes: deve funcionar

INSERT INTO clientes (nome) VALUES ('Fulano de Tal');       -- GRAVAR um cliente: deve ser negado
DROP TABLE clientes;                                        -- APAGAR a tabela: deve ser negado
SELECT user FROM mysql.user;                                -- ver os usuários do servidor: deve ser negado
