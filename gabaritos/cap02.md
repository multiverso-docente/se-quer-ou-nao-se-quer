# Gabarito comentado: Capítulo 2 (Quem toma conta do armário)

> Tente fazer o desafio **antes** de ler. O gabarito só ajuda se você já pensou.

## Classifique cada item

| # | Item | Classificação | Por quê |
|---|---|---|---|
| 1 | MySQL | **SGBD** | É o programa que toma conta dos dados: recebe os comandos, grava em disco e devolve. |
| 2 | `e_letrica` | **Banco de dados** | É o conjunto de dados guardado e organizado (o "armário" e o que há nele). |
| 3 | O site onde o cliente agenda a revisão da bike | **Aplicação** | É o programa que a pessoa usa; ele conversa com o SGBD, sem mexer nos dados diretamente. |
| 4 | A tabela `clientes` | **Banco de dados** (parte dele) | É uma das estruturas que moram dentro do banco `e_letrica`. |
| 5 | MySQL Workbench | **Aplicação** (um programa-cliente) | Tem janelas e botões, mas quem guarda e controla os dados continua sendo o servidor MySQL. Ele só conversa com o SGBD, como o `mysql` do terminal. |
| 6 | O aplicativo do celular da técnica | **Aplicação** | Mostra as ordens de serviço, mas os dados ficam no banco, cuidados pelo SGBD. |

## Se o servidor do MySQL estiver desligado

- **Os dados do Maurício não somem.** Eles estão gravados em arquivos no disco, e continuam lá: foi exatamente o que você viu ao reiniciar o computador. Quem estava desligado era o "zelador", não o "armário".
- **O site (a aplicação) não consegue mostrá-los.** Sem o servidor, ninguém abre o armário: o site pode ficar fora do ar, ou mostrar erro. Quando o servidor volta a funcionar, os dados reaparecem.

> Reparou na diferença entre "o banco caiu" (o servidor parou) e "o banco está corrompido" (os arquivos se estragaram)? Os remédios são diferentes, e é por isso que o administrador precisa saber distinguir.
