// node phone.mjs "<js expression>"  — выполняет JS во вкладке localhost:8765 на телефоне (CDP через adb forward 9222)
const expr = process.argv[2] || '1';
const tabs = await (await fetch('http://127.0.0.1:9222/json')).json();
const t = tabs.find(x => x.type === 'page' && x.url.includes(process.env.TAB || 'localhost:8765'));
if (!t) { console.log('no tab', tabs.map(x => x.url)); process.exit(1); }
const ws = new WebSocket(t.webSocketDebuggerUrl);
await new Promise(r => ws.onopen = r);
const res = await new Promise(r => {
  ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id === 1) r(d.result); };
  ws.send(JSON.stringify({id:1, method:'Runtime.evaluate', params:{expression:`(async()=>{ return (${expr}); })()`, awaitPromise:true, returnByValue:true}}));
});
console.log(JSON.stringify(res.result ? res.result.value : res, null, 0));
if (res.exceptionDetails) console.log(JSON.stringify(res.exceptionDetails).slice(0, 500));
ws.close();
