const statusEl=document.querySelector('#status');
const loading=document.querySelector('#loading');
const hud=document.querySelector('#hud');
const setStatus=s=>{if(statusEl)statusEl.textContent=s};
addEventListener('error',e=>setStatus('Game error: '+(e.message||'unknown error')));
addEventListener('unhandledrejection',e=>setStatus('Game startup error: '+(e.reason?.message||String(e.reason||'unknown error'))));

let THREE;
try{THREE=await import('https://cdn.jsdelivr.net/npm/three@0.160.0/build/three.module.js')}
catch(e){try{THREE=await import('https://unpkg.com/three@0.160.0/build/three.module.js')}
catch(e2){setStatus('3D engine could not load. Check internet and reload.');throw e2}}

const scene=new THREE.Scene();
scene.background=new THREE.Color(0x9bc5e8);
scene.fog=new THREE.Fog(0x9bc5e8,115,430);
const camera=new THREE.PerspectiveCamera(62,innerWidth/innerHeight,.1,650);
let renderer;
try{
  renderer=new THREE.WebGLRenderer({canvas:document.querySelector('#game'),antialias:true,powerPreference:'high-performance'});
}catch(err){setStatus('This device could not start WebGL graphics. '+(err?.message||''));throw err}
renderer.setPixelRatio(Math.min(devicePixelRatio||1,1.35));
renderer.setSize(innerWidth,innerHeight);
renderer.outputColorSpace=THREE.SRGBColorSpace;
renderer.toneMapping=THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure=1.08;
renderer.shadowMap.enabled=false;

const hemi=new THREE.HemisphereLight(0xdceeff,0x534334,1.45);scene.add(hemi);
const sun=new THREE.DirectionalLight(0xffe5c4,2.1);sun.position.set(-55,90,45);scene.add(sun);

// Procedural studio/sky environment: PMREM supplies reflections to metallic paint and glass.
const pmrem=new THREE.PMREMGenerator(renderer);
const envScene=new THREE.Scene();
envScene.background=new THREE.Color(0xc8d9e8);
const envHemi=new THREE.HemisphereLight(0xffffff,0x77716a,1.6);envScene.add(envHemi);
const envSun=new THREE.DirectionalLight(0xfff0d7,3.0);envSun.position.set(-3,8,5);envScene.add(envSun);
const envFill=new THREE.DirectionalLight(0x9fc7ff,1.5);envFill.position.set(6,3,-5);envScene.add(envFill);
const envMap=pmrem.fromScene(envScene,0.04).texture;
scene.environment=envMap;
pmrem.dispose();

