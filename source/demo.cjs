const {chromium}=require('playwright'),path=require('path'),{once}=require('events');
(async()=>{
 const b=await chromium.launch({headless:true,executablePath:process.env.CHROME,args:['--allow-file-access-from-files']})
 try{
 const p=await b.newPage({viewport:{width:1440,height:900}});p.on('pageerror',console.error);
 await p.goto('file://'+path.resolve('Preview.html'))
 await p.evaluate(async()=>{await lake.ready;lake.live(false);intro();lake.start=0;lake.j.blinkAt=12.76;lake.j.sent=13.49;lake.j.finish=17.25;lake.j.clock=()=>12;lake.j.mode='idle';document.querySelector('textarea').blur()})
 for(let i=0;i<492;i++){
 await p.evaluate(t=>{
   if(t>=13.49&&t<14.1){lake.j.mode='sent';$('#state').textContent='送出 · 抬眸'}
   if(t>=14.1&&t<17.25){lake.j.mode='think';lake.j.changed=14.1;$('#state').textContent='思考 · 龙角流金'}
   if(t>=17.25){lake.j.mode='done';$('#state').textContent='完成 · 微笑'}
   if(t>20)$('#state').textContent='静候 · 湖面微光'
   lake.render(t)
 },i/24)
 const buf=await p.screenshot({type:'jpeg',quality:94})
 if(!process.stdout.write(buf))await once(process.stdout,'drain')
 }
 }finally{await b.close()}
})()
