/* Qingheng: local layered character stage, all coordinates in original artwork space. */
class Jade {
  constructor(canvas,base=''){
    this.el=canvas;this.c=canvas.getContext('2d',{alpha:true});this.mode='idle';this.epoch=performance.now();this.changed=-30;
    this.ready=Promise.all(['jade','blink'].map(n=>new Promise((ok,no)=>{let im=new Image();im.onload=()=>ok(im);im.onerror=no;im.src=base+n+'.png'}))).then(([a,b])=>{
      this.a=a;this.b=b;
      function patch(img,x,y,w,h,angle,rx,ry){
        let z=document.createElement('canvas');z.width=w;z.height=h;let g=z.getContext('2d');
        g.drawImage(img,x,y,w,h,0,0,w,h);g.globalCompositeOperation='destination-in';g.translate(w/2,h/2);g.rotate(angle);g.scale(rx,ry);
        let m=g.createRadialGradient(0,0,.60,0,0,1);m.addColorStop(0,'#000');m.addColorStop(1,'#0000');g.fillStyle=m;g.fillRect(-2,-2,4,4);return [z,x,y]
      }
      this.eyes=[patch(b,1236,245,108,80,-.4,51,25),patch(b,1180,307,53,51,-.53,24,15)];
      this.gaze=[patch(a,1247,252,89,65,-.4,44,21),patch(a,1182,308,52,44,-.53,23,14)];
      this.smile=patch(b,1225,350,90,68,-.38,46,25);
      this.gems=[patch(a,1402,417,54,81,-.04,17,41),patch(a,1223,458,40,61,.05,11,30)];
      this.cloth=patch(a,1060,435,612,505,-.3,345,220);
      this.open=[patch(a,1236,245,108,80,-.4,51,25),patch(a,1180,307,53,51,-.53,24,15)];this.neutral=patch(a,1225,350,90,68,-.38,46,25);
    })
  }
  state(name){if(name===this.mode)return;this.mode=name;this.changed=this.clock();if(name==='sent')this.sent=this.changed;if(name==='done')this.finish=this.changed}
  clock(){return (performance.now()-this.epoch)/1000}
  pause(v){this.paused=v;cancelAnimationFrame(this.req);if(!v)this.run();else if(this.a)this.draw(0,true)}
  run(){
    cancelAnimationFrame(this.req);
    const tick=ms=>{if(this.paused)return;if(!document.hidden&&this.a&&(!this.last||ms-this.last>=32)){this.last=ms;this.draw(this.clock())}this.req=requestAnimationFrame(tick)};
    this.req=requestAnimationFrame(tick)
  }
  draw(t,still=false){
    let c=this.c,W=this.el.width,H=this.el.height,P=Math.PI*2,u=t*P/12;
    const exp=Math.exp,sin=Math.sin,cos=Math.cos,clamp=x=>Math.min(1,Math.max(0,x)),smooth=x=>{x=clamp(x);return x*x*(3-2*x)};
    let age=t-this.changed, sent=t-(this.sent??-30),done=t-(this.finish??-30);
    let lift=still?0:smooth(sent/.32)*(1-smooth((sent-.48)/.85)), think=!still&&this.mode==='think'?smooth(age/.6):0;
    let smile=still?0:smooth(done/.47)*(1-smooth((done-1.55)/1.4));
    this.probe={lift:Math.round(lift*100),think:Math.round(think*100),smile:Math.round(smile*100)};
    let blink=0;
    if(!still){
      let loop=t%12;
      if(this.loop){for(let start of [2.05,8.68])blink=Math.max(blink,smooth((loop-start)/.096)*(1-smooth((loop-start-.133)/.158)))}
      else{if(this.blinkAt===undefined)this.blinkAt=t+4.67;if(t>this.blinkAt+.34)this.blinkAt=t+4+Math.random()*3.65;
        let d=t-this.blinkAt;blink=smooth(d/.095)*(1-smooth((d-.129)/.17))}
    }
    blink=Math.max(blink,this.closed||0);let breath=still?0:sin(2*u-.45)*.78+sin(3*u+.86)*.22;
    let scale=Math.max(W/1672,H/941);
    if(this.portrait)scale=Math.max(W/726,H/700);
    let sw=W/scale,sh=H/scale;
    let ox=this.portrait?Math.min(1672-sw,1311-sw*.5):Math.max(0,Math.min(1672-sw,1280-sw*.784));
    let oy=Math.max(0,Math.min(941-sh,(this.portrait?311:309)-sh*.49));
    let focus=this.pan??1;
    ox=focus*ox+(1-focus)*Math.max(0,Math.min(1672-sw,304-sw*.23));
    oy=focus*oy+(1-focus)*Math.max(0,Math.min(941-sh,810-sh*.84));
    this.frame=[scale,0,0,scale,-ox*scale,-oy*scale];c.setTransform(...this.frame);
    c.globalCompositeOperation="copy";c.drawImage(this.b,0,0,1672,941);c.globalCompositeOperation="source-over";
    function layer(p,opacity=1,dx=0,dy=0){if(opacity<.002)return;c.globalAlpha=opacity;c.drawImage(p[0],p[1]+dx,p[2]+dy);c.globalAlpha=1}
    function glint(x,y,r,col,amp){
      if(amp<.002)return;let g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,col);g.addColorStop(1,'transparent');c.globalAlpha=amp;c.fillStyle=g;c.fillRect(x-r,y-r,r*2,r*2);c.globalAlpha=1
    }
    layer(this.cloth,1,0,-1.95*breath);
    for(let i=0;i<2;i++){let x=i?1245:1426,y=i?463:418;
      c.save();c.translate(x,y);c.rotate(still?0:(.024*sin(5*u+i)+.012*sin(3*u-.6)+lift*.015));c.translate(-x,-y);layer(this.gems[i]);c.restore()}
    layer(this.neutral,(1-smile)*.91,0,0);layer(this.open[0]);layer(this.open[1]);
    if(lift>0){layer(this.gaze[0],lift,-lift,-3.2*lift);layer(this.gaze[1],lift,-.7*lift,-1.9*lift)}
    // Upper eyelid descends along a sloped, curved lash line.
    for(let i=0;i<2;i++){let x=i?1208:1290,y=i?332:284;
      if(blink>.001){c.save();c.translate(x,y);c.rotate(i?-.53:-.4);let tip=(blink-.5)*(i?27:42);
      c.beginPath();c.moveTo(-60,-55);c.lineTo(60,-55);c.lineTo(60,tip+6);c.quadraticCurveTo(0,tip-4,-60,tip+6);c.closePath();c.clip();c.rotate(i?.53:.4);c.translate(-x,-y);layer(this.eyes[i],smooth(blink*2.1),1,0);c.restore()}
    }
    c.globalCompositeOperation='screen';
    if(!still){
      let shine=(.16+.08*sin(3*u)+lift*.62)*(1-blink);
      glint(1292,284-lift*3,10,'#79ffbe',shine);glint(1295,281-lift*3,3.3,'#fffade',shine);glint(1211,332-lift*2,5,'#a2f8be',shine*.65);
      glint(1429+sin(5*u),467,8,'#7cffce',.16+.12*sin(4*u));glint(1427,395,23,'#ffc564',.16+.11*sin(4*u));
      for(let k=0;k<3;k++){
        let q=(t*.36+k/3)%1;let r=1-q;
        let x=1362*r*r+1514*2*q*r+1557*q*q,y=181*r*r+125*2*q*r+2*q*q;
        let a=sin(q*Math.PI)*(.035+think*.64);
        glint(x,y,46,'#efab48',a);glint(x,y,8,'#ffe6a1',a*.85);
        glint(1200-45*q,127-120*q,30,'#ffb955',a*.65)
      }
      for(let j=0;j<47;j++){let z=(j*.61803398875+t/12)%1,ph=j*2.636;
        let x=(j*379.23)%1650+22*sin(u+ph),y=680-710*z;
        let a=sin(z*Math.PI)**2*(.19+.14*sin(ph+3*u)+.17*think);
        if(x>1170&&x<1400&&y>190&&y<435)continue;
        glint(x,y,3+j%4,'#e7b551',a*.57);glint(x,y,1.3+j%3*.6,'#ffeab8',a*1.75)}
      // Long secondary hair strands, with delayed wind response at the tips.
      for(let j=0;j<4;j++){let f=[0,.08,.32,.86][j],delta=6*sin(2*u+f)+3*sin(3*u-1.4+f);
        c.lineWidth=.72+f*.4;c.strokeStyle='rgba(255,231,204,0.19)';c.beginPath();c.moveTo(1158+13*f,240+30*f);
        c.bezierCurveTo(1120,355+30*f,1030+delta+f*42,375+90*f,1110+delta,472+48*f);
        c.bezierCurveTo(1195+delta,605+36*f,865,402+120*f+delta*2,758+delta*2+f*99,625+65*f+delta*2);c.stroke();
        c.beginPath();c.moveTo(1485,294+6*j);c.bezierCurveTo(1506,382+7*j,1606,416+38*f+delta,1690,349+67*f+2*delta);c.stroke()}
      for(let j=0;j<16;j++){let y=792+8*j;c.globalAlpha=.13*(.5+.5*sin(4*u+j));c.fillStyle='#f8cd81';c.fillRect(307+sin(j*34)*42+8*sin(2*u+j),y,12+8*sin(3*u+j),1)}
    }
    c.globalAlpha=1;c.globalCompositeOperation='source-over';
  }
}
window.Jade=Jade
