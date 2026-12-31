pauseService=function
    if g.screen!="plan" and g.screen!="run" then return
    g.resume=g.screen
    g.screen="pause"
    g.focus=0
    cue "back"
end function
cycle=function(d,count)
    g.focus=(g.focus+d+count)%count
    cue "tick"
end function
pageGuide=function(d)
    g.guidePage=(g.guidePage+d+4)%4
    cue "click"
end function
acceptResult=function
    if g.marks then
        if g.custom then
            workshop g.i,g.state.riders
        else if g.i==11 then
            indexPage
        else
            start g.i+1
        end if
    else if hasRoom then
        keepRoute
    else
        replan
    end if
end function
handle=function(k,x,y)
    tap=k==20
    choose=k==1
    if k==23 then
        g.mx=x
        g.my=y
        if g.screen=="plan" or g.edit then g.hover=stationAt(x,y)
        return
    end if
    if k==-1 then
        if g.screen=="run" then pauseService
        return
    end if
    if k==4 or (tap and near(x,y,1207,43,127,80)) then
        toggleSound
        return
    end if
    if k==16 then
        home
        return
    end if
    if g.screen=="guide" then
        if k==2 or k==6 or (tap and near(x,y,92,54,153,87)) then
            guide
        else if k==9 or k==7 or (tap and near(x,y,257,628,252,87)) then
            pageGuide -1
        else if k==10 or k==8 or choose or (tap and near(x,y,1023,628,252,87)) then
            if g.guidePage==3 then guide else pageGuide 1
        end if
        return
    end if
    if k==6 then
        guide
        return
    end if
    if k==15 then
        indexPage
        return
    end if
    if k==18 then
        workshop g.recent
        return
    end if
    d=0
    if k==7 or k==9 then d=-1
    if k==8 or k==10 then d=1
    if g.screen=="home" then
        if d then cycle d,4
        if (choose and g.focus==0) or (tap and near(x,y,284,495,466,89)) then
            start g.recent
        else if (choose and g.focus==1) or (tap and near(x,y,163,587,222,78)) then
            indexPage
        else if (choose and g.focus==2) or (tap and near(x,y,402,587,227,78)) then
            workshop g.recent
        else if (choose and g.focus==3) or (tap and near(x,y,154,665,222,68)) then
            guide
        end if
        return
    end if
    if g.screen=="shifts" then
        if k==2 or (tap and near(x,y,93,54,151,82)) then
            home
        else if k==7 then
            cycle -4,12
        else if k==8 then
            cycle 4,12
        else if d then
            cycle d,12
        else if choose or (tap and near(x,y,640,654,372,88)) then
            start g.focus
        else if tap and near(x,y,1070,654,255,88) then
            workshop g.focus
        else if tap then
            for ix in shifts.indexes
                if near(x,y,205+(ix%4)*290,210+floor(ix/4)*143,275,128) then
                    start ix
                    return
                end if
            end for
        end if
        return
    end if
    if g.screen=="code" then
        if k==2 or (tap and near(x,y,92,53,152,85)) then
            g.screen="workshop"
            g.tip=""
            cue "back"
        else if k>=30 and k<=39 then
            enterDigit k-30
        else if k==11 or (tap and near(x,y,474,583,320,90)) then
            g.entry=g.entry[:-1]
            g.tip=""
            g.version=g.version+1
            cue "back"
        else if choose or (tap and near(x,y,809,583,320,90)) then
            loadCode
        else if tap then
            for n in range(0,9)
                if near(x,y,376+(n%5)*132,367+floor(n/5)*105,122,92) then enterDigit n
            end for
        end if
        return
    end if
    if g.screen=="workshop" then
        if k==2 or (tap and near(x,y,86,43,153,83)) then
            home
        else if k==9 or (tap and near(x,y,481,43,124,77)) then
            workshop g.i-1
        else if k==10 or (tap and near(x,y,916,43,124,77)) then
            workshop g.i+1
        else if tap and near(x,y,1063,43,135,78) then
            guide
        else if k==3 or (tap and near(x,y,682,647,167,90)) then
            workshop g.i
        else if k==19 or (tap and near(x,y,885,647,230,90)) then
            openCode
        else if choose or (tap and near(x,y,1136,647,244,90)) then
            tryDraft
        else if k>=31 and k<=39 then
            editStop k-30
        else if tap then
            editStop stationAt(x,y)
        end if
        return
    end if
    if g.screen=="pause" then
        if d then cycle d,5
        if k==2 or (choose and g.focus==0) or (tap and near(x,y,640,223,463,80)) then
            g.screen=g.resume
            g.focus=0
            cue "click"
        else if k==3 or (choose and g.focus==1) or (tap and near(x,y,640,309,463,80)) then
            resetRoutes
        else if (choose and g.focus==2) or (tap and near(x,y,640,393,463,80)) then
            guide
        else if (choose and g.focus==3) or (tap and near(x,y,640,477,463,80)) then
            if g.custom then workshop g.i,g.state.riders else indexPage
        else if (choose and g.focus==4) or (tap and near(x,y,640,561,463,80)) then
            home
        end if
        return
    end if
    if k==3 then
        resetRoutes
        return
    end if
    if g.screen=="result" then
        if now<g.lock then return
        if d then cycle d,3
        if (choose and g.focus==0) or (tap and near(x,y,640,525,539,86)) then
            acceptResult
        else if k==2 or k==11 or (choose and g.focus==1) or (tap and near(x,y,503,605,257,71)) then
            if g.marks and k!=11 then resetRoutes else replan
        else if (choose and g.focus==2) or (tap and near(x,y,777,605,257,71)) then
            resetRoutes
        end if
        return
    end if
    if k==2 or (tap and near(x,y,76,43,147,83)) then
        pauseService
        return
    end if
    if tap and near(x,y,1074,43,125,79) then
        guide
        return
    end if
    if k==5 or (g.screen=="run" and tap and near(x,y,945,645,174,91)) then
        g.speed=1-g.speed
        print "!speed,"+g.speed
        cue "click"
        return
    end if
    if g.screen=="run" then
        if tap and near(x,y,790,645,132,90) then
            pauseService
        else if choose or (tap and near(x,y,1146,645,216,90)) then
            finish
        end if
        return
    end if
    if k==11 or (tap and near(x,y,655,645,121,90)) then
        undo
    else if k==12 or (tap and near(x,y,782,645,122,90)) then
        addStop g.active
    else if k==13 or (tap and near(x,y,911,645,128,90)) then
        nextHint
    else if k==17 then
        editLast
    else if choose or (tap and near(x,y,1123,645,283,90)) then
        runRoute
    else if k>=30 and k<=39 then
        addStop k-30
    else if tap then
        id=stationAt(x,y)
        if id>=0 then addStop id
    end if
