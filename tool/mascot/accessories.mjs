import * as T from '../../assets/mascot3d/vendor/three.module.min.js';
import { mergeGeometries } from '../../assets/mascot3d/vendor/BufferGeometryUtils.js';

const fabric = color => new T.MeshStandardMaterial({color, roughness: .92});
function mesh(parent, geometry, material, x = 0, y = 0, z = 0) {
  const part = new T.Mesh(geometry, material);
  part.position.set(x, y, z);
  parent.add(part);
  return part;
}

function tube(parent, material, radius, points) {
  const path = new T.CatmullRomCurve3(points.map(p => new T.Vector3(...p)));
  return mesh(parent, new T.TubeGeometry(path, 12, radius, 8), material);
}

// Horizontal elliptical sections, from bottom to top. Shared vertices across
// the seam keep the normals continuous, including the ribs in the wool.
function knit(parent, material, rows, ribs = 0, drape = 0) {
  const n = ribs ? ribs * 4 : 48;
  const stride = material.map ? n + 1 : n;
  const positions = [], indices = [], uv = [];
  for (const [y, width, depth, z = 0, x = 0] of rows) {
    const start = positions.length / 3;
    for (let j = 0; j < stride; j++) {
      const a = j * 2 * Math.PI / n;
      const r = ribs ? 1 + .009 * Math.cos(a * ribs) : 1;
      positions.push(x + width * r * Math.sin(a), y - drape * Math.cos(a),
        z + depth * r * Math.cos(a));
      if (material.map) uv.push(j / n, y * 4);
      if (!start || (material.map && j === n)) continue;
      const i = start + j, next = start + (j + 1) % stride;
      indices.push(i - stride, next - stride, i, i, next - stride, next);
    }
  }
  const geo = new T.BufferGeometry();
  geo.setAttribute('position', new T.Float32BufferAttribute(positions, 3));
  if (material.map) geo.setAttribute('uv', new T.Float32BufferAttribute(uv, 2));
  geo.setIndex(indices);
  geo.computeVertexNormals();
  return mesh(parent, geo, material);
}

function beanie(group, base = 0xe34780, trim = 0xff81ae, patchVisible = true) {
  const rose = fabric(base), pink = fabric(trim), cream = fabric(0xffefcd);
  knit(group, rose, [
    [.30,.51,.417], [.40,.484,.396], [.48,.417,.34], [.55,.31,.25,0,-.02],
    [.60,.18,.14,0,-.05], [.62,0,0,0,-.075],
  ], 28);
  knit(group, pink, [
    [.251,.4,.31], [.23,.493,.398], [.242,.528,.434],
    [.27,.538,.446], [.338,.518,.427], [.37,.503,.416],
    [.387,.474,.384], [.38,.44,.35],
  ], 52);
  // Plush pom and a small cream heart patch stitched onto the turned brim.
  mesh(group, new T.SphereGeometry(.124, 24, 16), pink, -.075,.674,0);
  if (!patchVisible) return;
  const heart = new T.Shape();
  heart.moveTo(0,-.045);
  heart.bezierCurveTo(-.106,.026,-.028,.069,0,.026);
  heart.bezierCurveTo(.028,.069,.106,.026,0,-.045);
  const patch = mesh(group, new T.ExtrudeGeometry(heart, {
    depth:.012, bevelThickness:.005, bevelSize:.005, bevelSegments:2, curveSegments:8,
  }), cream, .19,.306,.409);
  patch.rotation.set(-.22,.32,0);
}

