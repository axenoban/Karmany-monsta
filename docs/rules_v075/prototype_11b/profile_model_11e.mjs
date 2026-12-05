// Restricted tabletop QA model, not gameplay runtime. Run from root with node.
import {readFileSync} from 'node:fs';
import {dirname,resolve} from 'node:path';
import {fileURLToPath} from 'node:url';
const root=resolve(dirname(fileURLToPath(import.meta.url)),'..');
const names=["elemental_catalog_53.md","resonance_catalog_41.md","equipment_catalog_37.md","tile_catalog_41.md","objectives_missions_catalog.md","trainer_catalog_8.md","decisions_elemental_02.md","prototype_11b/map41_test_coordinates.csv"];
const data=Object.fromEntries(names.map(n=>[n,readFileSync(resolve(root,n),'utf8')]));
function experiment(data){
 const rows=(n,re)=>data[n].split("\n").filter(x=>re.test(x)).map(x=>x.split("|").slice(1,-1).map(s=>s.trim()));
 const cr=Object.fromEntries(rows("elemental_catalog_53.md",/^\| [KB]-\d\d \|/).map(x=>[x[0],{id:x[0],name:x[1],el:x[1].split(" / ")[1],level:x[0][0]==="K"&&x[0]!=="K-24"?x[2].split(" / ")[0]:"enemy",p:x[0][0]==="K"&&x[0]!=="K-24"?+x[2].split(" / ")[1]:0,d:x[0][0]==="K"&&x[0]!=="K-24"?parseInt(x[2].split(" / ")[2])||0:+x[2],obt:x[3],reward:x[3],loss:x[4],effect:x[5]}]));
 const rc=Object.fromEntries(rows("resonance_catalog_41.md",/^\| R-\d\d \|/).map(x=>[x[0],{id:x[0],type:x[2],p:+x[3],effect:x[5]}]));
 const ec=Object.fromEntries(rows("equipment_catalog_37.md",/^\| EQ-\d\d \|/).map(x=>[x[0],{id:x[0],level:x[2],cost:x[3],effect:x[4]}]));
 const tc=Object.fromEntries(rows("tile_catalog_41.md",/^\| (I|N1|N2|N3|L)-\d\d \|/).map(x=>[x[0],{id:x[0],name:x[1],level:x[0].split("-")[0],explore:x[2],use:x[3],entry:x[4]}]));
 const objectives=rows("objectives_missions_catalog.md",/^\| OP-/).map(x=>({id:x[0],pl:+x[3]}));
 const aff=Object.fromEntries(rows("decisions_elemental_02.md",/^\| (Ascua|Raíz|Mineral|Vendaval|Marea|Eco) \|/).map(x=>[x[0],x[1].split(", ")]));
 const xy=data["prototype_11b/map41_test_coordinates.csv"].trim().split("\n").slice(1).map((l,i)=>{const [q,r,zone]=l.split(",");return {i,q:+q,r:+r,zone};});
 const dist=(a,b)=>Math.max(Math.abs(a.q-b.q),Math.abs(a.r-b.r),Math.abs(a.q-b.q+a.r-b.r));
 const center=xy.find(x=>x.zone==="L").i, inner=xy.filter(x=>x.zone==="N3"||x.zone==="L").map(x=>x.i), startIds=xy.filter(x=>x.zone==="I").map(x=>x.i);
 const adj=xy.map(a=>xy.filter(b=>dist(a,b)===1).map(x=>x.i));
 const rng=seed=>()=>{seed=(seed+0x6D2B79F5)|0;let t=Math.imul(seed^(seed>>>15),1|seed);t=(t+Math.imul(t^(t>>>7),61|t))^t;return ((t^(t>>>14))>>>0)/4294967296};
 const shuffle=(a,r)=>{a=[...a];for(let i=a.length-1;i>0;i--){const j=Math.floor(r()*(i+1));[a[i],a[j]]=[a[j],a[i]]}return a};
 const nr=id=>+id.slice(id.lastIndexOf("-")+1), common=["MN","MR","EK"], rkeys=[...common,"FA"];
 const cost=s=>Object.fromEntries(rkeys.map(k=>[k,+(s.match(new RegExp("(\\d+) "+k))?.[1]||0)]));
 const adv=(a,b)=>aff[a].includes(b)?1:aff[b].includes(a)?-1:0;
 const cat=id=>id==="K-24"?4:nr(id)<=6?0:nr(id)<=14?1:nr(id)<=21?2:3;
 const inst=[-2,-1,0,0,1,2],rv=[-3,0,0,0,7,10];
 // Policy: all optional effects not implemented are intentionally not selected. No unknown tile identity in planning.
 // Choose subset of ordinary cards with implemented effects; no use of most utilities/reactions or optional peeks/movement combos.
 const supportedO=new Set(["R-02","R-05","R-01","R-03","R-04","R-06","R-07","R-08","R-09","R-10","R-11","R-12","R-13","R-15","R-16","R-20","R-29","R-32","R-37","R-41"]);
 const eqValue={"EQ-01":5,"EQ-02":2,"EQ-03":3,"EQ-04":2,"EQ-05":4,"EQ-06":4,"EQ-07":2,"EQ-08":4,"EQ-09":5,"EQ-10":2,"EQ-11":2,"EQ-12":2,"EQ-13":1,"EQ-14":2,"EQ-15":2,"EQ-16":3,"EQ-17":2,"EQ-18":5,"EQ-19":3,"EQ-20":1,"EQ-21":1,"EQ-22":3,"EQ-23":1,"EQ-24":1,"EQ-25":2,"EQ-26":3,"EQ-27":1,"EQ-28":3,"EQ-29":2,"EQ-30":4,"EQ-31":2,"EQ-32":3,"EQ-33":3,"EQ-34":3,"EQ-35":2,"EQ-36":4,"EQ-37":5};
 function match(seed,n,mixed,rounds=8,cohort='expert'){
  const mapR=rng(seed*17+1),deckR=rng(seed*31+7),diceR=rng(seed*71+9),policyR=rng(seed*43+3);
  const tiles=Array(xy.length),rev=new Set(startIds),beasts=new Map(),usedObjectives=new Set(),discard=[],edisc={B:[],A:[],AN:[]},dead=[[],[],[],[]];
  for(const z of ["I","N1","N2","N3"]){const a=shuffle(Object.keys(tc).filter(k=>tc[k].level===z),mapR);xy.filter(x=>x.zone===z).forEach((x,i)=>tiles[x.i]=a[i]);}
  tiles[center]="L-01";const chosen=inner[Math.floor(mapR()*7)];if(mixed)[tiles[center],tiles[chosen]]=[tiles[chosen],tiles[center]];
  const sanctuary=tiles.indexOf("L-01"),decks={R:shuffle(Object.keys(rc),deckR),I:shuffle(Object.keys(cr).filter(k=>cr[k].level==="Inicial"),deckR)};
  for(const z of ["N1","N2","N3"])decks[z]=shuffle(Object.keys(cr).filter(k=>cr[k].level===z),deckR);
  const bd=Array.from({length:4},(_,i)=>shuffle(Object.keys(cr).filter(k=>k.startsWith("B-")&&cat(k)===i),deckR));
  const eqd=Object.fromEntries(["B","A","AN"].map(k=>[k,shuffle(Object.keys(ec).filter(x=>ec[x].level===k),deckR)]));
  const market=Object.fromEntries(["B","A","AN"].map(k=>[k,eqd[k].shift()]));
  const publicOps=["E","D","C","A"].map(k=>shuffle(objectives.filter(x=>x.id[3]===k),deckR)[0]);
  const stats={seed,n,variant:mixed?"B":"A",cohort,mode:rounds===40?"race25":String(rounds),rounds,firstReveal:null,firstVisitor:null,encounters:{},legendLog:[],freeMoves:0,attempts:0,defeated:null,winRound:null,reveals:0,moves:0,actions:0,emptyActions:0,pve:0,pveWins:0,bind:0,bindWins:0,paidBinds:0,pvp:0,huida:0,blockedAttempts:0,blockedNoAction:0,risks:0,positiveRisk:0,affinity:[0,0,0],changed:0,marketCraft:[0,0,0],calls:0,guided:0,book2:0,book3:0,sintonia:0,resourceFA:0,objectiveClaims:0,missionClaims:0,eqPrizes:0,compromised:0,reacted:0,usedO:{},players:[],firstVisitDist:null,errors:[]};
  let order=shuffle([0,1,2,3],policyR);if(n===2)order=[order[0],(order[0]+2)%4];else order=order.slice(0,n);
  const trainers=shuffle([1,2,3,4,5,6,7,8],policyR),ps=[];
  let round=0,turn=null,globalVisit=false,legendDead=false;
  function take(a,trash,k){let out=[];for(let j=0;j<k;j++){if(!a.length&&trash.length)a.push(...shuffle(trash.splice(0),deckR));if(!a.length)break;out.push(a.shift())}return out}
  const sum=a=>Object.values(a).reduce((s,x)=>s+x,0);
  function addPL(u,pl,src){u.pl+=pl;u.sources[src]=(u.sources[src]||0)+pl}
  function key(u,k){if(u.used.has(k))return false;u.used.add(k);return true}
  function gain(u,k,a){u.r[k]+=a;if(k==="FA")stats.resourceFA+=a}
  function bestNeed(u,keys=common){return [...keys].sort((a,b)=>(b==="EK"?3:b==="MR"?2:1)-u.r[b]-((a==="EK"?3:a==="MR"?2:1)-u.r[a]))[0]}
  function pay(u,c){if(!rkeys.every(k=>u.r[k]>=(c[k]||0)))throw Error("illegal payment");for(const k of rkeys)u.r[k]-=c[k]||0}
  function afford(u,c){return rkeys.every(k=>u.r[k]>=(c[k]||0))}
  function discount(c,u,n){c={...c};while(n-->0){let k=common.filter(k=>c[k]>0).sort((a,b)=>(u.r[a]-c[a])-(u.r[b]-c[b]))[0];if(!k)break;c[k]--}return c}
  function takeR(u,n){let a=take(decks.R,discard,n);u.hand.push(...a);return a}
  function grade(id){return supportedO.has(id)?rc[id].p+1:({ "R-30":4,"R-33":4,"R-40":5,"R-19":3,"R-36":3,"R-14":3,"R-18":2,"R-34":3,"R-26":2,"R-27":2,"R-23":2}[id]||0)}
  function removeR(u,id,toDiscard=true){let i=u.hand.indexOf(id);if(i<0)throw Error("card missing");u.hand.splice(i,1);if(toDiscard)discard.push(id)}
  function drop(u,n){for(let i=0;i<n&&u.hand.length;i++)removeR(u,[...u.hand].sort((a,b)=>grade(a)-grade(b))[0])}
  function draw(u,a,d=0){takeR(u,a);drop(u,d)}
  function keepDraw(u,a,k){let cards=take(decks.R,discard,a).sort((a,b)=>grade(b)-grade(a));u.hand.push(...cards.slice(0,k));discard.push(...cards.slice(k))}
  function drawEvent(u,n,k){keepDraw(u,n,k)}
  function resourceLoss(u,k,n){let a=Math.min(u.r[k],n);u.r[k]-=a;return a}
  function loseCommons(u,n){let lost=0;for(let i=0;i<n;i++){let k=[...common].sort((a,b)=>u.r[b]-u.r[a])[0];if(u.r[k]===0)break;u.r[k]--;lost++}return lost}
  function hit(u,h,pl){if(!u.hits.has(h)){u.hits.add(h);addPL(u,pl,"hitos")}}
  function corona(u){if(u.book===3&&u.eq.includes("EQ-36")&&!u.hits.has("corona")){u.hits.add("corona");addPL(u,3,"corona")}}
  function finishMission(u){if(!u.missionDone){u.missionDone=true;addPL(u,4,"mision");gain(u,"FA",1);stats.missionClaims++}}
  function ownTurn(u){return turn===u}
  function missionCheck(u,ev={}){
   if(u.missionDone||!ownTurn(u))return;
   switch(u.mission){
    case "A1":if(ev.explore==="N3"&&u.ks.some(k=>cr[k].level!=="Inicial"))finishMission(u);break;
    case "A2":if(ev.explore&&["N2","N3","L"].includes(ev.explore)&&u.book>=2)finishMission(u);break;
    case "L1":if(ev.end&&u.ks.filter(k=>cr[k].level!=="Inicial").length>=2)finishMission(u);break;
    case "L2":if(u.book>=2&&u.ks.some(k=>cr[k].level==="N2"))finishMission(u);break;
    case "D1":if(ev.pvpWin&&ev.initiator&&ev.equalHigher)finishMission(u);break;
    case "D2":if(ev.pvpWin&&u.book>=2)finishMission(u);break;
    case "N1":if(ev.end&&u.eq.length>=2&&u.book>=2)finishMission(u);break;
    case "N2":if(ev.end&&u.eq.some(k=>ec[k].level==="B")&&u.eq.some(k=>ec[k].level==="A")&&u.hits.has("A"))finishMission(u);break;
    case "M1":if(ev.win&&ev.ordinary&&u.hand.length>=3)finishMission(u);break;
    case "M2":if(ev.win&&ev.converted)u.m2=true;if(u.m2&&u.book>=2)finishMission(u);break;
    case "K1":if(ev.win&&ev.beast&&ev.category>=1&&!ev.ordinary)finishMission(u);break;
    case "K2":if(ev.win&&ev.beast&&ev.category>=2&&tc[tiles[u.pos]].level==="N3")finishMission(u);break;
    case "S1":if(u.moveLevels.slice(-2).join(",")==="N2,N3")finishMission(u);break;
    case "S2":if(ev.end&&tiles[u.pos]==="L-01"&&u.book>=2)finishMission(u);break;
    case "O1":if(ev.win&&ev.risk>=5)finishMission(u);break;
    case "O2":if(ev.win&&ev.risk&&u.book>=2)finishMission(u);break;
   }
  }
  function opCheck(u){
   const lev=tc[tiles[u.pos]].level;
   for(const o of publicOps){if(usedObjectives.has(o.id))continue;let yes=false;switch(o.id){
    case "OP-E01":yes=lev==="N3"&&u.ks.length>=2;break;
    case "OP-E02":yes=u.ev.exploreHighWithBook;break;
    case "OP-E03":yes=u.ev.moveN1N2N3;break;
    case "OP-D01":yes=u.ev.bind;break;
    case "OP-D02":yes=u.eq.length>=3;break;
    case "OP-D03":yes=u.book>=2&&u.ks.length>=2;break;
    case "OP-C01":yes=u.ev.complex;break;
    case "OP-C02":yes=u.ev.twoCards;break;
    case "OP-C03":yes=u.ev.pvp||u.defenseClaim;break;
    case "OP-A01":yes=lev==="N3"&&u.eq.some(k=>ec[k].level==="AN");break;
    case "OP-A02":yes=tiles[u.pos]==="L-01"&&u.book>=2;break;
    case "OP-A03":yes=u.book>=2&&u.eq.length>=2&&u.r.FA>=1;break;
   }if(yes){usedObjectives.add(o.id);u.ops++;addPL(u,o.pl,"objetivo");stats.objectiveClaims++}}
  }
  const has=(u,id)=>u.eq.includes(id),kn=u=>cr[u.active],isBeast=i=>i<=2;
  function setActive(u,id){if(u.active!==id){u.active=id;u.zephyr=0;stats.changed++;u.changed++}}
  function collect(u,k,n){gain(u,k,n);const id=u.active;if(k==="MN"&&id==="K-05"&&key(u,"floravia"))gain(u,"MN",2);
   if(k==="MR"&&has(u,"EQ-19")&&key(u,"pico"))gain(u,"MR",2);
   // Gemmir/Lignar optional conversion declined by policy.
   if(k==="FA"&&has(u,"EQ-26")&&!u.hits.has("taladro")){u.hits.add("taladro");gain(u,"FA",1)}
  }
  function eqTake(u,id,created){
   if(!id)return;if(u.eq.length===3){const old=[...u.eq,id].sort((a,b)=>eqValue[a]-eqValue[b])[0];if(old===id){edisc[ec[id].level].push(id);if(created)hit(u,ec[id].level,ec[id].level==="AN"?2:ec[id].level==="A"?1:0);return}u.eq.splice(u.eq.indexOf(old),1);edisc[ec[old].level].push(old)}
   u.eq.push(id);if(created){if(ec[id].level==="A")hit(u,"A",1);if(ec[id].level==="AN")hit(u,"AN",2)}corona(u);
  }
  function renew(k){if(!market[k]){market[k]=take(eqd[k],edisc[k],1)[0];return}let newId=take(eqd[k],edisc[k],1)[0];if(!newId)return;eqd[k].push(market[k]);market[k]=newId}
  function craftCost(u,id){let c=cost(ec[id].cost);if(u.tr===4&&!u.used.has("naraDisc"))c=discount(c,u,1);if(ec[id].level==="B"&&has(u,"EQ-25")&&!u.used.has("kit"))c=discount(c,u,1);return c}
  function craftCandidates(u,levels){return levels.map(k=>market[k]).filter(id=>id&&afford(u,craftCost(u,id))&&(u.eq.length<3||eqValue[id]>Math.min(...u.eq.map(x=>eqValue[x])))).sort((a,b)=>eqValue[b]-eqValue[a])}
  function craft(u,id){let lev=ec[id].level;pay(u,craftCost(u,id));if(u.tr===4)key(u,"naraDisc");if(lev==="B"&&has(u,"EQ-25"))key(u,"kit");market[lev]=take(eqd[lev],edisc[lev],1)[0];eqTake(u,id,true);u.craft++;stats.marketCraft[["B","A","AN"].indexOf(lev)]++}
  function marketConsult(k,n){const a=take(eqd[k],edisc[k],n);if(!a.length)return;const picked=a.sort((a,b)=>eqValue[b]-eqValue[a]).shift();if(market[k])eqd[k].push(market[k]);market[k]=picked;eqd[k].push(...a)}
  function rewardEq(u,k,n){let a=take(eqd[k],edisc[k],n);if(!a.length)return;a.sort((a,b)=>eqValue[b]-eqValue[a]);eqTake(u,a.shift(),false);eqd[k].push(...a);stats.eqPrizes++}
  const bookCost=u=>u.book===1?{MR:2,EK:3}:{MR:3,EK:3,FA:1};
  function canBook(u){return u.book<3&&afford(u,bookCost(u))}
  function book(u){pay(u,bookCost(u));u.book++;if(u.book===2){stats.book2++;u.book2=round}else{stats.book3++;u.book3=round;hit(u,"book3",3)}corona(u);missionCheck(u)}
  function recruit(u,id){const c=cr[id];if(u.ks.length===(u.book===1?2:3)){let old=[...u.ks].sort((a,b)=>cr[a].p-cr[b].p)[0];u.ks.splice(u.ks.indexOf(old),1);decks[cr[old].level==="Inicial"?"I":cr[old].level].push(old)}u.ks.push(id);if(!u.ks.includes(u.active))setActive(u,id);u.linkedRound[id]=round;u.ev.bind=true;if(c.level==="N2")hit(u,"N2",1);if(c.level==="N3")hit(u,"N3",2);if(u.tr===2&&!u.firstBind){u.firstBind=true;draw(u,2,1)}missionCheck(u)}
  const getLevel=u=>tc[tiles[u.pos]].level;
  function baseP(u,id,enemy,kind,defending=false,consume=false){
   let c=cr[id],k=kind==="pvp"?-1:kind==="bind"?-2:cat(enemy.id),a=adv(c.el,enemy.el),P=c.p+(a===1&&enemy.id!=="B-03"?1:0);
   let equipP=0,own=0;const can=k=>!u.used.has(k),use=k=>{if(consume)key(u,k)};
   if(id==="K-01"&&can("terr")){own+=k>=0?2:1;use("terr")}
   if(id==="K-05"&&u.r.MN&&can("florP")){own+=2;if(consume){u.r.MN--;key(u,"florP")}}
   if(id==="K-10"&&getLevel(u)==="N2")own+=k>=0&&k<=2?2:k<0?1:0;
   if(id==="K-13")own+=k===1?2:kind==="pvp"&&enemy.eqs>=2?1:0;
   if(id==="K-15"&&can("lignar")&&u.ks.some(x=>x!==id&&cr[x].el!==c.el)){own+=2;use("lignar")}
   if(id==="K-17"&&defending)own+=2;
   if(id==="K-22"&&k>=2)own+=2;if(id==="K-29"&&k>=3)own+=3;
   if(id==="K-25"&&u.zephyr)own+=u.zephyr;
   if(k>=2&&u.book===3)P+=2;
   if(k>=0&&k<=2&&has(u,"EQ-01"))equipP+=2;
   if(k>=3&&has(u,"EQ-09"))equipP+=4;
   if(k===4&&has(u,"EQ-34"))equipP+=4;
   if(k>=3&&has(u,"EQ-37"))equipP+=3;
   if(k>=0&&k<=2&&a===-1&&has(u,"EQ-33"))equipP+=2;
   if(defending&&has(u,"EQ-12"))equipP+=2;
   if(u.staff&&has(u,"EQ-03"))equipP+=2;
   if(u.tr===3&&kind==="pvp"&&can("dorianP")){P+=3;use("dorianP")}
   if(u.tr===6&&k===0)P+=1;
   if(u.tr===6&&k>=1&&can("kaelP")&&!u.attacked){P+=2;use("kaelP")}
   if(u.sairaP){P+=1;if(consume)u.sairaP=0}
   if(u.entryP&&enemy.id!=="B-17"&&(u.entryP==="B"&&k>=0&&k<=2||u.entryP==="M"&&k>=1&&k<=2||u.entryP==="C"&&k>=2||u.entryP==="P"&&kind==="pvp"))P+=1;
   return {P:P+own+equipP,own,equipP,a,k};
  }
  function selectActive(u,enemy,kind,defending=false){let id=[...u.ks].sort((a,b)=>u.skill==="new"?cr[b].p-cr[a].p:baseP(u,b,enemy,kind,defending).P-baseP(u,a,enemy,kind,defending).P)[0];setActive(u,id);return id}
  function ordValue(u,id,enemy,kind,oppO=true){if(!id)return 0;let a=rc[id].p,k=kind==="pvp"?-1:kind==="bind"?-2:cat(enemy.id);
   if(id==="R-04"&&k>=0&&k<=2)a+=2;if(id==="R-08")a+=2;if(id==="R-10"&&kind==="pvp")a+=oppO?2:1;if(id==="R-12"&&k>=3)a+=3;if(id==="R-29"&&kind==="bind")a+=2;if(id==="R-32"&&u.linkedRound[u.active]===round)a+=2;if(id==="R-37"&&k>=0&&k<=2)a+=2;if(id==="R-41"&&k>=3&&adv(kn(u).el,enemy.el)===1)a+=2;
   if(rc[id].p===0&&(u.active==="K-23"||u.tr===5&&!u.used.has("maelisA")))a=4+(id==="R-37"&&k>=0&&k<=2?2:0);
   if(rc[id].p===0&&has(u,"EQ-02")&&!u.used.has("guante"))a+=2;
   return a;
  }
  function prepare(u){if(u.book>=2&&key(u,"bookDraw"))keepDraw(u,2,1);if(has(u,"EQ-05")&&key(u,"nucleo"))keepDraw(u,2,1);
   // Lumirra optional selection only if very weak hand.
   if(u.active==="K-04"&&u.hand.length&&!u.hand.some(x=>supportedO.has(x)&&rc[x].p>=4)){drop(u,1);keepDraw(u,2,1)}
  }
  function choices(u,enemy,kind,oppO=true){return u.hand.filter(x=>supportedO.has(x)&&(x!=="R-05"||kind==="pvp")&&(x!=="R-11"||round>=6&&enemy.id!=="K-24")).sort((a,b)=>ordValue(u,b,enemy,kind,oppO)-ordValue(u,a,enemy,kind,oppO))}
  function commit(u,enemy,kind,b,target,oppO=true){let a=choices(u,enemy,kind,oppO),k=b.k;let cards=[];
   if(kind==="pvp"||b.P<target+(u.skill==="new"?2:u.skill==="expert"?1:0)){if(a.length)cards.push(a.shift());if(k>=3&&has(u,"EQ-18")&&a.length&&b.P+ordValue(u,cards[0],enemy,kind)<target+1)cards.push(a.shift())}
   let power=0,converted=false;for(const id of cards)removeR(u,id,false);const remaining=u.hand.length;for(const id of cards){let value=ordValue(u,id,enemy,kind,oppO);if(rc[id].p===0&&(u.active==="K-23"||u.tr===5&&!u.used.has("maelisA"))){converted=true;if(u.active!=="K-23")key(u,"maelisA")}
    if(rc[id].p===0&&has(u,"EQ-02"))key(u,"guante");power+=value;stats.compromised++;stats.usedO[id]=(stats.usedO[id]||0)+1;if(rc[id].p===0&&u.tr===5&&key(u,"maelisP"))draw(u,1);if(rc[id].p===0&&has(u,"EQ-31")&&key(u,"medallon"))draw(u,1,1);
    if(id==="R-03"&&u.arrived)draw(u,2,1);if(id==="R-06"&&u.book>=2)draw(u,2,1)}
   if(cards.length&&has(u,"EQ-08"))power+=2;return {cards,power,converted,remaining}}
  function risk(u,enemy,kind,P,D,cards,slotUsed=false){const k=kind==="pvp"?-1:kind==="bind"?-2:cat(enemy.id),natural=["K-03","K-11","K-16","K-20"].includes(u.active)||u.active==="K-28"&&k>=0&&k<=2,oryn=u.tr===8&&!u.used.has("orynA");
   if(!(natural||oryn||cards.includes("R-02")||cards.includes("R-05"))||P>=D+1)return {face:0,p:0,react:null,drop:false,filter:false};
   if(oryn)key(u,"orynA");let face=1+Math.floor(diceR()*6),reaction=null,modified=false;
   if(enemy.id!=="B-23"&&!cards.includes("R-02")&&!cards.includes("R-05")){
    if(oryn&&face<=2){face=3;modified=true}
    else if(face<=2&&has(u,"EQ-07")&&!u.used.has("ring")){key(u,"ring");face=1+Math.floor(diceR()*6);modified=true}
    else if(face<=2&&!slotUsed&&u.hand.includes("R-39")&&!has(u,"EQ-07")&&!(k>=3&&has(u,"EQ-18"))){reaction="R-39";removeR(u,reaction,false);if(face===1)face=3;else face=1+Math.floor(diceR()*6);modified=true}
   }
   let delta=rv[face-1],drop=face===2,filter=face===4;
   if((face===1||face===2)&&has(u,"EQ-15")&&key(u,"coraza")){if(face===1)delta=0;else drop=false}
   if(u.active==="K-16"&&face===5&&key(u,"volcrin"))delta+=2;
   if(u.active==="K-28"&&k>=0&&k<=2&&(face===3||face===4))delta++;
   if(enemy.id==="B-02")delta+=2;
   if(cards.includes("R-08"))delta-=2;
   stats.risks++;if(face>=5)stats.positiveRisk++;return {face,p:delta,react:reaction,drop,filter,modified};
  }
  function riskPost(u,rr,win,enemy,kind){if(rr.drop)drop(u,1);if(rr.filter)draw(u,1,1);if(rr.face===6&&win){if(u.skill!=="new"&&u.book<3&&(u.r.MR<bookCost(u).MR||u.r.EK<bookCost(u).EK)){gain(u,bestNeed(u,["MR","EK"]),2)}else addPL(u,1,"riesgo");if(u.active==="K-11"&&!u.hits.has("rauk")){u.hits.add("rauk");addPL(u,1,"habilidad")};if(u.active==="K-20")gain(u,bestNeed(u),2)}
   if(u.active==="K-28"&&win&&kind==="beast"&&cat(enemy.id)<=2&&rr.face>=5)gain(u,bestNeed(u),1);
   if(u.tr===8&&rr.face&&key(u,"orynP")){if(rr.face===3||rr.face===4)draw(u,1);if(rr.face>=5&&win&&u.orynPL<2){u.orynPL++;addPL(u,1,"habilidad")}}if(enemy.id==="B-16"&&rr.face===1)drop(u,1)
  }
  function enemyBonus(e,u,b,com,rr,entering,remainingHand){let extra=0,ids=com.cards,pr=ids.map(x=>rc[x].p),id=e.id;
   if(id==="B-01"&&pr.some(x=>x>=5))extra++;
   if(id==="B-04"&&!ids.length)extra--;
   if(id==="B-05"&&ids.some(x=>["R-13","R-15","R-16","R-20"].includes(x)))extra--;
   if(id==="B-06"&&pr.includes(0))extra++;
   if(id==="B-07"&&com.power>0)extra+=2;if(id==="B-08"&&pr.includes(0))extra+=2;
   if(id==="B-09"&&remainingHand===0)extra+=2;if(id==="B-10"&&entering)extra+=2;
   if(id==="B-11"&&b.equipP>0)extra+=2;if(id==="B-12"&&rr.face)extra++;
   if(id==="B-14"&&!ids.length)extra+=2;if(id==="B-15"&&b.a!==1)extra+=2;
   if(id==="B-19"&&pr.some(x=>x>=3))extra+=2;if(id==="B-20"&&b.own>0)extra+=2;
   if(id==="B-21"&&u.eq.length>=2)extra+=2;if(id==="B-22"&&u.eq.length<2)extra+=2;
   if(id==="K-24"&&(rr.face||pr.some(x=>x>=5)))extra+=2;
   if(cat(id)>=3&&has(u,"EQ-37"))extra=Math.max(0,extra-1);return extra;
  }
  function free(i,u){return rev.has(i)&&!beasts.has(i)&&!ps.some(v=>v!==u&&v.pos===i)}
  function escape(u,origin=null){if(origin!==null){u.pos=origin;stats.huida++;return}const a=adj[u.pos].filter(i=>free(i,u));if(a.length){u.pos=a.sort((a,b)=>dist(xy[a],xy[center])-dist(xy[b],xy[center]))[0];stats.huida++}}
  function defeat(u,e,com,rr,react){let id=e.id,c=0,specific={},d=0;
   switch(id){case "B-01":case "B-05":case "B-07":case "B-13":c=2;break;
    case "B-03":if(u.r.MN>=2)specific.MN=2;else c=2;break;
    case "B-04":case "B-08":case "B-12":case "B-14":case "B-17":d=1;break;
    case "B-09":c=2;break;case "B-16":case "B-22":c=3;break;case "B-20":c=1;break;
    case "B-11":if(u.r.MR>=2)specific.MR=2;else c=2;break;
    case "B-15":c=2;d=1;break;case "B-18":specific.MR=2;c=1;break;
    case "B-19":d=2;break;case "B-21":if(u.eq.length){let k=u.eq.shift();edisc[ec[k].level].push(k)}else c=1;break;
    case "B-23":case "K-24":c=2;d=1;break;case "B-24":specific.EK=2;d=1;break;
   }
   const total=c+sum(specific);let protection=0,draws=0;
   if(u.active==="K-02"){if(total>=2)protection+=2;else draws++}
   if(u.active==="K-07"&&key(u,"rocerno")){protection+=2;draws++}
   if(u.active==="K-12"&&total&&key(u,"nimbara"))protection+=2;
   if(u.active==="K-21"&&(total||d)&&key(u,"celestia")){protection+=total;d=Math.max(0,d-1)}
   if(u.active==="K-18"&&u.hand.length&&(total+d>=2)&&key(u,"torkal")){drop(u,1);protection+=total;d=Math.max(0,d-1)}
   if(has(u,"EQ-10")&&cat(id)<=2&&key(u,"armadura"))protection+=2;
   if(has(u,"EQ-17")&&[2,3].includes(cat(id))&&key(u,"placa"))protection+=total;
   if(has(u,"EQ-13")&&sum(specific)&&key(u,"brazal")){let limit=2;for(const k of ["MN","MR"]){let a=Math.min(specific[k]||0,limit);specific[k]=(specific[k]||0)-a;limit-=a;if(!limit)break}}
   if(com.cards.includes("R-16"))protection+=2;
   if(!react&&!(cat(id)>=3&&has(u,"EQ-18"))&&u.hand.includes("R-14")&&cat(id)<=2&&total>protection){react="R-14";removeR(u,react,false);protection+=total;draws++}
   if(!react&&d&&u.hand.includes("R-18")&&!(cat(id)>=3&&has(u,"EQ-18"))){react="R-18";removeR(u,react,false);d--;draw(u,1,1)}
   if(d&&has(u,"EQ-14")&&cat(id)<=2&&key(u,"manto"))d--;
   if(d&&u.active==="K-26"&&sum(Object.fromEntries(common.map(k=>[k,u.r[k]])))>0&&key(u,"umbrio")){loseCommons(u,1);d--}
   for(const k of common){let a=Math.min(specific[k]||0,protection);protection-=a;resourceLoss(u,k,(specific[k]||0)-a)}loseCommons(u,Math.max(0,c-protection));drop(u,d);
   if(has(u,"EQ-11")&&cat(id)<=2&&key(u,"capa"))draws++;
   if(com.cards.includes("R-13"))draws++;if(com.cards.includes("R-20"))draw(u,2,1);
   if(u.active==="K-08"&&com.cards.length&&key(u,"mistLoss"))draws++;
   if(has(u,"EQ-16")&&key(u,"guardia"))keepDraw(u,2,1);
   if(!react&&u.hand.includes("R-19")&&com.cards.length&&!(cat(id)>=3&&has(u,"EQ-18"))){react="R-19";removeR(u,react,false);u.hand.push(com.cards.pop())}
   draw(u,draws);return react;
  }
  function victory(u,e,com){const id=e.id,k=cat(id),n=nr(id);addPL(u,k===0?1:k===1?2:k===2?3:id==="B-23"?6:k===3?5:8,k===4?"aeterna":k===3?"jefe":"bestia");
   const rw=e.reward;for(const z of rkeys){let m=rw.match(new RegExp("(\\d+) "+z));if(m&&!(id==="B-05"&&z==="EK"))gain(u,z,+m[1])}
   if(id==="B-04"||id==="B-09"||id==="B-14"||id==="B-19")draw(u,3,1);
   if(id==="B-21")draw(u,1);if(id==="B-24")keepDraw(u,2,1);
   if(id==="B-13")renew("A");if(id==="B-18")rewardEq(u,"A",2);if(id==="B-23")rewardEq(u,"A",2);
   if(id==="B-19"&&com.cards.some(x=>rc[x].p>=3))addPL(u,1,"habilidad");
   if(id==="K-24"){if(u.style==="forge"||u.eq.length<3)rewardEq(u,"AN",1);else keepDraw(u,3,2);legendDead=true;stats.defeated=u.id;stats.winRound=round}
   if(k<=2&&com.cards.includes("R-09"))gain(u,"MR",2);
   if(com.cards.includes("R-01"))gain(u,"EK",2);
   if(k<=2&&has(u,"EQ-06")&&k>=1&&key(u,"sello"))addPL(u,1,"equipo");
   if(k<=3&&rw.includes(" FA")&&has(u,"EQ-26")&&!u.hits.has("taladro")){u.hits.add("taladro");gain(u,"FA",1)}
   if(u.tr===6&&k<=3&&key(u,"kaelA")){let types=common.filter(z=>rw.match(new RegExp("\\d+ "+z)));if(types.length)gain(u,bestNeed(u,types),2)}
   // Selenix uses optional filter only when a one-card victory draw exists, not a free extra draw.
  }
  function combat(u,e,kind,entering=false,origin=null){
   const k=kind==="bind"?-2:cat(e.id);if(kind==="bind")stats.bind++;else {stats.pve++;u.pve++}
   if(e.id==="B-13")loseCommons(u,1);if(e.id==="B-24")drop(u,1);
   selectActive(u,e,kind);u.combatTurn=true;prepare(u);
   let b=baseP(u,u.active,e,kind,false,true),target=e.d+(b.a===-1?1:0);
   let com=commit(u,e,kind,b,target),remaining=com.remaining;
   let di=inst[Math.floor(diceR()*6)],D=target+di+(kind==="bind"?0:enemyBonus(e,u,b,com,{face:0},entering,remaining));
   let P=b.P+com.power;
   if(u.active==="K-09"&&!com.cards.length&&key(u,"verdan"))P++;
   if(u.active==="K-12"&&di>0&&key(u,"nimbara"))P+=2;
   if(u.active==="K-06"&&u.hand.length&&P<D&&key(u,"brisu")){drop(u,1);P+=2}
   let rr=risk(u,e,kind,P,D,com.cards);P+=rr.p;let react=rr.react;
   D=target+di+(kind==="bind"?0:enemyBonus(e,u,b,com,rr,entering,remaining));
   if(P<D&&D-P<=4&&!react&&u.hand.includes("R-40")&&!(k>=3&&has(u,"EQ-18"))){react="R-40";removeR(u,react,false);P+=4}
   if(react)stats.reacted++;
   const win=P>=D;let label=kind==="bind"?"bind":e.id==="K-24"?"legend":String(k);let z=stats.encounters[label]??(stats.encounters[label]={n:0,wins:0});z.n++;if(win)z.wins++;if(e.id==="K-24")stats.legendLog.push({round,player:u.id,trainer:u.tr,skill:u.skill,style:u.style,active:u.active,eq:[...u.eq],cards:[...com.cards],reaction:react,roll:rr.face,instinct:di,P,D,win,resources:{...u.r}});stats.affinity[b.a+1]++;u.aff[b.a+1]++;u.combats++;
   if(kind==="bind"){if(win){stats.bindWins++;u.bindWins++}else{if(u.active==="K-08"&&com.cards.length&&key(u,"mistLoss"))draw(u,1);if(has(u,"EQ-16")&&key(u,"guardia"))keepDraw(u,2,1);if(com.cards.includes("R-20"))draw(u,2,1)}}
   else if(win){stats.pveWins++;u.pveWins++;victory(u,e,com);if(k>=2&&k<=3)u.ev.complex=true}
   else react=defeat(u,e,com,rr,react);
   if(win&&com.cards.includes("R-07")&&P===D)draw(u,1);
   if(kind==="bind"&&win&&com.cards.includes("R-01"))gain(u,"EK",2);
   riskPost(u,rr,win,e,kind);if(com.cards.includes("R-11"))loseCommons(u,2);if(com.cards.includes("R-02"))drop(u,1);
   const nCards=com.cards.length+(react?1:0);if(win&&nCards>=2)u.ev.twoCards=true;
   discard.push(...com.cards);if(react)discard.push(react);
   missionCheck(u,{win,ordinary:nCards>0,beast:kind!=="bind"&&k<=3,category:k,converted:com.converted,risk:rr.face});
   u.staff=0;u.zephyr=0;u.entryP=null;
   if(!win&&kind!=="bind"){u.ev.lostBeast=k<=3;escape(u,entering?origin:null);u.arrived=false}return win;
  }
  function bindCost(u,id,includeR33=true){let c=cost(cr[id].obt);if(u.tr===2&&!u.used.has("lyraP"))c=discount(c,u,1);if(has(u,"EQ-28")&&!u.used.has("colgante"))c=discount(c,u,1);if(cr[id].level==="N2"&&has(u,"EQ-32")&&!u.used.has("reliquia"))c=discount(c,u,2);if(includeR33&&u.hand.includes("R-33"))c=discount(c,u,1);return c}
  function bind(u,level,guided=false){
   if(!decks[level]?.length)return false;
   if(guided){if(u.guided)return false;u.guided=true;stats.guided++}else{if(u.called||u.actions<(u.tr===2?1:2))return false;u.called=true;u.actions--;stats.actions++;stats.calls++;if(u.tr===2)key(u,"lyraA")}
   let r30=!guided&&u.hand.includes("R-30");if(r30)removeR(u,"R-30",false);
   const extra=!guided&&u.tr===2&&!u.used.has("lyraP")&&u.skill!=="new"&&(u.r.EK+u.r.MN+u.r.MR>=5||u.r.EK+u.r.MN+u.r.MR<=1);
   if(extra)key(u,"lyraP");
   const cards=decks[level].splice(0,2+(r30?1:0)+(extra?1:0)),ordered=[...cards].sort((a,b)=>((cr[b].p+(u.skill==="expert"&&!u.ks.some(k=>cr[k].el===cr[b].el)?1.5:0))-(cr[a].p+(u.skill==="expert"&&!u.ks.some(k=>cr[k].el===cr[a].el)?1.5:0))));
   let cand=ordered.find(x=>/\d+ (MN|MR|EK|FA)/.test(cr[x].obt)&&afford(u,bindCost(u,x)));
   let method=cand?"pay":null;
   if(!cand){cand=ordered.find(x=>/combate/i.test(cr[x].obt)&&!/^Solo \d/.test(cr[x].obt)&&Math.max(...u.ks.map(id=>baseP(u,id,cr[x],"bind").P))+(u.hand.some(x=>supportedO.has(x))?4:0)>=cr[x].d-1);if(cand)method="combat"}
   if(cand&&u.ks.length===(u.book===1?2:3)&&cr[cand].p<=Math.min(...u.ks.map(x=>cr[x].p))&&new Set(u.ks.map(x=>cr[x].el)).has(cr[cand].el)){cand=null;method=null}
   let success=false;if(cand){
    if(!guided&&u.tr!==2){u.actions--;stats.actions++}
    if(method==="pay"){let c=bindCost(u,cand),r33=u.hand.includes("R-33")&&common.some(k=>bindCost(u,cand,false)[k]>0);pay(u,c);if(u.tr===2)key(u,"lyraP");if(has(u,"EQ-28"))key(u,"colgante");if(cr[cand].level==="N2"&&has(u,"EQ-32"))key(u,"reliquia");if(r33){removeR(u,"R-33");draw(u,1)}stats.paidBinds++;success=true}
    else success=combat(u,cr[cand],"bind");
    if(success)recruit(u,cand);
   }else if(r30)gain(u,"EK",1);
   decks[level].push(...cards.filter(x=>!success||x!==cand));if(r30)discard.push("R-30");return true;
  }
  function firstArrival(u,i,exploring){const level=tc[tiles[i]].level;if(!exploring&&u.tr===7&&!u.seenLevels.has(level)&&["N1","N2","N3"].includes(level)){u.seenLevels.add(level);gain(u,bestNeed(u),1)}
   if(tiles[i]==="L-01"&&!legendDead&&!u.sintonia){u.sintonia=true;stats.sintonia++;if(!globalVisit){globalVisit=true;stats.firstVisitor=u.id;stats.firstVisitDist=dist(xy[u.start],xy[i]);if(u.skill==="expert"&&u.r.FA>=2&&u.book===3&&u.hand.length<=2)keepDraw(u,3,2);else gain(u,"FA",1)}else keepDraw(u,3,2);return true}return false;
  }
  function markMove(u,i,origin,ordinary=true){u.arrived=true;u.moveLevels.push(tc[tiles[i]].level);if(tc[tiles[origin]].level==="N1"&&tc[tiles[i]].level==="N2")u.stepFromN1=true;else if(u.stepFromN1&&tc[tiles[origin]].level==="N2"&&tc[tiles[i]].level==="N3"){u.ev.moveN1N2N3=true;u.stepFromN1=false}else u.stepFromN1=false;missionCheck(u);}
  function entry(u,i){const t=tc[tiles[i]],first=firstArrival(u,i,false);if(u.tr===7&&key(u,"sairaEntry"))gain(u,bestNeed(u),1);if(u.entryCount>=2||u.entered.has(i)||i===u.startTurn)return;u.entered.add(i);u.entryCount++;
   if(first)return;if(t.id==="L-01"){if(!legendDead)draw(u,1,1);return}
   let m=t.entry.match(/Obtén 1 (MN|MR|EK)/);if(m)gain(u,m[1],1);else if(t.entry.includes("común a elección"))gain(u,bestNeed(u),1);else if(t.entry.includes("Roba 1"))draw(u,1,1);else if(t.entry.includes("+1 Poder"))u.entryP=t.entry.includes("PvP")?"P":t.entry.includes("Compleja")?"C":t.entry.includes("media")?"M":"B";else if(t.entry.includes("oculta")&&!adj[i].some(j=>!rev.has(j)))draw(u,1,1);
   // Optional deck/hidden inspection normally declined except model uses R27 below.
  }
  function arrivalPower(u,explore){if(u.active==="K-25"&&key(u,"zephyr"))u.zephyr=2;if(explore&&has(u,"EQ-03"))u.staff=1}
  function tryEnemy(u,k,entering,origin,tileId){
   if(!bd[k].length&&!dead[k].length)return false;const id=take(bd[k],dead[k],1)[0];if(!id)return false;
   beasts.set(u.pos,id);let i=u.pos,win=combat(u,cr[id],"beast",entering,origin);
   if(win){beasts.delete(i);dead[k].push(id);if(tileId==="N2-03")keepDraw(u,2,1);if(tileId==="N3-03"&&k===2&&!u.used.has("fa:"+tileId)){key(u,"fa:"+tileId);gain(u,"FA",1);if(has(u,"EQ-26")&&!u.hits.has("taladro")){u.hits.add("taladro");gain(u,"FA",1)}}}
   return win;
  }
  function retry(u,i,origin){const id=beasts.get(i);let win=combat(u,cr[id],"beast",true,origin);if(win){beasts.delete(i);dead[cat(id)].push(id)}return win}
  function legend(u,entering,origin){if(legendDead||u.book!==3||u.r.FA<1)return false;u.r.FA--;stats.attempts++;u.aAttempts++;return combat(u,cr["K-24"],"beast",entering,origin)}
  function canPvp(u){if(round===1||u.attacked)return [];let t=tiles[u.pos],permission=["N2-04","N3-01"].includes(t);return ps.filter(v=>v!==u&&dist(xy[u.pos],xy[v.pos])===1&&(permission||u.tr===3&&v.pl>=u.pl))}
  function duel(u,v){u.attacked=true;stats.pvp++;u.pvpAttack++;v.pvpDefense++;
   const higher=v.pl>=u.pl;
   const enemy=(x)=>({...kn(x),eqs:x.eq.length});
   selectActive(u,enemy(v),"pvp");selectActive(v,enemy(u),"pvp",true);
   prepare(u);prepare(v);
   let bu=baseP(u,u.active,enemy(v),"pvp",false,true),bv=baseP(v,v.active,enemy(u),"pvp",true,true);
   // Fixed simultaneous policy commits independently; one Velkar can observe but policy still uses largest own ordinary.
   let cu=commit(u,enemy(v),"pvp",bu,bv.P),cv=commit(v,enemy(u),"pvp",bv,bu.P);
   let pu=bu.P+cu.power,pv=bv.P+cv.power;if(cu.cards.includes("R-10")&&!cv.cards.length)pu--;if(cv.cards.includes("R-10")&&!cu.cards.length)pv--;
   let reactionU=null,reactionV=null;
   if(!reactionU&&cv.cards.length&&u.hand.includes("R-35")){reactionU="R-35";removeR(u,reactionU,false);pu+=2}
   if(!reactionV&&cu.cards.length&&v.hand.includes("R-35")){reactionV="R-35";removeR(v,reactionV,false);pv+=2}
   let ru=risk(u,enemy(v),"pvp",pu,pv,cu.cards,!!reactionU),rd=risk(v,enemy(u),"pvp",pv,pu,cv.cards,!!reactionV);pu+=ru.p;pv+=rd.p;reactionU=reactionU||ru.react;reactionV=reactionV||rd.react;
   let loser=pu>pv?v:u,margin=Math.abs(pu-pv);if(margin<=4&&loser.hand.includes("R-40")&&!(loser===u?reactionU:reactionV)){removeR(loser,"R-40",false);if(loser===u){pu+=4;reactionU="R-40"}else{pv+=4;reactionV="R-40"}}
   let win=pu>pv?u:v;loser=win===u?v:u;let lc=loser===u?cu:cv;
   addPL(win,2,win===u?"pvpAtaque":"pvpDefensa");win.pvpWins++;win.ev.pvp=true;if(win===v)win.defenseClaim=true;escape(loser);
   if(win.tr===3)draw(win,2,1);if(has(loser,"EQ-29"))draw(loser,1);if(loser.active==="K-02")draw(loser,1);if(loser.active==="K-08"&&lc.cards.length&&key(loser,"mistLoss"))draw(loser,1);if(has(loser,"EQ-16")&&key(loser,"guardia"))keepDraw(loser,2,1);if((win===u?cu:cv).cards.includes("R-01"))gain(win,"EK",2);if(cu.cards.includes("R-11"))loseCommons(u,2);if(cv.cards.includes("R-11"))loseCommons(v,2);for(const [x,c] of [[u,cu],[v,cv]]){if(c.cards.includes("R-02"))drop(x,1);if(x===loser&&c.cards.includes("R-05"))drop(x,1)}
   if(lc.cards.includes("R-15"))draw(loser,1);if(lc.cards.includes("R-20"))draw(loser,2,1);
   if(loser.hand.includes("R-36")&&lc.cards.length&&!(loser===u?reactionU:reactionV)){removeR(loser,"R-36",false);loser.hand.push(lc.cards.pop());if(loser===u)reactionU="R-36";else reactionV="R-36"}
   if(reactionU)discard.push(reactionU);if(reactionV)discard.push(reactionV);discard.push(...cu.cards,...cv.cards);riskPost(u,ru,win===u,enemy(v),"pvp");riskPost(v,rd,win===v,enemy(u),"pvp");draw(u,1);draw(v,1);if(has(u,"EQ-04"))draw(u,1);if(has(v,"EQ-04"))draw(v,1);
   if(win===u)missionCheck(u,{win:true,pvpWin:true,initiator:true,equalHigher:higher,ordinary:cu.cards.length>0,risk:ru.face});u.combatTurn=true;u.staff=0;u.zephyr=0;u.entryP=null;v.entryP=null;
  }
  function combatEstimate(u,k){const max=Math.max(...u.ks.map(id=>cr[id].p))+(u.book===3&&k>=2?2:0)+(u.tr===6?k===0?1:2:0)+(has(u,"EQ-01")&&k<=2?2:0)+(has(u,"EQ-09")&&k>=3?4:0)+(has(u,"EQ-37")&&k>=3?3:0)+(u.hand.length?Math.max(0,...u.hand.filter(x=>supportedO.has(x)).map(x=>rc[x].p)):0);return max>=[8,12,17,23][k]}
  function resourceNeed(u,k){
   let need=0;
   if(u.book<3&&k!=="MN")need=Math.max(need,(bookCost(u)[k]||0)-u.r[k]);
   if(u.eq.length<3){const targets=["B",...(["N2","N3"].includes(getLevel(u))?["A"]:[])].map(l=>market[l]).filter(Boolean);if(targets.length){const best=targets.sort((a,b)=>sum(craftCost(u,a))-sum(craftCost(u,b)))[0];need=Math.max(need,(craftCost(u,best)[k]||0)-u.r[k]);}}
   if(u.ks.length<(u.book===1?2:3))need=Math.max(need, (k==="EK"?3:k==="MN"?2:2)-u.r[k]);
   return Math.max(0,Math.min(4,need));
  }
  function options(u,t,explore){
   const id=t.id,l=t.level,policy=u.style, opts=[],add=(type,v,score)=>opts.push({type,v,score});
   const desired=k=>k==="FA"?u.book<3||u.r.FA<2?4:1:Math.max(0,(k==="MN"?3:k==="MR"?u.book===3?2:5:u.book===3?2:6)-u.r[k]);
   const col=k=>add("collect",k,3+desired(k)*.7+(u.tr===4?1:0)+(u.skill!=="new"?resourceNeed(u,k)*2.0:0)+(policy==="ancestral"&&u.book<3&&((k==="MR"&&u.r.MR<bookCost(u).MR)||(k==="EK"&&u.r.EK<bookCost(u).EK))?6:0));
   const dr=(a,b,keep=false)=>add("draw",{a,b,keep},3+Math.max(0,5-u.hand.length)*1.4);
   const cb=k=>add("fight",k,(combatEstimate(u,k)?5.5+k*1.1:0.4)+(u.tr===6?2:0)+(u.tr===8?1:0)+(u.style==="hunter"?3:0)+(u.style==="duelist"?-1:0));
   const gd=()=>{if(!u.guided&&decks[l]?.length)add("guided",l,5+(policy==="ancestral"&&l==="N3"?5:0)+(u.tr===2?2:0)+(u.style==="binder"&&u.ks.length<(u.book===1?2:3)?4:0)+(u.ks.length< (u.book===1?2:3)?2:0)+(u.hits.has(l)?0:1))};
   const cf=levels=>{if(!u.craftedTile)for(const e of craftCandidates(u,levels).slice(0,1))add("craft",e,5+eqValue[e]*.7+(u.tr===4?2:0)+(u.style==="forge"&&u.eq.length<3?5:0)-(policy==="ancestral"&&u.book<3?3:0)+(policy==="ancestral"&&u.book===3&&["EQ-09","EQ-18","EQ-34","EQ-37","EQ-08"].includes(e)?4:0))};
   const peek=()=>add("peek",null,1);
   const step=()=>{const a=adj[u.pos].filter(i=>free(i,u));if(a.length)add("step",a.sort((a,b)=>dist(xy[a],xy[center])-dist(xy[b],xy[center]))[0],1.5)};
   const b=()=>{if(canBook(u))add("book",null,10)};
   const duelOpt=()=>{const a=canPvp(u);if(a.length)add("duel",a[0].id,u.tr===3?10:4)};
   const fa=()=>{if(!u.used.has("fa:"+id))add("fa",null,7+desired("FA"))};
   if(id==="L-01"){if(legendDead)return [];if(!explore){if(u.book===3&&u.r.FA&&(u.style==="ancestral"||combatEstimate(u,3)))add("legend",null,u.style==="ancestral"?20:14);if(!u.hits.has("sintonizar"))add("sintonizar",null,4+Math.max(0,4-u.hand.length))}return opts}
   switch(id){
    case "I-01":col("MN");break;case "I-02":col("EK");break;case "I-03":col("MR");break;case "I-04":col("MN");col("EK");break;
    case "N1-01":col("MN");if(explore)dr(2,1);break;
    case "N1-02":col("MR");if(explore)add("marketConsult",["B",2],2);break;
    case "N1-03":col("EK");if(explore)dr(2,1);break;
    case "N1-04":case "N1-15":col("MN");cf(["B"]);break;
    case "N1-05":cb(0);if(explore)col("MN");else step();break;
    case "N1-06":if(explore){dr(3,1);col("EK")}else dr(1,1);break;
    case "N1-07":cb(0);col("MR");col("EK");break;
    case "N1-08":gd();if(explore)peek();break;
    case "N1-09":case "N1-12":step();peek();break;
    case "N1-10":col("EK");dr(explore?2:1,1);break;
    case "N1-11":col("MR");if(explore&&u.r.MN>=2)add("swapMR",null,4);break;
    case "N1-13":gd();col("MN");break;
    case "N1-14":cb(0);if(explore)col("MN");else dr(2,1);break;
    case "N1-16":col("EK");dr(2,1);break;
    case "N1-17":cb(0);if(explore)peek();else col("MR");break;
    case "N1-18":col("MN");if(explore){col("MR");col("EK")}break;
    case "N2-01":cb(1);col("EK");break;
    case "N2-02":case "N2-06":case "N2-08":gd();col("EK");break;
    case "N2-03":cb(1);if(explore)col("EK");else dr(2,1,true);break;
    case "N2-04":duelOpt();add("atalaya",explore,explore?5:1);break;
    case "N2-05":col("MR");cf(["B","A"]);break;
    case "N2-07":case "N2-11":cb(1);dr(2,1);break;
    case "N2-09":cf(["B","A"]);add(explore?"marketConsult":"marketRenew",explore?["A",2]:"A",2);break;
    case "N2-10":step();peek();break;
    case "N2-12":col("EK");b();break;
    case "N3-01":duelOpt();dr(explore?3:2,explore?2:1,true);break;
    case "N3-02":cf(["B","A","AN"]);if(explore)add("marketConsult",["AN",3],2);else{b();if(!u.hits.has("forjaFA")&&sum(Object.fromEntries(common.map(k=>[k,u.r[k]])))>=2)add("forgeFA",null,7+desired("FA"))}break;
    case "N3-03":cb(2);cb(3);fa();if(explore)add("crystalDraw",null,7);else col("MR");break;
    case "N3-04":dr(explore?3:2,explore?2:1,true);break;
    case "N3-05":gd();break;
    case "N3-06":cb(2);cb(3);if(u.hand.length>=2&&!u.used.has("fa:"+id))add("fissureFA",null,7+desired("FA"));break;
   }
   // No enemy reveal if no evacuation from stationary tile; no deck-exhausted choice.
   return opts.filter(o=>o.type!=="fight"||((explore||adj[u.pos].some(i=>free(i,u)))&&(bd[o.v].length||dead[o.v].length)));
  }
  function peekTile(u,level=null){let a=adj[u.pos].filter(i=>!rev.has(i)&&(!level||(level==="N3"&&mixed?inner.includes(i):xy[i].zone===level)));if(a.length)u.known.set(a[0],tiles[a[0]]);else if(!adj[u.pos].some(i=>!rev.has(i)))draw(u,1,1)}
  function effect(u,o,explore,origin=null){if(!o)return;let t=tc[tiles[u.pos]],v=o.v;
   switch(o.type){case "collect":collect(u,v,2);break;case "draw":if(v.keep)keepDraw(u,v.a,v.b);else draw(u,v.a,v.b);break;
    case "craft":craft(u,v);u.craftedTile=true;break;case "guided":bind(u,v,true);break;case "book":book(u);break;case "fight":tryEnemy(u,v,explore,origin,t.id);break;
    case "step":move(u,v,false);break;case "peek":peekTile(u,explore?(t.level==="N1"?"N2":t.level==="N2"?"N3":null):null);break;case "marketConsult":marketConsult(...v);break;case "marketRenew":renew(v);break;
    case "swapMR":u.r.MN-=2;gain(u,"MR",2);break;case "atalaya":if(v)draw(u,1);peekTile(u,v?"N3":null);break;case "duel":duel(u,ps.find(x=>x.id===v));break;
    case "fa":key(u,"fa:"+t.id);collect(u,"FA",1);break;case "fissureFA":drop(u,2);key(u,"fa:"+t.id);collect(u,"FA",1);break;
    case "crystalDraw":collect(u,"MR",2);draw(u,2,1);break;case "forgeFA":loseCommons(u,2);u.hits.add("forjaFA");collect(u,"FA",1);break;
    case "legend":legend(u,false,null);break;case "sintonizar":u.hits.add("sintonizar");keepDraw(u,3,1);break;
   }
  }
  function move(u,i,ordinary){const from=u.pos;if(!rev.has(i)||!adj[from].includes(i)||ps.some(v=>v!==u&&v.pos===i))throw Error("illegal move");u.pos=i;if(ordinary)arrivalPower(u,false);else stats.freeMoves++;stats.moves++;u.moves++;u.recentMoves.push(i);if(u.recentMoves.length>6)u.recentMoves.shift();
   if(beasts.has(i)&&!retry(u,i,from))return;
   entry(u,i);markMove(u,i,from,ordinary);
   if(ordinary&&["N2","N3","L"].includes(getLevel(u))&&u.hand.includes("R-23")&&u.skill!=="new"){removeR(u,"R-23",false);draw(u,2,1);discard.push("R-23")}
   optionalStep(u,false);
  }
  function explore(u,i){const origin=u.pos;if(rev.has(i)||!adj[origin].includes(i)||u.explored)throw Error("illegal explore");u.explored=true;rev.add(i);u.pos=i;u.arrived=true;u.stepFromN1=false;u.moveLevels=[];stats.reveals++;u.explores++;arrivalPower(u,true);
   const t=tc[tiles[i]],level=t.level;if(t.id==="L-01"&&stats.firstReveal===null)stats.firstReveal=round;
   firstArrival(u,i,true);if(t.id==="L-01"){if(!legendDead&&u.book===3&&u.r.FA&&(u.style==="ancestral"||combatEstimate(u,3)))legend(u,true,origin)}
   else{let o=options(u,t,true).sort((a,b)=>b.score-a.score)[0];effect(u,o,true,origin);if(u.pos===i&&u.tr===7&&!u.seenLevels.has(level)&&["N1","N2","N3"].includes(level)){u.seenLevels.add(level);gain(u,bestNeed(u),1)}}
   if(u.tr===1&&level!=="N1"&&!u.used.has("alderHigh")){key(u,"alderHigh");gain(u,bestNeed(u),1)}
   if(u.tr===1&&key(u,"alderA"))draw(u,2,1);
   if(u.book>=2&&["N2","N3","L"].includes(level))u.ev.exploreHighWithBook=true;
   missionCheck(u,{explore:level});if(u.pos===i)optionalStep(u,true);
  }
  function optionalStep(u,exploring){
   if(u.skill==="new")return;
   // Choose a legal revealed free neighbor only; never look at a hidden face. Deliberately decline mandatory-combat paths here.
   const candidates=adj[u.pos].filter(i=>free(i,u));if(!candidates.length)return;
   const value=i=>{const t=tc[tiles[i]],l=t.level;let v=0;
     if(u.actions>0&&!u.explored&&adj[i].some(j=>!rev.has(j)))v+=4;
     if(u.actions>0){for(const k of common)if(t.use.includes("2 "+k))v+=resourceNeed(u,k)*1.5;
       if(u.style==="hunter"&&/Combate/.test(t.use))v+=3;
       if(t.use.includes("Vínculo guiado")&&u.ks.length<(u.book===1?2:3))v+=4;}
     if(l==="N3"&&u.style==="ancestral")v+=3;
     if(t.id==="L-01"&&!legendDead&&(u.book>=2||!u.sintonia))v+=5;
     if(!u.entered.has(i)&&u.entryCount<2&&i!==u.startTurn)v+=1.5;
     return v;
   };
   let best=candidates.sort((a,b)=>value(b)-value(a))[0];
   if(value(best)<value(u.pos)+1)return;
   let source=null;
   if(has(u,"EQ-24")&&!u.used.has("cuerda"))source="cuerda";
   else if(has(u,"EQ-20")&&["N2","N3","L"].includes(getLevel(u))&&!u.used.has("botas"))source="botas";
   else if(!exploring&&u.tr===7&&!u.used.has("sairaA"))source="sairaA";
   else if(exploring&&u.hand.includes("R-28"))source="R-28";
   else if(!exploring&&u.hand.includes("R-24"))source="R-24";
   if(!source)return;
   if(source.startsWith("R-")){removeR(u,source,false);discard.push(source)}else key(u,source);
   move(u,best,false);if(source==="R-24"&&["N2","N3","L"].includes(getLevel(u)))draw(u,1);
  }
  function paths(u){let q=[{i:u.pos,path:[]}],seen=new Set([u.pos]);for(let j=0;j<q.length;j++)for(const i of adj[q[j].i])if(!seen.has(i)&&free(i,u)){seen.add(i);q.push({i,path:[...q[j].path,i]})}return q}
  function selectPlan(u){
   const policy=u.style,t=tc[tiles[u.pos]],level=t.level,a=[],push=(type,v,score)=>a.push({type,v,score});
   if(canBook(u))push("book",null,12+(u.skill!=="new"&&u.book===1&&(u.style==="binder"||u.tr===2)?5:0));
   if(u.tr===4&&!u.used.has("naraA")){let e=craftCandidates(u,["B",...(["N2","N3"].includes(level)?["A"]:[])])[0];if(e)push("naraCraft",e,9+eqValue[e]*.5)}
   if(!u.called&&["N1","N2","N3"].includes(level)&&decks[level].length&&u.actions>=(u.tr===2?1:2)&&(u.ks.length<(u.book===1?2:3)||policy==="ancestral"&&level==="N3"&&!u.ks.some(k=>cr[k].level==="N3")))push("call",level,(level==="N2"?9:level==="N3"?9.5:6.4+(u.tr===2?3:0))+(policy==="ancestral"?(level==="N3"?4:u.book<3?-2:0):0)+(u.style==="binder"?5:0));
   let choicesLocal=options(u,t,false).sort((a,b)=>b.score-a.score);if(choicesLocal.length)push("use",choicesLocal[0],choicesLocal[0].score);
   const ds=canPvp(u);if(ds.length&&(u.tr===3||u.style==="duelist"))push("duel",ds.sort((a,b)=>Math.max(...a.ks.map(k=>cr[k].p))-Math.max(...b.ks.map(k=>cr[k].p)))[0].id,10.5+(u.style==="duelist"?4:0));
   const routes=paths(u);
   if(u.skill!=="new"){
    for(const route of routes){if(!route.path.length)continue;const tt=tc[tiles[route.i]];let value=0;
     for(const k of common)if(tt.use.includes("2 "+k))value=Math.max(value,5+resourceNeed(u,k)*2.8);
     const workshop=tt.id==="N3-02"?["B","A","AN"]:["N2-05","N2-09"].includes(tt.id)?["B","A"]:["N1-04","N1-15"].includes(tt.id)?["B"]:[];
     if(workshop.length&&u.eq.length<3&&craftCandidates(u,workshop).length)value=Math.max(value,11+(u.style==="forge"?5:0));
     if(tt.use.includes("Vínculo guiado")&&u.ks.length<(u.book===1?2:3))value=Math.max(value,11+(u.style==="binder"?5:0));
     if(/Combate/.test(tt.use)){const k=tt.level==="N1"?0:tt.level==="N2"?1:2;if(combatEstimate(u,k))value=Math.max(value,8+(u.style==="hunter"?4:0)+(u.book>=2?2:0)+(round>=8?3:0));}
     if(u.style==="duelist"&&ps.some(v=>v!==u&&dist(xy[route.i],xy[v.pos])===1&&(u.tr===3&&v.pl>=u.pl||["N2-04","N3-01"].includes(tt.id))))value=Math.max(value,13);
     if(value)push("move",route.path[0],value-route.path.length*(u.skill==="expert"?1.2:2.2));
    }
   }
   if(policy==="ancestral"){
     for(const route of routes){if(!route.path.length)continue;let tt=tc[tiles[route.i]],s=0;
      if(u.book<3&&u.r.MR<bookCost(u).MR&&tt.use.includes("2 MR"))s=13;
      if(u.book<3&&u.r.EK<bookCost(u).EK&&tt.use.includes("2 EK"))s=Math.max(s,13);
      if(u.book>=2&&u.r.FA<2&&(["N3-03","N3-06"].includes(tt.id)||tt.id==="N3-02"&&!u.hits.has("forjaFA")))s=Math.max(s,14);
      if(!legendDead&&tt.id==="L-01"&&(u.book===3&&u.r.FA||u.book>=2&&!u.sintonia))s=Math.max(s,18);
      if(u.book===3&&!u.ks.some(k=>cr[k].level==="N3")&&tt.id==="N3-05")s=Math.max(s,16);
      if(u.book===3&&u.hand.filter(x=>supportedO.has(x)).length<2&&tt.use.includes("Roba 2"))s=Math.max(s,13);
      if(s)push("move",route.path[0],s-route.path.length*1.5);
     }
   }
   // Plan without reading hidden tile identities. Bias explorers and early turns toward uncharted inner levels.
   for(const route of routes){for(const j of adj[route.i]){
     if(rev.has(j)||u.explored)continue;
     const spatial=xy[j].zone==="L"?"N3":xy[j].zone,rad=dist(xy[j],xy[center]),near=route.path.length===0;
     let value=7.5+(u.style==="explorer"?3:0)+(u.tr===1?1.5:0)+(u.tr===7?0.8:0)+(round<=3?1:0)+(rad<=1?1.6:rad===2?0.8:0)-(route.path.length*1.9);
     if(!mixed&&j===center)value+=1.6;if(mixed&&inner.includes(j)&&stats.firstReveal===null)value+=1.2;
     if(u.known.get(j)==="L-01")value+=u.book>=2?3:1;
     if(near)push("explore",j,value);else push("move",route.path[0],value);
   }}
   // If an adjacent revealed blocked tile is available, it can be challenged as a single Mover.
   for(const j of adj[u.pos])if(rev.has(j)&&!ps.some(v=>v!==u&&v.pos===j)){
    if(beasts.has(j)){if(combatEstimate(u,cat(beasts.get(j))))push("move",j,6.5+(u.tr===6?2:0));continue}
    const tt=tc[tiles[j]];let value=1.0; // revisit a revealed resource tile based on its public use options next turn
    if(tt.use.includes("2 MR")&&u.r.MR<3)value+=4;
    if(tt.use.includes("2 EK")&&u.r.EK<4)value+=4;
    if(tt.use.includes("Vínculo guiado")&&u.ks.length<(u.book===1?2:3))value+=5;
    if(tt.id==="L-01"&&!legendDead&&!u.sintonia)value+=5+(u.book>=2?2:0);
    if(tt.id==="L-01"&&!legendDead&&u.book===3&&u.r.FA)value+=9;
    if(tt.id==="N3-02"&&u.r.FA<2&&!u.hits.has("forjaFA"))value+=5;
    if(u.tr===3&&ps.some(v=>v!==u&&v.pl>=u.pl&&dist(xy[j],xy[v.pos])===1))value+=3;
    push("move",j,value)
   }
   // Move toward known sanctuary for progressed players using only revealed traversable paths.
   if(rev.has(sanctuary)&&!legendDead&&(u.book>=2||u.r.FA===0)&&!u.sintonia||rev.has(sanctuary)&&!legendDead&&u.book===3&&u.r.FA){
    let route=routes.find(x=>x.i===sanctuary);if(route?.path.length)push("move",route.path[0],8.8-route.path.length*.5+(u.book===3?3:0))
   }
   for(const x of a){if(x.type==="move"){const repeat=u.recentMoves.filter(i=>i===x.v).length;x.score-=repeat*(u.skill==="expert"?2.4:1.4);}if(x.type==="use"&&x.v.type==="fight"&&round>=8)x.score+=u.skill==="expert"?5:2;if(x.type==="use"&&x.v.type==="collect"&&u.r[x.v.v]>=8)x.score-=6;}if(u.skill==="new"){for(const x of a)x.score+=(policyR()-.5)*5;}else if(u.skill==="semi"){for(const x of a)x.score+=(policyR()-.5)*1.5;}return a.sort((a,b)=>b.score-a.score||String(a.v).localeCompare(String(b.v)))[0];
  }
  for(let i=0;i<n;i++){
   let cand=decks.I.splice(0,3),id=cohort==="new"?cand[Math.floor(policyR()*cand.length)]:cand.sort((a,b)=>cr[b].p-cr[a].p)[0];decks.I.push(...cand.filter(x=>x!==id));
   let tr=trainers[i],skill=cohort==="mixed"?["new","semi","expert"][(i+seed)%3]:cohort,style=skill==="new"?["balanced","explorer","duelist","hunter","forge","binder","ancestral"][(seed+i)%7]:((seed+i)%3===0?["balanced","explorer","duelist","hunter","forge","binder","ancestral"][(seed+i)%7]:["","explorer","binder","duelist","forge","balanced","hunter","explorer","ancestral"][tr]),u={id:i+1,tr,skill,style,mission:["","A","L","D","N","M","K","S","O"][tr]+(skill==="new"?1:1+((seed+i)%2)),missionDone:false,pos:startIds[order[i]],start:startIds[order[i]],r:{MN:2,MR:1,EK:1,FA:0},hand:[],ks:[id],active:id,eq:[],book:1,book2:null,book3:null,pl:0,sources:{},ops:0,hits:new Set(),used:new Set(),linkedRound:{},known:new Map(),seenLevels:new Set(),ev:{},changed:0,aff:[0,0,0],combats:0,craft:0,bindWins:0,pve:0,pveWins:0,pvpAttack:0,pvpDefense:0,pvpWins:0,aAttempts:0,explores:0,moves:0,orynPL:0,defenseClaim:false,sintonia:false};
   draw(u,5);if(u.skill!=="new"&&u.hand.filter(k=>supportedO.has(k)).length===0){discard.push(...u.hand.splice(0));draw(u,4)}if(tr===3||tr===8)draw(u,1);if(tr===5)draw(u,1,1);u.initial=id;u.recentMoves=[];ps.push(u);
  }
  const startPlayer=Math.floor(policyR()*n);
  function assertState(){
   if(new Set(ps.map(u=>u.pos)).size!==ps.length)throw Error("players overlap");
   for(const u of ps){if(sum(u.sources)!==u.pl||!rev.has(u.pos)||beasts.has(u.pos)||u.ks.length>(u.book===1?2:3)||u.eq.length>3||rkeys.some(k=>u.r[k]<0)||!u.ks.includes(u.active))throw Error("state invalid player "+u.id+" "+JSON.stringify({round,pos:u.pos,blocked:beasts.has(u.pos),book:u.book,ks:u.ks,active:u.active,resources:u.r,pl:u.pl,sources:u.sources,equipment:u.eq}))}
   const allR=[...decks.R,...discard,...ps.flatMap(u=>u.hand)];if(allR.length!==41||new Set(allR).size!==41)throw Error("resonance conservation "+allR.length);
   const allK=[...decks.I,...decks.N1,...decks.N2,...decks.N3,...ps.flatMap(u=>u.ks)];if(allK.length!==28||new Set(allK).size!==28)throw Error("karmany conservation");
   const allE=[...Object.values(eqd).flat(),...Object.values(edisc).flat(),...Object.values(market).filter(Boolean),...ps.flatMap(u=>u.eq)];if(allE.length!==37||new Set(allE).size!==37)throw Error("equip conservation "+allE.length);
   const allB=[...bd.flat(),...dead.flat(),...beasts.values()];if(allB.length!==24||new Set(allB).size!==24)throw Error("beast conservation");
  }
  for(round=1;round<=rounds;round++){
   for(const u of ps){u.used.clear();u.called=false;u.attacked=false;u.sairaP=0}
   for(let j=0;j<n;j++){
    let u=ps[(startPlayer+round-1+j)%n];turn=u;u.actions=2;u.explored=false;u.guided=false;u.craftedTile=false;u.entered=new Set();u.entryCount=0;u.startTurn=u.pos;u.ev={};u.moveLevels=[];u.stepFromN1=false;u.arrived=false;u.combatTurn=false;u.staff=0;u.zephyr=0;u.entryP=null;
    // Choose an active proactively only from public state before actions. Affinity choice happens before commitment.
    setActive(u,[...u.ks].sort((a,b)=>cr[b].p-cr[a].p)[0]);
    let safety=0;while(u.actions>0){
     if(++safety>4)throw Error("loop");
     let plan=selectPlan(u);if(!plan){stats.emptyActions+=u.actions;stats.blockedNoAction++;u.actions=0;break}
     if(plan.type==="call"){if(!bind(u,plan.v,false)){stats.emptyActions+=u.actions;u.actions=0;}assertState();continue}
     u.actions--;stats.actions++;
     if(plan.type==="book")book(u);else if(plan.type==="naraCraft"){key(u,"naraA");craft(u,plan.v)}else if(plan.type==="duel")duel(u,ps.find(x=>x.id===plan.v));else if(plan.type==="use")effect(u,plan.v,false);else if(plan.type==="move")move(u,plan.v,true);else if(plan.type==="explore")explore(u,plan.v);
     if(!u.ks.includes(u.active))setActive(u,u.ks[0]);missionCheck(u);assertState();
    }
    if(u.active==="K-25"&&u.explored&&!u.combatTurn)draw(u,1);if(has(u,"EQ-30")&&!u.combatTurn)draw(u,1);
    if(u.ks.length>=2&&u.hand.includes("R-34")){removeR(u,"R-34");draw(u,2,1)}
    drop(u,Math.max(0,u.hand.length-(has(u,"EQ-22")?7:5)));missionCheck(u,{end:true});opCheck(u);u.defenseClaim=false;u.staff=0;u.zephyr=0;u.entryP=null;u.arrived=false;assertState();
   }
   if(rounds===40&&ps.some(u=>u.pl>=25))break;if(round<rounds)for(const k of ["B","A","AN"])renew(k);
  }
  stats.players=ps.map(u=>({id:u.id,tr:u.tr,skill:u.skill,style:u.style,initial:u.initial||null,finalK:u.ks,finalEq:u.eq,start:u.start,pl:u.pl,sources:u.sources,book:u.book,book2:u.book2,book3:u.book3,linked:u.ks.length,diversity:new Set(u.ks.map(k=>cr[k].el)).size,eq:u.eq.length,crafted:u.craft,mission:u.mission,missionDone:u.missionDone,ops:u.ops,resources:u.r,hand:u.hand.length,changes:u.changed,affinity:u.aff,pve:u.pve,pveWins:u.pveWins,pvpAttack:u.pvpAttack,pvpDefense:u.pvpDefense,pvpWins:u.pvpWins,explores:u.explores,moves:u.moves,aAttempts:u.aAttempts,dist:dist(xy[u.start],xy[sanctuary])}));
  const ranking=[...ps].sort((a,b)=>b.pl-a.pl||b.ops-a.ops||Number(b.missionDone)-Number(a.missionDone)||b.book-a.book||b.ks.length-a.ks.length||sum(b.r)-sum(a.r));
  const top=ranking[0];stats.winners=ranking.filter(u=>u.pl===top.pl&&u.ops===top.ops&&u.missionDone===top.missionDone&&u.book===top.book&&u.ks.length===top.ks.length&&sum(u.r)===sum(top.r)).map(u=>u.id);
  stats.actualRounds=Math.min(round,rounds);stats.censored=rounds===40&&top.pl<25;stats.winnerPL=top.pl;stats.spread=top.pl-Math.min(...ps.map(u=>u.pl));stats.sanctuaryPos=[xy[sanctuary].q,xy[sanctuary].r];stats.finalRevealed=rev.size;return stats;
 }
 const all=[],errors=[];
 for(const cohort of ["new","semi","expert","mixed"])for(const n of [2,3,4])for(const rounds of [8,9,40])for(let j=0;j<12;j++){let seed=28001+n*100+j;try{all.push(match(seed,n,true,rounds,cohort))}catch(e){errors.push({seed,n,cohort,rounds,error:String(e)})}}
 const mean=a=>a.length?a.reduce((s,x)=>s+x,0)/a.length:null;
 function aggregate(a){let pl=a.flatMap(g=>g.players),source={};for(const x of pl)for(const [k,v] of Object.entries(x.sources))source[k]=(source[k]||0)+v;
  return {matches:a.length,players:pl.length,meanPL:mean(pl.map(x=>x.pl)),winnerPL:mean(a.map(x=>x.winnerPL)),spread:mean(a.map(x=>x.spread)),discoverRate:mean(a.map(x=>Number(x.firstReveal!==null))),discoverRound:mean(a.filter(x=>x.firstReveal!==null).map(x=>x.firstReveal)),attemptRate:mean(a.map(x=>Number(x.attempts>0))),victoryRate:mean(a.map(x=>Number(x.defeated!==null))),attempts:mean(a.map(x=>x.attempts)),victoryRound:mean(a.filter(x=>x.winRound!==null).map(x=>x.winRound)),book2:mean(pl.map(x=>Number(x.book>=2))),book3:mean(pl.map(x=>Number(x.book>=3))),linked:mean(pl.map(x=>x.linked)),diversity:mean(pl.map(x=>x.diversity)),equipment:mean(pl.map(x=>x.eq)),missionRate:mean(pl.map(x=>Number(x.missionDone))),pvpPerMatch:mean(a.map(x=>x.pvp)),pvePerMatch:mean(a.map(x=>x.pve)),pveWin:a.reduce((s,x)=>s+x.pveWins,0)/Math.max(1,a.reduce((s,x)=>s+x.pve,0)),bindCombatWin:a.reduce((s,x)=>s+x.bindWins,0)/Math.max(1,a.reduce((s,x)=>s+x.bind,0)),bindAttempts:a.reduce((s,x)=>s+x.bind+x.paidBinds,0),paidBinds:a.reduce((s,x)=>s+x.paidBinds,0),totalRisks:a.reduce((s,x)=>s+x.risks,0),positiveRisk:a.reduce((s,x)=>s+x.positiveRisk,0),moves:mean(a.map(x=>x.moves)),explores:mean(a.map(x=>x.reveals)),actions:mean(a.map(x=>x.actions)),emptyActions:a.reduce((s,x)=>s+x.emptyActions,0),changed:mean(pl.map(x=>x.changes)),affinity:[0,1,2].map(i=>a.reduce((s,x)=>s+x.affinity[i],0)),craft:[0,1,2].map(i=>a.reduce((s,x)=>s+x.marketCraft[i],0)),sources:Object.fromEntries(Object.entries(source).map(([k,v])=>[k,v/pl.length])),trainers:Array.from({length:8},(_,i)=>{const p=pl.filter(x=>x.tr===i+1);return {id:i+1,n:p.length,pl:mean(p.map(x=>x.pl)),mission:mean(p.map(x=>Number(x.missionDone))),pvp:mean(p.map(x=>x.pvpAttack)),linked:mean(p.map(x=>x.linked)),eq:mean(p.map(x=>x.eq))}})}
 }
 return {scope:"Restricted reference model, not full canonical engine. Profiles are heuristic proxies, not actual humans; race censored at 40 rounds.",errors,completed:all.filter(x=>!x.censored).length,censored:all.filter(x=>x.censored).length,executed:all.length,aggregate:aggregate(all.filter(x=>!x.censored)),runs:all};
}
console.log(JSON.stringify(experiment(data),null,2));
