// Original offline cartoon voices: breathy pulses, not fixed oscillator beeps.
import {writeFile, mkdir} from 'node:fs/promises';
const folder=new URL('../../assets/mascot3d/sounds/',import.meta.url);
await mkdir(folder,{recursive:true});
// Each phrase has its own rhythm, pitch contour and harmonic/breath balance.
// Tuple: start, length, start pitch, end pitch, harmonic brightness, breath.
const phrases={
 happy1:[[0,.10,530,790,.32,.14],[.14,.16,720,500,.25,.18]], // playful question/answer
 happy2:[[0,.15,410,590,.17,.24],[.19,.20,590,740,.22,.15]], // encouraging rise
 curious:[[0,.08,540,630,.28,.10],[.12,.08,670,770,.32,.10],[.24,.16,820,630,.24,.15]], // milestone flourish
 calm:[[0,.18,380,320,.10,.32]], // soft short murmur
 attention:[[0,.30,340,410,.08,.38]], // warm, airy reassurance
 celebrate:[[0,.12,480,650,.30,.14],[.16,.22,740,900,.38,.12]], // bright two-part cheer
};
for(const [name,notes] of Object.entries(phrases)) {
 const rate=22050,duration=Math.max(...notes.map(n=>n[0]+n[1]));
 const samples=new Float64Array(Math.ceil(rate*duration));
 let seed=73,air=0;
 for(const [start,length,low,high,tone,breath] of notes) {
  let phase=0;
  for(let i=0;i<Math.floor(length*rate);i++) {
   const t=i/rate,u=t/length;
   seed=(1664525*seed+1013904223)>>>0;
   air=.62*air+.38*(seed/2147483648-1);
   const pitch=low+(high-low)*Math.sin(u*Math.PI/2)+13*Math.sin(t*2*Math.PI*31);
   phase+=2*Math.PI*pitch/rate;
   const envelope=Math.sin(Math.PI*u)**1.6;
   const voice=Math.sin(phase)+tone*Math.sin(2*phase+.4)+tone*.35*Math.sin(3*phase+.9);
   const flutter=1-.13*Math.sin(2*Math.PI*19*t)**2;
   samples[Math.floor(start*rate)+i]+=.105*envelope*flutter*(voice+breath*air);
  }
 }
 const wav=Buffer.alloc(44+samples.length*2);
 wav.write('RIFF');wav.writeUInt32LE(wav.length-8,4);wav.write('WAVEfmt ',8);
 wav.writeUInt32LE(16,16);wav.writeUInt16LE(1,20);wav.writeUInt16LE(1,22);
 wav.writeUInt32LE(rate,24);wav.writeUInt32LE(rate*2,28);wav.writeUInt16LE(2,32);wav.writeUInt16LE(16,34);
 wav.write('data',36);wav.writeUInt32LE(samples.length*2,40);
 samples.forEach((v,i)=>wav.writeInt16LE(Math.round(Math.max(-1,Math.min(1,v))*32767),44+i*2));
 await writeFile(new URL(`${name}.wav`,folder),wav);
 console.log(`${name}: ${notes.length} pulses, ${duration.toFixed(2)}s, ${wav.length} bytes`);
}
