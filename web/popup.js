chrome.storage.local.get({active:true,paused:false,boot:true,density:71},p=>{
 for(const [k,v] of Object.entries(p)){const el=document.getElementById(k),prop=k==='density'?'value':'checked';el[prop]=v;
 el.onchange=()=>chrome.storage.local.set({[k]:prop==='value'?Number(el.value):el.checked})}
})
document.querySelector('button').onclick=async()=>{let [tab]=await chrome.tabs.query({active:true,currentWindow:true});try{await chrome.tabs.sendMessage(tab.id,'preview');window.close()}catch{document.querySelector('small').textContent='在 chatgpt.com 刷新页面后重试。'}}
