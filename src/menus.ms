// Menu coordinates are also the touch targets in loop.ms.
titleScreen=function
    draw "panorama",640,360
    rect 0,0,1280,720,[10,27,47,29]
    rect 0,0,575,720,[12,31,50,235]
    rect 572,0,5,720,gold
    rect 54,48,48,8,gold
    label "OMAR MOTION",119,52,22,ice,0,3,1
    fitText "LAST TRAM",48,166,108,486,paper,1,1
    label "LOOP",47,269,151,gold,1,1,1
    label "Send a tram. Keep its echo.",54,374,31,paper,0,0,1
    label "Get everyone to the last ferry.",54,412,31,paper,0,0,1
    startTxt="Start shift  "+pad(g.recent+1)
    if g.cleared then startTxt="Continue  /  "+pad(g.recent+1)
    button startTxt,284,495,456,78,gold,g.focus==0,37
    button "Shifts",163,587,214,65,slate,g.focus==1,30
    button "Workshop",402,587,220,65,slate,g.focus==2,30
    label "How to play",56,666,26,paper,1,0,1
    if g.focus==3 or near(g.mx,g.my,154,665,222,68) then rect 55,685,148,3,gold
    label ""+g.cleared+" / 12  cleared",512,668,24,ice,0,0,-1
    pill 932,661,540,55,fade(ink,0.93)
    label "12 NIGHT SHIFTS      /      3 TRAMS      /      1 PIER",932,661,22,paper,1,1
    soundButton
end function
backdrop=function
    draw "panorama",640,360
    rect 0,0,1280,720,[9,26,46,217]
end function
shiftPage=function
    backdrop
    button "Home",93,54,138,60,slate
    label "Night shifts",640,57,54,paper,1
    soundButton
    label "Choose any timetable. Earn three marks by meeting or beating the bell target.",640,113,25,ice
    for ix in shifts.indexes
        col=ix%4
        row=floor(ix/4)
        x=205+col*290
        y=210+row*143
        c=colors[row]
        if g.focus==ix or near(g.mx,g.my,x,y,269,125) then box x,y,274,130,c,18
        box x,y,265,121,ink,14
        label pad(ix+1),x-105,y-29,25,c,1
        dots x+73,y-28,g.tickets[ix]
        fitText shifts[ix].title,x,y+14,29,239,paper,1
        best="Target "+shifts[ix].par
        if g.best[ix] then best=best+"    Best "+g.best[ix]
        label best,x,y+43,18,ice
    end for
    fitText shifts[g.focus].story,640,596,26,1080,paper,0
    label ""+g.total+" / 36  marks",190,659,29,gold,1
    button "Start shift  "+pad(g.focus+1),640,654,358,70,gold,0,33
    button "Workshop",1070,654,238,66,slate,0,28
end function
helpPage=function
    backdrop
    p=g.guidePage
    button "Back",92,54,138,60,slate
    label "Conductor's guide",640,56,51,paper,1
    soundButton
    box 640,333,1032,434,ink,21
    topics=["Plan the route","Keep an echo","Open a bridge","Make a shift"]
    label topics[p],174,168,46,gold,1,0,1
    lines=[]
    if p==0 then
        lines=["Pick a connected stop by tapping it or pressing its number.","A gold +2 means two people are waiting. Riders board on arrival.","Tap the pier marked 0 to let everyone off. You may go out again.","Each stop takes a bell. Wait stays put for one bell. Undo goes back.","Run route plays the whole timetable. Finish skips the animation."]
    else if p==1 then
        lines=["Some crowds need more than one tram. Try shift 02 to learn.","Run one route. Choose Keep echo to send that tram again.","Your next tram starts at the same time. The oldest tram boards first.","An echo waits at its last stop. It can stay there to work a signal.","Undo on an empty route lets you edit the most recent echo."]
    else if p==2 then
        lines=["A red bridge is shut. Look for the stop labeled SIGNAL.","Park an earlier tram on the signal and keep it as an echo.","The bridge opens one bell after the echo arrives at the signal.","The echo must still be there before each crossing, even on return.","Use Wait to let that earlier tram get into place before you cross."]
    else
        lines=["Workshop lets you change the crowds on any of the twelve maps.","Tap a stop to cycle between zero and three riders. Test with Play.","Solve a new layout yourself to unlock its share code.","Share the digits with a friend. Enter code loads their challenge.","Home returns to the title. I gives a hint. M toggles sound. P pauses."]
    end if
    for idx in lines.indexes
        disc 181,242+idx*60,6,colors[idx%3]
        fitText lines[idx],204,242+idx*60,28,911,paper,0,1
    end for
    button "Previous",257,628,244,72,slate
    label "Page  "+(p+1)+" / 4",640,627,28,ice
    action="Next"
    if p==3 then action="Got it"
    button action,1023,628,244,72,gold
