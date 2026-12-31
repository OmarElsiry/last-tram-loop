// A diagram laid over the miniature district. All station placement and
// track availability come from the timetable, including in the workshop.
box=function(x,y,w,h,c,rad=13)
    rad=low(rad,low(h,w)/2)
    rect x-w/2+rad,y-h/2,w-2*rad,h,c
    rect x-w/2,y-h/2+rad,w,h-2*rad,c
    for u in [-1,1]
        for v in [-1,1]
            disc x+u*(w/2-rad),y+v*(h/2-rad),rad,c
        end for
    end for
end function
fitText=function(txt,x,y,size,maxWidth,col,bold=0,align=0,spacing=0)
    font=body
    if bold then font=heading
    width=r.MeasureTextEx(font,txt,size,spacing)
    if width.x>maxWidth then size=size*maxWidth/width.x
    label txt,x,y,size,col,bold,spacing,align
end function
button=function(txt,x,y,w,h,fill=null,selected=0,fs=29)
    if fill==null then fill=slate
    fg=paper
    if fill==paper or fill==gold or fill==mint or fill==sky or fill==rose then fg=ink
    if selected or near(g.mx,g.my,x,y,w,h) then
        box x,y,w+7,h+7,paper,16
    else
        box x,y+4,w,h,dark,14
    end if
    box x,y,w,h,fill,13
    fitText txt,x,y-1,fs,w-18,fg,1
end function
dots=function(x,y,value)
    for j in range(0,2)
        c=stone
        if j<value then c=gold
        disc x+(j-1)*24,y,8,c
    end for
end function
soundButton=function
    msg="Sound"
    if g.muted then msg="Muted"
    button msg,1207,43,114,51,slate,0,24
end function
speedButton=function
    msg="Speed  1x"
    if g.speed then msg="Speed  2x"
    button msg,945,645,166,72,slate,0,26
end function
trackPair=function(a,b,p,q)
    return (a==p and b==q) or (a==q and b==p)
end function
stationAt=function(x,y)
    for j in g.state.p.indexes
        p=g.state.p[j]
        if sq(p[0]-x)+sq(p[1]-y)<sq(56) then return j
        if j>0 and near(x,y,p[0]+36,p[1]-24,49,46) then return j
        if j==0 and near(x,y,p[0],p[1],176,80) then return j
    end for
    return -1
end function
drawTracks=function
    s=g.state
    for pass in [0,1]
        for e in s.edges
            a=s.p[e[0]]
            b=s.p[e[1]]
            blocked=0
            gate=0
            if s.bridge.len then gate=trackPair(e[0],e[1],s.bridge[0],s.bridge[1])
            if pass==0 then
                line a[0],a[1]+3,b[0],b[1]+3,22,fade(dark,0.45)
                line a[0],a[1],b[0],b[1],20,ink
            else
                rail=ice
                if gate then
                    rail=rose
                    if g.screen=="plan" and g.nextOpen then rail=mint
                    if g.screen=="run" and signalOpen(s,g.old,g.beat+1) then rail=mint
                end if
                line a[0],a[1],b[0],b[1],11,rail
                line a[0],a[1],b[0],b[1],4,ink
            end if
        end for
    end for
end function
drawRoutes=function
    s=g.state
    for car in g.routes.indexes
        path=g.routes[car]
        offset=(car-(g.routes.len-1)/2)*6
        for j in path.indexes
            n0=atStop(path,j)
            n1=path[j]
            if n0==n1 then continue
            a=s.p[n0]
            b=s.p[n1]
            dx=b[0]-a[0]
            dy=b[1]-a[1]
            mag=sqrt(dx*dx+dy*dy)
            if n0>n1 then mag=-mag
            ux=-dy/mag*offset
            uy=dx/mag*offset
            c=colors[car]
            if g.screen=="run" and j>=g.beat then c=fade(c,0.47)
            line a[0]+ux,a[1]+uy,b[0]+ux,b[1]+uy,6,c
        end for
    end for
end function
drawGate=function
    s=g.state
    if s.bridge.len==0 then return
    a=s.p[s.bridge[0]]
    b=s.p[s.bridge[1]]
    x=(a[0]+b[0])/2
    y=(a[1]+b[1])/2
    c=rose
    txt="SHUT"
    isOpen=0
    if g.screen=="plan" then isOpen=g.nextOpen
    if g.screen=="run" then isOpen=signalOpen(s,g.old,g.beat+1)
    if isOpen then
        c=mint
        txt="OPEN"
    end if
    if g.edit then txt="GATE"
    pill x,y,85,35,dark
    label txt,x,y,20,c,1,1
