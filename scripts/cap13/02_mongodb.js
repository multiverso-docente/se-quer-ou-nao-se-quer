// Capitulo 13 - Os dois mundos juntos (lado MongoDB)
// Como usar:   mongosh --file 02_mongodb.js     (NAO TESTADO num MongoDB real; confira na sua maquina)
// ATENCAO: no fim, apaga a colecao leituras do banco e_letrica_sensores.

db = db.getSiblingDB("e_letrica_sensores");

db.leituras.insertMany([                                        // dois momentos de cada uma das seis baterias
  { bateria: "B-0101", modelo: "novo",   temperatura: 42.8, carga: 12, momento: new Date("2026-10-20T08:00:00Z") },
  { bateria: "B-0101", modelo: "novo",   temperatura: 47.2, carga: 9,  momento: new Date("2026-10-20T09:00:00Z") },
  { bateria: "B-0102", modelo: "novo",   temperatura: 30.1, carga: 96, momento: new Date("2026-10-20T08:00:00Z") },
  { bateria: "B-0102", modelo: "novo",   temperatura: 33.0, carga: 94, momento: new Date("2026-10-20T09:00:00Z") },
  { bateria: "B-0103", modelo: "novo",   temperatura: 40.0, carga: 64, momento: new Date("2026-10-20T08:00:00Z") },
  { bateria: "B-0103", modelo: "novo",   temperatura: 46.1, carga: 60, momento: new Date("2026-10-20T09:00:00Z") },
  { bateria: "B-0104", modelo: "novo",   temperatura: 28.0, carga: 15, momento: new Date("2026-10-20T08:00:00Z") },
  { bateria: "B-0104", modelo: "novo",   temperatura: 29.5, carga: 12, momento: new Date("2026-10-20T09:00:00Z") },
  { bateria: "B-0105", modelo: "antigo", temperatura: 30.0, carga: 82, momento: new Date("2026-10-20T08:00:00Z") },
  { bateria: "B-0105", modelo: "antigo", temperatura: 31.0, carga: 80, momento: new Date("2026-10-20T09:00:00Z") },
  { bateria: "B-0106", modelo: "antigo", temperatura: 34.0, carga: 79, momento: new Date("2026-10-20T08:00:00Z") },
  { bateria: "B-0106", modelo: "antigo", temperatura: 35.2, carga: 77, momento: new Date("2026-10-20T09:00:00Z") }
])

db.leituras.aggregate([                                         // o RESUMO DO DIA, por bateria
  { $match: { momento: { $gte: new Date("2026-10-20T00:00:00Z"),      // só as leituras do dia 20...
                         $lt:  new Date("2026-10-21T00:00:00Z") } } },  // ...até antes do dia 21
  { $group: { _id: "$bateria",
              temp_maxima:  { $max: "$temperatura" },           // a maior temperatura do dia
              carga_minima: { $min: "$carga" } } },             // a menor carga do dia
  { $sort: { _id: 1 } }                                         // em ordem de bateria
])

db.leituras.drop()                                               // apaga a coleção de leituras
