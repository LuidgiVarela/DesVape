import * as T from '../../assets/mascot3d/vendor/three.module.min.js';
import { GLTFLoader } from '../../assets/mascot3d/vendor/GLTFLoader.js';
import { frameMascot, wardrobe } from './accessories.mjs';

function roomTexture() {
  const {width, height, pixels} = window.desvapeRoomMap;
  const raw = atob(pixels);
  if (raw.length !== width * height * 8) throw new Error('Invalid reflection map');
  const bytes = new Uint8Array(raw.length);
  for (let i = 0; i < raw.length; i++) bytes[i] = raw.charCodeAt(i);
  const texture = new T.DataTexture(
    new Uint16Array(bytes.buffer), width, height, T.RGBAFormat, T.HalfFloatType,
  );
  texture.mapping = T.CubeUVReflectionMapping;
  texture.colorSpace = T.LinearSRGBColorSpace;
  texture.minFilter = texture.magFilter = T.LinearFilter;
  texture.needsUpdate = true;
  return texture;
}

let renderer, scene, camera, mixer, model, idle, positive, attention, frame, turntable;
const actions = {};
let equip, modelHeight, wearingHat = false;
let mood = 'calm', currentEvent = 0, oneShot = null, walking = false;
const moodClip = () => walking
  ? ({bright:'WalkBright', support:'WalkSupport', calm:'Walk'}[mood] ?? 'Walk')
  : ({bright:'Bright', support:'Support', calm:'Idle'}[mood] ?? 'Idle');
