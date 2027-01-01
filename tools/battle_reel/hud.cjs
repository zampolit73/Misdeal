// Misdeal battle film. Original vector overlay renderer. Hero art is sampled
// from squad_dossier_d413 and development_a1, without modifying those assets.
const {createCanvas, loadImage, Path2D, GlobalFonts, ImageData}=require('@napi-rs/canvas')
const fs=require('fs'), path=require('path')
const PI=Math.PI, TAU=2*PI, {min,max,cos,sin,pow,abs,round,floor}=Math
let ctx, art={}, cache={}, dpi=Number(process.env.SCALE||1.5), frame, st, t, arena, prep, mode, globalFrame
const dst=process.env.ART||'/tmp/battleart'
const W=1280,H=720,band=56
const lineGold='#b38554',ivory='#fbe6ba',shine='#ffda8c',stone='#cbb89c',pale='#fcf0d7'
const roles=['knight','ranger','mage']
const names=['Рыцарь','Следопыт','Маг']
const col=['#d94c3a','#73b68a','#b288e7'], baseCol=['#54201a','#183728','#342247']
const glyphs={defense:'Оборона',hunt:'Охота',assault:'Натиск'}
const roman=['I','II','III']
const geo=[[188,33,280,280],[177,12,280,280],[169,31,280,280]]
const stained=[[92,4,304,380],[499,55,304,380],[1021,4,304,380]]
const plans=[['defense','hunt','assault'],['hunt','defense','hunt'],['assault','defense']]
const labels=['Текущий интерфейс','Военный совет','Готический триптих','Театр волшебника','Витражи и медальоны']
const ids=['СЕЙЧАС','A','B','C','B+C']
const mix=(a,b,q)=>a+(b-a)*q
const sat=x=>max(0,min(1,x))
function ease(a,b,v){let f=sat((v-a)/(b-a));return f*f*(3-2*f)}
function save(x=0,y=0,a=1,r=0,k=1){ctx.save();ctx.translate(x,y);ctx.globalAlpha*=sat(a);if(r)ctx.rotate(r);if(k!=1)ctx.scale(k,k)}
function end(){ctx.restore()}
function stops(g,cols){cols.forEach((c,i)=>Array.isArray(c)?g.addColorStop(...c):g.addColorStop(i/(cols.length-1),c));return g}
function grad(x,y,u,v,...cols){return stops(ctx.createLinearGradient(x,y,u,v),cols)}
function vert(y,h,...cols){return grad(0,y,0,y+h,...cols)}
function metal(y,h){return vert(y,h,'#ffe1a1','#b18141','#604127','#edbd76','#754626','#d69e53')}
function box(x,y,w,h,c){ctx.fillStyle=c;ctx.fillRect(x,y,w,h)}
function ink(p,c,l,w=1){if(c){ctx.fillStyle=c;ctx.fill(p)}if(l&&w>0){ctx.lineWidth=w;ctx.strokeStyle=l;ctx.stroke(p)}}
function rect(x,y,w,h,cut=0){let p=new Path2D();p.moveTo(x+cut,y);p.lineTo(x+w-cut,y);p.lineTo(x+w,y+cut);p.lineTo(x+w,y+h-cut);p.lineTo(x+w-cut,y+h);p.lineTo(x+cut,y+h);p.lineTo(x,y+h-cut);p.lineTo(x,y+cut);p.closePath();return p}
function disc(x,y,r,c,l,w=1){let p=new Path2D();p.arc(x,y,r,0,TAU);ink(p,c,l,w)}
function arc(x,y,r,a,b,l,w){let p=new Path2D();p.arc(x,y,r,a,b);ink(p,null,l,w)}
function poly(a,c,l,w=1,close=true){let p=new Path2D();p.moveTo(a[0],a[1]);for(let i=2;i<a.length;i+=2)p.lineTo(a[i],a[i+1]);if(close)p.closePath();ink(p,c,l,w)}
function line(a,b,x,y,l,w=1){poly([a,b,x,y],null,l,w,false)}
function gem(x,y,r,c=shine,d=1){poly([x-r,y,x,y-r*d,x+r,y,x,y+r*d],c)}
function glow(x,y,r,c,k=1){save(x,y);ctx.scale(1,k);let g=stops(ctx.createRadialGradient(0,0,0,0,0,r),[c,c.slice(0,7)+'00']);box(-r,-r,r*2,r*2,g);end()}
function type(s,x,y,sz,c=ivory,a='center',weight='bold',mx=0,shadow=1){
  ctx.font=(weight?weight+' ':'')+sz+'px "Liberation Serif"';ctx.textAlign=a;ctx.textBaseline='middle'
  let f=mx?[s,x,y,mx]:[s,x,y]
  if(shadow){ctx.strokeStyle='#080709da';ctx.lineWidth=1.9*shadow;ctx.lineJoin='round';ctx.strokeText(...f)}
  ctx.fillStyle=c;ctx.fillText(...f)
}
function artAt(key,x,y,w,h){ctx.drawImage(art[key],x,y,w,h)}
function nine(key,x,y,w,h,d,cap){
  let a=art[key],xx=[0,cap,a.width-cap,a.width],yy=[0,cap,a.height-cap,a.height],tx=[x,x+d,x+w-d,x+w],ty=[y,y+d,y+h-d,y+h]
  for(let i=0;i<3;i++)for(let j=0;j<3;j++)ctx.drawImage(a,xx[i],yy[j],xx[i+1]-xx[i],yy[j+1]-yy[j],tx[i],ty[j],tx[i+1]-tx[i],ty[j+1]-ty[j])
}
function memo(key,w,h,draw){
 if(!cache[key]){
  let c=createCanvas(round(w*dpi),round(h*dpi)),o=ctx
  ctx=c.getContext('2d');ctx.scale(dpi,dpi);ctx.imageSmoothingEnabled=true;ctx.imageSmoothingQuality='high';draw();ctx=o;cache[key]=c
 }
 return cache[key]
}
function floret(x,y,r=6,c=shine){save(x,y);for(let i=0;i<4;i++){gem(r*.64,0,r*.58,c,.43);ctx.rotate(PI/2)}gem(0,0,r*.34,c);end()}
function leaf(x,y,w,dir){
 save(x,y);ctx.scale(dir,1)
 let g=grad(0,0,w,0,'#edbb70','#976330','#db984500')
 line(0,0,w,0,g,1)
 for(let j=0;j<3;j++)for(let k of [1,-1]){
  let q=4+j*9;poly([q,0,q+6,k*3,q+20,k*(7-j),q+8,k*1.5],g)
 }
 gem(2,0,3,'#e8b766');gem(48,0,2,'#a3773f');end()
}
function emblem(kind,x,y,r,c,alpha=1){
 save(x,y,alpha,0,r/10);ctx.lineCap='round';ctx.lineJoin='round'
 if(kind==='defense'){
  let p=new Path2D('M0 -9 L8 -6 L7 2 Q6 6 0 10 Q-6 6 -7 2 L-8 -6Z')
  ink(p,null,c,1.55);ink(new Path2D('M-5.8 -4.8 L-0.2 -6.8 V7.5 Q-5.8 3 -5.8 -4.8Z'),c)
  line(2,-3,5,-3,c,1.1);line(3.5,-5,3.5,0,c,1.1)
 }else if(kind==='assault'){
  for(let d of [-1,1]){save();ctx.scale(d,1);poly([-4,4,5,-7,9,-9,7,-5,-4,5],c);line(-7,2,-2,7,c,1.65);line(-4,4,-8,8,c,1.9);disc(-8,8,1.3,c);end()}
 }else if(kind==='hunt'){
  disc(0,0,7,null,c,1.35);disc(0,0,2.4,c);for(let j=0;j<4;j++){line(4.5,0,10,0,c,1.5);ctx.rotate(PI/2)}
 }else if(kind==='bell'){
  ink(new Path2D('M-8 5 H8 L6 2 L5 -4 Q0 -10 -5 -4 L-6 2Z'),null,c,1.55);disc(0,-8,1.6,c);disc(0,7.5,1.8,c);line(-3,-3,-4,1,c,1.3)
 }else{line(-5,0,5,0,c,1.5);line(0,-5,0,5,c,1.5)}
 end()
}
function coin(x,y,r,i,lit=false,turn=0){
 save(x,y,1,turn)
 if(lit)glow(0,0,r*1.7,'#ffaf324f')
 disc(0,1,r+1.4,'#080609')
 disc(0,0,r,metal(-r,2*r),lit?'#ffda7a':'#4b3524',1)
 disc(0,0,r-2.1,lit?vert(-r,r*2,'#8f4315','#321b10','#673316'):vert(-r,r*2,'#352824','#0c0a0b','#2d2218'),'#2b160b')
 disc(0,0,r-4,null,lit?'#f5bb5f':'#825633',.85)
 emblem(i,0,0,r*.57,lit?'#ffe9a0':'#dfbc83')
 end()
}
function pip(x,y,w,h,f,tail,hot,cold=false){
 ink(rect(x-1.5,y-1.5,w+3,h+3,h*.5),'#140d0b',metal(y,h),1.1)
 save();ctx.clip(rect(x,y,w,h,h*.45))
 box(x,y,w,h,'#211818');box(x,y,tail*w,h,'#ffcc73')
 box(x,y,f*w,h,cold?vert(y,h,'#7e2819','#fc7770','#a3372c'):vert(y,h,'#326652','#94e2bf','#3f917e','#2c5145'))
 if(hot>.02)box(x,y,w*f,h,'rgba(255,240,202,'+hot*.7+')')
 if(w>100)for(let i=1;i<4;i++)box(x+w*i/4,y,1,h,'#1209099f')
 end()
}
async function init(){
 for(let file of ['knight_thumb','mage_thumb','ranger_thumb','glass','paths','orders_frame','gilt_corner','ruby_crest','fight_button_game','selected_game','idle_game'])art[file]=await loadImage(path.join(dst,file+'.webp'))
 for(let v of ['Bold','Regular','Italic','BoldItalic']){let f='/usr/share/fonts/truetype/liberation/LiberationSerif-'+v+'.ttf';if(fs.existsSync(f))GlobalFonts.registerFromPath(f,'Liberation Serif')}
}


