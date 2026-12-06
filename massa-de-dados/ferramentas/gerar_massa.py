#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Gerador da "massa de dados" do livro "Se quer ou não se quer? SQL ou NoSQL".

TUDO AQUI É FICTÍCIO: nomes sorteados de listas, telefones inventados (DDD 00),
placas sorteadas. Qualquer coincidência com pessoas ou veículos reais é casualidade.

Uso (precisa só do Python 3, sem instalar nada):
    python3 gerar_massa.py            # gera tudo na pasta pai (massa-de-dados/)
A semente é fixa (2026): rodar de novo produz EXATAMENTE os mesmos arquivos.
"""
import random, os, json, csv, datetime as dt

SEMENTE = 2026
R = random.Random(SEMENTE)
AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)

PRIMEIROS = ["Ana","Bruno","Carla","Daniel","Eduarda","Felipe","Gabriela","Hugo","Isabela","João","Karina","Leonardo","Mariana","Nelson","Olívia","Paulo","Quitéria","Rafael","Sônia","Tiago","Úrsula","Vitor","Wagner","Ximena","Yara","Zélia","Adriana","Breno","Cíntia","Diego","Elaine","Fábio","Giovana","Heitor","Irene","Jorge","Kátia","Lucas","Marta","Natália","Otto","Patrícia","Renato","Sílvia","Tânia","Valter","Alice","Caio","Denise","Edson"]
SOBRENOMES = ["Almeida","Barros","Cardoso","Duarte","Esteves","Ferraz","Gomes","Henrique","Ibrahim","Jardim","Klein","Lopes","Matos","Nogueira","Oliveira","Pereira","Queiroz","Ribeiro","Santos","Teixeira","Uchoa","Vasconcelos","Werneck","Xavier","Yamada","Zanetti","Andrade","Batista","Campos","Dantas","Esperança","Fontes","Guimarães","Holanda","Inácio","Junqueira","Lacerda","Moraes","Nunes","Paiva","Rocha","Salgado","Tavares","Valadares","Amaral","Borges","Coelho","Domingues","Farias","Macedo"]
TIPOS = {"bicicleta elétrica":["Urbana 350W","Dobrável 250W","Cargo 500W","Montanha 750W"],
         "moto elétrica":["Scooter 2000W","Street 3000W","Delivery 4000W"],
         "carro elétrico":["Compacto 40kWh","Sedan 60kWh","Utilitário 50kWh"],
         "patinete elétrico":["Lite 350W","Plus 500W"]}
PECAS_BASE = [("Bateria",["36V 10Ah","48V 13Ah","48V 20Ah","60V 20Ah","72V 30Ah"]),
              ("Controlador",["36V","48V","60V","72V"]),
              ("Carregador",["36V","48V","60V","72V"]),
              ("Motor",["250W","350W","500W","750W","2000W","3000W"]),
              ("Pneu",["aro 14","aro 16","aro 18","aro 20","aro 26"]),
              ("Pastilha de freio",["dianteira","traseira"]),
              ("Display",["LCD simples","LCD colorido"]),
              ("Cabo",["de acelerador","de freio","de bateria"]),
              ("Sensor",["de velocidade","de temperatura","de pedal"]),
              ("Câmara de ar",["aro 14","aro 16","aro 20","aro 26"])]
DESCR = ["Troca de bateria","Revisão geral","Freio com ruído","Pneu furado","Controlador com falha","Atualização do carregador","Motor com ruído","Display sem imagem","Troca de pastilhas","Cabo de acelerador rompido","Autonomia reduzida","Não carrega","Revisão de 6 meses","Sensor de velocidade com defeito"]
STATUS_RECENTE = ["em andamento","aguardando peça","pronta","entregue"]
FORN_A = ["Volt","Ampère","Eletro","Mobi","Ciclo","Energia","Norte","Sul","Central","Ágil"]
FORN_B = ["Peças","Distribuidora","Componentes","Importadora","Suprimentos"]
RUAS = ["Rua Exemplo","Avenida Modelo","Rua Teste","Travessa Fictícia","Rua dos Estudos"]

def tel(): return "(00) 9%04d-%04d" % (R.randint(0,9999), R.randint(0,9999))
def placa():
    L="ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    return "%s%s%s%d%s%02d" % (R.choice(L),R.choice(L),R.choice(L),R.randint(0,9),R.choice(L),R.randint(0,99))
def q(s):  # texto para SQL
    return "'" + s.replace("\\","\\\\").replace("'","''") + "'"
def qn(v): return "NULL" if v is None else (q(v) if isinstance(v,str) else str(v))

# ---------------- dados ----------------
N_CLI, N_TEC, N_FOR, N_ORD, N_BAT, N_BAT_LEIT, LEIT_POR_BAT = 2000, 8, 30, 12000, 1000, 200, 100
clientes = [(i, R.choice(PRIMEIROS)+" "+R.choice(SOBRENOMES)+" "+R.choice(SOBRENOMES), tel()) for i in range(1,N_CLI+1)]
tecnicos = [(i, R.choice(PRIMEIROS)+" "+R.choice(SOBRENOMES)) for i in range(1,N_TEC+1)]
nomes_f=set(); fornecedores=[]
while len(fornecedores)<N_FOR:
    n="%s %s %s Ltda" % (R.choice(FORN_B),R.choice(FORN_A),R.choice(FORN_A))
    if n in nomes_f: continue
    nomes_f.add(n); i=len(fornecedores)+1
    fornecedores.append((i,n,tel(),"%s, %d, Cidade Modelo" % (R.choice(RUAS),R.randint(10,990))))
pecas=[]; compat=[]
combos=[(a,b) for a,bs in PECAS_BASE for b in bs]
for i in range(1,201):
    a,b=combos[(i-1)%len(combos)]
    nome=a+" "+b+("" if i<=len(combos) else " (lote %d)"%((i-1)//len(combos)+1))
    pecas.append((i,nome,R.randint(0,60),R.randint(1,N_FOR)))
    for _ in range(R.randint(1,3)):
        t=R.choice(list(TIPOS)); m=R.choice(TIPOS[t])
        if (i,m) not in compat: compat.append((i,m))
veiculos=[]
for c in range(1,N_CLI+1):
    for _ in range(R.choice([0,1,1,1,2,2,3])):
        t=R.choice(list(TIPOS)); m=R.choice(TIPOS[t])
        pl = None if t in ("bicicleta elétrica","patinete elétrico") else placa()
        veiculos.append((len(veiculos)+1,c,t,m,pl))
INI, FIM = dt.date(2024,1,1), dt.date(2026,10,15)
ordens=[]; itens=[]
for i in range(1,N_ORD+1):
    v=R.choice(veiculos)[0]
    ent=INI+dt.timedelta(days=R.randint(0,(FIM-INI).days))
    recente=(FIM-ent).days<30
    st = R.choice(STATUS_RECENTE) if recente else "entregue"
    saida = (ent+dt.timedelta(days=R.randint(1,20))) if st=="entregue" else None
    valor = round(R.uniform(80,2500),2) if st in ("entregue","pronta") else None
    ordens.append((i,v,ent.isoformat(),R.choice(DESCR),saida.isoformat() if saida else None,valor,st,R.randint(1,N_TEC)))
    for p in R.sample(range(1,201), R.choice([0,1,1,2,2,3])):
        itens.append((i,p,R.randint(1,4)))
cli_com_veic=sorted({v[1] for v in veiculos})
baterias=[]
eletricos=[v for v in veiculos if v[2]!="patinete elétrico"]
for b in range(1,N_BAT+1):
    v=R.choice(eletricos)
    d=INI+dt.timedelta(days=R.randint(0,(FIM-INI).days))
    baterias.append(("B-%04d"%b, v[1], "novo" if b%2==0 else "antigo", d.isoformat()))
# leituras (B-0001..B-0200), a cada 5 minutos a partir de 2026-10-01 00:00 UTC
leituras=[]
t0=dt.datetime(2026,10,1,0,0,0)
for b in range(1,N_BAT_LEIT+1):
    modelo=baterias[b-1][2]
    carga=R.randint(30,100); temp=R.uniform(22,35)
    lat=round(R.uniform(-20.55,-20.35),5); lon=round(R.uniform(-54.75,-54.50),5)
    for k in range(LEIT_POR_BAT):
        temp=min(58,max(18,temp+R.uniform(-2.5,2.7)))
        carga=carga-R.randint(0,2) if R.random()<0.8 else min(100,carga+R.randint(5,25))
        carga=max(0,min(100,carga))
        r={"bateria":"B-%04d"%b,"modelo":modelo,"temperatura":round(temp,1),"carga":carga,
           "momento":(t0+dt.timedelta(minutes=5*k)).strftime("%Y-%m-%d %H:%M:%S")}
        if modelo=="novo":
            r["vibracao"]=round(R.uniform(0,1.5),2); r["latitude"]=lat; r["longitude"]=lon
        leituras.append(r)

# ---------------- saída: MySQL ----------------
def inserts(tabela, colunas, linhas, lote=500):
    out=[]
    for i in range(0,len(linhas),lote):
        parte=linhas[i:i+lote]
        out.append("INSERT INTO %s (%s) VALUES\n%s;\n" % (tabela, ", ".join(colunas),
            ",\n".join("  ("+", ".join(qn(x) for x in l)+")" for l in parte)))
    return "".join(out)
cab = """-- MASSA MÉDIA de dados (fictícios) do livro "Se quer ou não se quer? SQL ou NoSQL"
-- Gerado por ferramentas/gerar_massa.py (semente %d). Não edite à mão: gere de novo.
-- Pré-requisito: rodar antes 00_estrutura_massa.sql
-- Como usar (no cliente do MySQL):   source 01_massa_media.sql      (barras normais no Windows)
-- Todos os nomes, telefones e placas são inventados.

