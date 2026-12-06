// GERADOR de leituras de sensores para o MongoDB (massa de dados do livro) - a testar
// Como usar (no terminal do sistema, na pasta mongodb):   mongosh --file gerar_leituras.js
// ou, dentro do mongosh:   load("gerar_leituras.js")     (o caminho precisa estar certo)
// Cria a coleção "leituras" no banco e_letrica_sensores. TOTAL controla o tamanho.
// ATENÇÃO: APAGA a coleção leituras antes de gerar. Os dados são FICTÍCIOS.
// Usa um sorteador com semente fixa: rodar de novo gera as MESMAS leituras.

const TOTAL = 1000000;          // quantas leituras (experimente 100000 primeiro)
const BATERIAS = 200;           // B-0001 a B-0200 (as de número par são do modelo "novo")
const LOTE = 10000;             // quantos documentos por gravação (insertMany)

let semente = 2026;
function sorteio() {            // sorteador simples e repetível (mulberry32): devolve um número entre 0 e 1
  semente |= 0; semente = (semente + 0x6D2B79F5) | 0;
  let t = Math.imul(semente ^ (semente >>> 15), 1 | semente);
  t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
  return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
}

const banco = db.getSiblingDB("e_letrica_sensores");
banco.leituras.drop();                                        // começa do zero
const inicio = Date.UTC(2026, 9, 1);                           // 1/out/2026 (lembre: mês 9 = outubro)

let lote = [];
for (let i = 0; i < TOTAL; i++) {
  const numero = 1 + (i % BATERIAS);                           // rodízio de baterias
  const novo = (numero % 2 === 0);
  const doc = {
    bateria: "B-" + String(numero).padStart(4, "0"),
    modelo: novo ? "novo" : "antigo",
    temperatura: Math.round((18 + sorteio() * 40) * 10) / 10,  // de 18 a 58 graus
    carga: Math.floor(sorteio() * 101),                        // de 0 a 100
    momento: new Date(inicio + i * 1000)                       // um segundo depois da anterior
  };
  if (novo) {                                                  // só o modelo novo manda vibração e posição
    doc.vibracao = Math.round(sorteio() * 150) / 100;
    doc.posicao = { latitude: Math.round((-20.55 + sorteio() * 0.2) * 100000) / 100000,
                    longitude: Math.round((-54.75 + sorteio() * 0.25) * 100000) / 100000 };
  }
  lote.push(doc);
  if (lote.length === LOTE) { banco.leituras.insertMany(lote); lote = []; }
}
if (lote.length > 0) banco.leituras.insertMany(lote);
print("Leituras gravadas: " + banco.leituras.countDocuments());
