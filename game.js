if (typeof THREE === 'undefined') {
  document.body.innerHTML += '<div style="position:fixed;top:40%;left:10%;right:10%;background:#b91c1c;color:#fff;padding:16px;border-radius:8px;z-index:999;text-align:center;">3D Engine failed to load. Check internet connection and refresh!</div>';
  throw new Error('THREE not loaded');
}

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x87ceeb);
scene.fog = new THREE.FogExp2(0xdbeafe, 0.0055);
const camera = new THREE.PerspectiveCamera(58, window.innerWidth / window.innerHeight, 0.1, 450);
const renderer = new THREE.WebGLRenderer({ antialias: true });
renderer.setSize(window.innerWidth, window.innerHeight);
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.domElement.id = 'game-canvas';
document.body.appendChild(renderer.domElement);

scene.add(new THREE.HemisphereLight(0xe0f2fe, 0x78350f, 1.0));
const sun = new THREE.DirectionalLight(0xffedd5, 1.5);
sun.position.set(50, 75, 40);
scene.add(sun);

function makeSign(bg, fg, l1, l2 = '', sz = 44) {
  const c = document.createElement('canvas'); c.width = 512; c.height = 200;
  const ctx = c.getContext('2d'); ctx.fillStyle = bg; ctx.fillRect(0, 0, 512, 200);
  ctx.fillStyle = fg; ctx.font = `bold ${sz}px sans-serif`; ctx.textAlign = 'center';
  ctx.fillText(l1, 256, l2 ? 75 : 115);
  if (l2) { ctx.font = 'bold 32px sans-serif'; ctx.fillText(l2, 256, 135); }
  return new THREE.CanvasTexture(c);
}

const soil = new THREE.Mesh(new THREE.PlaneGeometry(500, 500), new THREE.MeshStandardMaterial({ color: 0x78553a }));
soil.rotation.x = -Math.PI / 2; scene.add(soil);
const walk = new THREE.Mesh(new THREE.PlaneGeometry(48, 500), new THREE.MeshStandardMaterial({ color: 0x9ca3af }));
walk.rotation.x = -Math.PI / 2; walk.position.set(2, 0.02, 0); scene.add(walk);
const r553 = new THREE.Mesh(new THREE.PlaneGeometry(18, 500), new THREE.MeshStandardMaterial({ color: 0x27272a }));
r553.rotation.x = -Math.PI / 2; r553.position.set(2, 0.04, 0); scene.add(r553);

for (let z = -120; z < 120; z += 4) {
  const dash = new THREE.Mesh(new THREE.PlaneGeometry(0.3, 2), new THREE.MeshBasicMaterial({ color: 0xffffff }));
  dash.rotation.x = -Math.PI / 2; dash.position.set(2, 0.05, z); scene.add(dash);
  const curb = new THREE.Mesh(new THREE.BoxGeometry(0.4, 0.16, 2), new THREE.MeshStandardMaterial({ color: z % 8 === 0 ? 0xdc2626 : 0xffffff }));
  curb.position.set(-7.1, 0.08, z); scene.add(curb);
}

const mall = new THREE.Mesh(new THREE.BoxGeometry(24, 14, 70), new THREE.MeshStandardMaterial({ color: 0xd6d3d1 }));
mall.position.set(32, 7, -18); scene.add(mall);
const mallSign = new THREE.Mesh(new THREE.PlaneGeometry(22, 5.5), new THREE.MeshBasicMaterial({ map: makeSign('#e7e5e4', '#1c1917', 'EVATON MALL', '', 56) }));
mallSign.position.set(19.9, 10.5, -18); mallSign.rotation.y = -Math.PI / 2; scene.add(mallSign);
const r553Board = new THREE.Mesh(new THREE.BoxGeometry(5.6, 2.4, 0.2), new THREE.MeshBasicMaterial({ map: makeSign('#065f46', '#facc15', 'R553', 'GOLDEN HIGHWAY ↑', 48) }));
r553Board.position.set(12.5, 4.8, -24); scene.add(r553Board);

const player = new THREE.Group();
const pBody = new THREE.Mesh(new THREE.BoxGeometry(0.7, 1.0, 0.4), new THREE.MeshStandardMaterial({ color: 0x111111 })); pBody.position.y = 1.2;
const pHead = new THREE.Mesh(new THREE.SphereGeometry(0.22), new THREE.MeshStandardMaterial({ color: 0x3d2314 })); pHead.position.y = 1.92;
const pLegs = new THREE.Mesh(new THREE.BoxGeometry(0.65, 0.8, 0.38), new THREE.MeshStandardMaterial({ color: 0x1e293b })); pLegs.position.y = 0.4;
player.add(pBody, pHead, pLegs);
player.position.set(-8.5, 0, 6);
scene.add(player);

