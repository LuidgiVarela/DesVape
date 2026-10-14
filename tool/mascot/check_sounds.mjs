import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
const bytes=[];
for(const name of ['happy1','happy2','curious','calm','attention','celebrate']) {
 const b=await readFile(new URL(`../../assets/mascot3d/sounds/${name}.wav`,import.meta.url));
 assert.equal(b.toString('ascii',0,4),'RIFF');
 const duration=b.readUInt32LE(40)/2/b.readUInt32LE(24);
 assert.ok(duration>=.15&&duration<=.41);
 let peak=0;
 for(let i=44;i<b.length;i+=2)peak=Math.max(peak,Math.abs(b.readInt16LE(i)));
 assert.ok(peak>500&&peak<10000,'quiet, non-clipping audio');
 bytes.push(b.toString('base64'));
}
assert.equal(new Set(bytes).size,6);
console.log('PASS: six distinct PCM assets, short durations, low peak and no clipping. Auditory approval still requires listening.');
