# Se quer ou não se quer? SQL ou NoSQL

**Bancos de dados SQL e NoSQL na oficina e-létrica** · Administração de Banco de Dados, volume 1
Autor: **Ridis Pereira Ribeiro** · ISBN 978-65-970460-0-3 · Editora Multiverso Docente™

Este é o repositório de **material de apoio** do livro: os códigos de cada capítulo (os "Praticódigos"), os gabaritos dos desafios, os diagramas e a massa de dados para treinar. O livro **não depende** desta página: o código principal está impresso nele. Aqui você encontra a versão pronta para copiar e executar.

> **Aviso.** Este material acompanha o livro *Se quer ou não se quer?*, que **não depende dele**: todo o código essencial está impresso. Os scripts foram testados em **MariaDB 10.11** e, pelos alunos testadores, em **MySQL 8.0 e 8.4** (versões no fim desta página). Os trechos de **MongoDB** estão marcados como **a conferir**. Se algo não funcionar na sua versão, abra uma *Issue* aqui ou escreva para **contato@multiverso.tec.br**, informando o capítulo, o sistema e a versão. Os dados são fictícios; use sempre um banco de laboratório e por sua conta e risco. Se este endereço mudar de lugar, o endereço impresso no livro continuará levando você ao material.

> **Tudo aqui é fictício.** Nomes, telefones (com DDD "00", que não existe), placas e valores são inventados. Qualquer semelhança com pessoas ou veículos reais é casualidade. **Nunca coloque dados reais neste repositório, nem nas suas cópias** (veja o Apêndice A do livro).

## Como está organizado

| Pasta | O que há |
|---|---|
| `scripts/` | Um conjunto de arquivos `.sql` por capítulo (`cap02`, `cap03`...), na ordem em que o livro os usa |
| `gabaritos/` | Respostas comentadas dos desafios de cada capítulo |
| `diagramas/` | Diagramas do livro (código PlantUML e imagens) |
| `massa-de-dados/` | Dados fictícios em volume, para treinar consultas, índices e comparações |
| `ERRATA.md` | Correções do livro, com data |
| `LICENSE` | Licença MIT (scripts, diagramas e massa de dados) |

## Como usar

1. Prepare o laboratório como ensina o **Capítulo 2** (MySQL direto no Windows, ou máquina virtual com Linux).
2. Entre no MySQL e, na pasta do capítulo, rode o script com `source`:

   ```sql
   source 01_primeiro_banco.sql
   ```

   (No Windows, use barras normais no caminho, por exemplo `source C:/livro/scripts/cap02/01_primeiro_banco.sql`.)
3. Os capítulos são **cumulativos**: o Capítulo 3 parte do banco criado no 2, e assim por diante. Cada pasta diz, no cabeçalho dos scripts, o que ela pressupõe.
4. Os **erros propositais** do livro aparecem **comentados** nos scripts, marcados com `ERRO PROPOSITAL`. Descomente um de cada vez, rode **no cliente de linha de comando** e leia a mensagem do MySQL com calma. (Num `source` de arquivo inteiro, o primeiro erro interrompe a leitura.)
5. No Capítulo 7, a Parte 4 precisa de **duas janelas** do MySQL abertas ao mesmo tempo: o arquivo `02_duas_janelas.sql` explica passo a passo. O Capítulo 9 também usa duas janelas (administrador e usuário).
6. No Capítulo 10, o comando `source` é do **cliente** do MySQL: não escreva comentário na mesma linha dele.

> Os scripts que apagam tabelas (`DROP TABLE`) dizem isso no topo. Use-os **só** no laboratório, nunca num banco de verdade.

## Em que versões foi testado

Os passos dos capítulos 2 em diante foram repetidos, em novembro de 2026, por um aluno testador em dois ambientes: **Windows 10 (22H2) com MySQL 8.0.46** e **Ubuntu Server 26.04.1 LTS com MySQL 8.4.11**. Os scripts de MySQL deste repositório também foram executados em sequência, em banco limpo, no **MariaDB 10.11**. Os scripts de **MongoDB** (capítulos 11 e 13) ainda precisam ser conferidos numa máquina com `mongosh`. Versões novas aparecem com o tempo: se algo mudar, avise pelas *Issues* ou pelo `ERRATA.md`.

## Situação do material

| Capítulo | Scripts | Gabarito |
|---|---|---|
| 2. Quem toma conta do armário | ✅ | ✅ |
| 3. Cada coisa no seu lugar | ✅ | ✅ |
| 4. Sem medo | ✅ | ✅ |
| 5. Planta antes da obra | ✅ | ✅ |
| 6. Cada coisa no seu lugar (de novo) | ✅ | ✅ |
| 7. Ou tudo, ou nada | ✅ | ✅ |
| 8. As etiquetas do armário | ✅ | ✅ |
| 9. Quem tem a chave | ✅ | ✅ |
| 10. O pendrive de março | ✅ | ✅ |
| 11. Mil baterias, um segundo | ✅ (MongoDB: a conferir) | ✅ |
| 12. Dois relógios, duas verdades | ✅ | ✅ |
| 13. Os dois mundos juntos | ✅ (MongoDB: a conferir) | ✅ |
| 14. De ponta a ponta (auditoria) | ✅ | ✅ |
| Apêndice B (programação) | ✅ | ✅ |
| Apêndice A (GitHub) | não tem scripts | não se aplica |

## Licença

Scripts, diagramas e massa de dados: **licença MIT** (veja `LICENSE`). Você pode usar, copiar e adaptar, mantendo o aviso de autoria. **O texto do livro não está incluído** neste repositório e permanece com todos os direitos reservados.

## Corrigir ou sugerir

Encontrou um erro, ou um script que não rodou na sua máquina? Abra uma *Issue* aqui no GitHub, contando o sistema que você usa e a mensagem que apareceu. **Não cole senhas nem dados reais.**