end function
announce=function
    token=g.screen+" "+g.focus+" "+g.version+" "+g.guidePage+" "+g.beat+" "+g.muted
    if token==g.read then return
    g.read=token
    s=g.state
    count=s.p.len
    detail=""
    msg="Last Tram Loop. Start, choose a shift, open Workshop or use H for help."
    if g.screen=="plan" then
        msg=s.title+". Tram "+letters[g.nCar]+", at "+g.active+". "+(s.beats-g.length)+" bells left. "+g.at.loads[-1]+" of "+s.cap+" seats occupied. "+g.delivered+" of "+g.target+" home. "
        msg=msg+"Connected stops "+formatRoute(g.legal,", ")+". "
        for n in g.at.waiting.indexes
            if g.at.waiting[n]>0 then msg=msg+"Stop "+n+", "+g.at.waiting[n]+" waiting. "
        end for
        msg=msg+planTip
    else if g.screen=="pause" then
        msg="Paused. Resume, reset routes, help, shifts or home."
    else if g.screen=="guide" then
        parts=["Pick a stop, then pier 0 to drop off riders. Wait uses one bell. Enter runs the route.","Keep a route to replay it as an echo alongside the next tram. The older tram boards first.","Park an echo on the signal a bell before crossing. It must be there before each crossing.","Use Workshop to change rider counts. C enters a friend's code. I gives a hint, P pauses, M toggles sound."]
        msg=parts[g.guidePage]
    else if g.screen=="shifts" then
        msg="Shift "+(g.focus+1)+". "+shifts[g.focus].title+". "+shifts[g.focus].story
    else if g.screen=="run" then
        msg="Bell "+g.beat+". "+g.delivered+" home."
    else if g.screen=="result" then
        detail=defaultResult
        msg="Result. "+g.delivered+" of "+g.target+" riders home. "+g.marks+" marks. "+detail+"."
    else if g.screen=="workshop" then
        msg="Workshop. Map "+(g.i+1)+". Riders "+formatRoute(s.riders[1:],", ")+". "
        if g.valid then msg=msg+"Ready. Code "+g.serial else msg=msg+"Change riders or test your own route. No solution verified."
        if g.tip!="" then msg=msg+" "+g.tip
    else if g.screen=="code" then
        count=10
        msg="Enter code. "+g.entry+" "+g.tip
    end if
    if g.muted then msg=msg+" Sound off."
    print "!read|"+g.screen+"|"+count+"|"+detail+"|"+msg
end function
layer=new Display
layer.mode=10
layer.render=@paint
layer.install 0
frames=0
while true
    print "!poll"
    rows=file.readLines("assets/input.txt")
    header=rows[0].split(",")
    previous=now
    now=header[0].val
    dt=limit((now-previous)/1000,0,0.12)
    if frames==0 then
        g.muted=header[1].val
        g.speed=header[2].val
        g.calm=header[3].val
        g.recent=header[4].val
        for n in g.best.indexes
            g.best[n]=header[5+n].val
            g.tickets[n]=header[17+n].val
        end for
        tally
    end if
    if now-previous>1700 and previous>0 and g.screen=="run" then pauseService
    for row in rows[1:]
        if not row then continue
        parts=row.split(",")
        handle parts[0].val,parts[1].val,parts[2].val
    end for
    advance dt
    announce
    // TEST FRAME
    frames=frames+1
    if frames==2 then print "FRAME_READY"
    yield
end while