function portrait(i,window,x,y,w,h){
 if(window)ctx.drawImage(art.paths,...stained[i],x,y,w,h)
 else ctx.drawImage(art[roles[i]+'_thumb'],...geo[i],x,y,w,h)
}
function circlePortrait(i,isGlass,r){
 return memo('orb'+i+isGlass+r,2*r+24,2*r+24,()=>{
  save(r+12,r+12)
  disc(0,2,r+3,'#0b0809bf');disc(0,0,r+2,metal(-r,2*r),'#28170d',1.6)
  disc(0,0,r,'#110e0d','#ffdc98',1)
  disc(0,0,r-7,metal(-r,2*r))
  save();let a=r-9;ctx.beginPath();ctx.arc(0,0,a,0,TAU);ctx.clip()
  if(isGlass)portrait(i,true,-a,-a*1.12,a*2,a*2.5)
  else portrait(i,false,-a,-a,a*2,a*2)
  box(-r,-r,2*r,2*r,stops(ctx.createRadialGradient(0,0,r*.3,0,0,r),['#08060200','#0a0706aa']))
  end()
  for(let j=0;j<48;j++){let a=j*TAU/48;line(cos(a)*(r-.2),sin(a)*(r-.2),cos(a)*(r-2.1),sin(a)*(r-2.1),'#cd9450',.9)}
  for(let d of [-1,1]){gem(d*(r+2),0,5,'#201008');gem(d*(r+2),0,3,shine)}
  end()
 })
}
function ring(i,u,r,glass,bottom=true){
 let f=sat(u.hp/u.max),alive=u.live
 if(u.flash>0)glow(0,0,r+27,'#ff613d97')
 save(0,0,alive?1:.42)
 let c=circlePortrait(i,glass,r)
 let z=r+12;ctx.drawImage(c,-z,-z,2*z,2*z)
 if(u.flash>0)disc(0,0,r-8,'rgba(255,100,62,'+(u.flash*.43)+')')
 if(glass&&alive)glow(-9,-14,r*.8,col[i]+'48')
 if(alive){
  let a=-PI/2
  arc(0,0,r-4.5,a,a+TAU*max(f,u.tail),'#ffe2a4',4.3)
  arc(0,0,r-4.5,a,a+TAU*f,f<.29?'#ff7959':'#83d4b6',4.3)
  for(let j=0;j<4;j++){let a=PI*j/2;line((r-6.2)*cos(a),(r-6.2)*sin(a),(r-2)*cos(a),(r-2)*sin(a),'#211510',1.6)}
 }
 end()
 if(bottom&&alive)coin(0,r-1,14,u.tactic,true,u.turn)
 if(!alive){disc(0,0,r-5,'#0705075d');emblem('assault',0,0,r*.38,'#dfb796')}
}
function arch(x,y,w,h){
 let p=new Path2D()
 p.moveTo(x-w/2,y+h);p.lineTo(x-w/2,y+w*.65)
 p.bezierCurveTo(x-w/2,y+w*.34,x-w*.26,y+w*.17,x,y)
 p.bezierCurveTo(x+w*.26,y+w*.17,x+w/2,y+w*.34,x+w/2,y+w*.65)
 p.lineTo(x+w/2,y+h);p.closePath()
 return p
}
function windowPortrait(i){
 return memo('win'+i,152,184,()=>{
  save(76,8)
  for(let d of [-1,1]){
   save();ctx.scale(d,1)
   for(let j=0;j<2;j++){
    let a=57+j*7,top=26+j*18
    poly([a-5,163,a-4,top+12,a,top-13,a+4,top+12,a+5,163],grad(a-5,0,a+5,0,'#110d0b','#b0844e','#29190f','#785131','#100d0b'),'#2b190b',1)
    for(let y of [top+14,top+18,top+38,top+40,143,146,151])box(a-6,y,12,2,metal(y,2))
    gem(a,top-9,2.5,'#f9c672',1.9)
   }
   poly([0,1,45,20,49,11,52,27,60,31,60,104,0,104],'#1f150e','#996c37',1)
   floret(39,26,6,'#b78549')
   end()
  }
  ink(arch(0,0,110,163),'#0e0b09','#daaf72',1.1)
  ink(arch(0,3,105,158),metal(2,142),'#2e1c0f',1.5)
  ink(arch(0,7,98,150),'#150d09','#f2c582',1.1)
  ink(arch(0,10,92,144),'#251a16','#765539',1)
  save()
  ctx.clip(arch(0,10,91,144))
  portrait(i,true,-55,15,110,137.5)
  box(-48,6,96,147,grad(-47,0,47,0,'#070502c8','#170c0605','#0b050600','#10090908','#070503ce'))
  box(-46,10,92,143,vert(10,143,'#100505cb','#15060400','#09080704','#0a0401b9'))
  end()
  for(let d of [-1,1]){
   let x=d*51
   box(x-3,63,6,82,grad(x-3,0,x+3,0,'#160e09','#cca062','#28190f','#c08a43'))
   for(let y of [60,64,67,134,137,142])box(x-5,y,10,2,metal(y,2))
   gem(x,106,3,shine,2.6)
  }
  gem(0,5,6,'#dbb16d',1.85);gem(0,5,4,'#402715',1.85);gem(0,5,2,shine,1.85)
  ink(rect(-62,148,124,12,4),metal(145,15),'#281409',1)
  ink(rect(-64,156,128,9,3),metal(154,12),'#21160f',1)
  for(let j=-3;j<=3;j++)gem(j*15,154,2.5,'#281608')
  end()
 })
}
function activeWindow(i,u,x,y,k){
 save(x,y,1,0,k)
 glow(0,92,103,col[i]+'61')
 ctx.drawImage(windowPortrait(i),-76,-8,152,184)
 save();ctx.clip(arch(0,10,92,139))
 let f=sat(u.hp/u.max)
 box(-48,4,100,(1-f)*145,'#08060899')
 save(0,0,.77+.18*sin(t*2.8+i))
 ctx.globalCompositeOperation='screen'
 glow(10,105,60,col[i]+'4f')
 let a=(t*.26+i*.37)%1*280-140
 box(-53,5,110,146,grad(a-43,24,a+14,10,'#ffde9300','#ffda8926','#ffeebe00'))
 end()
 if(!u.live)box(-50,0,100,150,'#0b090984')
 if(u.flash>.01)box(-50,4,100,160,'rgba(255,120,73,'+u.flash*.54+')')
 if(f<.34){
   poly([-46,45,-15,70,-21,75,8,90,6,109,30,133],null,'#ffce92bd',1.2,false)
   poly([-16,70,-16,46,0,36],null,'#fbc987a0',1,false)
 }
 end()
 for(let n=0;n<7;n++){
   let h=(n*.617+t*.17)%1
   disc(-36+76*((n*17.1)%1)+sin(t*2+n)*4,142-88*h,1.1*sin(PI*h),'#ffd895bd')
 }
 end()
}
function shortOrders(i){
 return arena==='iron_wall'?['assault']:plans[i]
}
function targetLine(i,u){
 if(!u.live)return 'Выбыл из боя'
 let z=shortOrders(i)
 if(u.timer)return u.timer
 if(i===0&&z.length>1)return 'через 5 с'
 if(i===1&&z.length>1)return 'удар  ·  до 8 с'
 if(i===2&&z.length>1)return 'удар  ·  до 6 с'
 return 'до конца'
}
function captionTarget(i,u){
 if(!u.live)return 'Вне строя'
 if(frame.live&&u.foe)return u.foe
 if(arena==='iron_wall'||i===0)return 'Ближайший'
 return 'Поддержка'
}
function hpstr(u){return String(round(max(0,u.hp)*10)/10).replace('.',',')+' / '+Math.ceil(u.max)}
function orderChain(i,u,x,y,gap,rad,showAll=true){
 let z=shortOrders(i),n=showAll?3:z.length
 for(let j=0;j<n;j++){
  let dx=x+j*gap,active=j===u.step
  if(j){line(dx-gap+rad+1,y,dx-rad-1,y,'#956531',1.2);gem(dx-gap/2,y,2.8,lineGold)}
  save(dx,y,j>=z.length?.49:j<u.step?.46:1)
  if(j<z.length)coin(0,0,rad,z[j],active,active?u.turn:0)
  else{
    disc(0,0,rad-2,'#130e0d','#a07748',1)
    emblem('plus',0,0,rad*.6,stone)
  }
  end()
 }
}
function numberTag(i,u,x,y){
 let a=u.step
 if(!u.live)return
 ink(rect(x-10,y-10,20,20,4),'#160f0d','#80562e',1)
 type(roman[a],x,y+1,13,shine)
}
function bevel(x,y,w,h,fill,cs=8){
 ink(rect(x,y+3,w,h,cs),'#050405e0','#0d0805',3)
 ink(rect(x,y,w,h,cs),fill,metal(y,h),2)
 ink(rect(x+3,y+3,w-6,h-6,cs-2),null,'#301907',1.1)
 ink(rect(x+4,y+4,w-8,h-8,cs-2),null,'#a37742',.75)
}
function oak(i){
 return memo('oak'+i,412,145,()=>{
  bevel(4,4,401,135,'#2f1b12',10)
  save();ctx.clip(rect(8,8,393,127,7))
  box(8,8,393,127,vert(8,127,'#170e0a','#412b1b','#291913','#1f130e','#3b2419','#0d0807'))
  let rnd=901
  for(let j=0;j<310;j++){
   rnd=(rnd*109+41)%3677
   let a=rnd*.14-40,y=8+(j*137.27)%128
   let p=new Path2D();p.moveTo(a,y)
   p.bezierCurveTo(a+95,y+sin(j)*4,a+143,y+cos(j+2)*3,a+265,y-1)
   ink(p,null,j%2?'#08030552':'#d6a36216',(j%9)*.13+.3)
  }
  for(let y=37;y<135;y+=32){box(4,y,410,1.2,'#08040396');box(4,y+1.5,410,1,'#aa7b442f')}
  box(12,7,385,129,grad(12,0,397,0,'#130c0703','#10080486','#10080432','#090405b0'))
  end()
  for(let x of [13,396])for(let y of [14,129]){
    disc(x,y,4.5,'#0f0a08');disc(x,y-1,3.2,metal(y-4,6));line(x-2,y-1,x+2,y-1,'#27180d')
  }
  poly([23,4,120,4,120,113,71,135,23,113],grad(23,0,120,0,'#150a07',baseCol[i],'#100c08',baseCol[i],'#130c09'),'#8e613a',1)
  poly([27,4,27,110,71,130,116,110,116,4],null,'#c28c47',.8,false)
  for(let j=0;j<6;j++)line(32+j*15,6,32+j*15,110,'#ffddba0b',7)
  box(21,5,102,4,metal(4,5))
  return null
 })
}
function gothic(i){
 return memo('panel'+i,410,144,()=>{
  nine('orders_frame',2,2,404,138,23,36)
  save();ctx.clip(rect(8,9,393,124,7))
  let a=art.paths
  ctx.globalAlpha=.25;ctx.drawImage(a,i*482,0,477,374,5,4,405,134)
  ctx.globalAlpha=1
  box(6,4,401,131,grad(8,0,400,0,baseCol[i],baseCol[i]+'77','#0b0709e3','#0e0b0cdc',baseCol[i]+'72'))
  for(let n=0;n<8;n++)ink(arch(130+36*n,19,35,107),null,'#f8c27215',1.0)
  end()
  for(let n=0;n<2;n++){
    save(397,n?132:9);ctx.scale(-1,n?-1:1);artAt('gilt_corner',0,0,24,24);end()
  }
 })
}

