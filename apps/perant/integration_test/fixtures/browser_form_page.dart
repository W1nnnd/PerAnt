// SPDX-License-Identifier: GPL-3.0-only

String browserFormPage(String nonce) =>
    '''
<!doctype html><html><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta http-equiv="Content-Security-Policy"
content="default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; connect-src 'self'">
<title>PerAnt native fixture</title><style>
html,body{margin:0;min-height:240vh;background:white;}
input{position:fixed;left:5vw;top:8vh;width:90vw;height:14vh;box-sizing:border-box;
border:0;background:rgb(19,91,187);color:white;font:24px sans-serif;}
button{position:fixed;left:5vw;top:35vh;width:90vw;height:45vh;border:0;
background:rgb(197,23,109);color:white;font:24px sans-serif;}
</style></head><body>
<p style="position:absolute;top:175vh">公开会议资料</p>
<input id="field" aria-label="Fixture input" autocomplete="off">
<button id="run">Run local JavaScript</button><script>
let clicks=0;
function post(value){return fetch('/events',{method:'POST',
headers:{'Content-Type':'application/json'},body:JSON.stringify(value)});}
document.getElementById('field').addEventListener('input',function(){
 post({type:'input',nonce:'$nonce',value:this.value});
});
document.getElementById('run').addEventListener('click',function(){
 const result=[6,7].reduce(function(a,b){return a*b;},1); clicks++;
 this.style.backgroundColor=clicks%2 ? 'rgb('+result+',203,149)' : 'rgb('+result+',91,211)';
 this.textContent='JS: '+result+' / click '+clicks;
 document.title='PerAnt native fixture '+clicks;
 post({type:'click',nonce:'$nonce',clicks:clicks,result:result,
 value:document.getElementById('field').value});
});
document.getElementById('run').addEventListener('pointerdown',function(){
 post({type:'pointerdown',nonce:'$nonce'});
});
let scrollSent=false;
window.addEventListener('scroll',function(){
 if(window.scrollY>0&&!scrollSent){scrollSent=true;
 post({type:'scroll',nonce:'$nonce',scrollY:window.scrollY});}
});
</script></body></html>
''';
