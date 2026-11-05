// Reproducible provisional 3D sculpture, not final commissioned brand art.
// node tool/mascot/build_companion.mjs
import * as T from '../../assets/mascot3d/vendor/three.module.min.js';
import { GLTFExporter } from './GLTFExporter.js';
import { writeFile } from 'node:fs/promises';

globalThis.FileReader = class {
  async readAsArrayBuffer(blob) {
    this.result = await blob.arrayBuffer(); this.onloadend?.();
  }
  async readAsDataURL(blob) {
    this.result = `data:${blob.type};base64,${Buffer.from(await blob.arrayBuffer()).toString('base64')}`;
    this.onloadend?.();
  }
};
const scene = new T.Scene();
const root = new T.Group(); root.name = 'Companion'; scene.add(root);
const material = (color, roughness = .88) => new T.MeshStandardMaterial({ color, roughness, metalness: 0 });
const cream = material('#ede6cf'), sage = material('#8caf9f'), dark = material('#173b39');
const amber = material('#dca46b', .82), white = material('#ffffff', .65);
const sphere = new T.SphereGeometry(1, 32, 24);
function form(parent, name, mat, position, scale) {
  const mesh = new T.Mesh(sphere, mat); mesh.name = name;
  mesh.position.fromArray(position); mesh.scale.fromArray(scale); parent.add(mesh); return mesh;
}
function group(parent, name, position) {
  const g = new T.Group(); g.name = name; g.position.fromArray(position); parent.add(g); return g;
}
const body = group(root, 'Body', [0, -.22, 0]);
form(body, 'Torso', dark, [0, 0, 0], [.57, .73, .42]);
form(body, 'Chest', cream, [0, .02, .32], [.40, .55, .15]);
// Two small rounded feet and swept flippers create a non-botanical silhouette.
form(body, 'FootLeft', amber, [-.25, -.63, .16], [.20, .10, .30]);
form(body, 'FootRight', amber, [.25, -.63, .16], [.20, .10, .30]);
const armL = group(body, 'ArmLeft', [-.43, .22, 0]);
const armR = group(body, 'ArmRight', [.43, .22, 0]);
form(armL, 'FlipperLeft', dark, [-.15, -.23, .025], [.13, .43, .12]).rotation.z = -.35;
form(armR, 'FlipperRight', dark, [.15, -.23, .025], [.13, .43, .12]).rotation.z = .35;
const head = group(root, 'Head', [0, .63, .035]);
// Broad cheek volume, no leaves, ears, hair, costume or medical symbols.
form(head, 'HeadVolume', dark, [0, 0, 0], [.54, .47, .43]);
form(head, 'FaceLeft', cream, [-.21, -.07, .29], [.25, .32, .17]);
form(head, 'FaceRight', cream, [.21, -.07, .29], [.25, .32, .17]);
const eyeL = group(head, 'EyeLeft', [-.22, .02, .447]);
const eyeR = group(head, 'EyeRight', [.22, .02, .447]);
for (const eye of [eyeL, eyeR]) {
  form(eye, `${eye.name}Ball`, dark, [0, 0, 0], [.068, .088, .045]);
  form(eye, `${eye.name}Light`, white, [-.022, .033, .043], [.015, .021, .011]);
}
function curve(name, points, radius, mat, parent) {
  const path = new T.CatmullRomCurve3(points.map(p => new T.Vector3(...p)));
  const m = new T.Mesh(new T.TubeGeometry(path, 20, radius, 6, false), mat);
  m.name = name; parent.add(m);
}
// A short, rounded tapered beak, genuinely projected forward from the face.
const beak = new T.Mesh(new T.ConeGeometry(.14, .27, 24), amber);
beak.name = 'Beak'; beak.rotation.x = Math.PI / 2;
beak.scale.z = .60; beak.position.set(0, -.13, .52); head.add(beak);
curve('BrowLeft', [[-.32, .18, .421], [-.25, .195, .437], [-.19, .18, .448]], .013, sage, head);
curve('BrowRight', [[.19, .18, .448], [.25, .195, .437], [.32, .18, .421]], .013, sage, head);
const happyEyes = group(head, 'HappyEyes', [0,0,0]);
for (const x of [-.22,.22]) {
  curve(`HappyEye${x < 0 ? 'Left' : 'Right'}`, [[x-.075,.005,.496],[x,.075,.503],[x+.075,.005,.496]], .021, dark, happyEyes);
}
happyEyes.scale.setScalar(0);

const tracks = [];
const vector = (name, property, times, values, out = tracks) => out.push(new T.VectorKeyframeTrack(`${name}.${property}`, times, values.flat()));
const rotation = (name, times, angles, out = tracks) => out.push(new T.QuaternionKeyframeTrack(`${name}.quaternion`, times,
  angles.flatMap(a => new T.Quaternion().setFromEuler(new T.Euler(...a)).toArray())));