function canvasTexture(draw,w=512,h=512){
  const c=document.createElement('canvas');c.width=w;c.height=h;
  const ctx=c.getContext('2d');draw(ctx,w,h);
  const t=new THREE.CanvasTexture(c);t.colorSpace=THREE.SRGBColorSpace;
  t.wrapS=t.wrapT=THREE.RepeatWrapping;t.anisotropy=Math.min(4,renderer.capabilities.getMaxAnisotropy());
  return t;
}
function asphaltTexture(){
  return canvasTexture((ctx,w,h)=>{
    ctx.fillStyle='#292d31';ctx.fillRect(0,0,w,h);
    for(let i=0;i<22000;i++){const v=25+Math.random()*42;ctx.fillStyle='rgba('+v+','+v+','+v+',0.65)';const s=Math.random()*1.8+.4;ctx.fillRect(Math.random()*w,Math.random()*h,s,s)}
    for(let i=0;i<80;i++){ctx.fillStyle='rgba(8,10,12,.18)';ctx.beginPath();ctx.arc(Math.random()*w,Math.random()*h,Math.random()*7,0,Math.PI*2);ctx.fill()}
  });
}
function concreteTexture(){
  return canvasTexture((ctx,w,h)=>{
    ctx.fillStyle='#aaa69b';ctx.fillRect(0,0,w,h);
    for(let i=0;i<9000;i++){const v=125+Math.random()*65;ctx.fillStyle='rgba('+v+','+v+','+Math.max(0,v-8)+',.5)';ctx.fillRect(Math.random()*w,Math.random()*h,2,2)}
    ctx.strokeStyle='#77766f';ctx.lineWidth=3;ctx.strokeRect(0,0,w,h);ctx.beginPath();ctx.moveTo(w/2,0);ctx.lineTo(w/2,h);ctx.moveTo(0,h/2);ctx.lineTo(w,h/2);ctx.stroke();
  });
}
function facadeTexture(base='#c9b99e'){
  return canvasTexture((ctx,w,h)=>{
    ctx.fillStyle=base;ctx.fillRect(0,0,w,h);
    for(let y=18;y<h;y+=92){for(let x=18;x<w;x+=100){
      ctx.fillStyle='#344b58';ctx.fillRect(x,y,48,48);
      ctx.fillStyle='rgba(190,220,226,.45)';ctx.fillRect(x+4,y+4,18,40);
      ctx.fillStyle='rgba(20,30,35,.5)';ctx.fillRect(x+24,y+4,20,40);
    }}
    ctx.fillStyle='rgba(70,55,42,.12)';for(let i=0;i<500;i++)ctx.fillRect(Math.random()*w,Math.random()*h,2,8);
  });
}
const asphalt=asphaltTexture();asphalt.repeat.set(2,22);
const concrete=concreteTexture();concrete.repeat.set(30,30);
const roadMat=new THREE.MeshStandardMaterial({map:asphalt,roughness:.96});
const pavementMat=new THREE.MeshStandardMaterial({map:concrete,roughness:.92});
const groundMat=new THREE.MeshStandardMaterial({color:0x777c61,roughness:1});
function box(x,y,z,w,h,d,material,parent=scene){
  const o=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),material);o.position.set(x,y,z);parent.add(o);return o;
}

// Evaton street setting: asphalt, pavement edges, lane lines and road furniture.
const ground=new THREE.Mesh(new THREE.PlaneGeometry(700,700),groundMat);ground.rotation.x=-Math.PI/2;ground.position.y=-.16;scene.add(ground);
const road= new THREE.Mesh(new THREE.PlaneGeometry(28,520),roadMat);road.rotation.x=-Math.PI/2;road.position.y=.015;scene.add(road);
for(const x of [-17,17]){const walk=new THREE.Mesh(new THREE.PlaneGeometry(7,520),pavementMat);walk.rotation.x=-Math.PI/2;walk.position.set(x,.025,0);scene.add(walk)}
const lineMat=new THREE.MeshStandardMaterial({color:0xf2e9d0,roughness:.8});
for(let z=-245;z<260;z+=18){box(-6,.12,z,.18,.035,8,lineMat);box(6,.12,z,.18,.035,8,lineMat)}
const yellowMat=new THREE.MeshStandardMaterial({color:0xe2b63e});
for(const x of [-13.4,13.4])box(x,.11,0,.12,.035,520,yellowMat);
for(let z=-230;z<250;z+=38){for(const x of [-20,20]){box(x,4.5,z,.22,9,.22,new THREE.MeshStandardMaterial({color:0x52585c}));const lamp=box(x+(x<0?1.1:-1.1),9,z+2,2.4,.13,.22,new THREE.MeshStandardMaterial({color:0xffe7b5,emissive:0x66502a}))}}

// Small shopfronts and suburban/township buildings with procedural wall and window detail.
const buildingColours=['#c9b99e','#d1c7b4','#b9c0ba','#bd8769','#aab5bd','#ded4bf'];
for(const side of [-1,1]){
  for(let z=-220;z<230;z+=24){
    const depth=9+Math.random()*7,width=9+Math.random()*9,x=side*(27+Math.random()*20),h=5+Math.random()*9;
    const tex=facadeTexture(buildingColours[Math.floor(Math.random()*buildingColours.length)]);
    const wallMat=new THREE.MeshStandardMaterial({map:tex,roughness:.92});
    const b=box(x,h/2,z,width,h,depth,wallMat);b.castShadow=true;
    box(x,h*.72,z+depth/2+.06,width*.86,.3,.1,new THREE.MeshStandardMaterial({color:0x604638}));
    if(Math.random()>.4)box(x,h+.45,z,width*.52,.7,depth*.56,new THREE.MeshStandardMaterial({color:0x744033,roughness:1}));
  }
}

