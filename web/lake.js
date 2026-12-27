(()=>{
const {PI,sin,cos,atan2,pow,exp}=Math,T=2*PI;
const ease=x=>{x=Math.min(1,Math.max(0,x));return x*x*(3-2*x)};
const smooth=(t,a,b)=>ease((t-a)/(b-a));
const wave=(t,a,b,c,d)=>smooth(t,a,b)*(1-smooth(t,c,d));
function gold(c,x,y,r,p,color='255,202,114'){
 if(p<=.002)return;
 const g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,'rgba('+color+','+Math.min(1,p)+')');g.addColorStop(.34,'rgba('+color+','+p*.36+')');g.addColorStop(1,'rgba('+color+',0)');c.fillStyle=g;c.fillRect(x-r,y-r,2*r,2*r)
}
function course(t){
 if(t<.535){
  let k=t/.535,h=1-k;
  return [304*h*h*h+3*413*h*h*k+3*920*h*k*k+920*k*k*k,810*h*h*h+3*414*h*h*k+3*875*h*k*k+318*k*k*k];
 }
 let a=PI+T*(t-.535)/.465;return [1266+346*cos(a),318+346*sin(a)]
}
function dragon(c,t,v){
 const power=wave(t,1.53,2.13,6.08,7.25);
 if(!power)return;
 const p=(t-1.53)/4.94,head=.63*p+.37*ease(p);
 c.save();c.globalCompositeOperation='lighter';c.lineCap='round';c.lineJoin='round';
 function trace(q,d=0){
  let j=head-.297*q,[x,y]=course(j),[x1,y1]=course(j+.00012),theta=atan2(y1-y,x1-x);
  let a=1-q,w=(3+10*ease(q/.13))*a,b=w*(.82*sin(22*q-t*4.6)+d+.19*sin(q*42+3*d-t*2));
  return [x-b*sin(theta),y+b*cos(theta),theta,w,j]
 }
 let [x,y,rot]=trace(0);
 for(let i=0;i<90;i++){let [a,b,,,j]=trace(i/90);if(j>0)gold(c,a,b,32-i*.23,power*.075*(1-i/90))}
 for(let i=-5;i<=5;i++){
   let d=i/5;c.beginPath();
   for(let k=0;k<=480;k++){let [a,b,,,j]=trace(k/480,d);if(j<0)break;c.lineTo(a,b)}
   c.strokeStyle='rgba(255,190,90,'+power*(.35+.2*cos(i*3+t*2))+')';c.lineWidth=i===0?2.3:.92;c.stroke()
 }
 for(let k=1;k<85;k++){
   let [a,b,angle,w,j]=trace(k/85,-.7);if(j<0)break;
   c.save();c.translate(a,b);c.rotate(angle);c.beginPath();c.moveTo(0,0);c.quadraticCurveTo(-w*.16,-w*.98,-w*1.85,-w*(1.36+.32*sin(k*.55+t)));c.strokeStyle='rgba(255,202,112,'+power*.6+')';c.lineWidth=1.05;c.stroke();c.restore()
 }
 for(let i=0;i<238;i++){
   let q=(i*.618+t*.41)%1,[a,b,,,j]=trace(q);if(j<0)continue;
   let f=sin(i*376.2);
   gold(c,a+q*74*cos(i*46),b+q*f*100-55*q*q,1.2+3*(1-q),power*(1-q)*(.64+.3*sin(i+t*7)))
 }
 c.translate(x,y);c.rotate(rot);c.globalAlpha=power;gold(c,0,0,63,.46);gold(c,0,0,23,.8);
 for(let flip of [-1,1]){
  c.save();c.scale(1,flip);
  for(let [path,w] of [['M-13 4 Q -6 17 3 10 L 12 6 Q 25 8 25 2 L 18 0',1.65],['M5 7 C-16 26 -25 13 -57 38 M-27 20 L-38 33 M-38 26 L-55 25',1.8],['M21 4 C 38 23 7 43 -30 '+(30+sin(t*5)*9)+' S -57 42 -78 46',1],['M2 5 L8 6 L5 3 Z M-6 10 Q-20 12 -28 8',2]]){
   c.strokeStyle='#ffdfa2';c.lineWidth=w;c.stroke(new Path2D(path))
  }c.restore()
 }c.restore()
}
function intro(c,t,f){
 c.save();c.setTransform(...f);
 const reveal=smooth(t,2.3,7.5),r=120+1750*reveal;
 const g=c.createRadialGradient(304,803,2,304,803,r);
 let cover=1-smooth(t,4.9,7.84);
 for(let [k,a] of [[0,.20],[.43,.58],[1,.985]])g.addColorStop(k,'rgba(2,12,14,'+(a*cover)+')');
 c.fillStyle=g;c.fillRect(0,0,1672,941);c.globalCompositeOperation='screen';
 let drop=wave(t,0,.5,1.19,1.38),dy=134+676*pow(Math.min(1,t/1.22),2.02);
 if(drop){gold(c,304,dy,33,drop*.9);gold(c,304,dy,6,drop);let streak=c.createLinearGradient(0,dy-155,0,dy);streak.addColorStop(0,'transparent');streak.addColorStop(1,'#ffdf9f');c.fillStyle=streak;c.fillRect(303.25,dy-155,1.5,155)}
 gold(c,304,810,130,wave(t,1,1.28,1.34,3)*.73);
 for(let i=0;i<6;i++){let d=t-1.2-i*.198;if(d<0||d>3.5)continue;
 let radius=292*(1-exp(-d*.92));c.beginPath();c.ellipse(304,810,radius,.125*radius,0,0,T);
 c.lineWidth=1.8;c.strokeStyle='rgba(251,206,133,'+(.75*wave(d,0,.14,.22,3.3))+')';c.stroke()}
 for(let i=0;i<95;i++){let d=t-1.21-(i%8)*.024;if(d<=0||d>2.1)continue;let y=810-d*(88+110*sin(i*724.24))+109*d*d;if(y<813)gold(c,304+sin(i*26.51)*d*156,y,2.6,.92*(1-d/2.1))}
 c.globalCompositeOperation='source-over';dragon(c,t);
 c.globalCompositeOperation='screen';
 let p=wave(t,4.03,5.35,6.1,8.9);
 if(p){let a=PI+smooth(t,4.12,6.51)*T;c.beginPath();c.arc(1266,318,346,PI,a);c.strokeStyle='rgba(255,225,156,'+p*.91+')';c.lineWidth=2;c.shadowColor='#ffbe54';c.shadowBlur=14;c.stroke();c.shadowBlur=0}
 for(let j=0;j<125;j++){
  let a=j*2.399,r0=346-290*smooth(t,5.88+j%9*.09,9.1),mx=1266+cos(a)*r0,my=318+sin(a)*r0;
  let k=smooth(t,6.7,8.37);gold(c,mx*(1-k)+1292*k,my*(1-k)+283*k,1.9+sin(j)*1.3,wave(t,5.3,6.38,7.5,8.34)*.95)
 }
 gold(c,1292,283,86,wave(t,7.99,8.51,8.61,9.61)*.42,'100,255,195');
 c.restore()
}
class Lake {
 constructor(el,base='',native=false){
  this.el=el;this.j=new Jade(el,base);this.native=native;this.running=false;this.start=-30;this.time=0;this.amount=.25;this.reduced=matchMedia('(prefers-reduced-motion: reduce)').matches;
  this.ready=this.j.ready.then(()=>{this.resize();this.render(0);return true})
 }
 resize(){
  const box=this.el.getBoundingClientRect(),ratio=Math.min(devicePixelRatio||1,1920/Math.max(1,box.width),1300/Math.max(1,box.height));
  let w=Math.max(4,Math.round(box.width*ratio)),h=Math.max(4,Math.round(box.height*ratio));
  if(this.el.width!==w||this.el.height!==h){this.el.width=w;this.el.height=h}
 }
 render(t){
  this.time=t;let d=t-this.start,j=this.j,c=j.c,W=this.el.width,H=this.el.height;
  let fade=smooth(d,9.25,12);
  j.pan=smooth(d,1.88,5.04);j.closed=this.reduced?1:1-smooth(d,8.13,8.92);
  j.draw(t,this.reduced);
  if(d<12&&!this.reduced)intro(c,d,j.frame);
  c.setTransform(1,0,0,1,0,0);
  if(fade>0){
   let mist=c.createLinearGradient(0,0,W,0);for(let [k,v] of [[0,.13],[.35,.47],[.56,.50],[.74,.12],[1,.06]])mist.addColorStop(k,'rgba(3,21,21,'+v*fade+')');
   c.fillStyle=mist;c.fillRect(0,0,W,H)
   for(let i=0;i<3;i++){
    let x=W*(.19+.32*i+.033*sin(t*.19+i)),y=H*(.59+.086*cos(t*.25+i*2));
    c.save();c.translate(x,y);c.scale(W*.49,H*.26);gold(c,0,0,1,.108*fade,'146,200,184');c.restore()
   }
  }
  if(this.native){
    let mask=c.createLinearGradient(0,0,W,0);
    for(let [x,v] of [[0,.63],[.17,.55],[.32,.33],[.57,.32],[.72,.83],[.84,1],[1,.83]])mask.addColorStop(x,'rgba(0,0,0,'+(1-fade+fade*this.amount*v)+')')
    c.globalCompositeOperation='destination-in';c.fillStyle=mask;c.fillRect(0,0,W,H);c.globalCompositeOperation='source-over'
  }
  if(this.onframe)this.onframe(fade,d)
 }
 cue(n){
   if(n==='intro'){this.start=this.reduced?-30:this.j.clock();this.j.blinkAt=this.start+13.8;this.j.finish=-30;this.j.sent=-30;this.j.state('idle')}
   else if(n==='skip')this.start=-30;
   else this.j.state(n)
 }
 live(on){
  cancelAnimationFrame(this.id);this.running=on;if(!on)return;
  let last=-100;
  const frame=now=>{
   if(!this.running)return;
   let t=this.j.clock();
   if(!document.hidden&&this.j.a&&now-last>=(this.reduced?900:t-this.start<12||this.j.mode!=='idle'||(t>=this.j.blinkAt-.15&&t<this.j.blinkAt+.35)?31:63)){
    this.render(t);last=now
   }
   this.id=requestAnimationFrame(frame)
  };this.id=requestAnimationFrame(frame)
 }
}
window.Lake=Lake
})();
