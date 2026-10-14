// Real AnimationMixer + actual GLB: assert pose continuity, not just API calls.
import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import vm from 'node:vm';
import * as T from '../../assets/mascot3d/vendor/three.module.min.js';
import {GLTFLoader} from '../../assets/mascot3d/vendor/GLTFLoader.js';
const bytes=await readFile(new URL('../../assets/mascot3d/companion.glb',import.meta.url));
const gltf=await new GLTFLoader().parseAsync(bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.byteLength),'');
const source=(await readFile(new URL('./viewer.mjs',import.meta.url),'utf8')).replace(/^import .*;$/gm,'');
const ctx=vm.createContext({T,gltf,window:{addEventListener(){}},document:{hidden:false,addEventListener(){}},requestAnimationFrame(){return 1;},cancelAnimationFrame(){}});
vm.runInContext(`
${source}
model=gltf.scene; mixer=new T.AnimationMixer(model);
for(const clip of gltf.animations)actions[clip.name]=mixer.clipAction(clip);
idle=actions.Idle;idle.play();ready=true;active=true;motion=true;
renderer={render(){}};
mixer.addEventListener('finished',event=>{if(event.action===oneShot)returnToMood();});
globalThis.step=seconds=>{for(let i=0;i<Math.round(seconds*120);i++){
 if(oneShot&&oneShot.time>=oneShot.getClip().duration-blendSeconds)returnToMood();
 mixer.update(1/120);
}};
globalThis.pose=()=>{const h=model.getObjectByName('Head');return [...h.position.toArray(),...h.quaternion.toArray(),...model.getObjectByName('Body').scale.toArray()];};
`,ctx);
let event=0;
for(const mood of ['calm','bright','support']) {
 for(const clip of ['Hop','Wave','Curious','Attention','Celebrate','Craving']) {
  ctx.window.desvapeMascot.control({active:true,motion:true,mood,event:++event,clip});
  ctx.step(.5);
  // Pose must not reset merely because we request the contextual return.
  const before=ctx.pose();
  const idleTime=vm.runInContext('actions[moodClip()].time',ctx);
  vm.runInContext('returnToMood();mixer.update(0)',ctx);
  const after=ctx.pose();
  assert.ok(before.every((v,i)=>Math.abs(v-after[i])<.0001),`${mood}/${clip}: no instantaneous pose jump`);
  assert.equal(vm.runInContext('idle.time',ctx),idleTime,'idle is not reset');
  ctx.step(.5);
  assert.ok(vm.runInContext('idle.getEffectiveWeight()>.99',ctx));
 }
}
ctx.window.desvapeMascot.control({active:true,motion:true,mood:'bright',event:++event,clip:'Celebrate'});
ctx.step(2.2);
assert.equal(vm.runInContext('oneShot',ctx),null,'settling starts before clip end');
ctx.step(.4);
assert.ok(vm.runInContext('idle.getEffectiveWeight()>.99',ctx));
console.log('PASS: real GLB crossfades across 3 moods and 6 reactions, no pose snap, preserved idle phase and early settling.');