vector('Companion', 'position', [0, 2, 4, 6, 8, 10], [[0,0,0],[0,.05,0],[0,0,0],[0,.04,0],[0,0,0],[0,0,0]]);
vector('Body', 'scale', [0,2,4,6,8,10], [[1,1,1],[1.025,1.035,1.025],[1,1,1],[1.018,1.025,1.02],[1,1,1],[1,1,1]]);
rotation('Head', [0,2,3,4.5,6,7,8.5,10], [[0,0,0],[.015,.07,-.025],[.01,.09,-.03],[0,0,0],[-.025,-.08,.025],[.015,-.04,.01],[0,0,0],[0,0,0]]);
rotation('ArmLeft', [0,2,4,6,8,10], [[0,0,0],[0,.05,-.06],[0,0,0],[0,-.03,.04],[0,0,0],[0,0,0]]);
rotation('ArmRight', [0,2,4,6,8,10], [[0,0,0],[0,-.03,.04],[0,0,0],[0,.04,-.06],[0,0,0],[0,0,0]]);
for (const eye of ['EyeLeft','EyeRight']) vector(eye,'scale', [0,2.7,2.80,2.90,3.04,6.4,6.50,6.62,6.78,10],
  [[1,1,1],[1,1,1],[1,.08,1],[1,.08,1],[1,1,1],[1,1,1],[1,.08,1],[1,.08,1],[1,1,1],[1,1,1]]);
