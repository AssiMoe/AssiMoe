AssiGarage.HTML = [==[<!DOCTYPE html><html><head><meta charset="utf-8"><style>
]==] .. AssiGarage.FontCSS .. [==[
*{margin:0;padding:0;box-sizing:border-box}
body{background:#181818;color:#969696;font:400 15px/1.4 Barlow,Arial,sans-serif;overflow:hidden;user-select:none;height:100vh;display:flex;flex-direction:column}
nav{display:flex;border-bottom:1px solid #303030;padding:0 20px;align-items:center}
nav button{background:none;border:0;border-bottom:3px solid transparent;color:inherit;padding:18px 0 15px;margin-right:28px;text-transform:uppercase;letter-spacing:1px;font:500 13px Barlow,Arial,sans-serif;cursor:pointer}
nav button.on{color:#fff;border-color:#da291c}
#money{margin-left:auto;margin-right:20px;color:#fff;font-size:18px}
#bar{display:flex;gap:10px;padding:14px 20px}
main{flex:1;overflow-y:auto;padding:0 20px 20px}
input,select{background:#181818;border:1px solid #666;color:#fff;padding:8px 10px;font:400 14px Barlow,Arial,sans-serif;min-width:0}
input:focus,select:focus{border-color:#fff;outline:0}
#bar input{flex:1}
.row{border-bottom:1px solid #303030;padding:14px 0}
.head{display:flex;justify-content:space-between;gap:12px;cursor:pointer}
.head b{color:#fff;font-weight:500;font-size:19px;display:block}
.head span{white-space:nowrap;color:#fff;font-size:17px}
.row.sel .head b{color:#da291c}
.acts{display:flex;flex-wrap:wrap;gap:8px;margin-top:12px;align-items:center}
.btn{background:none;border:1px solid #fff;color:#fff;padding:9px 16px;text-transform:uppercase;letter-spacing:1px;font:500 12px Barlow,Arial,sans-serif;cursor:pointer}
.btn:hover{background:#fff;color:#181818}
.btn.main{background:#da291c;border-color:#da291c;color:#fff}
.btn:focus-visible,nav button:focus-visible{outline:2px solid #f6e500}
label{display:flex;flex-direction:column;gap:4px;font-size:12px;text-transform:uppercase;letter-spacing:1px}
</style></head><body>
<nav id="nav"></nav><div id="bar"></div><main id="list"></main>
<script>
(function(){
var L={},S=null,A=null,tab='garage',sel=null,query='',cat='',started=false;
function t(k){return L[k]||k;}
function send(a,d){assi.send(a,JSON.stringify(d||{}));}
function el(tag,cls,text,parent){var e=document.createElement(tag);if(cls)e.className=cls;if(text!==undefined&&text!==null)e.textContent=text;if(parent)parent.appendChild(e);return e;}
function arr(x){var r=[],k;for(k in x)r.push(x[k]);return r;}
function btn(parent,text,fn,main){var b=el('button','btn'+(main?' main':''),text,parent);b.onclick=fn;return b;}
function sure(parent,text,fn){var b=btn(parent,text,function(){if(b.dataset.ok){fn();}else{b.dataset.ok=1;b.textContent=t('confirm');}});}
function input(parent,label,value){var w=el('label',null,label,parent),i=el('input',null,null,w);i.value=value===undefined||value===null?'':value;return i;}
function money(n){return S&&S.money?String(n).replace(/\B(?=(\d{3})+(?!\d))/g,'.')+' '+S.money.sign:'';}
function nav(){
    var n=document.getElementById('nav');n.innerHTML='';
    var tabs=[];if(S.dealer)tabs.push('dealer');tabs.push('garage');if(S.admin)tabs.push('admin','settings');
    tabs.forEach(function(k){var b=el('button',k===tab?'on':'',t(k==='admin'?'vehicles':k),n);b.onclick=function(){tab=k;sel=null;cat='';if((k==='admin'||k==='settings')&&!A)send('admin');draw();};});
    el('span',null,S.money?money(S.money.have):'',n).id='money';
    btn(n,t('close'),function(){send('close');});
}
function filters(items,extra){
    var bar=document.getElementById('bar');bar.innerHTML='';
    var s=el('input',null,null,bar);s.placeholder=t('search');s.value=query;s.oninput=function(){query=s.value;rows();};
    var c=el('select',null,null,bar),seen={};
    el('option',null,t('all'),c).value='';
    if(tab==='admin')el('option',null,t('offered'),c).value='*';
    items.forEach(function(i){if(!seen[i.cat]){seen[i.cat]=1;el('option',null,i.cat,c).value=i.cat;}});
    c.value=cat;c.onchange=function(){cat=c.value;rows();};
    if(extra)extra(bar);
}
function match(i){
    if(cat==='*'){if(!i.on)return false;}else if(cat&&i.cat!==cat)return false;
    return (i.name+' '+(i.key||'')+' '+(i.source||'')).toLowerCase().indexOf(query.toLowerCase())>=0;
}
function row(list,item,id,sub,right,acts){
    var r=el('div','row'+(sel===id?' sel':''),null,list),h=el('div','head',null,r),left=el('div',null,null,h);
    el('b',null,item.name,left);el('small',null,sub,left);el('span',null,right,h);
    h.onclick=function(){sel=sel===id?null:id;send('preview',{model:item.model||''});rows();};
    if(sel===id&&acts)acts(el('div','acts',null,r));
}
function rows(){
    var list=document.getElementById('list'),top=list.scrollTop,count=0;list.innerHTML='';
    if(tab==='dealer')arr(S.offers).filter(match).forEach(function(o){count++;row(list,o,o.key,o.cat,money(o.price),function(a){
        sure(a,t('buy'),function(){send('buy',{key:o.key});});});});
    if(tab==='garage')arr(S.cars).filter(match).forEach(function(c){count++;
        var status=t(c.destroyed?'destroyed':c.out?'out':'stored');
        row(list,c,c.id,(c.fav?'★ ':'')+c.cat+(c.duty?' · '+t('duty'):''),status,function(a){
            function go(action){return function(){send(action,{id:c.id});};}
            if(S.garage){
                if(c.destroyed)btn(a,t('repair'),go('repair'),true);
                else if(c.out){btn(a,t('park'),go('park'),true);sure(a,t('tow'),go('tow'));}
                else btn(a,t('spawn'),go('spawn'),true);
            }
            if(c.duty)return;
            btn(a,t('fav'),go('fav'));
            var n=el('input',null,null,a);n.value=c.name;n.maxLength=40;
            btn(a,t('rename'),function(){send('rename',{id:c.id,name:n.value});});
            var p=arr(S.players);
            if(p.length){
                var s=el('select',null,null,a);p.forEach(function(x){el('option',null,x.name,s).value=x.id;});
                btn(a,t('share'),function(){send('share',{id:c.id,player:s.value,give:true});});
                btn(a,t('unshare'),function(){send('share',{id:c.id,player:s.value,give:false});});
                if(S.garage)sure(a,t('give'),function(){send('give',{id:c.id,player:s.value});});
            }
            if(S.garage)sure(a,t('sell'),go('sell'));
        });});
    if(tab==='admin'&&A){var found=arr(A.rows).filter(match);found.sort(function(a,b){return (b.on?1:0)-(a.on?1:0)||a.name.localeCompare(b.name);});count=found.length;
        found.slice(0,200).forEach(function(v){row(list,v,v.key,v.source+' · '+v.cat+' · '+v.key,v.on?(v.duty?t('duty'):String(v.price)):'+',function(a){
            var name=input(a,t('name'),v.name),price=input(a,t('price'),v.price||0),c=input(a,t('category'),v.cat),jobs=input(a,t('jobs'),v.jobs),ranks=input(a,t('ranks'),v.ranks);
            var w=el('label',null,t('duty'),a),duty=el('input',null,null,w);duty.type='checkbox';duty.checked=!!v.duty;
            btn(a,t('save'),function(){send('vset',{key:v.key,name:name.value,price:price.value,cat:c.value,jobs:jobs.value,ranks:ranks.value,duty:duty.checked});},true);
            if(v.on)sure(a,t('remove'),function(){send('vdel',{key:v.key});});
        });});}
    if(tab!=='settings'&&!count)el('div','row',t('empty'),list);
    list.scrollTop=top;
}
function settings(){
    var bar=document.getElementById('bar'),list=document.getElementById('list');bar.innerHTML='';list.innerHTML='';
    if(!A)return;
    var fields={};
    Object.keys(A.settings).sort().forEach(function(k){fields[k]=input(el('div','row',null,list),t(k),A.settings[k]);});
    btn(el('div','acts',null,list),t('save'),function(){var d={},k;for(k in fields)d[k]=fields[k].value;send('settings',d);},true);
}
function draw(){
    if(!S)return;
    nav();
    if(tab==='settings'){settings();return;}
    var items=tab==='dealer'?arr(S.offers):tab==='garage'?arr(S.cars):A?arr(A.rows):[];
    filters(items,tab==='admin'?function(bar){
        var p=el('input',null,null,bar);p.placeholder=t('price');p.style.width='90px';p.style.flex='none';
        sure(bar,t('addall'),function(){send('vall',{price:p.value,keys:arr(A.rows).filter(match).filter(function(v){return !v.on;}).slice(0,200).map(function(v){return v.key;})});});
        var k=el('input',null,null,bar);k.placeholder=t('addclass');k.style.flex='none';
        btn(bar,t('add'),function(){if(k.value)send('vset',{key:'ent:'+k.value,price:p.value||0});});
    }:null);
    rows();
}
window.AG={
    init:function(d){L=d.lang;started=true;},
    state:function(d){S=d;if(d.tab)tab=d.tab;draw();},
    admin:function(d){A=d;if(tab==='admin'||tab==='settings')draw();}
};
var knock=setInterval(function(){if(started){clearInterval(knock);}else if(window.assi){send('ready');}},100);
document.onkeydown=function(e){if(e.keyCode===27)send('close');};
}());
</script></body></html>]==]