// Evaton Mall landmark massing, glass frontage and readable sign.
const mall=new THREE.Group();scene.add(mall);mall.position.set(52,0,-48);
box(0,7,0,58,14,22,new THREE.MeshStandardMaterial({map:facadeTexture('#c9c7bd'),roughness:.85}),mall);
box(0,14.2,0,59,.7,23,new THREE.MeshStandardMaterial({color:0x66747a,metalness:.25,roughness:.65}),mall);
const glassMat=new THREE.MeshPhysicalMaterial({color:0x7fa7b8,metalness:.2,roughness:.16,transmission:.12,transparent:true,opacity:.9,envMap,envMapIntensity:1.1});
box(0,7.5,11.2,52,5,.35,glassMat,mall);
for(let x=-23;x<=23;x+=7)box(x,7.5,11.45,.12,5,.12,new THREE.MeshStandardMaterial({color:0x45545a}),mall);
const mallSign=box(0,16,11.65,28,2.8,.28,new THREE.MeshStandardMaterial({color:0x10284b,emissive:0x08172a}),mall);
const signCanvas=canvasTexture((ctx,w,h)=>{ctx.fillStyle='#10284b';ctx.fillRect(0,0,w,h);ctx.fillStyle='#f5b900';ctx.font='bold 62px sans-serif';ctx.textAlign='center';ctx.fillText('EVATON MALL',w/2,h/2+20)},512,128);
mallSign.material=new THREE.MeshBasicMaterial({map:signCanvas});
box(0,1,-65,70,.3,28,pavementMat,mall);

// Player: articulated hierarchy with separate upper/lower limbs for walk/run cycles.
const player=new THREE.Group();scene.add(player);
const skinMat=new THREE.MeshStandardMaterial({color:0x80543b,roughness:.78});
const shirtMat=new THREE.MeshStandardMaterial({color:0x172b43,roughness:.9});
const trouserMat=new THREE.MeshStandardMaterial({color:0x242b35,roughness:.95});
const shoeMat=new THREE.MeshStandardMaterial({color:0x151719,roughness:.9});
const torso=new THREE.Mesh(new THREE.CapsuleGeometry(.36,.78,4,8),shirtMat);torso.position.y=1.35;player.add(torso);
const head=new THREE.Mesh(new THREE.SphereGeometry(.25,14,12),skinMat);head.position.y=2.12;player.add(head);
const leftArm=new THREE.Group(),rightArm=new THREE.Group();
for(const [arm,x] of [[leftArm,-.48],[rightArm,.48]]){
  arm.position.set(x,1.72,0);const upper=new THREE.Mesh(new THREE.CapsuleGeometry(.105,.43,3,7),shirtMat);upper.position.y=-.27;arm.add(upper);
  const fore=new THREE.Group();fore.position.y=-.52;const lower=new THREE.Mesh(new THREE.CapsuleGeometry(.085,.38,3,7),skinMat);lower.position.y=-.22;fore.add(lower);arm.add(fore);arm.userData.forearm=fore;player.add(arm);
}
const leftLeg=new THREE.Group(),rightLeg=new THREE.Group();
for(const [leg,x] of [[leftLeg,-.19],[rightLeg,.19]]){
  leg.position.set(x,.92,0);const upper=new THREE.Mesh(new THREE.CapsuleGeometry(.13,.48,3,7),trouserMat);upper.position.y=-.28;leg.add(upper);
  const shin=new THREE.Group();shin.position.y=-.54;const lower=new THREE.Mesh(new THREE.CapsuleGeometry(.105,.4,3,7),trouserMat);lower.position.y=-.22;shin.add(lower);
  const foot=new THREE.Mesh(new THREE.BoxGeometry(.24,.14,.4),shoeMat);foot.position.set(0,-.48,-.08);shin.add(foot);leg.add(shin);leg.userData.shin=shin;player.add(leg);
}
player.position.set(-8,0,6);