function sunglasses(group, style = 'classic') {
  const acetate = new T.MeshStandardMaterial({color:0x241e32, roughness:.32});
  const glass = new T.MeshStandardMaterial({color:0x15233e, roughness:.18, metalness:.32});
  const gold = new T.MeshStandardMaterial({color:0xffce83, roughness:.33, metalness:.45});
  const streamlined = style === 'mirror' || style === 'sport';
  const reflection = new T.MeshBasicMaterial({color:0x8fa9c6});
  // Rounded, slightly swept wayfarer lenses. The back clears HappyEyes too.
  const shape = new T.Shape();
  shape.moveTo(-.169,.065);
  shape.bezierCurveTo(-.166,.119,.14,.119,.169,.093);
  shape.bezierCurveTo(.19,.065,.159,-.084,.102,-.103);
  shape.bezierCurveTo(.036,-.126,-.098,-.12,-.133,-.076);
  shape.quadraticCurveTo(-.17,-.028,-.169,.065);
  if (streamlined) {
    group.position.y = -.043;
    const mirror = style === 'mirror';
    acetate.color.setHex(mirror ? 0x8a98a8 : 0x24272a);
    acetate.metalness = mirror ? .7 : .1;
    gold.color.setHex(mirror ? 0xc1d4da : 0xe45432);
    glass.color.setHex(mirror ? 0x45b7ce : 0x5e354c);
    glass.metalness = mirror ? .75 : .32;
    glass.roughness = mirror ? .1 : .21;
    reflection.color.setHex(mirror ? 0xc5f4ff : 0xc47c78);
    shape.curves.length = 0;
    shape.moveTo(-.174,.047);
    shape.bezierCurveTo(-.14,.093,.06,.105,.175,.095);
    shape.quadraticCurveTo(.211,.071,.143,-.029);
    shape.bezierCurveTo(.084,-.116,-.114,-.084,-.156,-.038);
    shape.quadraticCurveTo(-.187,-.003,-.174,.047);
  } else if (style === 'round') {
    acetate.color.setHex(0x533326);
    glass.color.setHex(0x8eedef);
    glass.transparent = true;
    glass.opacity = .12;
    glass.depthWrite = false;
  } else if (style === 'heart') {
    acetate.color.setHex(0xf93065);
    glass.color.setHex(0x7c153f);
    shape.curves.length = 0;
    shape.moveTo(0, -.14);
    shape.bezierCurveTo(-.345,.081,-.084,.189,0,.079);
    shape.bezierCurveTo(.084,.189,.345,.081,0,-.14);
  }
  const frame = style === 'round'
    ? new T.TorusGeometry(.158,.016,8,40)
    : new T.ExtrudeGeometry(shape, {
    depth:.026, bevelSize:.018, bevelThickness:.01, bevelSegments:3, curveSegments:8,
  });
  const lens = style === 'round'
    ? new T.CircleGeometry(.154,40)
    : new T.ExtrudeGeometry(shape, {
    depth:.004, bevelSize:.005, bevelThickness:.007, bevelSegments:2, curveSegments:8,
  });
  for (const side of [-1, 1]) {
    const half = new T.Group();
    group.add(half);
    half.scale.x = side;
    half.position.set(.224 * side,.039,.542);
    half.rotation.y = side * (streamlined ? .32 : .23);
    mesh(half, frame, acetate, 0,0,style === 'round' ? .026 : 0);
    mesh(half, lens, glass, 0,0,.038).scale.set(.96,.95,1);
    if (streamlined) half.scale.y = style === 'mirror' ? .94 : 1.09;
    mesh(half, new T.SphereGeometry(.014,10,8), gold, .155,.066,.038);
    // Parallel softbox reflections on both lenses.
    for (const offset of [-.021,.021]) {
      const x = .065 + offset;
      tube(half, reflection, offset < 0 ? .009 : .004, [
        [x-.028*side,-.01,.052], [x+.022*side,.059,.052],
      ]);
    }
    tube(group, acetate, .019, [
      [side*.37,.102,.53], [side*.508,.105,.339],
      [side*.555,.073,.065], [side*.518,.02,-.133],
    ]);
  }
  tube(group, acetate, streamlined ? .016 : .022, [[-.067,.074,.59],[0,.091,.602],[.067,.074,.59]]);
}

