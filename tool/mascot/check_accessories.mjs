import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import * as T from '../../assets/mascot3d/vendor/three.module.min.js';
import { GLTFLoader } from '../../assets/mascot3d/vendor/GLTFLoader.js';
import { frameMascot, wardrobe } from './accessories.mjs';

const bytes = await readFile(new URL('../../assets/mascot3d/companion.glb', import.meta.url));
const {scene, animations} = await new GLTFLoader().parseAsync(
  bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength), '');
const node = name => scene.getObjectByName(name);
const original = new T.Box3().setFromObject(scene);
const equip = wardrobe(scene);
const all = {head:'pink_beanie', face:'sunglasses', neck:'scarf'};
assert.equal(equip(all), true);
const hat = node(all.head), glasses = node(all.face), scarf = node(all.neck);
assert.equal(hat.parent, node('Head'));
assert.equal(glasses.parent, node('Head'));
assert.equal(scarf.parent, node('Body'));
const brim = new T.Box3().setFromObject(hat).min.y;
for (const brow of ['BrowLeft', 'BrowRight']) {
  assert.ok(brim > new T.Box3().setFromObject(node(brow)).max.y);
}
equip({...all});
assert.equal(hat, node(all.head));
assert.equal(glasses, node(all.face));
assert.equal(scarf, node(all.neck));
let triangles = 0;
for (const item of [hat, glasses, scarf]) {
  item.traverse(part => {
    if (!part.isMesh) return;
    const geo = part.geometry;
    assert.ok(geo.attributes.position.array.every(Number.isFinite));
    assert.ok(geo.attributes.normal.array.every(Number.isFinite));
    triangles += (geo.index?.count ?? geo.attributes.position.count) / 3;
  });
}
assert.ok(triangles < 20000);
const mixer = new T.AnimationMixer(scene);
const point = new T.Vector3();
const camera = new T.PerspectiveCamera(32, 1, .01, 100);
const height = original.getSize(new T.Vector3()).y;
frameMascot(camera, height, true);
camera.updateMatrixWorld();
const frame = new T.Group();
frame.add(scene);
frame.position.copy(original.getCenter(new T.Vector3())).negate();
let peak = 0;
for (const clip of animations) {
  const action = mixer.clipAction(clip).play();
  for (const t of new Set(clip.tracks.flatMap(track => Array.from(track.times)))) {
    mixer.setTime(t);
    for (const yaw of [-.77, -.12, .55, 1.2]) {
      frame.rotation.y = yaw;
      frame.updateMatrixWorld();
      for (const part of [hat, glasses, scarf, node('FootLeft'), node('FootRight')]) {
        part.traverse(mesh => {
          if (!mesh.isMesh) return;
          const pos = mesh.geometry.attributes.position;
          const matrix = new T.Matrix4().multiplyMatrices(camera.projectionMatrix,
            camera.matrixWorldInverse).multiply(mesh.matrixWorld);
          for (let i = 0; i < pos.count; i++) {
            point.fromBufferAttribute(pos, i).applyMatrix4(matrix);
            peak = Math.max(peak, Math.abs(point.x), Math.abs(point.y));
          }
        });
        assert.ok(peak < 1, clip.name + ' cropped ' + part.name + ' at ' + t);
      }
    }
  }
  action.stop();
}
assert.equal(equip({head:'scarf', neck:'scarf', face:'unknown'}), false);
assert.equal(hat.parent, null);
assert.equal(glasses.parent, null);
assert.equal(node('scarf'), scarf);
equip({});
assert.equal(scarf.parent, null);
frame.remove(scene);
assert.ok(original.equals(new T.Box3().setFromObject(scene)));
console.log({triangles, peak, clips:animations.length, checks:'passed'});
