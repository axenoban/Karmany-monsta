// Reference checks for v0.75 prototype. Execute: node docs/rules_v075/prototype_11b/reference_checks_11c.mjs
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname,resolve } from 'node:path';
const root=resolve(dirname(fileURLToPath(import.meta.url)),'..');
const names=["master_v075.md","elemental_catalog_53.md","resonance_catalog_41.md","equipment_catalog_37.md","tile_catalog_41.md","decisions_elemental_02.md","decisions_10d.md","decisions_11a.md","prototype_11b/map41_test_coordinates.csv"];
const data=Object.fromEntries(names.map(n=>[n,readFileSync(resolve(root,n),'utf8')]));
function run(data) {
 const rows=(name,re)=>data[name].split("\n").filter(l=>re.test(l)).map(l=>l.split("|").slice(1,-1).map(s=>s.trim()));
 const cr=Object.fromEntries(rows("elemental_catalog_53.md",/^\| [KB]-\d\d \|/).map(x=>[x[0],x]));
 const res=Object.fromEntries(rows("resonance_catalog_41.md",/^\| R-\d\d \|/).map(x=>[x[0],x]));
 const eq=Object.fromEntries(rows("equipment_catalog_37.md",/^\| EQ-\d\d \|/).map(x=>[x[0],x]));
 const aff=Object.fromEntries(rows("decisions_elemental_02.md",/^\| (Ascua|Raíz|Mineral|Vendaval|Marea|Eco) \|/).map(x=>[x[0],x[1].split(", ")]));
 const map=data["prototype_11b/map41_test_coordinates.csv"].trim().split("\n").slice(1).map(l=>{const [q,r,level]=l.split(",");return {q:+q,r:+r,level,id:q+","+r}});
 const dist=(a,b)=>Math.max(Math.abs(a.q-b.q),Math.abs(a.r-b.r),Math.abs(a.q-b.q+a.r-b.r));
 const center=map.find(x=>x.level==="L"),inner=map.filter(x=>dist(x,center)<=1), starts=map.filter(x=>x.level==="I"),n2=map.filter(x=>x.level==="N2");
 const neighbors=Object.fromEntries(map.map(a=>[a.id,map.filter(b=>dist(a,b)===1)]));
 const checks=[];function check(id,scope,actual,expected){const ok=JSON.stringify(actual)===JSON.stringify(expected);checks.push({id,scope,actual,expected,pass:ok});}
 const num=(id)=>Number(cr[id][2]);const stat=(id)=>Number(cr[id][2].split(" / ")[1]);const printed=(id)=>Number(res[id][3]);
 const advantage=(a,b)=>aff[a].includes(b)?1:aff[b].includes(a)?-1:0;
 const inst=[-2,-1,0,0,1,2],risk=[-3,0,0,0,7,10];
 const pve=(p,d,a,b,die)=>p+(advantage(a,b)===1?1:0)>=d+inst[die-1]+(advantage(a,b)===-1?1:0);
 const pvp=(p,d,a,b)=>p+(advantage(a,b)===1?1:0)>d+(advantage(a,b)===-1?1:0);
 check("SET-01","conteo de posiciones, inicios y vecinos N1", [map.length,starts.length,starts.map(s=>neighbors[s.id].filter(x=>x.level==="N1").length),inner.length],[41,4,[2,2,2,2],7]);
 check("SET-02","separación de niveles de Equipos en catálogo",["B","A","AN"].map(l=>Object.values(eq).filter(x=>x[2]===l).length),[16,12,9]);
 check("EL-T01","ventajas Ascua y distribución de las 36 afinidades", [advantage("Ascua","Raíz"),advantage("Ascua","Mineral"),advantage("Ascua","Vendaval"),Object.keys(aff).flatMap(a=>Object.keys(aff).map(b=>advantage(a,b))).reduce((x,y)=>(x[y]++,x),{"-1":0,"0":0,"1":0})],[1,-1,0,{"-1":12,"0":12,"1":12}]);
 check("VC-T01","comparación de Poder/Defensa con Instinto cara5, igualdad PvE/vínculo", [pve(8,8,"Ascua","Raíz",5),pve(8,8,"Ascua","Mineral",5),pve(9,8,"Ascua","Vendaval",5)],[true,false,true]);
 check("VC-T02","comparación empate defensor y afinidad (no privacidad ni Velkar)",[pvp(9,9,"Ascua","Vendaval"),pvp(9,9,"Ascua","Raíz"),pvp(9,9,"Ascua","Mineral")],[false,true,false]);
 const r12=printed("R-12")+3,r41=printed("R-41")+2;
 check("VC-T03","suma de ordinarias legales sin cap",r12+r41,14);
 const conversion=(e,m)=>e||m?4:printed("R-37");
 check("VC-T04","conversión única y adiciones R37, Guante, Prisma, contra Bestia", [conversion(true,true)+2+2+2,conversion(false,false)+2+2+2],[10,6]);
 const legalRiskModification=(previous,forbidden)=>!previous&&!forbidden;
 check("VC-T05","valores de Poder de Riesgo y condición aislada de modificación", [risk,legalRiskModification(false,false),legalRiskModification(true,false),legalRiskModification(false,true)],[[-3,0,0,0,7,10],true,false,false]);
 const closure=(p,d,attacking,alreadyRolled,choice)=>{const margin=d-p;if(margin<0||margin>4||(margin===0&&!attacking))return null;if(choice==="power")return p+4;if(choice==="risk"&&!alreadyRolled)return "risk";return null};
 check("VC-T06","ventana numérica R40 (no cadena ni resolución completa)",[closure(8,12,false,false,"power"),closure(7,12,false,false,"power"),closure(9,9,true,false,"power"),closure(9,9,false,false,"power"),closure(8,12,false,true,"risk")],[12,null,13,null,null]);
 const escape=(from,revealed,occupied)=>neighbors[from.id].filter(x=>revealed.has(x.id)&&!occupied.has(x.id)).map(x=>x.id).sort();
 const near=neighbors[center.id];const revealed=new Set(near.slice(0,3).map(x=>x.id)),occupied=new Set([near[0].id,near[1].id]);
 check("OC-T04","destino revelado, adyacente, libre; excluye ocupados y ocultos",escape(center,revealed,occupied),[near[2].id]);
 check("OC-T05","sin salida legal (no resuelve combate PvP)",escape(center,revealed,new Set(revealed)),[]);
 const canCall=(actions,lyra,used)=>!used&&actions>=(lyra?1:2);
 const callCost=(attempt,lyra)=>1+(attempt&&!lyra?1:0);
 check("VN-T01","presupuesto aislado VN03", [canCall(1,false,false),canCall(2,false,false),canCall(2,false,true),callCost(false,false),callCost(true,false)],[false,true,false,1,2]);
 check("VN-T02","activa Lyra y coste, no verifica efectos de mano", [canCall(1,true,false),callCost(true,true)],[true,1]);
 const guided=rows("tile_catalog_41.md",/^\| (I|N1|N2|N3|L)-\d\d \|/).filter(x=>x[2].includes("Vínculo guiado")&&x[3].includes("Vínculo guiado")).map(x=>x[0]);
 check("VN-T03","seis IDs guiadas en ambas ventanas",guided,["N1-08","N1-13","N2-02","N2-06","N2-08","N3-05"]);
 const callPeek=(r30,extra)=>2+Number(r30)+Number(extra);
 check("VN-T04","tamaño de consulta y EK aislados",[callPeek(true,false),callPeek(true,true),Number(!true),Number(!false)],[3,4,0,1]);
 check("VN-T06","resistencia de vínculo igual a Defensa final",[pve(12,12,"Ascua","Vendaval",3),pve(11,12,"Ascua","Vendaval",3)],[true,false]);
 check("VN-T07","capacidad según tabla maestra",["I","II","III"].map(level=>{const l=data["master_v075.md"].split("\n").find(l=>l.startsWith("| "+level+" |"));return 1+Number(l.match(/(\d) reserva/)[1]);}),[2,3,3]);
 check("AG-T01","canon no fatiga, texto de decisión",data["decisions_10d.md"].includes("eliminar agotamiento de Karmany por derrota en PvE, PvP, vínculo y Aeterna"),true);
 const b24=cr["B-24"];check("BOS-T02","D impresa y ausencia de duplicación en catálogo", [num("B-24"),b24[5].includes("únicamente el +2 Poder general"),b24[5].includes("mano vacía")],[23,true,true]);
 const aeternaBonus=(roll,prints,egida)=>Math.max(0, (roll||prints.some(x=>x>=5)?2:0)-(egida?1:0));
 check("SAN-T02","bono de Aeterna una vez, reducción Égida, no por impreso 0 convertido",[num("K-24"),aeternaBonus(true,[5,4],false),aeternaBonus(false,[0],true),aeternaBonus(false,[5],true)],[26,2,0,1]);
 check("PL-T01","suma hitos y Corona", [1+2+1+2+3,1+2+1+2+3+3],[9,12]);
 // Exact geometry, exhaustive paired position enumeration. No movement bonuses or combat in search model.
 const dists=starts.flatMap(s=>inner.map(t=>dist(s,t)));
 const hist=a=>a.reduce((o,x)=>(o[x]=(o[x]||0)+1,o),{});
 const mean=a=>a.reduce((x,y)=>x+y,0)/a.length;
 const summary=a=>({n:a.length,mean:mean(a),min:Math.min(...a),max:Math.max(...a),hist:hist(a)});
 function bfs(from,to,blocked){if(blocked.has(from.id)||blocked.has(to.id))return null;const q=[[from.id,0]],seen=new Set([from.id]);for(let i=0;i<q.length;i++){const [id,k]=q[i];if(id===to.id)return k;for(const n of neighbors[id])if(!blocked.has(n.id)&&!seen.has(n.id)){seen.add(n.id);q.push([n.id,k+1])}}return null;}
 function comb(a,k){if(!k)return [[]];return a.flatMap((v,i)=>comb(a.slice(i+1),k-1).map(x=>[v,...x]));}
 const blocks=[];for(let k=0;k<=3;k++){const fixed=[],mixed=[];for(const blocked of comb(n2,k)){const s=new Set(blocked.map(x=>x.id));for(const a of starts){fixed.push(bfs(a,center,s));for(const b of inner)mixed.push(bfs(a,b,s));}}blocks.push({blockedN2:k,fixed:{n:fixed.length,unreachable:fixed.filter(x=>x===null).length,meanReachable:mean(fixed.filter(x=>x!==null))},mixed:{n:mixed.length,unreachable:mixed.filter(x=>x===null).length,meanReachable:mean(mixed.filter(x=>x!==null))}});}
 // Search along a deterministic frontier, no hidden identity consulted except upon reveal.
 function search(start,target,mode,seed){
  const seen=new Set(starts.map(s=>s.id));let at=start,round=1,spent=0,explored=false,reveals=0,moves=0,innerSeen=0;
  function hash(id){let h=seed;for(let j=0;j<id.length;j++)h=Math.imul(h^id.charCodeAt(j),16777619);return h>>>0;}
  function pathToFrontier(){const queue=[{id:at.id,path:[]}],visited=new Set([at.id]), candidates=[];for(let i=0;i<queue.length;i++){let v=queue[i];for(const n of neighbors[v.id]){
    if(!seen.has(n.id)){if((mode==="mixed"&&innerSeen>0)&&dist(n,center)>1)continue;candidates.push({tile:n,path:v.path,rad:dist(n,center)});}
    else if(!visited.has(n.id)){visited.add(n.id);queue.push({id:n.id,path:[...v.path,n]});}
  }}return candidates.sort((a,b)=> (mode==="fixed"||innerSeen===0?a.rad-b.rad:0)||a.path.length-b.path.length||hash(a.tile.id)-hash(b.tile.id))[0];}
  while(round<=50){if(spent>=2){round++;spent=0;explored=false;}const next=pathToFrontier();if(!next)throw Error("no frontier");if(next.path.length){at=next.path[0];spent++;moves++;continue;}if(explored){round++;spent=0;explored=false;continue;}at=next.tile;seen.add(at.id);reveals++;spent++;explored=true;if(dist(at,center)<=1)innerSeen++;if(at.id===target.id)return {round,reveals,moves,innerSeen,actions:reveals+moves};}throw Error("search exceeded");
 }
 const samples=[];for(let seed=1;seed<=64;seed++)for(const start of starts){const a=search(start,center,"fixed",seed);for(const target of inner){const b=search(start,target,"mixed",seed);samples.push({seed,start:start.id,target:target.id,fixed:a,mixed:b});}}
 const searchStats={};for(const mode of ["fixed","mixed"]){searchStats[mode]=Object.fromEntries(["round","reveals","moves","actions","innerSeen"].map(k=>[k,summary(samples.map(x=>x[mode][k]))]));}
 const builds=[
 {name:"Thalvyr + Libro III",p:stat("K-29")+3+2+1,bonus:0},
 {name:"+ R41",p:stat("K-29")+3+2+1+r41,bonus:0},
 {name:"+ R41 + Égida",p:stat("K-29")+3+2+1+r41+3,bonus:0},
 {name:"+ Velo, R12 y R41",p:stat("K-29")+3+2+1+r12+r41,bonus:2}
 ].map(x=>({...x,wins:inst.filter(i=>x.p>=num("K-24")+x.bonus+i).length,faces:6}));
 return {checks,geometry:{fixed:summary(starts.map(s=>dist(s,center))),mixed:summary(dists),directN2Fixed:neighbors[center.id].filter(x=>x.level==="N2").length,directN2Mixed:inner.map(x=>neighbors[x.id].filter(y=>y.level==="N2").length),outerChance:6/7,blockSensitivity:blocks},search:searchStats,builds,samplesCount:samples.length,limits:"Reference model checks only; no full game, no Godot, no resources/combat or opponent blocking in discovery search."};
}
const result=run(data);
console.log(JSON.stringify(result,null,2));
if(result.checks.some(c=>!c.pass))process.exitCode=1;