function heater(i,u){
 let c=memo('heater'+i,116,130,()=>{
  save(58,4)
  let shape=new Path2D('M0 0 L49 6 L48 72 Q47 99 0 117 Q-47 99 -48 72 L-49 6 Z')
  ink(shape,'#281b13','#120a06',6)
  ink(shape,metal(0,105),'#c8a86b',1.6)
  save(0,4,1,0,.917)
  ink(shape,'#0c0805','#2a1d0c',4)
  save();ctx.clip(shape)
  portrait(i,false,-57,-4,114,120)
  box(-53,-1,106,120,vert(0,114,'#08030600','#08030600','#0a0604bd'))
  end()
  ink(shape,null,'#f4cc79',1.2)
  end()
  for(let s of [-1,1]){
   for(let j=0;j<5;j++){
    let x=s*(46.7-.22*j),y=11+j*15
    disc(x,y,1.45,'#1b130c');disc(x,y-.5,.91,'#ffe49e')
   }
  }
  end()
 })
 save(0,0,u.live?1:.36)
 ctx.drawImage(c,-58,-58,116,130)
 if(u.flash>0){save(0,0,u.flash);glow(0,0,53,'#ff662095');end()}
 end()
 if(!u.live)emblem('assault',0,0,18,'#cfb598')
}