const car = new THREE.Group();
const cBody = new THREE.Mesh(new THREE.BoxGeometry(2.1, 0.85, 4.5), new THREE.MeshStandardMaterial({ color: 0xb91c1c, metalness: 0.6, roughness: 0.2 })); cBody.position.y = 0.65;
const cRoof = new THREE.Mesh(new THREE.BoxGeometry(1.75, 0.6, 2.2), new THREE.MeshStandardMaterial({ color: 0x111827 })); cRoof.position.set(0, 1.25, -0.15);
car.add(cBody, cRoof);
car.position.set(-5.2, 0, 3);
scene.add(car);

const taxis = [];
for (let i = 0; i < 4; i++) {
  const tx = new THREE.Mesh(new THREE.BoxGeometry(2.05, 1.95, 4.9), new THREE.MeshStandardMaterial({ color: 0xffffff }));
  const nb = i % 2 === 0; tx.position.set(nb ? -2.2 : 6.2, 1.0, -90 + i * 55); tx.userData.s = nb ? -0.28 : 0.28;
  scene.add(tx); taxis.push(tx);
}

const input = { x: 0, z: 0, sprint: false };
let inCar = false, carSpeed = 0, velY = 0, grounded = true, joyActive = false;
const joyZone = document.getElementById('joystick-zone'), joyKnob = document.getElementById('joystick-knob');

joyZone.addEventListener('touchstart', (e) => { e.preventDefault(); joyActive = true; });
window.addEventListener('touchmove', (e) => {
  if (!joyActive || !e.touches[0]) return;
  const t = e.touches[0], r = joyZone.getBoundingClientRect();
  let dx = t.clientX - (r.left + r.width / 2), dy = t.clientY - (r.top + r.height / 2);
  const d = Math.hypot(dx, dy); if (d > 35) { dx = (dx / d) * 35; dy = (dy / d) * 35; }
  joyKnob.style.transform = `translate(${dx}px, ${dy}px)`;
  input.x = dx / 35; input.z = dy / 35;
}, { passive: false });
window.addEventListener('touchend', () => { joyActive = false; joyKnob.style.transform = 'translate(0,0)'; input.x = 0; input.z = 0; });

document.getElementById('btn-car').addEventListener('click', () => {
  if (!inCar && player.position.distanceTo(car.position) < 4.5) { inCar = true; player.visible = false; }
  else if (inCar) { inCar = false; player.visible = true; player.position.copy(car.position).add(new THREE.Vector3(2.2, 0, 0)); }
});
document.getElementById('btn-jump').addEventListener('click', () => { if (!inCar && grounded) { velY = 0.22; grounded = false; } });
document.getElementById('btn-sprint').addEventListener('touchstart', () => input.sprint = true);
document.getElementById('btn-sprint').addEventListener('touchend', () => input.sprint = false);

window.addEventListener('resize', () => {
  camera.aspect = window.innerWidth / window.innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(window.innerWidth, window.innerHeight);
});

const mCtx = document.getElementById('minimap').getContext('2d');
function animate() {
  requestAnimationFrame(animate);
  taxis.forEach(t => { t.position.z += t.userData.s; if (t.position.z > 140) t.position.z = -140; if (t.position.z < -140) t.position.z = 140; });
  if (inCar) {
    if (input.z < -0.1) carSpeed = Math.min(carSpeed + 0.018, 0.75);
    else if (input.z > 0.1) carSpeed = Math.max(carSpeed - 0.025, -0.25);
    else carSpeed *= 0.96;
    if (Math.abs(carSpeed) > 0.02) car.rotation.y -= input.x * 0.038 * Math.sign(carSpeed);
    car.position.x -= Math.sin(car.rotation.y) * carSpeed; car.position.z -= Math.cos(car.rotation.y) * carSpeed;
    const off = new THREE.Vector3(0, 3.6, 7.8).applyAxisAngle(new THREE.Vector3(0, 1, 0), car.rotation.y);
    camera.position.lerp(car.position.clone().add(off), 0.1); camera.lookAt(car.position.clone().add(new THREE.Vector3(0, 1.3, 0)));
  } else {
    const sp = input.sprint ? 0.18 : 0.09;
    if (Math.hypot(input.x, input.z) > 0.1) {
      const a = Math.atan2(input.x, input.z); player.rotation.y = a;
      player.position.x += Math.sin(a) * sp; player.position.z += Math.cos(a) * sp;
    }
    player.position.y += velY; if (player.position.y > 0) velY -= 0.012; else { player.position.y = 0; velY = 0; grounded = true; }
    camera.position.lerp(new THREE.Vector3(player.position.x + 1.2, player.position.y + 2.8, player.position.z + 5.8), 0.12);
    camera.lookAt(player.position.clone().add(new THREE.Vector3(0, 1.4, 0)));
  }
  const tgt = inCar ? car : player;
  mCtx.clearRect(0, 0, 110, 110); mCtx.fillStyle = '#374151'; mCtx.fillRect(50 - tgt.position.x, 0, 18, 110);
  mCtx.fillStyle = '#facc15'; mCtx.beginPath(); mCtx.arc(55, 55, 4, 0, Math.PI * 2); mCtx.fill();
  renderer.render(scene, camera);
}
animate();
