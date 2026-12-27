const {chromium}=require('playwright'),path=require('path'),fs=require('fs'),assert=require('assert/strict');
(async()=>{
 const ext=path.resolve('web')
 const b=await chromium.launchPersistentContext('',{headless:true,executablePath:process.env.CHROME,args:['--disable-extensions-except='+ext,'--load-extension='+ext,'--allow-file-access-from-files'],ignoreDefaultArgs:['--disable-extensions']})
 try{
 let p=await b.newPage();p.setDefaultTimeout(5500);p.on('pageerror',e=>console.error(e))
 await p.goto('file://'+path.resolve('Preview.html'));await p.setViewportSize({width:1203,height:955})
 await p.click('#film');await p.waitForTimeout(1120);await p.screenshot({path:'/tmp/lake-drop.png'});await p.keyboard.press('Escape');assert(await p.isHidden('#qh-intro'))
 await p.fill('textarea','试一试');await p.press('textarea','Enter');await p.waitForTimeout(780);assert.equal(await p.evaluate(()=>lake.j.mode),'think');await p.click('#act');assert.equal(await p.evaluate(()=>lake.j.mode),'idle')
 await p.click('#pause');assert(await p.evaluate(()=>lake.reduced));await p.click('#pause')
 await p.setViewportSize({width:430,height:780});await p.screenshot({path:'/tmp/lake-small.png'});assert(await p.evaluate(()=>document.documentElement.scrollWidth===430))
 console.log('Preview OK')
 await b.route(/^https?:/,route=>route.request().url()==='https://chatgpt.com/'?route.fulfill({contentType:'text/html',body:'<body style="background:white"><div><main><div id="thread"><div data-message-author-role="assistant">Local preview</div></div><form><textarea id="prompt-textarea"></textarea><button type="button" data-testid="send-button">send</button></form></main></div></body>'}):route.abort())
 await p.goto('https://chatgpt.com/');await p.waitForSelector('#qh-intro');await p.waitForTimeout(480);await p.mouse.click(100,100);await p.waitForSelector('#qh-intro',{state:'detached'})
 assert.equal(await p.evaluate(()=>document.querySelectorAll('#qh-lake').length),1)
 await p.fill('textarea','sample');await p.evaluate(()=>document.querySelector('button').dataset.testid='stop-button');await p.waitForTimeout(900)
 await p.evaluate(()=>document.querySelector('button').dataset.testid='send-button');await p.waitForTimeout(690)
 assert.equal(await p.inputValue('textarea'),'sample')
 await p.screenshot({path:'/tmp/lake-web.png'})
 console.log('Extension injected on offline fixture, intro skip and native editor input OK')
 }finally{await b.close()}
})()