const blendSeconds = .32;
function blendTo(next, restart = false) {
  if (!next) return;
  for (const action of Object.values(actions)) {
    if (action !== next && action.enabled && action.getEffectiveWeight() > 0) {
      action.fadeOut(blendSeconds);
    }
  }
  // Keep the idle's local time: breathing resumes in phase, not at frame zero.
  if (restart) next.reset();
  next.enabled = true; next.paused = false;
  next.stopFading().setEffectiveTimeScale(1).setEffectiveWeight(1).fadeIn(blendSeconds).play();
}
function returnToMood(immediate = false) {
  oneShot = null;
  const previous = idle;
  const next = actions[moodClip()] ?? idle;
  if (walking && idle && next !== idle) {
    next.time = (idle.time / idle.getClip().duration) * next.getClip().duration;
  }
  idle = next;
  if (immediate) {
    mixer.stopAllAction();
    idle?.reset().setLoop(T.LoopRepeat, Infinity).play();
  } else {
    idle?.setLoop(T.LoopRepeat, Infinity);
    blendTo(idle);
    // Match stride phase and interpolate cadence as well as pose. Three.js
    // warps both clips' time scales during this short walking crossfade.
    if (walking && previous !== idle &&
        previous?.getClip().name.startsWith('Walk') &&
        idle?.getClip().name.startsWith('Walk')) {
      previous.crossFadeTo(idle, .48, true);
    }
  }
}
let yaw = 0, targetYaw = 0;
let frameInterval = 1000 / 60;
let active = false, motion = false, visible = !document.hidden, ready = false;
let last = 0, previousRender = 0, presented = false;
const notify = type => window.MascotBridge?.postMessage(type);
const fail = () => { stop(); notify('error'); };
function stop() { cancelAnimationFrame(frame); frame = null; last = 0; previousRender = 0; }
function render() {
  if (!ready) return;
  renderer.render(scene, camera);
  if (!presented) {
    presented = true;
    // Fade the native placeholder only after the equipped frame is submitted.
    requestAnimationFrame(() => notify('presented'));
  }
}
function loop(time) {
  if (!active || !motion || !visible || !ready) { stop(); return; }
  frame = requestAnimationFrame(loop);
  // Carry fractional frame time so 59.94 Hz does not accidentally become 30 Hz.
  const elapsed = time - previousRender;
  if (elapsed < frameInterval - .5) return;
  const delta = last ? Math.min((time - last) / 1000, .06) : 0;
  last = time;
  previousRender += Math.max(1, Math.floor((elapsed + .5) / frameInterval)) * frameInterval;
  yaw += (targetYaw - yaw) * (1 - Math.exp(-12 * delta));
  if (turntable) turntable.rotation.y = yaw;
  // Begin settling before the clip ends; never drop its last pose abruptly.
  if (oneShot && oneShot.time >= oneShot.getClip().duration - blendSeconds) returnToMood();
  mixer.update(delta); render();
}
function sync() {
  if (!ready || !active || !visible) { stop(); return; }
  if (!motion) {
    stop();
    yaw = targetYaw = 0;
    if (turntable) turntable.rotation.y = 0;
    returnToMood(true); mixer.setTime(0);
    render(); return;
  }
  if (!idle?.isRunning() && !oneShot?.isRunning()) returnToMood();
  if (frame == null) frame = requestAnimationFrame(loop);
}
function rotate(value) {
  if (!ready || !active || !visible) return;
  targetYaw = Number.isFinite(value) ? Math.max(-.65, Math.min(.65, value)) : 0;
  if (!motion) {
    // User-driven movement is direct; no autonomous motion under Reduce Motion.
    yaw = targetYaw;
    if (turntable) turntable.rotation.y = yaw;
    render();
  }
}
function control(state) {
  // Leave composition time for the moving shop while keeping the pose animated.
  const nextInterval = 1000 / (state.scrolling ? 30 : 60);
  if (nextInterval !== frameInterval) {
    frameInterval = nextInterval;
    previousRender = last;
  }
  if (equip && state.active && state.equipment) {
    const hat = equip(state.equipment);
    if (hat !== wearingHat) {
      wearingHat = hat;
      frameMascot(camera, modelHeight, hat);
    }
  }
  active = state.active === true; motion = state.motion === true;
  if (!active) {
    yaw = targetYaw = 0;
    if (turntable) turntable.rotation.y = 0;
  }
  const nextMood = ['calm','bright','support'].includes(state.mood) ? state.mood : mood;
  if (nextMood !== mood) {
    mood = nextMood;
    if (ready && !oneShot) returnToMood();
  }
  const isNew = (state.event ?? 0) > currentEvent;
  const response = isNew ? actions[state.clip] : null;
  if (response && ready && active && visible && motion) {
    oneShot = response;
    response.setLoop(T.LoopOnce, 1);
    response.clampWhenFinished = true;
    blendTo(response, true);
    notify(`sound:${state.event}`);
  }
  currentEvent = Math.max(currentEvent, state.event ?? 0);
  sync();
}
async function load(base64, options) {
  if (renderer) return;
  walking = options.walking === true;
  try {
    renderer = new T.WebGLRenderer({ antialias: true, alpha: true, powerPreference: 'low-power' });
    renderer.setPixelRatio(Math.min(devicePixelRatio || 1, 1.5));
    renderer.setClearColor(0x000000, 0);
    renderer.toneMapping = T.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.15;
    document.body.appendChild(renderer.domElement);
    renderer.domElement.addEventListener('webglcontextlost', e => { e.preventDefault(); fail(); });
    scene = new T.Scene();
    scene.environment = roomTexture();
    scene.environmentIntensity = .35;
    scene.add(new T.HemisphereLight(0xf8f4df, 0x426760, 1.1));
    const key = new T.DirectionalLight(0xfff1db, 2.2); key.position.set(-3, 4, 5); scene.add(key);
    const rim = new T.DirectionalLight(0x9dcfc0, 1.2); rim.position.set(3, 2, -2); scene.add(rim);
    const raw = atob(base64);
    const bytes = new Uint8Array(raw.length);
    for (let i = 0; i < raw.length; ++i) bytes[i] = raw.charCodeAt(i);
    const gltf = await new GLTFLoader().parseAsync(bytes.buffer, '');
    model = gltf.scene; scene.add(model);
    const bounds = new T.Box3().setFromObject(model);
    const center = bounds.getCenter(new T.Vector3());
    modelHeight = bounds.getSize(new T.Vector3()).y;
    const framing = new T.Group(); scene.remove(model); framing.add(model); scene.add(framing);
    framing.position.copy(center).multiplyScalar(-1);
    framing.rotation.y = walking ? .55 : -.12;
    // Independent parent: rotating the view never overwrites animation tracks.
    turntable = new T.Group(); scene.remove(framing);
    turntable.add(framing); scene.add(turntable);
    camera = new T.PerspectiveCamera(32, 1, .01, 100);
    frameMascot(camera, modelHeight, false);
    equip = wardrobe(model);
    mixer = new T.AnimationMixer(model);
    for (const clip of gltf.animations) actions[clip.name] = mixer.clipAction(clip);
    const idleClip = T.AnimationClip.findByName(gltf.animations, walking ? moodClip() : options.idle);
    const positiveClip = T.AnimationClip.findByName(gltf.animations, options.positive);
    const attentionClip = T.AnimationClip.findByName(gltf.animations, options.attention);
    if (!idleClip) throw new Error('Idle clip missing');
    idle = mixer.clipAction(idleClip); idle.play();
    positive = positiveClip ? mixer.clipAction(positiveClip) : null;
    attention = attentionClip ? mixer.clipAction(attentionClip) : null;
    mixer.addEventListener('finished', event => {
      if (event.action === oneShot) returnToMood();
    });
    ready = true;
    let width = 0, height = 0;
    const resize = () => {
      if (!innerWidth || !innerHeight || (width === innerWidth && height === innerHeight)) return;
      width = innerWidth; height = innerHeight;
      renderer.setSize(innerWidth, innerHeight, false);
      camera.aspect = innerWidth / innerHeight; camera.updateProjectionMatrix();
      if (active && visible && !motion) render();
    };
    new ResizeObserver(resize).observe(document.body); resize();
    // Native bridge decides lifecycle, route visibility and reduce motion.
    notify('ready'); sync();
  } catch (_) { fail(); }
}
document.addEventListener('visibilitychange', () => { visible = !document.hidden; sync(); });
window.addEventListener('pagehide', () => { active = false; stop(); });
window.desvapeMascot = { load, control, rotate };