end function
drawStop=function(id)
    s=g.state
    p=s.p[id]
    x=p[0]
    y=p[1]
    hot=g.hover==id and (g.screen=="plan" or g.edit)
    scale=1
    if not g.calm and g.hit==id and now-g.lastTap<280 and g.screen=="plan" then
        scale=1+0.11*sin((now-g.lastTap)*0.0112)
    end if
    active=g.screen=="plan" and g.active==id
    useful=g.screen=="plan" and g.legal.indexOf(id)!=null
    if id==0 then
        if hot or useful then pill x,y,186,87,mint
        if active then pill x,y,186,87,colors[g.nCar]
        pill x,y,174,75,dark
        disc x-46,y,26,gold
        label "0",x-46,y-1,36,ink,1
        label "PIER",x+24,y-1,34,paper,1,1
        return
    end if
    count=s.riders[id]
    if not g.edit then count=g.at.waiting[id]
    signal=s.bridge.len>0 and s.bridge[2]==id
    rim=dark
    if hot or useful then rim=mint
    if active then rim=colors[g.nCar]
    if g.edit and g.focus==id then rim=gold
    disc x,y+5,44*scale,fade(dark,0.47)
    disc x,y,44*scale,rim
    disc x,y,38*scale,dark
    fill=paper
    if signal then fill=gold
    if count==0 and not signal and not g.edit then fill=ice
    disc x,y,33*scale,fill
    label ""+id,x,y-2,45*scale,ink,1
    if count>0 or g.edit then
        cx=x+37
        cy=y-25
        pill cx,cy,62,42,dark
        pill cx,cy,54,34,gold
        if g.edit and not count then pill cx,cy,54,34,ice
        label "+"+count,cx,cy-1,25,ink,1
    end if
    if signal then
        pill x,y+42,109,34,dark
        label "SIGNAL",x,y+41,19,gold,1,1
    end if
end function
// Parking rank is relative to other trams at this stop. Interpolate both
// endpoints, including the sideways shuffle when a neighbor heads out.
parking=function(state,car)
    node=state.positions[car]
    pos=g.state.p[node]
    rank=0
    for n in state.positions.indexes
        if n<car and state.positions[n]==node then rank=rank+1
    end for
    if node==0 then return [-132-rank*104,-5]
    dx=-86-rank*79
    if pos[0]+dx<48 then dx=94+rank*79
    return [dx,10]
end function
drawCars=function
    s=g.state
    nextState=g.at
    amount=0
    if g.screen=="run" and g.beat<s.beats and not g.calm then
        nextState=g.events[g.beat+1]
        amount=limit((g.progress-0.12)/0.81)
        amount=amount*amount*(3-2*amount)
    end if
    for car in g.routes.indexes
        a=s.p[g.at.positions[car]]
        b=s.p[nextState.positions[car]]
        za=parking(g.at,car)
        zb=parking(nextState,car)
        f=1-amount
        t=amount
        if b!=a then
            f=1-limit(amount*3)
            t=limit((amount-0.70)/0.30)
        end if
        x=a[0]+(b[0]-a[0])*amount+za[0]*f+zb[0]*t
        y=a[1]+(b[1]-a[1])*amount+za[1]*f+zb[1]*t
        scale=0.48
        if car<g.nCar then scale=0.43
        draw cars[car],x,y-5,scale
        tag=letters[car]
        if g.screen!="plan" or g.length then tag=tag+"  "+g.at.loads[car]+"/"+s.cap
        pill x,y+31,79,30,dark
        label tag,x,y+31,20,colors[car],1,1
    end for
