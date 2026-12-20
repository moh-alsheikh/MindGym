const fs=require('fs'),vm=require('vm'),assert=require('assert');
let source=fs.readFileSync(process.argv[2]||'dist/MindGym.html','utf8').split('<script>')[1].split('</script>')[0];
class Node{
 constructor(tag='div'){this.tagName=tag;this.children=[];this.parent=null;this.style={};this.dataset={};this.attrs={};this.className='';this.textContent='';this._html='';this.disabled=false;this.value='';this.classList={add:c=>{if(!this.className.split(' ').includes(c))this.className+=' '+c},remove:c=>{this.className=this.className.split(' ').filter(x=>x!==c).join(' ')},toggle:(c,f)=>{if(f===undefined)f=!this.className.split(' ').includes(c);f?this.classList.add(c):this.classList.remove(c)}}}
 set innerHTML(v){this._html=v;this.children=[]}get innerHTML(){return this._html}
 appendChild(n){this.children.push(n);n.parent=this;return n}
 setAttribute(k,v){this.attrs[k]=v}
 remove(){if(this.parent)this.parent.children=this.parent.children.filter(x=>x!==this)}
 focus(){}
 click(){if(!this.disabled&&this.onclick)this.onclick()}
 querySelectorAll(sel){let tags=sel.split(',');let out=[];for(let ch of this.children){if(tags.includes(ch.tagName))out.push(ch);out=out.concat(ch.querySelectorAll(sel))}return out}
}
const ids={};for(let id of ['view','notice','nav','footer','lang','theme'])ids[id]=new Node();
let storage={},pending=new Map(),serial=0,context={document:{getElementById:id=>ids[id],createElement:t=>new Node(t),documentElement:new Node('html'),body:new Node('body')},localStorage:{getItem:k=>storage[k]||null,setItem:(k,v)=>storage[k]=v},setTimeout:(f,ms)=>{pending.set(++serial,f);return serial},clearTimeout:id=>pending.delete(id),performance:{now:()=>Date.now()},console,Date,Blob,URL};context.window=context;
source=source.replace("render();\n})();","window.__test={start,next,finish,result,daily,navigate,validate,getSession:()=>s,getDB:()=>db,root,day,save};render();\n})();");
vm.createContext(context);vm.runInContext(source,context);
let test=context.__test;assert(test,'Test hooks did not load');
function scan(n,f){let out=[];if(f(n))out.push(n);for(let child of n.children)out.push(...scan(child,f));return out}
function buttons(){return scan(test.root,n=>n.tagName==='button'&&!n.disabled)}
function clickText(re){let b=buttons().find(x=>re.test(x.textContent));assert(b,'button missing '+re);b.click()}
function flush(){for(let [id,fn] of [...pending]){pending.delete(id);fn()}}
function playRound(id){
 if(id===0){clickText(/Ready|جاهز/);clickText(/Check|تحقق/)}
 else if(id===1||id===4){clickText(/Ready|جاهز/);clickText(/Check|تحقق/)}
 else if(id===3||id===5){clickText(/Ready|جاهز/);clickText(/Check|تحقق/)}
 else if(id===2){
  let cards=scan(test.root,n=>n.className.split(' ').includes('cell')),remaining=new Set(cards.map((_,i)=>i)),known=new Map(),guard=0;
  while(remaining.size){assert(++guard<300,'Matching pairs did not complete');let indices=[...remaining];let i=indices.find(i=>known.has(i)&&indices.some(j=>i!==j&&known.get(j)===known.get(i)));if(i===undefined)i=indices.find(i=>!known.has(i));if(i===undefined)i=indices[0];cards[i].click();known.set(i,cards[i].textContent);let j=indices.find(j=>j!==i&&known.get(j)===known.get(i));if(j===undefined)j=indices.find(j=>j!==i&&!known.has(j));if(j===undefined)j=indices.find(j=>j!==i);cards[j].click();known.set(j,cards[j].textContent);if(known.get(i)===known.get(j)){remaining.delete(i);remaining.delete(j)}else flush()}
 }
 else if(id===6||id===7||id===11){scan(test.root,n=>n.className==='cell')[0].click()}
 else if(id===19){flush();clickText(/TAP NOW|اضغط الآن/)}
 else {let options=scan(test.root,n=>n.className==='options')[0];assert(options&&options.children.length>=2,'No choices for '+id);options.children[0].click()}
 assert(test.getSession().locked,'round did not lock: '+id);clickText(/Continue|متابعة/)
}
let count=0,rounds=0;
for(let ar of [false,true]){test.getDB().ar=ar;test.getDB().rounds=5;for(let level=1;level<=8;level++){test.getDB().difficulty=level;for(let g=0;g<36;g++){test.start(g,false);for(let r=0;r<5;r++){playRound(g);rounds++}assert(!test.getSession());let h=test.getDB().hist.slice(-1)[0];assert(h.g===g&&h.level===level&&h.n===5&&h.score>=0&&h.score<=5);count++}}}
assert(JSON.parse(Object.values(storage)[0]).hist.length===count);
test.getDB().ar=false;test.getDB().daily={};for(let i=0;i<6;i++){test.daily();let g=test.getSession().g;for(let r=0;r<5;r++)playRound(g)}assert(test.getDB().daily[test.day()].length===6);
test.navigate('progress');test.navigate('settings');test.navigate('home');test.navigate('games');
assert(test.validate({hist:[{g:99,n:5,score:5,level:1,time:0}]}).hist.length===0);
console.log('PASS: '+count+' sessions / '+rounds+' rounds across 36 games, 2 languages, 8 difficulty levels.');
console.log('PASS: daily workout completion, JSON serialization, data filtering, navigation, timer-based reaction and matching interactions.');
console.log('Scope: Node.js mock DOM and mock storage; not a real browser, macOS WebKit or independent answer-verification test.');
