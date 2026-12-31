// The dispatcher works only from small route arrays. A saved route is an echo.
// Every time the player adds a tram we run the whole schedule from the start.
g={"screen":"home","i":0,"recent":0,"focus":0,"muted":0,"speed":0,"calm":0}
g.best=[0]*12
g.tickets=[0]*12
g.total=0
g.cleared=0
g.back="home"
g.card=0
g.guidePage=0
g.tip=""
g.until=0
g.guided=0
g.marks=0
g.beat=0
g.delivered=0
g.target=0
g.nCar=0
g.length=0
g.custom=0
g.edit=0
g.valid=0
g.serial=""
g.old=[]
g.path=[]
g.state=shifts[0]
g.speech=""
g.version=0
g.read=-1
g.hover=-1
g.mx=-200
g.my=-200
g.legal=[]
g.hit=-1
g.lastTap=-1000
g.shown=0
g.lastTime=0
g.progress=0
g.lock=0
now=0
dt=0
cue=function(what)
    if not g.muted then print "!cue,"+what
end function
say=function(msg)
    g.tip=msg
    g.until=now+3100
    g.version=g.version+1
end function
tally=function
    g.total=0
    g.cleared=0
    for value in g.tickets
        g.total=g.total+value
        if value>0 then g.cleared=g.cleared+1
    end for
end function
toggleSound=function
    g.muted=1-g.muted
    print "!mute,"+g.muted
    cue "click"
end function
home=function
    g.screen="home"
    g.focus=0
    g.custom=0
    g.edit=0
    g.hover=-1
    cue "back"
end function
indexPage=function
    g.screen="shifts"
    g.focus=g.recent
    g.custom=0
    g.edit=0
    cue "open"
end function
guide=function
    if g.screen=="guide" then
        g.screen=g.back
        cue "back"
        return
    end if
    if g.screen=="run" then pauseService
    g.guidePage=0
    if g.screen=="plan" and g.i>0 then g.guidePage=1
    if g.screen=="plan" and g.state.bridge.len then g.guidePage=2
    g.back=g.screen
    g.screen="guide"
    cue "open"
end function
countRiders=function(s)
    count=0
    for num in s.riders
        count=count+num
    end for
    return count
end function
formatRoute=function(path,sep="  ")
    txt=""
    for idx in path.indexes
        if idx then txt=txt+sep
        txt=txt+path[idx]
    end for
    return txt
end function
// Precompute projected loads. Rendering and screen-reader hints share a view.
project=function
    g.nCar=g.old.len
    g.length=g.path.len
    g.routes=g.old+[g.path]
    g.events=dispatch(g.state,g.routes)
    g.at=g.events[g.length]
    g.endState=g.events[-1]
    g.target=countRiders(g.state)
    g.delivered=g.at.delivered
    g.beat=g.length
    g.moves=g.length
    for route in g.old
        g.moves=g.moves+route.len
    end for
    g.active=atStop(g.path,g.length)
    g.legal=[]
    for id in g.state.p.indexes
        if id!=g.active and canHop(g.state,g.old,g.path,id)==1 then g.legal.push id
    end for
    g.nextOpen=signalOpen(g.state,g.old,g.length+1)
    g.version=g.version+1
end function
replan=function
    g.screen="plan"
    g.focus=0
    g.progress=0
    g.tip=""
    g.hover=-1
    g.hit=-1
    project
end function
start=function(i,board=null)
    g.i=i
    g.old=[]
    g.path=[]
    g.marks=0
    g.guided=0
    g.edit=0
    g.custom=0
    if board==null then
        g.state=shifts[i]
        g.recent=i
        print "!recent,"+i
    else
        g.state=board
        g.custom=1
    end if
    replan
    cue "open"
end function
resetRoutes=function
    g.old=[]
    g.path=[]
    replan
    cue "rewind"
end function
editLast=function
    if g.old.len==0 then
        say "No echo saved yet. Run a route to keep one."
        return
    end if
    g.path=g.old[-1][:]
    g.old=g.old[:-1]
    replan
    cue "back"
end function
undo=function
    if g.length==0 then
        if g.nCar then
            editLast
        else
            say "Choose a numbered stop to set your first destination."
        end if
        return
    end if
    g.path=g.path[:-1]
    replan
    cue "back"
