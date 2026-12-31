// Unmodified Kenney Interface Sounds samples are the only audio source.
// Decode once, after a user gesture. No oscillator, music or remote endpoint.
const tramAudio=(()=>{
  const files={click:'click_001',tick:'tick_002',back:'back_001',open:'open_001',
    rewind:'minimize_006',board:'select_007',drop:'drop_001',departure:'switch_004',
    gate:'toggle_004',win:'bong_001',error:'error_001'};
  let context,muted=false;
  const buffers=new Map();
  function unlock() {
    if (muted || !window.AudioContext) return;
    try {
      if (!context) {
        context=new AudioContext();
        for (const [key,name] of Object.entries(files)) {
          const bytes=FS.readFile('/assets/'+name+'.ogg');
          const exact=bytes.buffer.slice(bytes.byteOffset,bytes.byteOffset+bytes.length);
          buffers.set(key,context.decodeAudioData(exact).catch(()=>null));
        }
      }
      if (context.state==='suspended') context.resume().catch(()=>{});
    } catch {}
  }
  async function cue(key) {
    if (muted || !context) return;
    const data=await buffers.get(key);
    if (muted || !data || context.state!=='running') return;
    const source=context.createBufferSource(),gain=context.createGain();
    source.buffer=data;
    gain.gain.value=key==='error'?.20:key==='tick'?.65:.42;
    source.connect(gain);gain.connect(context.destination);
    source.start();
  }
  return {cue,unlock,mute(value){muted=value;},suspend(){context?.suspend().catch(()=>{});}};
})();
