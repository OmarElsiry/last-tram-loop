"""Author the twelve night shifts. Output is data, directly readable in MiniScript.

The numbers in each edge are station IDs. Station zero is always the pier.
A bridge tuple means (left end, right end, signal station). A route does not
include its starting pier and continues waiting after its final stop.
"""
import json
from pathlib import Path
from itertools import combinations
from math import hypot

ROOT=Path(__file__).resolve().parent.parent
PIER=(640,478)
shifts=[]

def night(name, story, points, edges, requests, beats, cap, routes, bridge=(), tip=''):
    s=dict(title=name, story=story, p=[PIER,*points], edges=[[int(c) for c in x] for x in edges.split()],
           riders=[0,*map(int,requests)], beats=beats, cap=cap, routes=[list(map(int,r)) for r in routes.split()],
           bridge=list(bridge), tip=tip)
    s['fleet']=len(s['routes'])
    s['par']=sum(len(t) for t in s['routes'])
    shifts.append(s)

# Chapter one. Learn to return to the pier and work alongside an echo.
night('First bell','The florist is taking jasmine across the bay.',
      [(337,278),(904,218)],'01 12 20','11',4,2,'120',
      tip='Visit both stops, then tap the pier to bring everyone home.')
night('One more try','A film has just ended on the other side of town.',
      [(359,350),(251,165),(921,350),(1029,165)],'01 12 03 34','1111',4,2,'1210 3430',
      tip='Run one branch. Keep that tram as an echo, then drive the other.')
night('Market day','The fruit sellers have packed their carts for the night.',
      [(257,391),(324,182),(651,246),(1018,175),(1031,411)],
      '01 12 23 30 34 45 50','11121',5,3,'1230 5430',
      tip='Each car has three seats. Spread the crowd across two routes.')
night('Open rehearsal','The orchestra has left the opera house in twos.',
      [(240,390),(285,168),(520,281),(755,153),(1013,192),(1065,423)],
      '01 12 23 30 34 45 56 60 46','210111',5,3,'1230 65460',
      tip='Station 3 is a junction. Nobody is waiting there tonight.')

# Chapter two. An echo can staff a signal even if it never returns to port.
night('The keeper','The drawbridge keeper has left the lever unattended.',
      [(298,320),(849,321),(1034,161)],
      '01 02 23','012',5,3,'1 2320',(2,3,1),
      'Send your first tram to signal 1 and leave it there. Keep it as an echo.')
night('Amber crossing','The postcard seller needs a lift before the ferry sails.',
      [(224,319),(475,198),(754,246),(1037,206),(1016,426)],
      '01 12 20 03 34 45 50','20111',6,3,'102 333450',(3,4,2),
      'An echo can deliver people before it parks. Watch the bridge timetable.')
night('Two for tea','The cafe closes early, just as the last show lets out.',
      [(185,343),(360,172),(531,319),(822,318),(1092,235)],
      '01 12 23 30 04 45','11012',6,3,'12330 444540',(4,5,3),
      'A switch opens a crossing at the following bell. Use Wait to meet the echo.')
night('The matinee','All three cars are on duty for the first time.',
      [(185,407),(243,175),(491,239),(718,161),(1014,190),(1093,407)],
      '01 12 23 30 34 40 45 56 60','210121',5,3,'1230 430 6540',(5,4,3),
      'The signal at 3 is a useful place to end an echo.')

# Chapter three. More than one visit to a station can be useful.
night('An extra carriage','The station master turns a spare key in a brass lock.',
      [(184,399),(244,176),(494,257),(651,145),(851,307),(1082,166),(1098,410)],
      '01 12 23 30 34 45 50 56 67 70','1111112',5,3,'1230 3450 7650',
      tip='When routes overlap, the oldest tram gets first pick at a stop.')
night('Lantern lane','A lantern must stay lit until the far platform clears.',
      [(176,392),(222,163),(441,306),(665,175),(861,307),(1098,169),(1102,405)],
      '01 12 23 30 34 45 50 56 67 70','1200111',5,3,'1230 34 7650',(6,5,4),
      'Try the shortcut past 6. Park an echo at the lantern on 4 to open it.')
night('Last orders','The conductor knows which doors will still be open.',
      [(169,303),(369,159),(433,400),(650,264),(866,154),(970,404),(1110,253)],
      '03 31 12 24 40 45 57 76 60 46','1111111',6,3,'31240 44540 67540',
      (7,5,4),'The bridge gives you a shortcut from 7 if an echo is at 4.')
night('Before sunrise','The harbor is quiet. One last boat is waiting.',
      [(164,371),(216,159),(442,226),(643,320),(810,153),(1050,190),(1099,403),(883,353)],
      '01 12 23 34 40 45 56 78 80 48 58','11102111',7,3,'12340 456540 8888780',
      (8,7,4),'Two echoes can take turns holding signal 4. Time the trip to 7 and back.')

def simulate(s,routes):
    """Reference rule for checking timetables independently of rendering."""
    assert len(routes)<=s['fleet']
    tracks={tuple(sorted(e)) for e in s['edges']}
    paths=[[0]+r+[r[-1]]*(s['beats']-len(r)) for r in routes]
    for r in routes:assert 1<=len(r)<=s['beats']
    gate=s['bridge']
    loads=[0]*len(routes);waiting=s['riders'].copy();pier=0
    for beat in range(s['beats']):
        for i,path in enumerate(paths):
            prev,node=path[beat:beat+2]
            if prev!=node:assert tuple(sorted((prev,node))) in tracks,(s['title'],i,prev,node)
            if gate and {prev,node}==set(gate[:2]):
                assert any(p[beat]==gate[2] for p in paths[:i]),(s['title'],'closed',beat+1,prev,node)
            if node==0:
                pier+=loads[i];loads[i]=0
            elif prev!=node:
                count=min(s['cap']-loads[i],waiting[node])
                loads[i]+=count;waiting[node]-=count
    return pier,waiting,loads

def verify(s):
    assert len(s['p'])==len(s['riders'])<=10
    assert len(s['routes'])<=3
    for a,b in combinations(s['p'],2):assert hypot(a[0]-b[0],a[1]-b[1])>=141,(a,b)
    if s['bridge']:
        a,b,key=s['bridge'];assert key not in [a,b]
    total=sum(s['riders'])
    delivered,waiting,loads=simulate(s,s['routes'])
    assert delivered==total,(s['title'],delivered,total,waiting,loads)
    return total

if __name__=='__main__':
    for n,s in enumerate(shifts):
        print(n+1,s['title'],verify(s),'riders',s['par'],'bells')
    data='// Generated by timetable.py. Each path starts at station zero.\nshifts=[]\n'
    for s in shifts:data+='shifts.push '+json.dumps(s,separators=(',',':'))+'\n'
    (ROOT/'src/shifts.ms').write_text(data)
