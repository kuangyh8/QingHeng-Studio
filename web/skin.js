(()=>{
'use strict'
const root=document.documentElement,store=chrome.storage.local;
const prefs={active:true,paused:false,boot:true,density:71};
let cover,scene,box,active=false,marker=0,film=false,initialized=false,old=false,stopped=false,token=0,checkTimer=0;
function paint(){
 if(!scene)return;
 scene.reduced=prefs.paused||matchMedia('(prefers-reduced-motion: reduce)').matches;
 box.style.setProperty('--qh-shade',String(Math.min(1.18,1.45-prefs.density/155)));
 box.querySelector('canvas').style.opacity=String(.54+prefs.density*.0044)
 if(scene.j.a)scene.render(scene.j.clock())
}
function stopFilm(){
 if(!film)return;film=false;cover?.remove();cover=null;scene.cue('skip');paint()
}
function play(){
 if(!active||scene.reduced)return;
 cover?.remove();cover=document.createElement('canvas');cover.id='qh-intro';cover.setAttribute('aria-hidden','true');cover.addEventListener('click',stopFilm);document.documentElement.append(cover);film=true;scene.cue('intro');paint()
}
function check(){
 checkTimer=0;if(!active||!scene)return;
 const busy=!!document.querySelector('button[data-testid="stop-button"],button[aria-label="停止生成"],button[aria-label="Stop generating"],button[aria-label="Stop streaming"],button[aria-label="停止流式传输"]')
 if(busy===old)return;
 old=busy;const id=++token;
 if(busy){stopped=false;scene.cue('sent');setTimeout(()=>{if(active&&token===id)scene.cue('think')},470)}
 else{scene.cue(stopped?'idle':'done');setTimeout(()=>{if(active&&token===id)scene.cue('idle')},3200)}
}
const observer=new MutationObserver(()=>{if(!checkTimer)checkTimer=setTimeout(check,100)});
const resize=()=>{if(active){scene.resize();paint()}};
const escape=e=>{if(film&&e.key==='Escape')stopFilm()}
const cancel=e=>{if(e.target.closest?.('[data-testid="stop-button"],[aria-label="停止生成"],[aria-label="Stop generating"]'))stopped=true}
async function apply(){
 if(!prefs.active){
  token++;observer.disconnect();window.removeEventListener('resize',resize);document.removeEventListener('keydown',escape,true);document.removeEventListener('click',cancel,true)
  active=false;film=false;cover?.remove();cover=null;scene?.live(false);box?.remove();delete root.dataset.qh;return
 }
 if(active){if(prefs.paused)stopFilm();paint();return}
 active=true;root.dataset.qh='lake';box=document.createElement('div');box.id='qh-lake';box.setAttribute('aria-hidden','true');
 const c=document.createElement('canvas');box.append(c);document.body.prepend(box);
 const local=scene=new Lake(c,chrome.runtime.getURL(''));box.addEventListener('click',stopFilm);
 local.onframe=(fade,d)=>{if(film){if(cover.width!==c.width||cover.height!==c.height){cover.width=c.width;cover.height=c.height}cover.getContext('2d').drawImage(c,0,0);cover.style.opacity=String(1-fade);if(d>=12)queueMicrotask(stopFilm)}};
 await local.ready;if(!active||local!==scene)return;
 paint();local.live(true);window.addEventListener('resize',resize);document.addEventListener('keydown',escape,true);document.addEventListener('click',cancel,true);
 observer.observe(document.body,{subtree:true,childList:true,attributes:true,attributeFilter:['data-testid','aria-label']});
 if(!initialized&&prefs.boot&&document.visibilityState==='visible')play();initialized=true;check()
}
chrome.storage.onChanged.addListener((changes,area)=>{if(area!=='local')return;for(const key of Object.keys(prefs))if(key in changes)prefs[key]=changes[key].newValue;apply()})
chrome.runtime.onMessage.addListener(m=>{if(m==='preview'&&active)play()})
store.get(prefs,v=>{Object.assign(prefs,v);apply()})
})();