end function
pausePage=function
    board
    rect 0,0,1280,720,fade(dark,0.69)
    box 640,360,623,582,ink,25
    label "At the platform",640,131,53,paper,1
    button "Resume",640,223,451,70,gold,g.focus==0,33
    button "Reset routes",640,309,451,67,slate,g.focus==1
    button "How to play",640,393,451,67,slate,g.focus==2
    option="All shifts"
    if g.custom then option="Back to workshop"
    button option,640,477,451,67,slate,g.focus==3
    button "Home",640,561,451,67,slate,g.focus==4
    soundButton
end function
resultPage=function
    board
    rect 0,0,1280,720,fade(dark,0.68)
    box 640,361,815,579,ink,24
    s=g.state
    fitText pad(g.i+1)+"   /   "+s.title,640,130,29,708,ice,1,0,2
    headingTxt="One more try"
    note="Edit this route or reset to plan all trams again."
    if hasRoom then
        headingTxt="Keep this route?"
        note="It will replay from bell one alongside your next tram."
    end if
    if g.marks then
        headingTxt="All aboard!"
        if g.i==11 and not g.custom then headingTxt="The ferry can sail!"
        note="Used "+g.moves+" bells across all trams.   Target "+s.par+"."
        if g.custom then note="Your timetable works. Share code  "+g.serial+"  with a friend."
    end if
    fitText headingTxt,640,204,62,718,paper,1
    for j in g.routes.indexes
        x=640+(j-(g.routes.len-1)/2)*178
        draw cars[j],x,297,0.63
    end for
    label ""+g.delivered+" of "+g.target+" riders home",640,374,36,mint,1
    if g.marks and not g.custom then dots 640,413,g.marks
    fitText note,640,452,26,743,ice
    button defaultResult,640,525,522,73,gold,g.focus==0,35
    option="Edit route"
    if g.marks then option="Replay"
    button option,503,605,249,57,slate,g.focus==1,26
    button "Reset routes",777,605,249,57,slate,g.focus==2,26
    soundButton
end function
workshopPage=function
    board
    rect 0,0,1280,87,ink
    rect 0,85,1280,3,gold
    button "Home",86,43,134,53,slate,0,24
    label "Workshop",191,42,38,paper,1,0,1
    button "Prev",481,43,108,53,slate,0,25
    fitText pad(g.i+1)+"   "+g.state.title,697,43,28,291,paper,1
    button "Next",916,43,108,53,slate,0,25
    button "Help",1063,43,124,53,slate,0,25
    soundButton
    msg="Tap a stop to change its crowd. If the test falls short, try your own route."
    if g.tip!="" and now<g.until then msg=g.tip
    fitText msg,30,578,25,1220,paper,0,1
    status="Unproven shift"
    if g.target==0 then status="Add riders"
    if g.valid then status="Ready to play"
    label status,31,631,31,mint,1,0,1
    label ""+g.delivered+" / "+g.target+" home in route test",31,672,22,ice,0,0,1
    txt="Solve to share"
    if g.valid then txt=g.serial
    label "SHARE CODE",470,627,19,ice,1,2
    fitText txt,470,665,32,247,gold,1,0,2
    button "Restore",682,647,144,72,slate,0,25
    button "Enter code",885,647,214,72,slate
    fill=stone
    if g.target then fill=gold
    testLabel="Try route"
    if g.valid then testLabel="Play"
    button testLabel,1136,647,224,72,fill,0,32
end function
codePage=function
    backdrop
    button "Back",92,53,130,56,slate
    label "Load a timetable",640,88,53,paper,1
    label "Enter the digits exactly as shown in the workshop.",640,148,26,ice
    box 640,233,674,104,ink,17
    msg=g.entry+"_"
    if g.entry.len==10 then msg=g.entry
    label msg,640,230,54,gold,1,4
    for d in range(0,9)
        button ""+d,376+(d%5)*132,367+floor(d/5)*105,115,83,slate,0,37
    end for
    button "Undo",474,583,307,77,slate
    button "Load",809,583,307,77,gold
    if g.tip!="" and now<g.until then fitText g.tip,640,665,25,1160,rose
    soundButton
end function
paint=function
    if g.screen=="home" then
        titleScreen
    else if g.screen=="shifts" then
        shiftPage
    else if g.screen=="guide" then
        helpPage
    else if g.screen=="workshop" then
        workshopPage
    else if g.screen=="code" then
        codePage
    else if g.screen=="pause" then
        pausePage
    else if g.screen=="result" then
        resultPage
    else
        board
    end if
end function
