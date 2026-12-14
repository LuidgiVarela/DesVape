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
assert.equal(equip({head:'scarf', neck:'scarf', face:'unknown'}), false);
assert.equal(hat.parent, null);
assert.equal(glasses.parent, null);
assert.equal(node('scarf'), scarf);
equip(all);
assert.equal(node(all.head),hat,'a recently removed hat is reusable');
assert.equal(node(all.face),glasses);
equip({});
assert.equal(scarf.parent, null);

const slots = {head:[],face:[],neck:[]};
for (const migration of ['202612130003_gamification_cosmetics','202612130005_gamification_accessories']) {
  const sql = await readFile(new URL('../../supabase/migrations/' + migration + '.sql', import.meta.url),'utf8');
  for (const [,id,category] of sql.matchAll(/\('([a-z_]+)', '(head|face|neck)'/g)) {
    slots[category].push(id);
    const image = await readFile(new URL('../../assets/mascot3d/cosmetics/' + id + '.png', import.meta.url));
    assert.equal(image.readUInt32BE(0),0x89504e47,id);
  }
}
assert.equal(new Set(Object.values(slots).flat()).size,15);
const mixer = new T.AnimationMixer(scene);
const point = new T.Vector3();
const camera = new T.PerspectiveCamera(32, 1, .01, 100);
const height = original.getSize(new T.Vector3()).y;
frameMascot(camera, height, true);
camera.updateMatrixWorld();
const frame = new T.Group();
frame.add(scene);
frame.position.copy(original.getCenter(new T.Vector3())).negate();

let peak = 0, maxTriangles = 0;
for (let index = 0; index < Math.max(...Object.values(slots).map(ids => ids.length)); index++) {
  const outfit = {};
  for (const [slot, ids] of Object.entries(slots)) outfit[slot] = ids[index % ids.length];
  equip(outfit);
  const parts = Object.values(outfit).map(node);
  let triangles = 0;
  for (const [slot, id] of Object.entries(outfit)) {
    const item = node(id);
    assert.equal(item?.parent, node(slot === 'neck' ? 'Body' : 'Head'),id);
    item.traverse(part => {
      if (!part.isMesh) return;
      const geo = part.geometry;
      assert.ok(geo.attributes.position.array.every(Number.isFinite));
      assert.ok(geo.attributes.normal.array.every(Number.isFinite));
      triangles += (geo.index?.count ?? geo.attributes.position.count) / 3;
    });
  }
  maxTriangles = Math.max(maxTriangles, triangles);
  assert.ok(triangles < 20000);
  for (const clip of animations) {
    const action = mixer.clipAction(clip).play();
    for (const t of new Set(clip.tracks.flatMap(track => Array.from(track.times)))) {
      mixer.setTime(t);
      for (const yaw of [-.77, -.12, .55, 1.2]) {
        frame.rotation.y = yaw;
        frame.updateMatrixWorld();
        for (const part of [...parts, node('FootLeft'), node('FootRight')]) {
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
}
equip({});
frame.remove(scene);
assert.ok(original.equals(new T.Box3().setFromObject(scene)));
console.log({maxTriangles, peak, clips:animations.length, items:15, checks:'passed'});
