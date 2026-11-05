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
for (const walking of [false,true]) {
vm.runInContext(`walking=${walking}`,ctx);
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
}
ctx.window.desvapeMascot.control({active:true,motion:true,mood:'bright',event:++event,clip:'Celebrate'});
ctx.step(2.2);
assert.equal(vm.runInContext('oneShot',ctx),null,'settling starts before clip end');
ctx.step(.4);
assert.ok(vm.runInContext('idle.getEffectiveWeight()>.99',ctx));
for (const name of ['Walk','WalkBright','WalkSupport']) {
 const clip=gltf.animations.find(c=>c.name===name);
 assert.ok(clip, `${name} exists`);
 for(const track of clip.tracks) {
  const n=track.getValueSize(), v=track.values;
  for(let i=0;i<n;i++)assert.ok(Math.abs(v[i]-v[v.length-n+i])<.00001,`${name}/${track.name}: closed seam`);
 }
 const left=clip.tracks.find(t=>t.name==='FootLeft.position');
 const right=clip.tracks.find(t=>t.name==='FootRight.position');
 assert.ok(Math.abs(left.values[2]-right.values[2])>.1,'feet alternate');
}
for (const nextMood of ['calm','support','bright','calm']) {
 ctx.step(.7);
 const before = ctx.pose();
 ctx.window.desvapeMascot.control({active:true,motion:true,mood:nextMood,event});
 vm.runInContext('mixer.update(0)',ctx);
 assert.ok(before.every((v,i)=>Math.abs(v-ctx.pose()[i])<.0001),'walking mood change has no pose snap');
 ctx.step(.7);
 assert.ok(Math.abs(vm.runInContext('idle.getEffectiveTimeScale()',ctx)-1)<.001,'cadence settles to native rate');
}
const normal = gltf.animations.find(c=>c.name==='Walk');
const tired = gltf.animations.find(c=>c.name==='WalkSupport');
const bright = gltf.animations.find(c=>c.name==='WalkBright');
assert.ok(bright.duration < normal.duration && normal.duration < tired.duration);
const initial = (clip,track,index) => clip.tracks.find(t=>t.name===track).values[index];
assert.ok(initial(tired,'EyeLeft.scale',1)<initial(normal,'EyeLeft.scale',1));
assert.ok(initial(bright,'EyeLeft.scale',1)>initial(normal,'EyeLeft.scale',1));
assert.ok(initial(tired,'Head.position',1)<initial(normal,'Head.position',1));
assert.ok(initial(bright,'Head.position',1)>initial(normal,'Head.position',1));
console.log('PASS: GLB reactions and walking crossfades, cadence interpolation, closed seams, alternating feet and distinct posture/eyes/speed.');
