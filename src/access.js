// Stable native buttons for keyboard and screen-reader navigation.
const tramReader=(()=>{
  const nav=document.createElement('nav'),rotate=document.createElement('div');
  const speaker=document.createElement('div');
  nav.id='commands';nav.setAttribute('aria-label','Last Tram Loop controls');
  speaker.id='announcer';speaker.setAttribute('role','status');speaker.setAttribute('aria-atomic','true');
  rotate.id='rotate';rotate.textContent='Turn your screen sideways for a larger timetable.';
  document.body.append(rotate,nav,speaker);
  let last='';
  function update([id,limit,detail,msg],enqueue) {
    const token=[id,limit,detail].join('.');
    if (last!==token) {
      last=token;
      const items=({
        home:[['Start or continue',1],['All shifts',15],['Workshop',18],['How to play',6]],
        shifts:Array.from({length:12},(_,i)=>['Shift '+(i+1),20,205+(i%4)*290,210+Math.floor(i/4)*143]),
        plan:[['Undo stop',11],['Wait one bell',12],['Run routes',1],['Hint',13],['Edit last echo',17],['Reset routes',3],['Pause menu',2]],
        run:[['Skip to result',1],['Change speed',5],['Pause',2]],
        pause:[['Resume',2],['Reset routes',3],['All shifts',15]],
        guide:[['Next page',10],['Previous page',9],['Close guide',2]],
        result:[[detail,1],['Edit current route',11],['Reset routes',3],['All shifts',15]],
        workshop:[['Previous layout',9],['Next layout',10],['Enter code',19],['Test this timetable',1],['Restore layout',3]],
        code:[['Undo digit',11],['Load code',1],['Return to workshop',2]]
      })[id]||[];
      if(['plan','workshop','code'].includes(id)){
        const start=id==='workshop'?1:0;
        const entries=[];
        for(let i=start;i<+limit;i++)entries.push([id==='code'?'Digit '+i:id==='workshop'?'Change riders at '+i:i===0?'Pier 0':'Stop '+i,30+i]);
        items.unshift(...entries);
      }
      if(id!=='home')items.push(['Home',16]);
      if(!['guide','code','home'].includes(id))items.push(['How to play',6]);
      items.push(['Toggle sound',4]);
      const previous=nav.contains(document.activeElement)?document.activeElement.textContent:null;
      nav.replaceChildren();
      for(const [label,k,x,y] of items){
        const btn=document.createElement('button');
        btn.type='button';btn.textContent=label;
        btn.addEventListener('click',()=>{
          tramAudio.unlock();enqueue(k,x,y);
        });
        nav.append(btn);
      }
      if (previous) {
        const next=[...nav.children].find(b=>b.textContent===previous)||nav.firstElementChild;
        next?.focus({preventScroll:true});
      }
    }
    if(speaker.textContent!==msg)speaker.textContent=msg;
  }
  return {update};
})();
