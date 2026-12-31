// Browser input and local save data. Only numeric input reaches the game.
(()=>{
  const original=Module.print, slot='omar-motion.last-tram-loop.v1';
  const codes={Enter:1,NumpadEnter:1,Space:1,Escape:2,KeyP:2,KeyR:3,KeyM:4,
    KeyF:5,KeyH:6,ArrowUp:7,ArrowDown:8,ArrowLeft:9,ArrowRight:10,
    Backspace:11,Delete:11,KeyZ:11,KeyW:12,KeyI:13,KeyL:15,Home:16,KeyE:17,
    KeyT:18,KeyC:19,KeyB:21,KeyA:22};
  for (let n=0;n<=9;n++) codes['Digit'+n]=codes['Numpad'+n]=30+n;
  const calm=!!window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
  let active=false, first=true, queue=[], muted=false, speed=false, recent=0;
  let best=Array(12).fill(0),tickets=Array(12).fill(0);
  function safe(saved,limit) {
    if (!Array.isArray(saved)||saved.length!==12) return Array(12).fill(0);
    return saved.map(x=>Number.isInteger(x)&&x>=0&&x<=limit?x:0);
  }
  try {
    const obj=JSON.parse(localStorage.getItem(slot)||'{}');
    best=safe(obj.best,21);tickets=safe(obj.tickets,3);
    muted=obj.muted===true;speed=obj.speed===true;
    if (Number.isInteger(obj.recent)&&obj.recent>=0&&obj.recent<=11) recent=obj.recent;
  } catch {}
  function save() {
    try {localStorage.setItem(slot,JSON.stringify({muted,speed,recent,best,tickets}));} catch {}
  }
  tramAudio.mute(muted);
  const enqueue=(code,x=0,y=0)=>{
    if (!active) return;
    if (code===23&&queue.at(-1)?.[0]===23) queue.pop();
    if (queue.length<128) queue.push([code,Math.round(x),Math.round(y)]);
  };
  function point(e) {
    const b=surface.getBoundingClientRect();
    return [(e.clientX-b.left)*1280/b.width,(e.clientY-b.top)*720/b.height];
  }
  surface.addEventListener('pointerdown',e=>{
    if (!active||e.button!==0||!e.isPrimary) return;
    e.preventDefault();tramAudio.unlock();enqueue(20,...point(e));
  });
  surface.addEventListener('pointermove',e=>{
    if(e.pointerType==='mouse')enqueue(23,...point(e));
  });
  surface.addEventListener('pointerleave',()=>enqueue(23,-200,-200));
  window.addEventListener('keydown',e=>{
    if(e.code==='Tab'){e.stopImmediatePropagation();return;}
    if(e.target.tagName==='BUTTON'&&['Space','Enter'].includes(e.code)){
      e.preventDefault();e.stopImmediatePropagation();if(!e.repeat)e.target.click();return;
    }
    const key=codes[e.code];
    if (!active||!key||e.ctrlKey||e.altKey||e.metaKey) return;
    e.preventDefault();if(e.repeat)return;
    tramAudio.unlock();enqueue(key);
  },true);
  function pause(){queue=[];enqueue(-1);tramAudio.suspend();}
  window.addEventListener('blur',pause);
  document.addEventListener('visibilitychange',()=>{if(document.hidden)pause();});
  window.addEventListener('sodaready',()=>{active=true;},{once:true});
  Module.print=line=>{
    if(line==='!poll') {
      const head=[Math.round(performance.now())];
      if(first)head.push(+muted,+speed,+calm,recent,...best,...tickets);
      first=false;
      FS.writeFile('/assets/input.txt',[head,...queue].map(r=>r.join(',')).join('\n'));
      queue=[];return;
    }
    if (!line.startsWith('!'))return original(line);
    if (line.startsWith('!read|'))return tramReader.update(line.slice(6).split('|'),enqueue);
    const [name,a,b,c,d]=line.slice(1).split(',');
    switch(name) {
      case 'cue':tramAudio.cue(a);break;
      case 'save':best[+a]=+b;tickets[+a]=+c;recent=+d;save();break;
      case 'recent':recent=+a;save();break;
      case 'mute':muted=!!+a;tramAudio.mute(muted);if(!muted)tramAudio.unlock();save();break;
      case 'speed':speed=!!+a;save();break;
    }
  };
})();