USE e_letrica_massa;
""" % SEMENTE
sql = cab
sql += inserts("tecnicos",["id","nome"],tecnicos)
sql += inserts("fornecedores",["id","nome","telefone","endereco"],fornecedores)
sql += inserts("clientes",["id","nome","telefone"],clientes)
sql += inserts("pecas",["id","nome","estoque_atual","fornecedor_id"],pecas)
sql += inserts("pecas_compativeis",["peca_id","modelo"],compat)
sql += inserts("veiculos",["id","cliente_id","tipo","modelo","placa"],veiculos)
sql += inserts("ordens_servico",["id","veiculo_id","data_entrada","descricao","data_saida","valor","status","tecnico_id"],ordens)
sql += inserts("itens_ordem",["ordem_id","peca_id","quantidade"],itens)
sql += inserts("baterias_vendidas",["codigo","cliente_id","modelo","vendida_em"],baterias)
cols=["bateria","modelo","temperatura","carga","vibracao","latitude","longitude","momento"]
sql += inserts("leituras_sensores",cols,[[l["bateria"],l["modelo"],l["temperatura"],l["carga"],l.get("vibracao"),l.get("latitude"),l.get("longitude"),l["momento"]] for l in leituras],lote=1000)
open(RAIZ+"/mysql/01_massa_media.sql","w",encoding="utf-8").write(sql)

# ---------------- saída: CSV ----------------
def csvw(nome, cab, linhas):
    with open(RAIZ+"/csv/"+nome,"w",encoding="utf-8",newline="") as f:
        w=csv.writer(f, lineterminator="\n"); w.writerow(cab)
        for l in linhas: w.writerow(["" if x is None else x for x in l])
csvw("clientes.csv",["id","nome","telefone"],clientes)
csvw("veiculos.csv",["id","cliente_id","tipo","modelo","placa"],veiculos)
csvw("ordens_servico.csv",["id","veiculo_id","data_entrada","descricao","data_saida","valor","status","tecnico_id"],ordens)
csvw("itens_ordem.csv",["ordem_id","peca_id","quantidade"],itens)
csvw("pecas.csv",["id","nome","estoque_atual","fornecedor_id"],pecas)

# ---------------- saída: MongoDB (JSON Lines, datas no formato estendido) ----------------
with open(RAIZ+"/mongodb/leituras_amostra_20k.jsonl","w",encoding="utf-8") as f:
    for l in leituras:
        d=dict(l); d["momento"]={"$date": l["momento"].replace(" ","T")+"Z"}
        if "latitude" in d:
            d["posicao"]={"latitude":d.pop("latitude"),"longitude":d.pop("longitude")}
        f.write(json.dumps(d,ensure_ascii=False)+"\n")
by_cli={}
for b in baterias: by_cli.setdefault(b[1],[]).append({"codigo":b[0],"modelo":b[2],"vendida_em":{"$date":b[3]+"T00:00:00Z"}})
nome_cli={c[0]:c[1] for c in clientes}
with open(RAIZ+"/mongodb/clientes_baterias.jsonl","w",encoding="utf-8") as f:
    for cid in sorted(by_cli):
        f.write(json.dumps({"cliente_id":cid,"nome":nome_cli[cid],"baterias":by_cli[cid]},ensure_ascii=False)+"\n")

# ---------------- valores de conferência ----------------
conf = {
 "clientes":len(clientes),"veiculos":len(veiculos),"tecnicos":len(tecnicos),"fornecedores":len(fornecedores),
 "pecas":len(pecas),"pecas_compativeis":len(compat),"ordens_servico":len(ordens),"itens_ordem":len(itens),
 "baterias_vendidas":len(baterias),"leituras_sensores":len(leituras),
 "soma_valor_ordens":round(sum(o[5] for o in ordens if o[5] is not None),2),
 "ordens_entregues":sum(1 for o in ordens if o[6]=="entregue"),
 "temperatura_maxima":max(l["temperatura"] for l in leituras),
 "clientes_com_bateria":len(by_cli)}
json.dump(conf,open(AQUI+"/valores_de_conferencia.json","w"),indent=1)
print(json.dumps(conf,indent=1,ensure_ascii=False))
