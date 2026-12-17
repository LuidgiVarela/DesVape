// Development-only local render, never bundled in the Flutter application.
import { readFile, writeFile } from 'node:fs/promises';
const root = new URL('../../assets/mascot3d/', import.meta.url);
const script = await readFile(new URL('viewer.bundle.js', root), 'utf8');
const room = await readFile(new URL('room-environment.js', root), 'utf8');
const model = (await readFile(new URL('companion.glb', root))).toString('base64');
await writeFile('/tmp/desvape-mascot-preview.html', `<!doctype html><html><head><style>
html,body{margin:0;width:100%;height:100%;background:#163633}canvas{display:block}
</style></head><body><script>window.MascotBridge={postMessage:m=>{document.title=m; if(m==='ready') window.desvapeMascot.control({active:true,motion:false,reaction:0})}};</script>
<script>${room}</script><script>${script}</script><script>window.desvapeMascot.load('${model}',{idle:'Idle',positive:'Positive'});</script></body></html>`);
console.log('/tmp/desvape-mascot-preview.html');
