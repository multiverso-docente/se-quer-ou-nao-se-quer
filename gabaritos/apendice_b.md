# Gabarito comentado: Apêndice B (Noções de programação)

> Os trechos em JavaScript foram executados com o Node.js, com a função `print` definida como `console.log` (no `mongosh` ela já existe). O comportamento do roteiro de shell foi testado no Linux, com um MariaDB no lugar do MySQL.

## 1. Os números de 1 a 10

```js
for (let i = 1; i <= 10; i++) {   // começa em 1; repete enquanto i for menor ou igual a 10
  print(i);
}
```

(Na versão do apêndice, `i` começa em zero e usa `<`. Aqui começamos em 1 e usamos `<=` para chegar ao 10.)

## 2. Lista de cinco temperaturas

```js
let temperaturas = [22.5, 30.1, 41.0, 35.7, 28.4];
print(temperaturas.length);   // 5
print(temperaturas[0]);       // 22.5 (a posição zero é a primeira)
```

## 3. Temperaturas entre 30 e 60 graus

A conta alterada é a da linha 6: troque `20 + Math.random() * 30` por `30 + Math.random() * 30`. O `Math.random() * 30` sorteia entre 0 e 30; somar **30** desloca para entre 30 e 60. O `Math.round(... * 10) / 10` continua só limitando a uma casa decimal.

## 4. Códigos de `B-0501` a `B-0505`

Troque a linha 4 por:

```js
bateria: "B-" + String(501 + i).padStart(4, "0"),
```

Com `i` de 0 a 4, saem 501 a 505. (Sem o rodízio `% 100`, pois o número já não passa de 100 voltas.)

## 5. Duas execuções no mesmo minuto

O nome do arquivo usa `date +%F_%H%M%S`, que inclui os **segundos** (por exemplo, `2026-12-06_091032`). Duas execuções no mesmo minuto, mas em segundos diferentes, geram **nomes diferentes**, e nenhuma sobrescreve a outra. O problema só existiria se as duas terminassem **no mesmo segundo**, o que na prática não acontece num backup noturno. O arquivo provisório tem nome único (`mktemp`), então duas execuções simultâneas também não se pisam. (Um cuidado: se alguém rodar à mão na hora do agendamento, haverá dois backups seguidos: sem problema, só mais espaço.)

## 6. O que faz `find ... -mtime +14 -delete`

Procura, na pasta de destino, os arquivos de backup (`e_letrica_*.sql.gz`) **modificados há mais de 14 dias** e **apaga**. Ela é importante porque, sem a limpeza, o disco **enche** com o tempo, e um disco cheio **faz o próprio backup falhar** (muitas vezes de forma silenciosa). No roteiro, a limpeza fica **no fim**, depois de todos os testes: assim, se o backup de hoje falhar, **os antigos não são apagados**. (Um cuidado: `-mtime +14` conta períodos completos de 24 horas e não equivale a "guardar exatamente os últimos 14 arquivos".)