// Metallic red sedan with clearcoat and environment reflections.
const car=new THREE.Group();scene.add(car);car.position.set(-3,0,12);
const carPaint=new THREE.MeshPhysicalMaterial({color:0xb51f25,metalness:.72,roughness:.2,clearcoat:1,clearcoatRoughness:.09,envMap,envMapIntensity:1.5});
const body=box(0,.78,0,2.1,.72,4.25,carPaint,car);body.castShadow=true;
const cabin=box(0,1.35,-.18,1.72,.68,2.15,new THREE.MeshPhysicalMaterial({color:0x233b49,metalness:.28,roughness:.14,clearcoat:.8,envMap,envMapIntensity:1.1}),car);
const windowMat=new THREE.MeshPhysicalMaterial({color:0x8eb4c3,metalness:.12,roughness:.12,transparent:true,opacity:.72,envMap,envMapIntensity:1.4});
box(0,1.4,-.18,1.74,.46,2.17,windowMat,car);
const wheelMat=new THREE.MeshStandardMaterial({color:0x151719,roughness:.86});
const wheels=[];
for(const x of [-1.02,1.02])for(const z of [-1.38,1.38]){
  const w=new THREE.Mesh(new THREE.CylinderGeometry(.36,.36,.24,16),wheelMat);w.rotation.z=Math.PI/2;w.position.set(x,.39,z);car.add(w);wheels.push(w);
}
const tailMat=new THREE.MeshBasicMaterial({color:0xf21e2b});
for(const x of [-.68,.68])box(x,.76,2.14,.42,.16,.06,tailMat,car);
const headMat=new THREE.MeshBasicMaterial({color:0xfff1c4});
for(const x of [-.68,.68])box(x,.82,-2.14,.42,.16,.06,headMat,car);

// Traffic is kept simple to protect performance on entry-level Android phones.
const traffic=[];
for(let i=0;i<5;i++){const v=new THREE.Group();scene.add(v);const c=[0xe2e2dc,0x2859a5,0x242424,0xc5a33b][i%4];box(0,.62,0,1.8,.65,3.5,new THREE.MeshStandardMaterial({color:c,roughness:.5}),v);box(0,1.1,-.1,1.4,.42,1.7,new THREE.MeshStandardMaterial({color:0x7795a2,metalness:.1,roughness:.25}),v);v.position.set(i%2?3:-3,0,-180+i*72);traffic.push(v)}

let inCar=false,speed=0;
const keys={};addEventListener('keydown',e=>{keys[e.key.toLowerCase()]=true;if(e.key.toLowerCase()==='e')toggleCar()});
addEventListener('keyup',e=>keys[e.key.toLowerCase()]=false);
function setHint(t){const el=document.querySelector('#hint');if(el)el.textContent=t}
function toggleCar(){
  if(!inCar&&player.position.distanceTo(car.position)<5){inCar=true;player.visible=false;setHint('Driving • tap ENTER / EXIT to leave the car')}
  else if(inCar){inCar=false;player.visible=true;player.position.copy(car.position).add(new THREE.Vector3(2,0,0));speed=0;setHint('On foot • explore Evaton')}
}
const joy={x:0,y:0};const stick=document.querySelector('#stick');let stickId=null;
stick.addEventListener('pointerdown',e=>{stickId=e.pointerId;stick.setPointerCapture(stickId);stick.classList.add('moving');moveStick(e)});
stick.addEventListener('pointermove',e=>{if(e.pointerId===stickId)moveStick(e)});
function moveStick(e){const r=stick.getBoundingClientRect(),cx=r.left+r.width/2,cy=r.top+r.height/2;joy.x=THREE.MathUtils.clamp((e.clientX-cx)/(r.width*.36),-1,1);joy.y=THREE.MathUtils.clamp((e.clientY-cy)/(r.height*.36),-1,1)}
function endStick(e){if(e.pointerId===stickId){stickId=null;joy.x=joy.y=0;stick.classList.remove('moving')}}
stick.addEventListener('pointerup',endStick);stick.addEventListener('pointercancel',endStick);
document.querySelector('#enter').addEventListener('click',toggleCar);
const runButton=document.querySelector('#run');
runButton.addEventListener('pointerdown',()=>keys.shift=true);
runButton.addEventListener('pointerup',()=>keys.shift=false);
runButton.addEventListener('pointercancel',()=>keys.shift=false);
runButton.addEventListener('pointerleave',()=>keys.shift=false);