// A and B use the same ordered data. Anchors stay fixed as the player moves into battle.
function plaque(i,u,glass,compactness=0){
 let f=sat(u.hp/u.max),start=!frame.live,live=u.live
 let x=16+i*418,shrink=compactness,y=glass?569:565
 let ap=mix(1,.84,shrink)
 save(x+205,y+136,1,0,ap)
 ctx.translate(-205,-136)
 if(glass)ctx.drawImage(gothic(i),0,0,410,144)
 else ctx.drawImage(oak(i),0,0,412,145)
 if(u.flash>0){
  save(0,0,u.flash)
  ink(rect(5,5,399,132,9),null,'#ffb25f',2)
  glow(126,70,160,'#e14e205a',.44)
  end()
 }
 if(!glass){
  save(71,61,1,0,.965);heater(i,u);end()
 }
 let startX=glass?151:133,w=glass?231:251
 let hpX=startX+w
 type(names[i],startX,29,24,live?pale:stone,'left','bold',126)
 type(hpstr(u),hpX,30,18,live?(f<.3?'#ff947a':ivory):'#e6987b','right','bold',93)
 pip(startX+2,48,w-4,7,f,u.tail,u.flash,f<=.3)
 let j=u.step,ls=shortOrders(i)
 let flash=1-ease(0,.7,u.change)
 if(flash>.001){save(0,0,flash);glow(startX+84,79,110,'#ffba3045',.26);end()}
 if(live){
  numberTag(i,u,startX+11,80)
  type(glyphs[u.tactic],startX+30,81,21,flash>.25?'#fff8c0':shine,'left','bold',90)
  type(targetLine(i,u),hpX,81,18,ivory,'right','',w-117)
  orderChain(i,u,startX+14,114,43,15.5)
  let label=captionTarget(i,u)
  type(label,hpX,115,16,stone,'right','italic',w-120)
 }else{
  emblem('defense',startX+16,89,14,lineGold)
  type('Выбыл из боя',startX+44,90,21,stone,'left','italic',171)
 }
 if(glass&&!(mode===4&&compactness>0))activeWindow(i,u,77,-26,1)
 end()
}
function medallion(i,u,blend=1){
 let a=blend,x=640+(i-1)*mix(392,320,a),y=mix(620,647,a),r=48
 let c=mode===4
 save(x,y)
 let alpha=1-a
 let w=mix(361,308,a),l=-w/2,h=mix(92,83,a)
 // wing behind the pendant
 let left=l+24,right=w/2
 glow(-8,8,225,'#060509ec',.34)
 let path1=[left,-h*.5,right-17,-h*.5,right,-h*.5+17,right-8,0,right,h*.5-17,right-17,h*.5,left,h*.5]
 poly(path1,grad(l,0,right,0,'#0d0b0cfb','#161316f2','#0b090ad4','#160e0e80'),'#a076414f',1)
 for(let s of [-1,1]){
   let v=h*.5*s
   let g=grad(left,0,right,0,'#ffdb90','#996737','#e6b56c','#d7a36430')
   line(left,v,right-16,v,g,1)
   line(left,v-s*3,right-26,v-s*3,g,.6)
   gem(right-16,v,2,lineGold,1.6)
   for(let j=0;j<3;j++){
    let x=left+10+j*6
    let r=mix(18,10,a)
    poly([x+6,v-s*5,x-r-j*3,v-s*(2+j*7),x+1,v-s*(9+j*5)],'#46311b','#a4783a',.65)
   }
 }
 let px=l+49
 if(mode!==4||frame.mix>.999){save(px,-2,1,0,1-a*.15);ring(i,u,r,c);end()}
 let start=l+109-a*10,rgt=right-23,space=rgt-start
 type(names[i],start,-14,23,u.live?pale:stone,'left','bold',space-80)
 type(hpstr(u),rgt,-13,17,u.live?(u.hp/u.max<.29?'#ffaf86':ivory):'#e7a28a','right','bold',79)
 line(start,1,rgt,1,'#795735',.9)
 if(u.live){
   type(glyphs[u.tactic],start,19,19,shine,'left','bold',88)
   type(targetLine(i,u),rgt,19,17,ivory,'right','',space-91)
 }else type('Выбыл из боя',start,18,19,stone,'left','italic')
 if(alpha>.01&&u.live){
  save(0,0,alpha)
  orderChain(i,u,start+15,67-a*7,43,15)
  type(captionTarget(i,u),rgt,67-a*6,16,stone,'right','italic',space-120)
  end()
 }
 end()
}
function hybrid(i,u,progress){
 let a=progress
 if(a<.001){plaque(i,u,true);return}
 if(a>.999){medallion(i,u,1);return}
 // The window frame closes, leaving its inlaid portrait on the pendant.
 let sx=93+i*418,sy=625,ex=640+(i-1)*320-105,ey=645
 let q=ease(.0,.96,a),out=1-ease(.1,.79,a),into=ease(.38,.97,a)
 if(out>.001){
   save(0,116*a,out)
   plaque(i,u,true,a)
   end()
 }
 if(into>0){
   save(0,(1-into)*70,into)
   medallion(i,u,1)
   end()
 }
 let x=mix(sx,ex,q),y=mix(sy,ey,q)-sin(PI*q)*31
 save(x,y)
 save(0,0,sin(PI*a));glow(0,0,111,'#d9ac504f');end()
 if(a<.6){save(0,0,1-ease(.3,.6,a));activeWindow(i,u,0,-81*(1-a*.64),1-.64*a);end()}
 save(0,0,ease(.25,.66,a),sin(PI*q)*.32,1-q*.15)
 ring(i,u,48,true)
 for(let j=0;j<8;j++){let ang=j*.785+a*1.37;floret(cos(ang)*(48+36*q),sin(ang)*(48+24*q),sin(PI*q)*3.6,shine)}
 end()
 end()
}
function deck(){
 let a=frame.mix
 let high=mode===3||mode===4?a:0
 box(0,496+high*45,W,224-high*45,vert(496+high*45,224-high*45,'#07040600','#09050877','#040304d6'))
 if(mode<3||mode===4&&high<.98){
  save(0,0,1-high)
  let g=grad(0,0,1280,0,'#94643800','#fbcc7c','#97683c','#fac582','#a0703200')
  line(6,710,1274,710,g,1)
  for(let x of [431,849]){
    line(x,596,x,680,vert(596,84,'#d9b26400','#e8c17a','#d9b26400'))
    floret(x,638,6,'#daae67')
  }
  end()
 }
 let heroes=frame.heroes
 heroes.forEach((u,i)=>{
   if(mode===1)plaque(i,u,false)
   if(mode===2){save(0,0);ctx.translate(640,704);ctx.scale(1-.065*a,1-.065*a);ctx.translate(-640,-704);plaque(i,u,true);end()}
   if(mode===3)medallion(i,u,a)
   if(mode===4)hybrid(i,u,a)
 })
}


