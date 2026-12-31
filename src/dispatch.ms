// A route stores destinations after the pier, not the starting station.
// Once its last entry is reached, the tram remains there on later beats.
atStop=function(path,beat)
    if beat<=0 or path.len==0 then return 0
    if beat>path.len then return path[path.len-1]
    return path[beat-1]
end function

// A bridge crossing at beat N uses the signal state at the end of N-1.
// Only older trams operate the signal for the current tram.
signalOpen=function(s,older,beat)
    if s.bridge.len==0 then return 1
    for route in older
        if atStop(route,beat-1)==s.bridge[2] then return 1
    end for
    return 0
end function

// Result: 1 legal, 0 invalid station/track, -1 closed bridge, -2 no beats.
// A wait is always legal, including at the pier; it does not need a track.
canHop=function(s,older,path,dest)
    if path.len>=s.beats then return -2
    if dest==null then return 0
    if dest<0 or dest>=s.p.len then return 0
    if floor(dest)!=dest then return 0
    prev=atStop(path,path.len)
    if prev==dest then return 1
    found=0
    for edge in s.edges
        if (edge[0]==prev and edge[1]==dest) or (edge[1]==prev and edge[0]==dest) then found=1
    end for
    if not found then return 0
    if s.bridge.len>0 then
        a=s.bridge[0]
        b=s.bridge[1]
        if (prev==a and dest==b) or (prev==b and dest==a) then
            if not signalOpen(s,older,path.len+1) then return -1
        end if
    end if
    return 1
end function

// Each snapshot owns new lists. Processing older routes first gives them
// first choice of riders when multiple trams arrive at the same station.
dispatch=function(s,paths)
    waiting=[]
    loads=[]
    positions=[]
    pickup=[]
    drop=[]
    snapshots=[]
    for n in s.riders
        waiting.push n
    end for
    for route in paths
        loads.push 0
        positions.push 0
        pickup.push 0
        drop.push 0
    end for
    // Copy lists even at beat zero so later updates cannot alter history.
    snapshots.push {"waiting":waiting[:],"loads":loads[:],"delivered":0,"pickup":pickup[:],"drop":drop[:],"positions":positions[:]}
    delivered=0
    for beat in range(1,s.beats)
        pickup=[]
        drop=[]
        positions=[]
        for i in paths.indexes
            prev=atStop(paths[i],beat-1)
            node=atStop(paths[i],beat)
            positions.push node
            picked=0
            dropped=0
            if node==0 then
                dropped=loads[i]
                delivered=delivered+dropped
                loads[i]=0
            else if node!=prev then
                picked=s.cap-loads[i]
                if waiting[node]<picked then picked=waiting[node]
                loads[i]=loads[i]+picked
                waiting[node]=waiting[node]-picked
            end if
            pickup.push picked
            drop.push dropped
        end for
        snapshots.push {"waiting":waiting[:],"loads":loads[:],"delivered":delivered,"pickup":pickup[:],"drop":drop[:],"positions":positions[:]}
    end for
    return snapshots
end function