function scarf(group, base = 0x10897f, trim = 0x27b5a5, rainbow = false, plaid = false) {
  const teal = fabric(base), sea = fabric(trim);
  const ivory = fabric(0xffedc6), honey = fabric(0xffb747);
  if (plaid) {
    // Small woven check in UV space, shared across the collar folds and tail.
    const size = 32, pixels = new Uint8Array(size * size * 4);
    for (let y = 0; y < size; y++) {
      for (let x = 0; x < size; x++) {
        const block = Number(x % 8 < 4) + Number(y % 8 < 4);
        const stripe = x % 8 === 1 || y % 8 === 1;
        const cell = [30,34,43].map((base, i) => base + block * 19 +
          (stripe ? [48,29,21][i] : 0) + (x+y)%2*4);
        pixels.set([...cell,255],4*(y*size+x));
      }
    }
    const pattern = new T.DataTexture(pixels,size,size);
    pattern.colorSpace = T.SRGBColorSpace;
    pattern.wrapS = pattern.wrapT = T.RepeatWrapping;
    pattern.magFilter = T.LinearFilter;
    pattern.minFilter = T.LinearMipmapLinearFilter;
    pattern.generateMipmaps = true;
    pattern.needsUpdate = true;
    teal.map = sea.map = pattern;
    teal.color.setHex(0xffffff);
    sea.color.setHex(0xd5d7df);
  }
  // Body-local collar with a dipped front and two overlapping folds.
  knit(group, teal, [
    [.365,.36,.29], [.36,.483,.398], [.392,.527,.448],
    [.441,.53,.46], [.493,.499,.444], [.512,.39,.32],
  ], 0, .045);
  knit(group, sea, [
    [.455,.41,.36], [.462,.504,.456], [.495,.527,.469],
    [.551,.515,.459], [.584,.477,.423], [.58,.32,.26],
  ], 0, .047);
  // A curved end follows the chest, with woven contrast stripes near the hem.
  const end = (y, width = .093, depth = .045) =>
    [y, width, depth, .485 - .34 * y * y, -.26 + .19 * y];
  knit(group, teal, [end(-.124,0,0), end(-.121,.082,.034), end(-.103),
    end(.01),end(.16),end(.28),end(.395),end(.431,0,0)]);
  if (rainbow) {
    const spectrum = [0xf2426f,0xff8b38,0xffd451,0x21c99a,0x3196ef,0x985ce4];
    for (const [i, color] of spectrum.entries()) {
      const stripe = fabric(color);
      const y = .35 - i * .076;
      knit(group, stripe, [end(y-.077,.097,.049),end(y,.097,.049)]);
      const level = .548 - i * .032;
      const row = h => [h,.538 - 2*(h-.47)**2,.476 - 2*(h-.47)**2];
      knit(group, stripe, [row(level-.032),row(level)],0,.047);
    }
  } else if (!plaid) for (const [y, mat] of [[-.078, ivory],[-.033, honey]]) {
    knit(group, mat, [end(y,.096,.048),end(y+.023,.096,.048)]);
  }
  mesh(group, new T.SphereGeometry(1,20,14), sea, -.19,.391,.438)
    .scale.set(.126,.096,.081);
  for (let i = -2; i <= 2; i++) {
    tube(group, teal, .014, [[-.282+i*.032,-.106,.478],[-.30+i*.036,-.178,.469]]);
  }
}

function oval(parent, material, position, radii) {
  const part = mesh(parent, new T.SphereGeometry(1,20,12), material, ...position);
  part.scale.set(...radii);
  return part;
}

function cap(group, duck = false, style = 'blue') {
  const backwards = style === 'red';
  const flat = style === 'black';
  const top = fabric(duck ? 0xffbf20 : backwards ? 0xb2242e : flat ? 0x222330 : 0x3169db);
  const brim = fabric(duck ? 0xffdc45 : backwards ? 0x761523 : flat ? 0x101117 : 0x224795);
  const white = fabric(0xfff4da);
  knit(group, top, [
    [.23,.47,.38],[.25,.507,.421],[.34,.49,.407],[.43,.433,.36],
    [.51,.316,.254],[.552,.213,.176],[.58,.08,.07],[.582,0,0],
  ]);
  if (duck) {
    knit(group, brim, [
      [.25,.4,.31],[.222,.593,.48],[.227,.623,.507],[.248,.616,.5],
      [.302,.505,.417],[.30,.46,.385],
    ]);
    for (const side of [-1,1]) {
      oval(group,fabric(0x362633),[.152*side,.409,.367],[.027,.036,.022]);
      oval(group,white,[.152*side-.006,.422,.386],[.008,.01,.006]);
      oval(group,fabric(0xff805f),[.215*side,.355,.368],[.041,.018,.016]);
      oval(group,brim,[.043*side,.607,0],[.034,.072,.026]).rotation.z = -.55*side;
    }
    oval(group,fabric(0xed7120),[0,.35,.42],[.098,.035,.074]);
    return;
  }
  if (flat) {
    const visor = new T.Shape();
    visor.moveTo(-.45,.29);
    visor.quadraticCurveTo(-.44,.61,-.35,.66);
    visor.quadraticCurveTo(0,.72,.35,.66);
    visor.quadraticCurveTo(.44,.61,.45,.29);
    visor.closePath();
    const peak = mesh(group,new T.ExtrudeGeometry(visor,{
      depth:.026, bevelSize:.022, bevelThickness:.008, bevelSegments:1, curveSegments:7,
    }),brim,0,.249,0);
    peak.rotation.x = Math.PI/2;
  } else {
    oval(group,brim,[0,.26,backwards ? -.36 : .372],[.47,.035,.286])
      .rotation.x = backwards ? .08 : -.06;
  }
  oval(group,brim,[0,.581,0],[.055,.023,.055]);
  for (const side of [-1,1]) {
    tube(group,brim,.006,[[side*.29,.26,.345],[side*.235,.434,.305],
      [side*.115,.547,.16],[0,.58,0]]);
  }
  if (backwards) {
    // Visible adjustment strap and compact buckle at the front.
    tube(group,brim,.023,[[-.19,.278,.394],[0,.278,.431],[.19,.278,.394]]);
    oval(group,fabric(0xde7755),[.09,.278,.426],[.045,.027,.015]);
    return;
  }
  if (flat) return;
  const badge = mesh(group,new T.CircleGeometry(.076,26),white,0,.391,.397);
  badge.rotation.x = -.46;
  tube(group,brim,.012,[[-.04,.396,.416],[0,.362,.425],[.04,.413,.4]]);
}

