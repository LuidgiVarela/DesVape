import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { GLTFLoader } from '../../assets/mascot3d/vendor/GLTFLoader.js';
import { AnimationMixer, Box3, Vector3 } from '../../assets/mascot3d/vendor/three.module.min.js';
const bytes = await readFile(new URL('../../assets/mascot3d/companion.glb', import.meta.url));
const buffer = bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength);
const gltf = await new GLTFLoader().parseAsync(buffer, '');
assert.deepEqual(gltf.animations.map(c => c.name), ['Idle', 'Positive', 'Attention', 'Bright', 'Support', 'Celebrate', 'Craving', 'Hop', 'Wave', 'Curious', 'Walk', 'WalkBright', 'WalkSupport']);
for (const name of ['Beak','FaceLeft','FaceRight','FootLeft','FootRight']) {
  assert.ok(gltf.scene.getObjectByName(name)?.isMesh, `penguin requires ${name}`);
}
let triangles = 0, meshes = 0;
gltf.scene.traverse(node => {
  if (!node.isMesh) return;
  meshes++;
  assert.equal(node.material.metalness, 0, 'no metallic/plastic sheen');
  assert.ok(node.material.roughness >= .65, 'soft matte materials');
  assert.ok(node.geometry.getAttribute('normal'));
  triangles += (node.geometry.index?.count ?? node.geometry.getAttribute('position').count) / 3;
});
const mixer = new AnimationMixer(gltf.scene);
const idle = mixer.clipAction(gltf.animations[0]).play();
const eye = gltf.scene.getObjectByName('EyeLeft');
mixer.setTime(2.85); assert.ok(eye.scale.y < .15, 'blink must close eye geometry');
mixer.setTime(3.1); assert.ok(eye.scale.y > .9, 'blink must reopen');
const head = gltf.scene.getObjectByName('Head');
mixer.setTime(3); assert.ok(Math.abs(head.quaternion.y) > .01, 'head must actually turn');
idle.stop(); mixer.clipAction(gltf.animations[1]).play();
mixer.setTime(.5);
assert.ok(Math.abs(gltf.scene.getObjectByName('ArmLeft').quaternion.z) > .1);
const size = new Box3().setFromObject(gltf.scene).getSize(new Vector3());
mixer.stopAllAction(); mixer.clipAction(gltf.animations[2]).play();
mixer.setTime(.5);
assert.ok(head.quaternion.x > .04, 'attention gently nods');
assert.ok(gltf.scene.getObjectByName('Body').scale.y < 1, 'attention exhales');
assert.ok(size.y > 1 && size.z > .5, 'must be volumetric, not a plane');
assert.ok(bytes.length < 500000); assert.ok(triangles < 40000);
for (const [name, eyeHeight] of [['Bright',1.22], ['Support',.60]]) {
  mixer.stopAllAction(); mixer.clipAction(gltf.animations.find(c=>c.name===name)).play();
  mixer.setTime(0);
  assert.ok(Math.abs(eye.scale.y-eyeHeight)<.001, `${name} expression visible without motion`);
}
mixer.stopAllAction(); mixer.clipAction(gltf.animations.find(c=>c.name==='Celebrate')).play();
mixer.setTime(.75);
assert.ok(gltf.scene.getObjectByName('HappyEyes').scale.x>.9);
assert.equal(eye.scale.y,0);
console.log(JSON.stringify({bytes: bytes.length, meshes, triangles, clips: gltf.animations.map(c => c.name), checks: 'passed'}));