end function
planTip=function
    if g.tip!="" and now<g.until then return g.tip
    if g.length and g.endState.delivered==g.target then return "Everyone can get home. Run the timetable to finish this shift."
    if g.length>=g.state.beats then return "Time is up. Run the route or undo a stop."
    if g.i==0 and not g.custom then
        if g.length==0 then return "Tap stop 1 or 2. The gold +1 means one rider is waiting."
        if g.at.loads[-1]==g.state.cap then return "Your tram is full. Tap the pier marked 0 to bring everyone home."
        if g.active==1 then return "One aboard. Tap stop 2 for the second rider, then return to pier 0."
        if g.active==2 then return "One aboard. Tap stop 1 for the second rider, then return to pier 0."
        return "Everyone on board must return to pier 0. Undo a stop to change your route."
    end if
    if g.length==0 and not g.nCar and not g.custom then return g.state.tip
    if g.state.bridge.len then
        gate=g.state.bridge
        msg="Echo needed at "+gate[2]+" before crossing "+gate[0]+" - "+gate[1]+"."
        if g.nextOpen then msg="Bridge "+gate[0]+" - "+gate[1]+" is open for your next move."
        return msg+"   Wait uses one bell."
    end if
    if g.length>0 and g.at.loads[-1]==g.state.cap then return "All seats taken. Head to pier 0 to let your riders off."
    if g.length and g.active==0 and hasRoom then return "Run and keep this tram as an echo. The next tram starts at the first bell."
    return "Follow the tracks. Gold numbers show who is waiting. Bring your riders to pier 0."
end function
drawSlots=function
    s=g.state
    car=g.nCar
    label "TRAM  "+letters[car],29,620,21,colors[car],1,1,1
    label ""+(s.beats-g.length)+" left",29,656,26,paper,1,0,1
    for j in range(0,s.beats-1)
        x=170+j*60
        fill=slate
        fg=paper
        value="-"
        if j<g.length then
            value=""+g.path[j]
            fill=colors[car]
            fg=ink
        end if
        if j==g.length then box x,638,56,62,colors[car],12
        box x,638,50,56,fill,9
        label value,x,637,32,fg,1
    end for
    msg="Each stop or wait costs one bell."
    if g.old.len then
        msg=""
        for n in g.old.indexes
            if n>0 then msg=msg+"     "
            msg=msg+letters[n]+"   "+formatRoute(g.old[n]," - ")
        end for
        msg="Echoes     "+msg
    end if
    fitText msg,28,695,21,564,ice,0,1
end function
boardHeader=function
    s=g.state
    rect 0,0,1280,88,ink
    rect 0,85,1280,3,gold
    button "Menu",76,43,116,51,slate,0,25
    label pad(g.i+1),177,42,34,gold,1
    fitText s.title,218,43,35,283,paper,1,1
    noun=" trams"
    if s.fleet==1 then noun=" tram"
    fitText ""+s.beats+" bells    "+s.cap+" seats    "+s.fleet+noun,529,43,24,284,ice,0,1
    fitText ""+g.delivered+"/"+g.target+" home",925,42,28,164,mint,1
    button "Help",1074,43,114,51,slate,0,25
    soundButton
end function
board=function
    s=g.state
    place=["district","sunset","night"][floor(g.i/4)]
    draw place,640,360
    rect 0,86,1280,462,fade(ink,0.12)
    drawTracks
    if not g.edit then drawRoutes
    drawGate
    for id in g.state.p.indexes
        drawStop id
    end for
    if not g.edit then drawCars
    rect 0,547,1280,173,ink
    rect 0,547,1280,3,gold
    if g.edit then return
    boardHeader
    if g.screen=="plan" then
        fitText planTip,30,575,25,1210,paper,0,1
        drawSlots
        button "Undo",655,645,112,72,slate
        if not g.length and g.nCar then button "Edit echo",655,645,112,72,slate,0,23
        button "Wait",782,645,115,72,slate
        button "Hint",911,645,116,72,slate
        fill=gold
        if not g.length then fill=stone
        button "Run route",1123,642,266,68,fill,0,34
        if g.custom then
            label "Workshop  /  Test run",1123,697,20,ice,0
        else
            label ""+g.moves+" bells used    /    target "+s.par,1123,697,21,ice,0
        end if
    else
        label "BELL  "+g.beat+" / "+g.state.beats,32,589,30,paper,1,1,1
        for j in g.routes.indexes
            x=125+j*236
            pill x,656,202,66,slate
            label letters[j]+"    "+g.at.loads[j]+" / "+g.state.cap+" seats",x,655,25,colors[j],1
        end for
        button "Pause",790,645,126,72,slate
        speedButton
        button "Finish",1146,645,201,72,gold
    end if
end function