function bow(group, tie = false) {
  const ribbon = new T.Group();
  group.add(ribbon);
  const silk = fabric(tie ? 0xb11840 : 0xf34383);
  const knot = fabric(tie ? 0xf64450 : 0xff88b6);
  ribbon.position.set(...(tie ? [0,.363,.482] : [-.22,.365,.235]));
  if (tie) {
    knit(group,silk,[[.375,.42,.35],[.38,.505,.46],[.453,.484,.447],
      [.463,.39,.32]],0,.039);
  } else {
    ribbon.rotation.set(-.42,-.41,.32);
    ribbon.scale.setScalar(1.14);
  }
  for (const side of [-1,1]) {
    const loop = new T.Group();
    ribbon.add(loop);
    loop.rotation.z = -side*Math.PI/2;
    knit(loop,silk,[[.015,.042,.037],[.12,.098,.062],[.18,.113,.071],
      [.211,.102,.058],[.22,.06,.034],[.22,0,0]]);
    tube(loop,knot,.008,[[0,.043,.047],[0,.086,.055],[0,.125,.062]]);
  }
  oval(ribbon,knot,[0,0,.035],[.067,.076,.073]);
}

function crown(group) {
  const gold = new T.MeshStandardMaterial({color:0xffb62c,metalness:.58,roughness:.29});
  const edge = new T.MeshStandardMaterial({color:0xffda67,metalness:.38,roughness:.28});
  const jewel = new T.MeshStandardMaterial({color:0xcb235b,roughness:.2});
  const band = new T.CylinderGeometry(.39,.341,.244,64,1,true);
  const points = band.attributes.position;
  for (let i = 0; i <= 64; i++) {
    points.setY(i, .157 - .158*Math.abs(Math.sin(i*Math.PI/8)));
  }
  band.computeVertexNormals();
  gold.side = T.DoubleSide;
  mesh(group,band,gold,0,.48,0);
  for (const h of [.361,.437]) {
    mesh(group,new T.TorusGeometry(h === .361 ? .344 : .36,.018,8,48),edge,0,h,0)
      .rotation.x = Math.PI/2;
  }
  for (let i = 0; i < 8; i++) {
    const a = i*Math.PI/4;
    const x = Math.sin(a), z = Math.cos(a);
    oval(group,edge,[x*.39,.635,z*.39],[.034,.034,.034]);
    const gem = mesh(group,new T.OctahedronGeometry(.063),jewel,x*.377,.494,z*.377);
    gem.scale.set(.73,1,.48);
    gem.rotation.y = a;
  }
}

function necklace(group) {
  const gold = new T.MeshStandardMaterial({color:0xffbd47,metalness:.43,roughness:.3});
  const path = new T.CatmullRomCurve3(Array.from({length:32},(_,i) => {
    const a = i * Math.PI/16;
    const front = Math.cos(a);
    // Hug the narrower shoulders at the back, reaching forward over the chest.
    const width = .476 + .068 * front;
    const depth = .362 + .123 * Math.max(0,front);
    return new T.Vector3(width*Math.sin(a),.417-.191*front,depth*front);
  }),true);
  mesh(group,new T.TubeGeometry(path,64,.017,8,true),gold);
  mesh(group,new T.TorusGeometry(.032,.011,8,18),gold,0,.205,.497);
  const heart = new T.Shape();
  heart.moveTo(0,-.108);
  heart.bezierCurveTo(-.216,.051,-.061,.13,0,.058);
  heart.bezierCurveTo(.061,.13,.216,.051,0,-.108);
  const charm = new T.ExtrudeGeometry(heart,{
    depth:.025,bevelThickness:.012,bevelSize:.009,bevelSegments:3,curveSegments:12,
  });
  mesh(group,charm,gold,0,.121,.48);
  mesh(group,charm,new T.MeshStandardMaterial({color:0xfb2765,roughness:.25}),0,.121,.508)
    .scale.set(.81,.81,.72);
}

