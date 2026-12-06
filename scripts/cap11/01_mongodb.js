// Capitulo 11 - NoSQL e MongoDB (e-letrica: sensores das baterias)
// Como usar: no terminal do sistema, dentro desta pasta, digite:   mongosh --file 01_mongodb.js
// ou abra o mongosh e cole os blocos aos poucos, lendo o capitulo.
// (NAO TESTADO: este script ainda nao foi executado num MongoDB real; confira na sua maquina)
// ATENCAO: o fim do script APAGA o banco e_letrica_sensores. Nao use em banco com dados seus.

db = db.getSiblingDB("e_letrica_sensores");

db.leituras.insertOne({                 // db = o banco escolhido; leituras = a "coleção"; insertOne = guarde um documento
  bateria: "B-0001",                    // cada par "nome: valor" é um CAMPO
  modelo: "antigo",
  temperatura: 31.5,
  carga: 87,
  momento: new Date("2026-10-20T08:00:00Z")   // um instante no tempo
})

// ----------------------------------------------
db.leituras.find()                      // find = "ache": sem condição, traz tudo da coleção

// ----------------------------------------------
db.leituras.insertMany([                // insertMany = guarde vários, de uma só vez (uma lista entre colchetes)
  { bateria: "B-0002", modelo: "antigo", temperatura: 35.0, carga: 54,
    momento: new Date("2026-10-20T08:00:00Z") },
  { bateria: "B-0101", modelo: "novo",   temperatura: 42.8, carga: 12,
    vibracao: 0.7,                                   // este modelo manda vibração...
    posicao: { latitude: -20.46, longitude: -54.62 }, // ...e uma posição, que é um documento DENTRO do documento
    momento: new Date("2026-10-20T08:00:00Z") },
  { bateria: "B-0102", modelo: "novo",   temperatura: 29.9, carga: 96,
    vibracao: 0.1,
    posicao: { latitude: -20.47, longitude: -54.60 },
    momento: new Date("2026-10-20T08:00:00Z") }
])

db.leituras.find()                      // olhe: documentos de formatos diferentes, na mesma coleção

// ----------------------------------------------
db.leituras.find({ modelo: "novo" })                          // filtro: só os do modelo novo
db.leituras.find({ temperatura: { $gt: 40 } })               // $gt = "maior que" (greater than)
db.leituras.find({ carga: { $lt: 20 }, modelo: "novo" })     // $lt = "menor que"; duas condições = "e"
db.leituras.find({ "posicao.latitude": { $lt: -20.465 } })   // entrando no documento interno com um ponto

db.leituras.find({ modelo: "novo" }, { bateria: 1, temperatura: 1, _id: 0 })
                                                              // 2º argumento = projeção: quais campos mostrar (1 = sim, 0 = não)

db.leituras.find().sort({ temperatura: -1 }).limit(2)        // as 2 mais quentes (-1 = do maior para o menor)
db.leituras.countDocuments({ modelo: "antigo" })             // quantos documentos do modelo antigo?

// ----------------------------------------------
db.leituras.updateOne(                  // updateOne = altere UM documento
  { bateria: "B-0002" },                // quem? (o filtro)
  { $set: { temperatura: 36.1 } }       // o quê? $set = "defina este campo com este valor"
)

db.leituras.updateMany(                 // updateMany = altere TODOS os que casarem com o filtro
  { modelo: "antigo" },
  { $set: { alerta: false } }           // cria o campo "alerta" nos documentos antigos
)

db.leituras.find({ modelo: "antigo" })  // confira

db.leituras.deleteOne({ bateria: "B-0001" })     // apaga UM documento

// ----------------------------------------------
let lote = [];                                              // uma lista vazia
for (let i = 0; i < 100000; i++) {                          // repita 100 mil vezes
  lote.push({
    bateria: "B-" + String(1 + (i % 100)).padStart(4, "0"), // B-0001 ... B-0100, em rodízio
    modelo: "antigo",
    temperatura: Math.round((20 + Math.random() * 30) * 10) / 10,   // entre 20 e 50 graus
    carga: Math.floor(Math.random() * 101),                          // de 0 a 100
    momento: new Date(Date.UTC(2026, 9, 21) + i * 1000)             // um segundo depois da anterior
  });
}
db.leituras.insertMany(lote);                               // guarda as 100 mil de uma vez
db.leituras.countDocuments()                                // quantas há agora?

// ----------------------------------------------
db.leituras.find({ bateria: "B-0042" }).explain("executionStats")

// ----------------------------------------------
db.leituras.createIndex({ bateria: 1 })                     // índice crescente pelo campo bateria
db.leituras.find({ bateria: "B-0042" }).explain("executionStats")

// ----------------------------------------------
db.leituras.aggregate([
  { $match: { temperatura: { $gt: 45 } } },                 // etapa 1: fique só com as leituras acima de 45 graus
  { $group: { _id: "$bateria",                              // etapa 2: agrupe por bateria...
              quentes: { $sum: 1 },                         //   ...contando quantas leituras quentes cada uma teve
              maxima:  { $max: "$temperatura" } } },        //   ...e a maior temperatura
  { $sort: { quentes: -1 } },                               // etapa 3: ordene, a que mais esquentou primeiro
  { $limit: 5 }                                             // etapa 4: só as 5 primeiras
])

// ----------------------------------------------
db.clientes_sensores.insertOne({
  nome: "Oficina do Seu Zé",
  cidade: "Campo Grande",
  baterias: [                                                // uma LISTA de documentos, dentro do documento
    { codigo: "B-0101", instalada_em: new Date("2026-09-15T00:00:00Z"), modelo: "novo" },
    { codigo: "B-0102", instalada_em: new Date("2026-09-15T00:00:00Z"), modelo: "novo" }
  ]
})

db.clientes_sensores.find({ "baterias.codigo": "B-0102" })  // de quem é a bateria B-0102?

// ----------------------------------------------
db.leituras.drop()                       // apaga a coleção inteira
db.clientes_sensores.drop()              // apaga a outra
db.dropDatabase()                        // apaga o banco em uso (cuidado: confira com "db" qual é!)