function held(...names){return names.some(n=>keys[n])}
let last=performance.now(),walkCycle=0;
function animate(now){
  requestAnimationFrame(animate);
  const dt=Math.min((now-last)/1000,.04);last=now;
  const forward=held('w','arrowup')||joy.y<-.18,back=held('s','arrowdown')||joy.y>.18;
  const left=held('a','arrowleft')||joy.x<-.18,right=held('d','arrowright')||joy.x>.18;
  const target=new THREE.Vector3();
  if(inCar){
    speed+=(forward?13:back?-15:0)*dt;speed*=Math.pow(.985,dt*60);speed=THREE.MathUtils.clamp(speed,-9,25);
    if(left)car.rotation.y+=dt*(speed>=0?1:-1)*1.55;if(right)car.rotation.y-=dt*(speed>=0?1:-1)*1.55;
    car.position.x-=Math.sin(car.rotation.y)*speed*dt;car.position.z-=Math.cos(car.rotation.y)*speed*dt;
    wheels.forEach(w=>w.rotation.x-=speed*dt*1.8);target.copy(car.position);
  }else{
    const move=(forward?1:0)-(back?1:0),turn=(left?1:0)-(right?1:0);
    if(move||turn){player.rotation.y-=turn*dt*2.3;const pace=held('shift')?10:5.5;player.position.x-=Math.sin(player.rotation.y)*move*pace*dt;player.position.z-=Math.cos(player.rotation.y)*move*pace*dt}
    const moving=!!(move||turn);walkCycle+=dt*(held('shift')?12:8);
    const swing=moving?Math.sin(walkCycle)*(held('shift')?.85:.55):0;
    leftLeg.rotation.x=swing;rightLeg.rotation.x=-swing;
    leftLeg.userData.shin.rotation.x=Math.max(0,-swing)*.8;rightLeg.userData.shin.rotation.x=Math.max(0,swing)*.8;
    leftArm.rotation.x=-swing*.75;rightArm.rotation.x=swing*.75;
    leftArm.userData.forearm.rotation.x=-.12;rightArm.userData.forearm.rotation.x=-.12;
    target.copy(player.position);speed=0;
  }
  for(const t of traffic){t.position.z+=dt*7;if(t.position.z>35)t.position.z=-250}
  const yaw=inCar?car.rotation.y:player.rotation.y;
  const desired=new THREE.Vector3(target.x+Math.sin(yaw)*8,6.2,target.z+Math.cos(yaw)*9);
  camera.position.lerp(desired,1-Math.pow(.001,dt));camera.lookAt(target.x,1.35,target.z-1.5);
  document.querySelector('#speed').textContent=Math.round(Math.abs(speed)*5)+' km/h';
  document.querySelector('#mode').textContent=inCar?'DRIVING':'ON FOOT';
  document.querySelector('#coords').textContent='EVATON • GAUTENG';
  renderer.render(scene,camera);
}
requestAnimationFrame(animate);
loading.classList.add('hidden');hud.classList.remove('hidden');
setStatus('World ready');
setHint('Joystick / WASD to move • RUN to sprint • ENTER / EXIT near car');
addEventListener('resize',()=>{camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();renderer.setSize(innerWidth,innerHeight);renderer.setPixelRatio(Math.min(devicePixelRatio||1,1.35))});