function bucket(group) {
  const green = fabric(0x198347), underside = fabric(0x0b5535);
  knit(group,green,[
    [.195,.61,.50],[.23,.593,.485],[.305,.515,.427],[.46,.447,.373],
    [.516,.381,.312],[.522,.28,.229],[.522,0,0],
  ],0,.018);
  knit(group,underside,[[.21,.46,.36],[.188,.606,.497],[.195,.612,.501]],
    0,.018);
  knit(group,fabric(0xf4ce42),[[.296,.522,.433],[.313,.515,.431],
    [.345,.5,.418],[.355,.495,.414]],0,.018);
}

function chain(group, color, studded = false) {
  const metal = new T.MeshStandardMaterial({color,metalness:.72,roughness:.27});
  const count = studded ? 34 : 38;
  const link = new T.TorusGeometry(studded ? .048 : .042,.011,6,12);
  const geometry = [];
  const tangent = new T.Vector3();
  const up = new T.Vector3(0,1,0);
  const position = a => {
    const front = Math.cos(a);
    return new T.Vector3((.46+.08*front)*Math.sin(a),.401-.178*front,
      (.36+.139*Math.max(0,front))*front);
  };
  for (let i=0; i<count; i++) {
    const a = i*2*Math.PI/count;
    tangent.subVectors(position(a+.01),position(a-.01)).normalize();
    const across = new T.Vector3().crossVectors(up,tangent).normalize();
    const height = new T.Vector3().crossVectors(tangent,across);
    const transform = new T.Matrix4().makeBasis(tangent,height,across)
      .multiply(new T.Matrix4().makeRotationX(i%2 ? .97 : -.29))
      .scale(new T.Vector3(1.35,.73,1)).setPosition(position(a));
    geometry.push(link.clone().applyMatrix4(transform));
  }
  mesh(group,mergeGeometries(geometry),metal);
  link.dispose();
  for (const segment of geometry) segment.dispose();
  if (studded) {
    const ice = fabric(0xbbefff), pale = fabric(0xf2fcff);
    for (let i = -6; i <= 6; i++) {
      const p = position(i * 2 * Math.PI / count);
      const stone = mesh(group,new T.OctahedronGeometry(.027),
        i % 2 ? ice : pale,p.x,p.y+.009,p.z+.043);
      stone.scale.set(1,.83,.57);
      stone.rotation.z = i * .23;
    }
  }
}

function cowboyHat(group) {
  const felt = fabric(0xa2603b), edge = fabric(0x713b29), band = fabric(0x452929);
  const brim = knit(group,edge,[[.247,.42,.355],[.21,.69,.51],
    [.235,.73,.55],[.269,.71,.54],[.273,.50,.404]],0,.025);
  const positions = brim.geometry.attributes.position;
  for (let i = 0; i < positions.count; i++) {
    positions.setY(i,positions.getY(i)+.15*(positions.getX(i)/.73)**4);
  }
  brim.geometry.computeVertexNormals();
  knit(group,felt,[[.252,.49,.402],[.32,.476,.388],[.465,.424,.342,.012],
    [.557,.355,.286,.014],[.575,.24,.214,.018],[.53,0,0,.03]]);
  knit(group,band,[[.284,.487,.405],[.31,.484,.401],[.341,.473,.39]]);
  mesh(group,new T.BoxGeometry(.083,.051,.025),fabric(0xddac65),0,.317,.406);
}

function gamerHeadset(group) {
  const graphite = fabric(0x25243a), padding = fabric(0x443c5e);
  const violet = fabric(0x8c60e7), mint = fabric(0x68ebcd);
  tube(group,graphite,.048,[[-.55,.04,-.02],[-.51,.42,-.023],
    [-.34,.63,-.025],[0,.70,-.026],[.34,.63,-.025],[.51,.42,-.023],[.55,.04,-.02]]);
  tube(group,violet,.024,[[-.46,.43,-.049],[-.31,.63,-.056],
    [0,.722,-.057],[.31,.63,-.056],[.46,.43,-.049]]);
  for (const side of [-1,1]) {
    oval(group,padding,[side*.524,.008,-.015],[.065,.169,.149]);
    oval(group,graphite,[side*.579,.008,-.015],[.079,.179,.146]);
    oval(group,violet,[side*.629,.013,-.019],[.039,.119,.096]);
    oval(group,mint,[side*.654,.022,-.017],[.014,.064,.048]);
  }
  tube(group,graphite,.021,[[-.593,-.09,.046],[-.56,-.183,.241],[-.36,-.224,.465]]);
  oval(group,mint,[-.35,-.224,.472],[.064,.034,.034]);
}

