# Gabarito comentado: Capítulo 10 (O pendrive de março)

> Tente sozinho antes de ler. As respostas do plano dependem do que o Seu Otávio responder: as abaixo são **um bom modelo**, e não a única resposta possível. Os comandos de backup e restauração foram testados em banco limpo (MariaDB 10.11, Linux). Os do Windows seguem o que foi testado no Windows 10 com MySQL 8.0.

## 1. RPO e RTO da e-létrica (modelo)

- **RPO** (quanto de dado posso perder): a oficina anota ordens o dia todo, e refazer um dia de ordens de memória é doloroso. Um RPO de **um dia** é o mínimo; mais confortável: **algumas horas** (backup diário mais cópia do log binário ou um segundo backup no meio do dia).
- **RTO** (quanto tempo posso ficar parado): a oficina consegue trabalhar de papel por **meio dia**, mas não por dias. RTO de **4 horas** é uma meta razoável.
- Quanto perde sem sistema por um dia: ordens sem registro, clientes sem aviso de "pronto", peças pedidas em duplicidade. **Valores em dinheiro vêm do Seu Otávio**: pergunte a ele.

## 2. Cronograma (modelo)

Backup lógico **completo, todas as noites, às 2h** (banco pequeno), com **retenção de 30 dias**; ao menos uma cópia por semana guardada por mais tempo (por exemplo, 3 meses). Se o RPO exigir, acrescentar o **log binário** (recuperação até um ponto no tempo). Além disso: **monitorar** que o backup rodou e **testar a restauração todo mês**.

## 3. Regra 3-2-1

- **3 cópias:** (1) o banco em produção; (2) o backup diário no disco do próprio servidor (em outra pasta ou disco); (3) a cópia semanal levada pela Dalva.
- **2 mídias:** disco do servidor e um disco externo (ou a nuvem).
- **1 fora do local:** a cópia que a Dalva leva para casa (ou a nuvem, cifrada).

## 4. Incidentes: qual cópia resolve e quanto se perde

a) **Disco queimou, último backup às 2h de hoje:** restaura-se o backup das 2h num computador novo. Perde-se o que foi feito **desde as 2h** (até o RPO).
b) **`DELETE FROM ordens_servico;` às 14h:** restaura-se o backup das 2h **num banco de teste**, e traz-se de volta só a tabela afetada (como na Parte 7). Perdem-se as ordens **entre as 2h e as 14h**, a menos que haja **log binário**: com ele, é possível voltar até **um minuto antes do `DELETE`** (point-in-time recovery).
c) **Vírus cifrou tudo, inclusive o disco externo ligado:** o disco externo **sempre ligado** caiu junto. Salva-se a cópia **fora do local** (a da Dalva ou a da nuvem). Perde-se tudo desde essa cópia, em geral até uma semana. Lição: cópia **desconectada** ou com versões que o vírus não consegue alterar.
d) **Cliente pede a eliminação dos dados, e há 14 dias de backups:** apaga-se do banco de produção (e dos dados que não precisam ser guardados por lei). Os dados continuam nos backups antigos até **vencerem pela política de retenção**. Isso deve estar escrito na política (prazo de retenção, procedimento para o caso de restauração: **reaplicar a eliminação** depois de restaurar). *(A conferir com o orientador jurídico.)*

## 5. Modificando o roteiro da Parte 8

(a) Retenção de 30 dias: trocar `-mtime +14` por `-mtime +30` na linha do `find`.

(b) Copiar para um segundo lugar, depois do `mv` e antes do `find`, por exemplo:

```bash
cp -- "$FINAL" /media/disco_externo/e_letrica/        # disco externo montado
# ou, para a nuvem/outro servidor (com ferramenta apropriada e chave própria):
# rclone copy "$FINAL" nuvem:backups_e_letrica/
```

Cuidados de segurança: o backup tem **dados pessoais**, então a cópia precisa ser **cifrada** se sair do servidor (a conferir a ferramenta), com **acesso restrito** (`umask 077` já cuida do arquivo local); a chave ou a senha da nuvem **não** vai escrita no roteiro; e é preciso **conferir** que a cópia chegou (um erro silencioso, descoberto só no desastre, é a pior surpresa). Convém também desconectar o disco externo depois da cópia, para que um vírus não o alcance.

## 6. Procedimento de restauração em cinco linhas (modelo)

1. Instale o MySQL (mesma versão ou mais nova) num computador e entre como administrador.
2. Copie o arquivo de backup mais recente (`/var/backups/e_letrica/e_letrica_AAAA-MM-DD_hhmmss.sql.gz`) para este computador.
3. Descompacte e restaure: `gunzip -c ARQUIVO.sql.gz | sudo mysql`.
4. Confira: `SHOW DATABASES;`, e as contagens de `clientes`, `pecas`, `itens_ordem`, `ordens_servico` contra a anotação do último relatório.
5. Avise o responsável, anote o tempo gasto e informe quais ordens posteriores ao backup precisam ser relançadas pelos cadernos e mensagens.