const positive = [];
rotation('Head', [0,.3,.65,1,1.8], [[0,0,0],[.1,0,-.045],[-.045,0,.035],[.025,0,0],[0,0,0]], positive);
rotation('ArmLeft', [0,.3,.55,.8,1.1,1.8], [[0,0,0],[0,0,-.65],[0,0,-.2],[0,0,-.6],[0,0,-.2],[0,0,0]], positive);
rotation('ArmRight', [0,.3,.55,.8,1.1,1.8], [[0,0,0],[0,0,.65],[0,0,.2],[0,0,.6],[0,0,.2],[0,0,0]], positive);
vector('Companion','position',[0,.45,1,1.8], [[0,0,0],[0,.09,0],[0,.025,0],[0,0,0]], positive);
const attention = [];
rotation('Head', [0,.45,1,1.8], [[0,0,0],[.13,.03,.035],[.07,0,0],[0,0,0]], attention);
// A gentle tilt and small open-wing gesture, never a disappointed slump.
rotation('ArmRight',[0,.45,1,1.8],[[0,0,0],[0,0,.28],[0,0,.16],[0,0,0]],attention);
for (const eye of ['EyeLeft','EyeRight']) vector(eye,'scale',[0,.45,1,1.8],[[1,1,1],[1.08,.8,1],[1.04,.9,1],[1,1,1]],attention);
vector('Body','scale',[0,.5,1.8], [[1,1,1],[1.025,.97,1.025],[1,1,1]], attention);
vector('Companion','position',[0,.5,1.8], [[0,0,0],[0,-.025,0],[0,0,0]], attention);
const clips = [new T.AnimationClip('Idle', 10, tracks), new T.AnimationClip('Positive', 1.8, positive), new T.AnimationClip('Attention', 1.8, attention)];
// Expression nodes share the same mesh/rig. Pose at t=0 is meaningful under
// Reduce Motion; each loop closes on its starting pose.
for (const [name, support] of [['Bright',false], ['Support',true]]) {
  const a = [], duration = support ? 8 : 6, times = [0,duration/2,duration];
  const pose = support ? [.08,0,.22] : [-.06,0,-.04];
  rotation('Head', times, [pose,[pose[0],.08,pose[2]-.04],pose], a);
  vector('Head','position',times, [[0,support?.55:.69,.035],[0,support?.57:.71,.035],[0,support?.55:.69,.035]],a);
  vector('Body','scale',times, support ? [[1.03,.91,1.02],[1.05,.94,1.04],[1.03,.91,1.02]] : [[1,1.07,1],[1.02,1.10,1.02],[1,1.07,1]], a);
  for (const [arm, sign] of [['ArmLeft',-1],['ArmRight',1]]) {
    const z = sign * (support ? -.22 : .38);
    rotation(arm,times,[[0,0,z],[.04,0,z+sign*.07],[0,0,z]],a);
  }
  for (const eye of ['EyeLeft','EyeRight']) {
    const width = support ? 1.13 : 1.08, height = support ? .60 : 1.22;
    vector(eye,'scale',[0,2.5,2.6,2.75,2.9,duration],[[width,height,1],[width,height,1],[width,.06,1],[width,.06,1],[width,height,1],[width,height,1]],a);
  }
  vector('Companion','position',times, support ? [[0,-.035,0],[0,-.02,0],[0,-.035,0]] : [[0,.015,0],[0,.065,0],[0,.015,0]],a);
  clips.push(new T.AnimationClip(name,duration,a));
}
for (const name of ['Celebrate','Craving','Hop','Wave','Curious']) {
  const a = [], t = [0,.35,.75,1.15,1.65,2.4];
  const curious = name === 'Curious', wave = name === 'Wave';
  const large = name === 'Celebrate' || name === 'Craving';
  const lift = large ? .22 : .10;
  vector('Companion','position',t, [[0,0,0],[0,curious||wave?.015:lift,0],[0,.015,0],[0,large?lift*.65:.025,0],[0,.01,0],[0,0,0]],a);
  rotation('Companion', t, [[0,0,0],[0,large?-.3:0,0],[0,large?.32:0,0],[0,0,0],[0,0,0],[0,0,0]],a);
  rotation('Head',t,[[0,0,0],[-.07,curious?.3:0,curious?.25:-.1],[.02,curious?-.15:0,.08],[-.04,0,-.08],[0,0,0],[0,0,0]],a);
  for (const [arm,sign] of [['ArmLeft',-1],['ArmRight',1]]) {
    const spread = curious ? .1 : wave && sign < 0 ? .15 : large ? 1.0 : .6;
    rotation(arm,t,[[0,0,0],[0,0,sign*spread],[0,0,sign*spread*.4],[0,0,sign*spread],[0,0,sign*.15],[0,0,0]],a);
  }
  if (large || name === 'Hop' || name === 'Wave') {
    vector('HappyEyes','scale',t,[[0,0,0],[1,1,1],[1,1,1],[1,1,1],[1,1,1],[0,0,0]],a);
    for (const eye of ['EyeLeft','EyeRight']) vector(eye,'scale',t,[[1,1,1],[0,0,0],[0,0,0],[0,0,0],[0,0,0],[1,1,1]],a);
  }
  if (name === 'Craving') vector('Body','scale',t,[[1,1,1],[1.07,.94,1.07],[.98,1.10,.98],[1,1.04,1],[1,1,1],[1,1,1]],a);
  clips.push(new T.AnimationClip(name,2.4,a));
}
// Four strides per loop, sampled densely. Periodic position AND velocity avoid
// a visible seam; feet have a grounded stance and a smooth airborne swing.
for (const [name, duration, energy] of [['Walk',5.4,1],['WalkBright',4.8,1.24],['WalkSupport',7.8,.55]]) {
  const tired = name === 'WalkSupport', bright = name === 'WalkBright';
  const a = [], times = Array.from({length:257},(_,i)=>duration*i/256);
  const phases = times.map(t=>t/duration*Math.PI*8);
  vector('Companion','position',times,phases.map(p=>[0,.014*energy*(1-Math.cos(2*p)),0]),a);
  rotation('Body',times,phases.map(p=>[tired?.12:bright?.005:.045, .025*Math.sin(p), .035*energy*Math.sin(p)]),a);
  vector('Body','scale',times,phases.map(p=>[1,(tired?.95:bright?1.025:1)+.008*Math.sin(p/2),bright?1.02:1]),a);
  vector('Head','position',times,phases.map(p=>[0,(tired?.58:bright?.655:.63)+.005*Math.cos(2*p),.035]),a);
  rotation('Head',times,phases.map(p=>[tired?.09:bright?-.065:-.025,.025*Math.sin(p),-.023*energy*Math.sin(p)+(tired?.10:0)]),a);
  for (const [side,sign] of [['Left',-1],['Right',1]]) {
    const wave = phases.map(p=>p+(sign===1?Math.PI:0));
    vector(`Foot${side}`,'position',times,wave.map(p=>[
      sign*.25,-.63+.065*energy*Math.pow(Math.max(0,Math.sin(p)),2),
      .16+.105*energy*Math.cos(p)]),a);
    rotation(`Foot${side}`,times,wave.map(p=>[.13*energy*Math.sin(p),0,0]),a);
    rotation(`Arm${side}`,times,phases.map(p=>[
      sign*.12*energy*Math.cos(p),0,sign*((tired?.025:bright?.24:.09)+.045*energy*Math.sin(p))]),a);
  }
  const blink = [0,duration*.43,duration*.445,duration*.46,duration*.48,duration];
  for (const eye of ['EyeLeft','EyeRight']) {
    const open = bright?1.22:tired?.65:1;
    vector(eye,'scale',blink,[[1,open,1],[1,open,1],[1,.06,1],[1,.06,1],[1,open,1],[1,open,1]],a);
  }
  clips.push(new T.AnimationClip(name,duration,a));
}
// A short anticipation, clear lift, soft landing and settling. Same rig/model.
const hop = clips.find(c=>c.name==='Hop');
hop.tracks = hop.tracks.filter(t=>t.name!=='Companion.position');
vector('Companion','position',[0,.15,.34,.52,.70,.84,1.02,1.30,2.4],
  [[0,0,0],[0,-.025,0],[0,.15,0],[0,.20,0],[0,.09,0],[0,0,0],[0,.025,0],[0,0,0],[0,0,0]],hop.tracks);
const data = await new GLTFExporter().parseAsync(scene, { binary: true, animations: clips, onlyVisible: true });
await writeFile(new URL('../../assets/mascot3d/companion.glb', import.meta.url), Buffer.from(data));
console.log(`companion.glb: ${data.byteLength} bytes, ${clips.map(c=>c.name).join('/')}`);