function futuristicVisor(group) {
  const frame = fabric(0x242750), cyan = fabric(0x63eadc);
  const optic = new T.MeshStandardMaterial({color:0x4f7fcb,metalness:.26,roughness:.32});
  const shape = new T.Shape();
  shape.moveTo(-.49,.135);
  shape.lineTo(-.39,.229); shape.lineTo(.39,.229); shape.lineTo(.49,.135);
  shape.lineTo(.386,-.035); shape.lineTo(.119,-.073); shape.lineTo(0,-.028);
  shape.lineTo(-.119,-.073); shape.lineTo(-.386,-.035); shape.closePath();
  const shell = new T.ExtrudeGeometry(shape,{depth:.026,bevelEnabled:false});
  const bow = part => {
    const points = part.attributes.position;
    for (let i = 0; i < points.count; i++) points.setZ(i,points.getZ(i)-.43*points.getX(i)**2);
    part.computeVertexNormals();
    return part;
  };
  mesh(group,bow(shell.clone()),frame,0,0,.519);
  const lens = shell.scale(.91,.77,.5).translate(0,.018,.024);
  mesh(group,bow(lens),optic,0,0,.529);
  for (const side of [-1,1]) {
    tube(group,frame,.027,[[side*.46,.14,.47],[side*.51,.127,.239],[side*.5,.089,.105]]);
  }
  tube(group,cyan,.011,[[-.37,.129,.511],[-.245,.153,.55],[0,.163,.57],
    [.245,.153,.55],[.37,.129,.511]]);
}

function wizardHat(group) {
  const cloth = fabric(0x443176), underside = fabric(0x302456), gold = fabric(0xffd185);
  knit(group,underside,[[.251,.44,.359],[.222,.64,.508],[.251,.645,.512],
    [.281,.55,.439],[.286,.469,.383]],0,.055);
  knit(group,cloth,[[.252,.49,.409],[.355,.451,.371],[.485,.367,.301,0,-.025],
    [.633,.267,.222,-.01,-.071],[.749,.171,.148,-.014,-.139],
    [.808,.088,.083,0,-.23],[.796,.037,.039,.029,-.326],[.763,0,0,.045,-.382]]);
  knit(group,fabric(0x7050a4),[[.292,.481,.399],[.319,.477,.393],[.365,.446,.37]]);
  const star = new T.Shape();
  for (let i = 0; i < 10; i++) {
    const a = Math.PI/2 + i*Math.PI/5;
    const r = i % 2 ? .037 : .082;
    if (i === 0) star.moveTo(r*Math.cos(a),r*Math.sin(a));
    else star.lineTo(r*Math.cos(a),r*Math.sin(a));
  }
  star.closePath();
  const badge = mesh(group,new T.ExtrudeGeometry(star,{depth:.009,bevelEnabled:false}),
    gold,.103,.406,.381);
  badge.rotation.set(-.45,.20,-.15);
}

function spaceHelmet(group) {
  const ceramic = fabric(0xe3e9e8), gasket = fabric(0x273b55);
  const orange = fabric(0xf49d56), teal = fabric(0x4bccb7);
  // Leave the face open so the beak, expressions and face slot stay visible.
  const opening = .96;
  const shell = new T.SphereGeometry(1,32,18,0,Math.PI*2,opening,Math.PI-opening);
  shell.rotateX(Math.PI/2).scale(.659,.603,.643);
  mesh(group,shell,ceramic,0,.047,.025);
  const rim = mesh(group,new T.TorusGeometry(1,.06,6,32),gasket,
    0,.047,.025+.643*Math.cos(opening));
  rim.scale.set(.659*Math.sin(opening),.603*Math.sin(opening),.46);
  const trim = mesh(group,new T.TorusGeometry(1,.025,6,32),orange,0,.047,.399);
  trim.scale.set(.563,.518,.40);
  for (const side of [-1,1]) {
    oval(group,gasket,[side*.626,.025,.033],[.077,.155,.16]);
    oval(group,ceramic,[side*.677,.025,.033],[.045,.118,.119]);
    oval(group,teal,[side*.709,.025,.062],[.018,.055,.053]);
  }
}

