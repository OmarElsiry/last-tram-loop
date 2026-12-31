// A known timetable proves one way to win, not the only way. Any nonempty
// draft can be tried. A proof unlocks sharing, without embedding the answer.
// Codes are digits only. The player's solutions stay in this session.
g.proofs={}
checkDraft=function
    s=g.state
    g.target=countRiders(s)
    g.serial=pad(g.i+1)+formatRoute(s.riders[1:],"")
    s.routes=shifts[g.i].routes
    if g.proofs.hasIndex(g.serial) then s.routes=g.proofs[g.serial]
    trial=dispatch(s,s.routes)
    g.delivered=trial[-1].delivered
    g.valid=g.target>0 and g.delivered==g.target
    g.version=g.version+1
end function
workshop=function(i,passengers=null)
    g.i=(i+12)%12
    g.screen="workshop"
    g.custom=1
    g.edit=1
    g.state=shifts[g.i]+{}
    g.state.riders=shifts[g.i].riders[:]
    if passengers!=null then g.state.riders=passengers[:]
    g.tip=""
    g.focus=1
    g.hover=-1
    checkDraft
    cue "open"
end function
editStop=function(id)
    if id<1 or id>=g.state.riders.len then return
    g.state.riders[id]=(g.state.riders[id]+1)%4
    g.focus=id
    g.tip=""
    checkDraft
    cue "board"
end function
tryDraft=function
    if g.target==0 then
        say "Add at least one rider. Tap a numbered stop to change it."
        cue "error"
        return
    end if
    start g.i,g.state
end function
openCode=function
    g.screen="code"
    g.entry=""
    g.tip=""
    cue "click"
end function
enterDigit=function(number)
    if g.entry.len>=10 then return
    g.entry=g.entry+number
    g.tip=""
    g.version=g.version+1
    cue "tick"
end function
loadCode=function
    if g.entry.len>=3 then
        ix=g.entry[:2].val-1
        if ix>=0 and ix<12 then
            s=shifts[ix]+{}
            if g.entry.len==s.p.len+1 then
                s.riders=[0]
                valid=1
                for c in g.entry[2:]
                    if c.val>3 then valid=0
                    s.riders.push c.val
                end for
                if valid and countRiders(s)>0 then
                    workshop ix,s.riders
                    if g.valid then
                        say "Timetable checked. Choose Play to try it."
                    else
                        say "Challenge loaded. Try a new route. A solution is not guaranteed."
                    end if
                    return
                end if
            end if
        end if
    end if
    cue "error"
    say "Code not recognized. Check the map number and each rider digit."
end function
