const scene = new THREE.Scene();
scene.background = new THREE.Color(0x87ceeb);
const camera = new THREE.PerspectiveCamera(60, window.innerWidth / window.innerHeight, 0.1, 400);
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setSize(window.innerWidth, window.innerHeight);
renderer.domElement.id = 'c';
document.body.appendChild(renderer.domElement);

scene.add(new THREE.HemisphereLight(0xffffff, 0x444444, 1.1));
const sun = new THREE.DirectionalLight(0xfff5e4, 1.2);
sun.position.set(40, 60, 30); scene.add(sun);

function signTex(bg, fg, t1, t2 = '') {
  const cv = document.createElement('canvas'); cv.width = 512; cv.height = 180;
  const cx = cv.getContext('2d'); cx.fillStyle = bg; cx.fillRect(0, 0, 512, 180);
  cx.fillStyle = fg; cx.font = 'bold 44px sans-serif'; cx.textAlign = 'center';
  cx.fillText(t1, 256, t2 ? 70 : 105);
  if (t2) { cx.font = 'bold 28px sans-serif'; cx.fillText(t2, 256, 125); }
  return new THREE.CanvasTexture(cv);
}

// Ground, Sidewalk & R553 Highway
const ground = new THREE.Mesh(new THREE.PlaneGeometry(400, 400), new THREE.MeshStandardMaterial({ color: 0x78553a }));
ground.rotation.x = -Math.PI / 2; scene.add(ground);
const walk = new THREE.Mesh(new THREE.PlaneGeometry(44, 400), new THREE.MeshStandardMaterial({ color: 0x9ca3af }));
walk.rotation.x = -Math.PI / 2; walk.position.set(2, 0.02, 0); scene.add(walk);
const road = new THREE.Mesh(new THREE.PlaneGeometry(18, 400), new THREE.MeshStandardMaterial({ color: 0x222222 }));
road.rotation.x = -Math.PI / 2; road.position.set(2, 0.04, 0); scene.add(road);

for (let z = -120; z < 120; z += 4) {
  const dash = new THREE.Mesh(new THREE.PlaneGeometry(0.3, 2), new THREE.MeshBasicMaterial({ color: 0xffffff }));
  dash.rotation.x = -Math.PI / 2; dash.position.set(2, 0.05, z); scene.add(dash);
  const curb = new THREE.Mesh(new THREE.BoxGeometry(0.4, 0.16, 2), new THREE.MeshStandardMaterial({ color: z % 8 === 0 ? 0xdc2626 : 0xffffff }));
  curb.position.set(-7.1, 0.08, z); scene.add(curb);
}

// Evaton Mall & R553 Sign
const mall = new THREE.Mesh(new THREE.BoxGeometry(22, 13, 65), new THREE.MeshStandardMaterial({ color: 0xd6d3d1 }));
mall.position.set(30, 6.5, -18); scene.add(mall);
const mSign = new THREE.Mesh(new THREE.PlaneGeometry(20, 5), new THREE.MeshBasicMaterial({ map: signTex('#e7e5e4', '#111', 'EVATON MALL') }));
mSign.position.set(18.9, 10, -18); mSign.rotation.y = -Math.PI / 2; scene.add(mSign);
const hSign = new THREE.Mesh(new THREE.BoxGeometry(5.5, 2.2, 0.2), new THREE.MeshBasicMaterial({ map: signTex('#065f46', '#facc15', 'R553', 'GOLDEN HIGHWAY ↑') }));
hSign.position.set(12.5, 4.6, -24); scene.add(hSign);

// Player & Red Sedan
const player = new THREE.Group();
const pTorso = new THREE.Mesh(new THREE.BoxGeometry(0.7, 0.95, 0.4), new THREE.MeshStandardMaterial({ color: 0x111111 })); pTorso.position.y = 1.25;
const pHead = new THREE.Mesh(new THREE.SphereGeometry(0.22), new THREE.MeshStandardMaterial({ color: 0x3d2314 })); pHead.position.y = 1.95;
const pLegs = new THREE.Mesh(new THREE.BoxGeometry(0.65, 0.8, 0.38), new THREE.MeshStandardMaterial({ color: 0x1e293b })); pLegs.position.y = 0.4;
player.add(pTorso, pHead, pLegs); player.position.set(-8.5, 0, 6); scene.add(player);

const car = new THREE.Group();
const cBody = new THREE.Mesh(new THREE.BoxGeometry(2.1, 0.85, 4.5), new THREE.MeshStandardMaterial({ color: 0xb91c1c })); cBody.position.y = 0.65;
const cTop = new THREE.Mesh(new THREE.BoxGeometry(1.75, 0.6, 2.2), new THREE.MeshStandardMaterial({ color: 0x111827 })); cTop.position.set(0, 1.25, -0.15);
car.add(cBody, cTop); car.position.set(-5.2, 0, 3); scene.add(car);