function santaHat(group) {
  const velvet = fabric(0xca2134), fur = fabric(0xfff5e7);
  knit(group,velvet,[
    [.277,.50,.42],[.38,.482,.393],[.48,.42,.338,.004,.029],
    [.59,.326,.259,.008,.08],[.679,.219,.18,.012,.168],
    [.721,.128,.107,.016,.258],[.702,.077,.069,.027,.375],
    [.646,.046,.048,.058,.451],[.61,0,0,.073,.47],
  ],18);
  knit(group,fur,[[.225,.45,.365],[.217,.509,.424],[.247,.539,.451],
    [.313,.525,.435],[.352,.487,.4],[.338,.466,.379]],26);
  oval(group,fur,[.47,.598,.073],[.107,.103,.101]);
}

function antlers(group) {
  const leather = fabric(0x4d291e), wood = fabric(0xa97448), tip = fabric(0xd49c63);
  knit(group,leather,[[.235,.479,.393],[.253,.517,.432],[.285,.509,.43],
    [.303,.476,.4]],0,.022);
  const rack = new T.Group();
  rack.scale.y = .85;
  rack.position.y = .042;
  group.add(rack);
  for (const side of [-1,1]) {
    const branch = (radius,points) => tube(rack,wood,radius,
      points.map(([x,y,z]) => [x*side,y,z]));
    branch(.042,[[.36,.276,.06],[.44,.43,.049],[.55,.59,.028],[.65,.74,-.045]]);
    branch(.032,[[.488,.51,.041],[.387,.603,.069],[.351,.718,.038]]);
    branch(.026,[[.568,.623,.015],[.526,.716,.058],[.493,.806,.06]]);
    for (const [x,y,z,r] of [[.65,.74,-.045,.041],[.351,.718,.038,.032],[.493,.806,.06,.026]]) {
      oval(rack,tip,[x*side,y,z],[r,r*1.19,r]);
    }
  }
}

function beard(group) {
  const cream = fabric(0xf3e9db), soft = fabric(0xfff9f0);
  // A cupped profile hugs the cheeks and leaves the beak and eyes uncovered.
  oval(group,cream,[0,-.301,.405],[.322,.188,.147]);
  for (const side of [-1,1]) {
    oval(group,soft,[.229*side,-.241,.432],[.131,.103,.083]).rotation.z = side*.34;
    oval(group,soft,[.175*side,-.339,.472],[.124,.133,.077]).rotation.z = -side*.32;
    oval(group,cream,[.094*side,-.403,.475],[.102,.131,.074]).rotation.z = -side*.23;
    oval(group,soft,[.097*side,-.197,.51],[.129,.055,.062]).rotation.z = side*.22;
  }
  oval(group,soft,[0,-.429,.485],[.111,.123,.078]);
}

// One local factory per known item. No server-supplied paths or executable code.
const items = new Map([
  ['pink_beanie', {slot:'head', build:beanie}],
  ['sunglasses', {slot:'face', build:sunglasses}],
  ['scarf', {slot:'neck', build:scarf}],
  ['lilac_beanie', {slot:'head', build:g => beanie(g,0x8761d6,0xc0a0ff)}],
  ['blue_cap', {slot:'head', build:cap}],
  ['duck_hat', {slot:'head', build:g => cap(g,true)}],
  ['pink_bow', {slot:'head', build:bow}],
  ['gold_crown', {slot:'head', build:crown}],
  ['heart_glasses', {slot:'face', build:g => sunglasses(g,'heart')}],
  ['round_glasses', {slot:'face', build:g => sunglasses(g,'round')}],
  ['pink_scarf', {slot:'neck', build:g => scarf(g,0xe34283,0xff85ab)}],
  ['lilac_scarf', {slot:'neck', build:g => scarf(g,0x8461cf,0xc299ff)}],
  ['bow_tie', {slot:'neck', build:g => bow(g,true)}],
  ['heart_necklace', {slot:'neck', build:necklace}],
  ['rainbow_scarf', {slot:'neck', build:g => scarf(g,0x8153cc,0xf2426f,true)}],
  ['mirrored_glasses', {slot:'face', build:g => sunglasses(g,'mirror')}],
  ['sport_glasses', {slot:'face', build:g => sunglasses(g,'sport')}],
  ['gold_chain', {slot:'neck', build:g => chain(g,0xffca56)}],
  ['silver_chain', {slot:'neck', build:g => chain(g,0xd2e2ee)}],
  ['black_flat_cap', {slot:'head', build:g => cap(g,false,'black')}],
  ['red_backward_cap', {slot:'head', build:g => cap(g,false,'red')}],
  ['brazil_bucket_hat', {slot:'head', build:bucket}],
  ['black_beanie', {slot:'head', build:g => beanie(g,0x191b24,0x2b2f39,false)}],
  ['dark_plaid_scarf', {slot:'neck', build:g => scarf(g,0x242733,0x333947,false,true)}],
  ['santa_hat', {slot:'head', build:santaHat}],
  ['reindeer_antlers', {slot:'head', build:antlers}],
  ['santa_beard', {slot:'beard', build:beard}],
  ['cowboy_hat', {slot:'head', build:cowboyHat}],
  ['gamer_headset', {slot:'head', build:gamerHeadset}],
  ['futuristic_visor', {slot:'face', build:futuristicVisor}],
  ['wizard_hat', {slot:'head', build:wizardHat}],
  ['iced_chain', {slot:'neck', build:g => chain(g,0xb9d2e7,true)}],
  ['space_helmet', {slot:'head', build:spaceHelmet}],
]);

