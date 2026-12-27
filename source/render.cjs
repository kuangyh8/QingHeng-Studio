const {chromium}=require('playwright'),path=require('path'),fs=require('fs'),{once}=require('events');
(async()=>{
const browser=await chromium.launch({executablePath:process.env.CHROME,args:['--allow-file-access-from-files']})
try{
const p=await browser.newPage({viewport:{width:1920,height:1080}});p.on('pageerror',e=>console.error(e));
await p.goto('file://'+path.resolve('stage.html'));await p.evaluate(async()=>{await lake.ready;lake.start=0;lake.j.blinkAt=12.91;lake.native=false;lake.j.loop=false});
for(let i=0;i<420;i++){
 const png=await p.evaluate(i=>{lake.render(i/30);return lake.el.toDataURL('image/jpeg',.97).split(',')[1]},i);
 if(!process.stdout.write(Buffer.from(png,'base64')))await once(process.stdout,'drain')
}
}finally{await browser.close()}})()