// SA Left-Hand Quantum Taxis
const taxis = [];
for (let i = 0; i < 4; i++) {
  const tx = new THREE.Mesh(new THREE.BoxGeometry(2.05, 1.95, 4.9), new THREE.MeshStandardMaterial({ color: 0xffffff }));
  const nb = i % 2 === 0; tx.position.set(nb ? -2.2 : 6.2, 1.0, -90 + i * 55); tx.userData.s = nb ? -0.28 : 0.28;
  scene.add(tx); taxis.push(tx);
}

// Touch Controls
const inp = { x: 0, z: 0, sprint: false };
let inCar = false, spd = 0, vy = 0, gnd = true, active = false;
const jZone = document.getElementById('joy-zone'), jKnob = document.getElementById('joy-knob');
jZone.addEventListener('touchstart', (e) => { e.preventDefault(); active = true; }, { passive: false });
window.addEventListener('touchmove', (e) => {
  if (!active || !e.touches) return;
  const t = e.touches, r = jZone.getBoundingClientRect();
  let dx = t.clientX - (r.left + r.width / 2), dy = t.clientY - (r.top + r.height / 2);
  const d = Math.hypot(dx, dy); if (d > 35) { dx = (dx / d) * 35; dy = (dy / d) * 35; }
  jKnob.style.transform = `translate(${dx}px, ${dy}px)`; inp.x = dx / 35; inp.z = dy / 35;
}, { passive: false });
window.addEventListener('touchend', () => { active = false; jKnob.style.transform = 'translate(0,0)'; inp.x = 0; inp.z = 0; });

document.getElementById('btn-car').addEventListener('click', () => {
  if (!inCar && player.position.distanceTo(car.position) < 5) { inCar = true; player.visible = false; }
  else if (inCar) { inCar = false; player.visible = true; player.position.copy(car.position).add(new THREE.Vector3(2.2, 0, 0)); }
});
document.getElementById('btn-jump').addEventListener('click', () => { if (!inCar && gnd) { vy = 0.22; gnd = false; } });
document.getElementById('btn-sprint').addEventListener('touchstart', () => inp.sprint = true);
document.getElementById('btn-sprint').addEventListener('touchend', () => inp.sprint = false);

const mCtx = document.getElementById('minimap').getContext('2d');
function loop() {
  requestAnimationFrame(loop);
  taxis.forEach(t => { t.position.z += t.userData.s; if (t.position.z > 130) t.position.z = -130; if (t.position.z < -130) t.position.z = 130; });
  if (inCar) {
    if (inp.z < -0.1) spd = Math.min(spd + 0.018, 0.75);
    else if (inp.z > 0.1) spd = Math.max(spd - 0.025, -0.25);
    else spd *= 0.96;
    if (Math.abs(spd) > 0.02) car.rotation.y -= inp.x * 0.04 * Math.sign(spd);
    car.position.x -= Math.sin(car.rotation.y) * spd; car.position.z -= Math.cos(car.rotation.y) * spd;
    const off = new THREE.Vector3(0, 3.6, 7.8).applyAxisAngle(new THREE.Vector3(0, 1, 0), car.rotation.y);
    camera.position.lerp(car.position.clone().add(off), 0.12); camera.lookAt(car.position.clone().add(new THREE.Vector3(0, 1.3, 0)));
  } else {
    const s = inp.sprint ? 0.18 : 0.09;
    if (Math.hypot(inp.x, inp.z) > 0.1) {
      const a = Math.atan2(inp.x, inp.z); player.rotation.y = a;
      player.position.x += Math.sin(a) * s; player.position.z += Math.cos(a) * s;
    }
    player.position.y += vy; if (player.position.y > 0) vy -= 0.012; else { player.position.y = 0; vy = 0; gnd = true; }
    camera.position.lerp(new THREE.Vector3(player.position.x + 1.2, player.position.y + 2.8, player.position.z + 5.8), 0.12);
    camera.lookAt(player.position.clone().add(new THREE.Vector3(0, 1.4, 0)));
  }
  const tgt = inCar ? car : player;
  mCtx.clearRect(0, 0, 90, 90); mCtx.fillStyle = '#374151'; mCtx.fillRect(40 - tgt.position.x, 0, 16, 90);
  mCtx.fillStyle = '#facc15'; mCtx.beginPath(); mCtx.arc(45, 45, 4, 0, Math.PI * 2); mCtx.fill();
  renderer.render(scene, camera);
}
loop();
