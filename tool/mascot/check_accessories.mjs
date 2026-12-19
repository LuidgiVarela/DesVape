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

const shop = await readFile(new URL(
  '../../lib/features/gamification/presentation/mascot_shop_page.dart', import.meta.url), 'utf8');
const slots = {head:[],face:[],neck:[],beard:[]};
for (const migration of ['202612130003_gamification_cosmetics','202612130005_gamification_accessories',
  '202612150002_gamification_catalog_expansion','202612190001_gamification_new_accessories']) {
  const sql = await readFile(new URL('../../supabase/migrations/' + migration + '.sql', import.meta.url),'utf8');
  for (const [,id,category] of sql.matchAll(/\('([a-z_]+)', '(head|face|neck|beard)'/g)) {
    slots[category].push(id);
    assert.ok(shop.includes(`'${id}': '${category}'`), id + ' missing in shop');
    const image = await readFile(new URL('../../assets/mascot3d/cosmetics/' + id + '.png', import.meta.url));
    assert.equal(image.readUInt32BE(0),0x89504e47,id);
  }
}
const catalogSize = new Set(Object.values(slots).flat()).size;
assert.equal(catalogSize,33);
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
const outfits = Array.from({length:Math.max(...Object.values(slots).map(ids => ids.length))},
  (_,index) => Object.fromEntries(Object.entries(slots).map(([slot,ids]) => [slot,ids[index % ids.length]])));
assert.ok(equip({head:'santa_hat', beard:'santa_beard'}));
const beard = node('santa_beard');
equip({head:'reindeer_antlers', beard:'santa_beard'});
assert.equal(node('santa_beard'),beard);
equip({head:'reindeer_antlers', face:'santa_beard'});
assert.equal(beard.parent,null);
assert.equal(equip({beard:'santa_beard'}),false);
outfits.push({beard:'santa_beard'}, {
  head:'santa_hat', beard:'santa_beard', face:'round_glasses', neck:'dark_plaid_scarf',
});
for (const head of ['cowboy_hat','gamer_headset','wizard_hat','space_helmet']) {
  outfits.push({head,face:'futuristic_visor',neck:'iced_chain'});
}
const budgets = Object.fromEntries([
  'cowboy_hat','gamer_headset','futuristic_visor','wizard_hat','iced_chain','space_helmet',
].map(id => [id,0]));
for (const outfit of outfits) {
  frameMascot(camera,height,equip(outfit));
  camera.updateMatrixWorld();
  const parts = Object.values(outfit).map(node);
  let triangles = 0;
  for (const [slot, id] of Object.entries(outfit)) {
    const item = node(id);
    assert.equal(item?.parent, node(slot === 'neck' ? 'Body' : 'Head'),id);
    let itemTriangles = 0;
    item.traverse(part => {
      if (!part.isMesh) return;
      const geo = part.geometry;
      assert.ok(geo.attributes.position.array.every(Number.isFinite));
      assert.ok(geo.attributes.normal.array.every(Number.isFinite));
      itemTriangles += (geo.index?.count ?? geo.attributes.position.count) / 3;
    });
    triangles += itemTriangles;
    if (Object.hasOwn(budgets,id)) {
      budgets[id] = itemTriangles;
      assert.ok(itemTriangles <= 5000, id + ' exceeds geometry budget');
    }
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
console.log({maxTriangles, peak, clips:animations.length, items:catalogSize, budgets, checks:'passed'});