end function
addStop=function(id)
    status=canHop(g.state,g.old,g.path,id)
    if status!=1 then
        msg="Choose a stop connected to "+g.active+" by a track."
        if status==-1 then msg="Bridge closed. An echo must be at "+g.state.bridge[2]+" before this bell."
        if status==-2 then msg="All bells used. Run this route or undo a stop."
        say msg
        cue "error"
        return
    end if
    last=g.active
    before=g.nextOpen
    g.path.push id
    replan
    g.hit=id
    g.lastTap=now
    if g.state.bridge.len and g.nextOpen!=before then
        cue "gate"
    else if g.at.drop[-1] then
        cue "drop"
    else if g.at.pickup[-1] then
        cue "board"
    else
        cue "tick"
    end if
end function
hasRoom=function
    return g.routes.len<g.state.fleet
end function
keepRoute=function
    g.old.push g.path[:]
    g.path=[]
    replan
    cue "rewind"
    say "Echo "+letters[g.nCar-1]+" will replay. Now plot tram "+letters[g.nCar]+"."
end function
runRoute=function
    if not g.length then
        say "Choose a stop first. Tap the number or press its key."
        cue "error"
        return
    end if
    g.screen="run"
    g.focus=0
    g.beat=0
    g.progress=0
    g.delivered=0
    g.tip=""
    g.at=g.events[0]
    g.lastTime=now
    cue "departure"
end function
finish=function
    g.screen="result"
    g.focus=0
    g.lock=now+170
    g.beat=g.state.beats
    g.at=g.endState
    g.progress=0
    g.delivered=g.at.delivered
    g.marks=0
    if g.delivered<g.target then
        if hasRoom then cue "back" else cue "error"
        return
    end if
    g.marks=high(1,3-high(0,g.moves-g.state.par))
    if g.custom then
        g.proofs[g.serial]=g.routes[:]
    else
        if g.best[g.i]==0 or g.moves<g.best[g.i] then g.best[g.i]=g.moves
        g.tickets[g.i]=high(g.tickets[g.i],g.marks)
        tally
        if g.i<11 then g.recent=g.i+1
        print "!save,"+g.i+","+g.best[g.i]+","+g.tickets[g.i]+","+g.recent
    end if
    cue "win"
end function
advance=function(elapsed)
    if g.screen!="run" then return
    duration=0.80
    if g.speed then duration=0.40
    g.progress=g.progress+elapsed/duration
    if g.progress<1 then return
    g.progress=g.progress-1
    if g.beat>=g.state.beats then
        finish
        return
    end if
    g.beat=g.beat+1
    g.at=g.events[g.beat]
    g.delivered=g.at.delivered
    g.lastTime=now
    pickups=0
    drops=0
    for idx in g.routes.indexes
        pickups=pickups+g.at.pickup[idx]
        drops=drops+g.at.drop[idx]
    end for
    if drops then
        cue "drop"
    else if pickups then
        cue "board"
    else
        cue "tick"
    end if
    if g.beat==g.state.beats then g.progress=0.46
end function
defaultResult=function
    if g.marks then
        if g.custom then return "Edit shift"
        if g.i==11 then return "All shifts"
        return "Next shift"
    end if
    if hasRoom then return "Keep echo"
    return "Edit route"
end function
// Each hint shows one legal move. No route changes until the player acts.
nextHint=function
    g.guided=1
    if g.custom and not g.valid then
        say "Return to the pier with a full tram. Use echoes to share the work."
        return
    end if
    if g.nCar>=g.state.routes.len then
        say "Reset routes to try the example timetable, or edit your last echo."
        return
    end if
    for idx in g.old.indexes
        if g.old[idx]!=g.state.routes[idx] then
            say "Try this first route from the pier.  "+formatRoute(g.state.routes[0],"  -  ")+"     Reset to start over."
            return
        end if
    end for
    goal=g.state.routes[g.nCar]
    if goal[:g.length]!=g.path then
        say "Try tram "+letters[g.nCar]+" on  "+formatRoute(goal,"  -  ")+".   0 is the pier."
    else if g.length>=goal.len then
        say "Run the route now. Keep it as an echo if more people need a ride."
    else
        dest=goal[g.length]
        if dest==g.active then
            say "Wait here for one bell. An echo needs time to get into position."
        else if dest==0 then
            say "Choose 0 to return to the pier and let everyone off."
        else
            say "Next, tap stop "+dest+" or press "+dest+" on your keyboard."
        end if
    end if
    cue "click"
end function
