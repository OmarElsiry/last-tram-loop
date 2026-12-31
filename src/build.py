"""Package Last Tram Loop as a standalone, deterministic HTML5 archive."""
from hashlib import sha256
from pathlib import Path
from soda_web import package, zipped

SRC=Path(__file__).resolve().parent
ROOT=SRC.parent
OUT=ROOT/'dist'
STYLE="""
body,html{background:#0a1725}
#canvas:focus-visible{outline:3px solid #ffc446;outline-offset:-3px}
#rotate{display:none}
@media(max-aspect-ratio:4/5){#rotate{display:block;position:fixed;top:10%;width:87%;text-align:center;color:#fff4d4;font:700 clamp(14px,4vw,24px) system-ui}}
#commands,#announcer{position:fixed;top:0;left:0;width:1px;height:1px;clip-path:inset(100%);overflow:hidden;white-space:nowrap}
#commands:focus-within{left:0;top:0;padding:12px;background:#122334;width:100%;height:auto;max-height:100%;clip-path:none;display:flex;gap:8px;justify-content:center;flex-wrap:wrap;overflow:auto;white-space:normal}
#commands button{color:#122334;background:#fff4d4;border:0;border-radius:8px;padding:12px;font:700 16px system-ui}
#commands button:focus{outline:4px solid #ffc446}
#status{background:#122334;color:#ffc446;font:800 clamp(16px,4vmin,34px) system-ui}
"""
def make(debug=False):
    names='main shifts dispatch service workshop paint menus loop'.split()
    script='\n'.join((SRC/(n+'.ms')).read_text() for n in names)
    if debug:
        fields='screen i focus nCar length beat delivered target marks cleared guided muted speed custom edit'.split()
        script=script.replace('// TEST FRAME','print "QA|"+'+'+"|"+'.join('g.'+f for f in fields))
    data={p.name:p.read_bytes() for p in sorted((ROOT/'assets').glob('*.png'))}
    data.update({p.name:p.read_bytes() for p in sorted((ROOT/'packs/interface').glob('*.ogg'))})
    data.update({'main.ms':script,'input.txt':'0','Lilita.ttf':(SRC/'LilitaOne-Regular.ttf').read_bytes(),
                 'Nunito.ttf':(ROOT/'assets/NunitoHeavy.ttf').read_bytes()})
    js='\n'.join((SRC/(n+'.js')).read_text() for n in ['samples','access','bridge'])
    files=package(data,1280,720,'Last Tram Loop',style=STYLE,prelude=js)
    html=files['index.html'].decode().replace('Loading…','Last Tram Loop · Opening the line…')
    access='Last Tram Loop. Enter starts. Pick stops with 1 to 8. Return to pier 0. W waits, Backspace undoes, Enter runs. H for help, I for a hint, M for sound, P for pause.'
    files['index.html']=html.replace('aria-label="Last Tram Loop"','aria-label="'+access+'"').encode()
    notices=[SRC/'Lilita-OFL.txt',SRC/'Nunito-OFL.txt',ROOT/'LICENSE',ROOT/'THIRD_PARTY_NOTICES.md']
    for notice in notices+sorted((ROOT/'packs').glob('*/License.txt')):
        files['licenses.txt']+=b'\n\n'+notice.read_bytes()
    return files

if __name__=='__main__':
    files=make()
    OUT.mkdir(exist_ok=True)
    for name,data in files.items(): (OUT/name).write_bytes(data)
    data=zipped(files,(2026,12,31))
    (OUT/'LastTramLoop.zip').write_bytes(data)
    print('LastTramLoop.zip',len(data),'bytes',sha256(data).hexdigest())
