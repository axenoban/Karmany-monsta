// Isolated conditional Aeterna build checks; not engine.
import {readFileSync} from 'node:fs';
import {dirname,resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
const root=resolve(dirname(fileURLToPath(import.meta.url)),'..');
const names=["elemental_catalog_53.md","resonance_catalog_41.md","equipment_catalog_37.md","decisions_elemental_02.md","decisions_06a.md","decisions_06b.md","master_v075.md"];
const data=Object.fromEntries(names.map(n=>[n,readFileSync(resolve(root,n),'utf8')]));
function analyze(data){
 const rows=(n,re)=>data[n].split("\n").filter(x=>re.test(x)).map(x=>x.split("|").slice(1,-1).map(v=>v.trim()));
 const c=Object.fromEntries(rows("elemental_catalog_53.md",/^\| [KB]-\d\d \|/).map(x=>[x[0],x]));
 const r=Object.fromEntries(rows("resonance_catalog_41.md",/^\| R-\d\d \|/).map(x=>[x[0],x]));
 const e=Object.fromEntries(rows("equipment_catalog_37.md",/^\| EQ-\d\d \|/).map(x=>[x[0],x]));
 const aff=Object.fromEntries(rows("decisions_elemental_02.md",/^\| (Ascua|Raíz|Mineral|Vendaval|Marea|Eco) \|/).map(x=>[x[0],x[1].split(", ")]));
 const faces=[-2,-1,0,0,1,2];
 const pow=id=>+c[id][2].split(" / ")[1];const el=id=>c[id][1].split(" / ")[1];const cost=str=>Object.fromEntries(["MN","MR","EK","FA"].map(k=>[k,+(str.match(new RegExp("(\\d+) "+k))?.[1]||0)]));
 const sum=(a,b)=>Object.fromEntries(["MN","MR","EK","FA"].map(k=>[k,(a[k]||0)+(b[k]||0)]));
 // Fixed legal fixtures only. No general engine, no Risk, no timing-dependent assumptions except R40 closure.
 function legend(id,eq=[],ordinary=[],reaction=null,trainer=null,convert=false){
  if(eq.length>3||new Set(eq).size!==eq.length||ordinary.length>(eq.includes("EQ-18")?2:1)||eq.includes("EQ-18")&&reaction)throw Error("illegal slots");
  if(ordinary.some(x=>r[x][2]!=="O"||x==="R-05"||x==="R-11"))throw Error("illegal ordinary");
  const a=aff[el(id)].includes("Eco")?1:aff.Eco.includes(el(id))?-1:0;
  let P=pow(id)+2+Math.max(0,a)+(id==="K-29"?3:id==="K-22"?2:0)+(trainer==="Kael"?2:0);
  P+=eq.includes("EQ-09")?4:0;P+=eq.includes("EQ-34")?4:0;P+=eq.includes("EQ-37")?3:0;
  let op=0,converted=false,guante=false;
  for(const idr of ordinary){const pr=+r[idr][3];let v=pr;if(idr==="R-12")v+=3;if(idr==="R-41"&&a===1)v+=2;
    if(pr===0&&convert&&!converted&&(id==="K-23"||trainer==="Maelis")){v=4;converted=true}
    if(pr===0&&eq.includes("EQ-02")&&!guante){v+=2;guante=true}op+=v;}
  if(ordinary.length&&eq.includes("EQ-08"))op+=2;
  P+=op;
  let D=+c["K-24"][2]+(a===-1?1:0);
  const skill=ordinary.some(x=>+r[x][3]>=5)?2:0;D+=Math.max(0,skill-(eq.includes("EQ-37")?1:0));
  let results=faces.map(f=>{let d=D+f,delta=d-P,close=reaction==="R-40"&&delta>=1&&delta<=4?4:0;return {D:d,P:P+close,win:P+close>=d,close:!!close}});
  let resources={MN:0,MR:5,EK:6,FA:2};for(let k of eq)resources=sum(resources,cost(e[k][3]));const payOption=/\d+ (MN|MR|EK|FA)/.test(c[id][3]);const pay=payOption?sum(resources,cost(c[id][3])):null;
  return {id,name:c[id][1],eq,ordinary,reaction,trainer,P,D,wins:results.filter(x=>x.win).length,total:6,viaClosure:results.filter(x=>x.close).length,resourcesIfCombat:resources,resourcesIfPaid:pay,faces:results};
 }
 const examples=[
  ["Thalvyr sin cartas",legend("K-29")],
  ["Thalvyr + Convergencia",legend("K-29",[],["R-41"])],
  ["Thalvyr + Ira",legend("K-29",[],["R-12"])],
  ["Thalvyr + Convergencia + Égida",legend("K-29",["EQ-37"],["R-41"])],
  ["Thalvyr + Convergencia + Catalizador",legend("K-29",["EQ-09"],["R-41"])],
  ["Thalvyr + Convergencia + Último Aliento",legend("K-29",[],["R-41"],"R-40")],
  ["Thalvyr + Ira + Último Aliento",legend("K-29",[],["R-12"],"R-40")],
  ["Thalvyr + Velo + Ira + Convergencia",legend("K-29",["EQ-18"],["R-12","R-41"])],
  ["Thalvyr + Velo/Catalizador/Sello + Ira/Convergencia",legend("K-29",["EQ-18","EQ-09","EQ-34"],["R-12","R-41"])],
  ["Runakar + Ira",legend("K-22",[],["R-12"])],
  ["Runakar + Ira + Catalizador",legend("K-22",["EQ-09"],["R-12"])],
  ["Eryndra + R37 + Guante + Prisma",legend("K-23",["EQ-02","EQ-08"],["R-37"],null,null,true)],
  ["Kael + Thalvyr + Convergencia",legend("K-29",[],["R-41"],null,"Kael")],
 ];
 // Enumerate single-ordinary, no-gear cases for Thalvyr and Runakar using specified cards.
 const candidates=["R-01","R-02","R-03","R-04","R-06","R-07","R-10","R-12","R-13","R-15","R-16","R-20","R-29","R-37","R-41"];
 const scan=["K-29","K-22"].flatMap(id=>candidates.map(k=>legend(id,[],[k],"R-40")));
 const oddsPair=n=>n*(n-1)/(41*40);
 return {examples:examples.map(([label,v])=>({label,...v})),scan,oddsPair:{hand5:oddsPair(5),hand7:oddsPair(7)},scope:"Exact six-face fixtures, already assembled builds; no natural/external Risk, no unlisted modifiers. Costs include Libro II + III, one Aeterna attempt and listed equipment, plus paid Karmany where available; excludes actions, acquisition, other Karmany or discounts. Not probability of assembling build."};
}
console.log(JSON.stringify(analyze(data),null,2));
