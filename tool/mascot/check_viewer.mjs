import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import vm from 'node:vm';
const source = (await readFile(new URL('./viewer.mjs', import.meta.url), 'utf8')).replace(/^import .*;$/gm, '');
let scheduled=0;
const sounds=[];
const context=vm.createContext({window:{addEventListener(){},MascotBridge:{postMessage(v){sounds.push(v);}}},document:{hidden:false,addEventListener(){}},T:{LoopOnce:2200,LoopRepeat:2201},requestAnimationFrame(){return ++scheduled;},cancelAnimationFrame(){}});
vm.runInContext(source+`
globalThis.plays={};
for(const name of ['Idle','Bright','Support','Hop','Attention','Celebrate','Craving']) {
 plays[name]=0;
 actions[name]={enabled:true,time:0,reset(){this.time=0;return this;},setLoop(){return this;},play(){plays[name]++;return this;},isRunning(){return true;},
 getEffectiveWeight(){return 1;},getClip(){return {duration:2.4};},fadeOut(){return this;},fadeIn(){return this;},stopFading(){return this;},setEffectiveWeight(){return this;},setEffectiveTimeScale(){return this;}};
}
idle=actions.Idle; mixer={stopAllAction(){},setTime(){},update(){}};
globalThis.renderCount=0; renderer={render(){globalThis.renderCount++;}};ready=true;
turntable={rotation:{y:0}};
`,context);
const control=context.window.desvapeMascot.control;
const equipmentUpdates=[];
context.captureItems=items=>{equipmentUpdates.push(items);return false;};
vm.runInContext('equip = captureItems',context);
control({active:true,motion:true,mood:'bright',event:0});
assert.equal(context.plays.Bright,1);
control({active:true,motion:true,mood:'bright',event:1,clip:'Hop'});
control({active:true,motion:true,mood:'bright',event:1,clip:'Hop',equipment:{face:'sunglasses'}});
control({active:true,motion:true,mood:'bright',event:1,clip:'Hop',equipment:{}});
assert.deepEqual(equipmentUpdates,[{face:'sunglasses'},{}]);
assert.equal(vm.runInContext('oneShot === actions.Hop',context),true);
assert.equal(context.plays.Hop,1,'rebuild does not repeat');
control({active:true,motion:true,mood:'support',event:2,clip:'Attention'});
assert.equal(context.plays.Attention,1);
vm.runInContext('returnToMood()',context);
assert.equal(context.plays.Support,1,'returns to contextual pose');
control({active:true,motion:true,mood:'support',event:3,clip:'Craving'});
assert.equal(context.plays.Craving,1);
vm.runInContext('returnToMood()',context);
assert.equal(context.plays.Support,2);
control({active:true,motion:false,mood:'bright',event:4,clip:'Celebrate'});
assert.equal(context.plays.Celebrate,0);
assert.deepEqual(sounds,['sound:1','sound:2','sound:3']);
const frames=scheduled;
control({active:false,motion:true,event:5,clip:'Celebrate'});
assert.equal(scheduled,frames);
control({active:true,motion:true,event:5,clip:'Celebrate'});
assert.equal(context.plays.Celebrate,0);
for(const hz of [59.94,60,120]) {
 context.renderCount=0;
 vm.runInContext(`stop();for(let i=1;i<=${Math.floor(hz)};i++)loop(i*1000/${hz});`,context);
 assert.ok(context.renderCount>=58&&context.renderCount<=61);
}
context.window.desvapeMascot.rotate(50);
assert.equal(vm.runInContext('targetYaw',context),.65);
vm.runInContext('loop(last+17)',context);
assert.ok(vm.runInContext('turntable.rotation.y>0&&turntable.rotation.y<.65',context));
context.window.desvapeMascot.rotate(0);
vm.runInContext('for(let i=0;i<100;i++)loop(last+17)',context);
assert.ok(vm.runInContext('Math.abs(turntable.rotation.y)<.001',context));
control({active:true,motion:false,event:5});
context.window.desvapeMascot.rotate(-.3);
assert.equal(vm.runInContext('turntable.rotation.y',context),-.3);
console.log('PASS: moods, event/audio deduplication, contextual return, reduced motion, pause, 60 FPS pacing and rotation.');