// The undecorated model defines the baseline. Leave room for the pom even
// at the peak of Celebrate, without changing the GLB or its animation tracks.
export function frameMascot(camera, height, hat) {
  const lift = hat ? .19 : 0;
  camera.position.set(.15, .07 + lift, height * 2.05 * (hat ? 1.215 : 1));
  camera.lookAt(0, lift, 0);
}

// Knit stripes, stitches and pom-poms are rigid relative to their anchor.
// Bake their transforms and linear colours once, retaining the original normals.
// Keep reflective, transparent, mirrored and double-sided parts independent.
function batchFabric(group) {
  const parts = [];
  group.updateMatrixWorld(true);
  group.traverse(part => {
    const m = part.material;
    if (part.isMesh && m.isMeshStandardMaterial && m.roughness === .92 &&
        !m.map && !m.transparent && m.side === T.FrontSide && part.matrixWorld.determinant() > 0) {
      parts.push(part);
    }
  });
  if (parts.length < 2) return;
  const geometries = parts.map(part => {
    const geo = part.geometry.clone().applyMatrix4(part.matrixWorld);
    geo.deleteAttribute('uv');
    const count = geo.attributes.position.count;
    if (!geo.index) geo.setIndex(Array.from({length:count}, (_,i) => i));
    const colors = new Float32Array(count * 3);
    for (let i = 0; i < colors.length; i += 3) part.material.color.toArray(colors, i);
    geo.setAttribute('color', new T.BufferAttribute(colors, 3));
    return geo;
  });
  const combined = mergeGeometries(geometries);
  if (!combined) return;
  const originals = new Set(parts.flatMap(part => [part.geometry, part.material]));
  for (const part of parts) part.removeFromParent();
  for (const original of originals) original.dispose();
  const material = fabric(0xffffff);
  material.vertexColors = true;
  mesh(group, combined, material);
}

export function wardrobe(model) {
  const slots = {head:'Head', face:'Head', neck:'Body', beard:'Head'};
  const attached = new Map();
  // Bounded to one recently removed item per slot for A/B previews.
  const spare = new Map();
  return function equip(equipment) {
    for (const [slot, node] of Object.entries(slots)) {
      const item = items.get(equipment?.[slot]);
      const next = item?.slot === slot ? item : undefined;
      const previous = attached.get(slot);
      if (previous?.item === next) continue;
      let reusable;
      if (spare.get(slot)?.item === next && next) {
        reusable = spare.get(slot).group;
        spare.delete(slot);
      }
      if (previous) {
        previous.group.removeFromParent();
        const evicted = spare.get(slot);
        if (evicted) {
          const resources = new Set();
          evicted.group.traverse(part => {
            if (!part.isMesh) return;
            resources.add(part.geometry).add(part.material);
            if (part.material.map) resources.add(part.material.map);
          });
          for (const resource of resources) resource.dispose();
        }
        spare.set(slot, previous);
        attached.delete(slot);
      }
      const parent = model.getObjectByName(node);
      if (!parent || !next) continue;
      const group = reusable ?? new T.Group();
      if (!reusable) {
        group.name = equipment[slot];
        next.build(group);
        batchFabric(group);
      }
      parent.add(group);
      attached.set(slot, {item:next, group});
    }
    return attached.has('head');
  };
}
