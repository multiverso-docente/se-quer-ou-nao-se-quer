// ============================================================
// Apêndice B (B.1): a versão PEQUENA do roteiro do Capítulo 11 (5 leituras)
// Como usar: cole no mongosh (a função print(...) mostra um valor na tela).
// Este arquivo só fabrica a lista na memória: NÃO grava nada no banco.
// Para gravar, depois: db.leituras.insertMany(lote)
// ============================================================
let lote = [];                                              // 1. cria uma lista vazia, chamada "lote"
for (let i = 0; i < 5; i++) {                               // 2. repete 5 vezes (no livro: 100 mil)
  lote.push({                                               // 3. a cada volta, acrescenta UM documento à lista
    bateria: "B-" + String(1 + (i % 100)).padStart(4, "0"), // 4. o código: B-0001, B-0002... em rodízio até 100
    modelo: "antigo",                                       // 5. um campo fixo
    temperatura: Math.round((20 + Math.random() * 30) * 10) / 10,   // 6. temperatura sorteada, de 20 a 50
    carga: Math.floor(Math.random() * 101),                 // 7. carga sorteada, de 0 a 100
    momento: new Date(Date.UTC(2026, 9, 21) + i * 1000)     // 8. instante: 21/10/2026, mais i segundos
  });
}
print(lote.length);                                         // 9. quantos documentos há na lista: 5
print(lote[0]);                                             // 10. mostra o primeiro, para você conferir