function filigree(x,y,w){
 save(x,y)
 for(let d of [-1,1]){
  save();ctx.scale(d,1)
  let c=grad(0,0,w,0,'#edbe6f','#b58a4b','#ce994600')
  line(5,0,w,0,c,1)
  for(let j=0;j<3;j++)for(let q of [-1,1]){
    let l=6+j*10
    let p=new Path2D();p.moveTo(l,0);p.quadraticCurveTo(l+7,q*6,l+17,q*3)
    p.quadraticCurveTo(l+7,q*3,l+6,0);ink(p,c)
  }
  gem(55,0,3,'#ffd78a',.7);end()
 }
 gem(0,0,6,metal(-5,10),.86);gem(0,0,3,'#251203');end()
}
function top(){
 let a=frame.mix,isBell=arena==='grave_bell',interval=frame.phase==='interval'
 box(0,0,W,160,vert(0,160,'#060509ee','#08060a91','#06040927','#00000000'))
 let sy=mix(42,33,a)
 let title=isBell?'МОГИЛЬНЫЙ ЗВОН':'ЖЕЛЕЗНАЯ СТЕНА'
 let heading=mode===1?'#e6c893':ivory
 let tw=mix(191,146,a)
 for(let d of [-1,1])leaf(640+d*tw,sy,83,d)
 type(title,640,sy,mix(33,25,a),heading,'center','bold',tw*2-10)
 filigree(640,sy+mix(24,20,a),214)
 if(a<.98){
  save(0,-a*8,1-a)
  type(interval?'Первая волна отбита. Можно изменить приказы.':isBell?'Звонарь лечит нежить. «Охота» поможет добраться до него.':'Удержите строй до второй волны.',640,92,18,'#e6cdb0','center','italic',520)
  end()
 }
 let f=frame.phaseFrame
 if((frame.phase==='fight'||frame.phase==='wave2')&&f<75){
   save(0,4*ease(45,72,f),ease(0,14,f)*(1-ease(48,74,f)))
   type(isBell?'«Послушаем, по кому сегодня звонит колокол».':frame.phase==='fight'?'«Не обязательно ломать стену. Но обычно именно так и делаете».':'Вторая волна',640,81,18,'#e9d8bb','center','italic',533)
   end()
 }
 // A wax seal for the optional challenge, replaced with a wave marker at the gate.
 save(21,12)
 let gild=mode===3||mode===4
 let width=isBell?310:268
 if(!gild)ink(rect(2,5,width,66,9),'#110b0ab5','#ac814475',.9)
 else box(0,0,width,82,grad(0,0,width,0,'#120f0ed9','#100a069a','#100a0600'))
 for(let x of [19,53]){
  for(let y=-11;y<18;y+=6){ink(rect(x-1.8,y,3.6,6,1),null,'#af7e42',.8);line(x-2,y+1,x+2,y-1,'#6c482d',.8)}
 }
 save(36,38,1,.023*sin(t*2.4))
 poly([-17,6,-15,41,0,31,15,41,17,6],grad(-18,0,18,0,'#4d170d','#ab4125','#411008'),'#ad6a32',.6)
 disc(0,0,24,'#1a100a',metal(-23,46),2)
 disc(0,0,19,vert(-16,35,'#78301a','#29100c'),'#bc7a3f',1.4)
 emblem(isBell?'bell':'defense',0,0,12,shine);end()
 if(isBell){
   type('УСЛОВИЕ',74,25,14,'#ddb577','left')
   type('+15 золота',width-12,25,16,shine,'right')
   type('Звонарь должен пасть первым',74,50,17,pale,'left','',width-84)
 }else{
   type(interval?'ПЕРЕДЫШКА':'ВОЛНА '+roman[frame.wave-1]+' / II',76,26,19,shine,'left')
   let left=frame.units.filter(u=>u.team===1&&u.live).length
   type(interval?'Здоровье сохранено':'Врагов в строю   '+left,76,50,17,pale,'left','',178)
 }
 end()
 if(a<.99){
   let d=frame.toStart
   let hover=1-ease(0,18,d)
   save(1139,44-a*12,1-a,0,1-.06*ease(3,0,d))
   glow(0,0,146,'#920e0478',.38)
   artAt('fight_button_game',-124,-36,248,72)
   if(hover>.01){save(0,0,hover);glow(0,0,120,'#ffb750bd',.3);end()}
   type(interval?'НАЧАТЬ ВОЛНУ II':'НАЧАТЬ БОЙ',0,1,21,hover>.5?'#fff7b9':pale)
   end()
 }
 if(a>.02){
   save(1045,26-(1-a)*8,a)
   let x=0
   for(let [j,l] of ['1×','1,5×','2×'].entries()){
     let w=[61,74,61][j],selected=j===(frame.speed??0)
     ink(rect(x,0,w,34,6),!selected?'#0c0a0bba':vert(0,34,'#904011','#482008','#773910'),!selected?'#8b693b':'#e4b974',1.1)
     if(selected){ink(rect(x+3,3,w-6,28,4),null,'#dc9454a6',.8);gem(x+w/2,0,3,shine)}
     type(l,x+w/2,18,18,selected?shine:stone)
     x+=w+4
   }
   end()
 }
 let call=frame.phase==='intro'||frame.phase==='second'
 if(call){
  let alpha=ease(0,6,f)*(1-ease(14,23,f))
  save(640,207,alpha,0,.94+.06*ease(0,8,f))
  glow(0,0,277,'#07060af2',.35)
  leaf(-120,0,99,-1);leaf(120,0,99,1)
  type(frame.phase==='second'?'ВОЛНА II':'СХВАТКА',0,0,32,shine)
  end()
 }
}
function markUnits(){
 let all=frame.units.filter(u=>u.live)
 let bare=mode===3||mode===4&&frame.mix>.48
 for(let u of all){
  let i=roles.indexOf(u.role),p=u.tag
  if(!p)continue
  let x=p[0],y=p[1]
  if(u.team===0&&bare){
   let y0=u.y+45
   save(u.x,y0,.95)
   gem(0,1,7.4,'#130a0a');gem(0,0,6.2,'#ffe0a3');gem(0,0,4.5,col[i])
   end()
   continue
  }
  let wid=u.team?69:72
  let f=sat(u.hp/u.max)
  if(abs(x-u.x)>19||abs(y-u.y-u.height)>56){
   let h=u.y+u.height-25
   if(h>y+8 && abs(x-u.x)>14)line(x,y+3,mix(x,u.x,.72),min(y+48,h),'#e5c99566',1)
  }
  let hue=u.team?'#ff966b':'#a2eddd'
  save(x,y)
  if(!frame.live||u.role==='grave_bellkeeper'){
   let word=u.team?(u.role==='grave_bellkeeper'?'Звонарь':u.role==='crypt_guard'?'Часовой':u.name):names[i]
   if(!frame.live&&u.role==='skeleton'&&arena==='grave_bell')word='Скелет'
   if((u.team&&u.role!=='skeleton')||!u.team){
    type(word,0,-16,15,u.team?'#ffcf98':'#eff4e0','center','bold',107,1.65)
   }
  }
  if(u.flash>.05){save(0,0,u.flash);glow(0,0,69,'#ffac535a',.21);end()}
  ink(rect(-wid/2-2,-5,wid+4,10,3),'#0b0808ed','#100e0d',1.5)
  pip(-wid/2,-2.5,wid,5,f,u.tail,u.flash,u.team===1||f<.25)
  let L=-wid/2-4
  gem(L,0,6.6,'#0a0908',1.3);gem(L,0,5,metal(-6,12),1.32)
  gem(L,0,3.3,u.team?hue:col[i],1.26)
  if(u.role==='grave_bellkeeper')emblem('bell',wid/2+12,0,7,'#ffd38c')
  end()
 }
}
function ribbon(){
 let g=grad(0,0,W,0,'#110e0b','#211811','#100c0b','#0f0d0e')
 box(0,0,W,band,g)
 line(0,band-2,W,band-2,'#66452a')
 line(0,band-4,W,band-4,'#251b12')
 let maxL=mode===0?107:mode===4?76:52
 let f=frame.phase,progress=st.progress
 let state={plan:'Подготовка',intro:'Начало боя',fight:'Автобой',interval:'Между волнами',second:'Вторая волна',wave2:'Вторая волна'}[f]
 let x=23
 ink(rect(x,10,maxL,33,5),mode?vert(7,40,'#72321d','#411b12'):'#251e1b','#a9834b',1)
 type(ids[mode],x+maxL*.5,28,mode?23:17,shine)
 type(labels[mode],x+maxL+17,28,23,pale,'left')
 for(let j=0;j<5;j++){
  let xx=640+(j-2)*38
  if(j)line(xx-30,27,xx-8,27,'#956c3877',1)
  gem(xx,27,j===mode?9:5,j===mode?'#ffce7a':'#79573b')
  gem(xx,27,j===mode?6:3,j===mode?'#6c2c13':'#190e0b')
  if(j===mode){glow(xx,27,26,'#ffb24a55');gem(xx,27,3.4,shine)}
 }
 type(state,1250,28,20,stone,'right','')
 let endX=progress*W
 line(0,band-2,endX,band-2,'#d6ac68',2);glow(endX,band-2,34,'#f7aa4e81',.14)
}


const root=process.env.TAKES||'/tmp', fullW=round(W*dpi), fullH=round((H+band)*dpi)
function populate(which){
 let lines=fs.readFileSync(path.join(root,which,'clean.jsonl'),'utf8').trim().split('\n').map(JSON.parse)
 let frames=[],prev={},phase='',p=0,diff=0
 let starts=lines.filter((l,i)=>l.phase!==lines[i-1]?.phase).map(l=>[l.phase,l.f])
 for(let row of lines){
  if(phase!==row.phase){p=row.f;phase=row.phase}
  row.phaseFrame=row.f-p
  row.toStart=(starts.find(s=>s[1]>row.f)?.[1]||9999)-row.f
  row.mix=row.phase==='plan'?0:row.phase==='interval'?1-ease(0,22,row.phaseFrame):row.live?1:ease(0,23,row.phaseFrame)
  row.heroes=[]
  for(let u of row.units){
   let prior=prev[u.id],ratio=u.hp/u.max
   u.step=u.step??0
   u.tactic=u.tactic||shortOrders(roles.indexOf(u.role))?.[0]||'assault'
   if(!u.team)row.heroes[roles.indexOf(u.role)]=u
   u.change=!prior?12:prior.step!==u.step?0:prior.change+1/30
   u.turn=TAU*ease(0,.46,u.change)
   let foe=row.units.find(z=>z.id===u.target)
   u.foe=foe?.name?.replace('Могильный звонарь','Звонарь').replace('Склепный часовой','Часовой').replace('Костяной лучник','Лучник')
   u.flash=prior&&u.hp+.01<prior.hp?1:max(0,(prior?.flash||0)-.112)
   u.tail=max(0,ratio,(prior?.tail||0)-(u.flash>.4?0:.021))
  }
  // Protect the sprite silhouettes; use the same stable cohort order even when actors pass each other.
  let visible=row.units.filter(o=>o.live)
  let used=[]
  for(let u of visible){
   let last=prev[u.id]?.tag
   let ay=u.y+min(-100,u.height-6),q=u.x,top=ay
   for(let o of visible){
    if(abs(o.x-q)<68)top=min(top,o.y+min(-100,o.height-6))
   }
   let occupied=used.filter(z=>abs(z[0]-q)<95)
   let ht=u.team===1&&u.role==='grave_bellkeeper'||!row.live?32:17
   for(let c=0;c<8;c++){
     let clash=occupied.find(z=>top+9>z[1]-z[2]&&top-ht<z[1]+8)
     if(!clash)break
     top=clash[1]-clash[2]-9
   }
   if(last&&abs(q-last[0])<22)top=min(last[1]+3,top)
   u.tag=[q,top]
   used.push([q,top,ht])
  }
  for(let u of row.units)prev[u.id]=u
  frames[row.f-1]=row
 }
 return frames
}
function render(base,vid,num,frameNo,serial){
 frame=vid[num]
 if(!frame)throw Error('Missing sample '+num)
 globalFrame=frameNo
 st={progress:frameNo/659}; t=num/30
 ctx.save()
 ctx.scale(dpi,dpi)
 ctx.imageSmoothingEnabled=true;ctx.imageSmoothingQuality='medium'
 ctx.translate(0,band)
 ctx.drawImage(base,0,0,W,H)
 if(mode!==0){
  markUnits()
  top()
  deck()
 }
 let j=frameNo%330
 let fade=.8*(1-ease(-1,6,min(j,329-j)))
 if(fade>0)box(0,0,W,H,'rgba(4,3,4,'+fade+')')
 ctx.translate(0,-band);ribbon()
 ctx.restore()
}
async function main(){
 await init()
 let canvas=createCanvas(fullW,fullH);ctx=canvas.getContext('2d')
 if(process.argv[2]==='check'){
  let dir=process.argv[3]||'exports';fs.mkdirSync(dir,{recursive:true})
  for(let [which,nums] of [['grave_bell',[50,217,298]],['iron_wall',[300,488,594]]]){
   arena=which
   let v=populate(arena),cut=require('./timeline.cjs').cutStart(arena)
   for(let num of nums){
    let base=await loadImage(path.join(root,which,num+'.png'))
    for(mode=1;mode<=4;mode++){
     render(base,v,num,num-cut+(arena==='grave_bell'?0:330))
     fs.writeFileSync(path.join(dir,mode+'_'+num+'.jpg'),canvas.toBuffer('image/jpeg',94))
    }
   }
  }
  return
 }
 mode=+process.argv[2];arena=process.argv[3];let start=Number(process.env.START ?? require('./timeline.cjs').cutStart(arena))
 let v=populate(arena),rgb=createCanvas(W,H),r=rgb.getContext('2d'),num=0
 let n=W*H*4,bytes=Buffer.alloc(n),at=0,limit=Number(process.env.FRAMES||330)
 for await(let chunk of process.stdin){
  let pos=0
  while(pos<chunk.length){
   let take=min(chunk.length-pos,n-at)
   chunk.copy(bytes,at,pos,pos+take);at+=take;pos+=take
   if(at===n){
    r.putImageData(new ImageData(new Uint8ClampedArray(bytes.buffer,bytes.byteOffset,n),W,H),0,0)
    render(rgb,v,start+num,(arena==='grave_bell'?0:330)+num)
    if(!process.stdout.write(canvas.data()))await new Promise(ok=>process.stdout.once('drain',ok))
    num+=1;at=0
   }
  }
 }
 if(num!==limit)throw Error('Invalid frame count '+num)
}
main().catch(e=>{console.error(e.stack);process.exitCode=1})
