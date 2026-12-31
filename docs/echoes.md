# Let the last attempt drive a tram

At first it seems natural to store a replay as frames of animation. But what should the replay do if the new tram has already picked up someone it carried the first time?

In Last Tram Loop the previous player leaves a **list of decisions**. The game replays the decisions in the new world. Passengers still waiting on that bell are the only ones who can get on.

![Two routes meeting at the same pier](echoes.png)

## One index for the whole town

Station 0 is the pier. Each tram starts there. Store only its destinations, one number per bell. An empty list means the tram never leaves. One stop repeated twice is a wait.

```miniscript
atStop = function(path, beat)
    if beat <= 0 or path.len == 0 then return 0
    if beat > path.len then return path[-1]
    return path[beat-1]
end function

west = [1, 2, 1, 0]
east = [3, 4, 3, 0]
for bell in range(0, 4)
    print "Bell " + bell + "   A " + atStop(west, bell) + "   B " + atStop(east, bell)
end for
```

MiniScript counts list positions from zero. Bell 1 reads item 0. Bell 0 is the moment before either tram departs.

| Bell | A | B | Riders inside A and B | Home |
| --- | --- | --- | --- | --- |
| 0 | Pier | Pier | 0 and 0 | 0 |
| 1 | 1 | 3 | 1 and 1 | 0 |
| 2 | 2 | 4 | 2 and 2 | 0 |
| 3 | 1 | 3 | 2 and 2 | 0 |
| 4 | Pier | Pier | 0 and 0 | 4 |

The animation can glide between those rows at any speed. Switching from 1× to 2× never changes the result.

## Who gets the last seat?

Try sending both trams to stop 1 on bell 1. There is one person waiting. If both trams read the same old passenger count, both can claim a rider. Shift 2 would suddenly have five passengers.

The dispatcher visits tram A first, immediately subtracts whoever got on, and then lets B inspect the platform. Older routes win ties. This is the boarding rule, with one variable per part of the calculation.

```miniscript
seats = 2
onboard = 1
waiting = 3
boarding = seats - onboard
if waiting < boarding then boarding = waiting
onboard = onboard + boarding
waiting = waiting - boarding
print onboard  // 2
print waiting  // 2
```

At the pier, move the onboard count into the delivered count. A useful check after any bell is that **waiting + onboard + delivered** still equals the starting crowd. The [game dispatcher](../src/dispatch.ms) copies each list before saving a snapshot. Otherwise later changes could rewrite what happened on bell 1.

## Open a bridge with yesterday's route

![Tram A on signal 1 while B crosses to station 3](bridge.png)

In shift 5 the first tram visits stop 1 and stays there. The second tram drives from the pier to 2 and then across the bridge to 3. Which signal state should the second tram see?

```miniscript
keeper = [1]
for crossingBell in range(1, 3)
    print atStop(keeper, crossingBell - 1) == 1
end for
```

The output is 0, 1, 1. On the first bell the keeper has only just left. At the start of the second bell, it is already standing at the signal. Play the same shift again with `[1, 0]` for the keeper. The outward crossing works. The return crossing fails because the keeper has gone home.

## Two experiments

1. Open Workshop and enter `0121`. A full tram cannot take the last person at stop 2. Split the journey into two loops that begin and end at 0. The same tram has empty seats again after the first loop.
2. In [timetable.py](../src/timetable.py), look for *Before sunrise*. Record which tram is at 4 just before each of the last three moves. A single signal can pass from one echo to the next without closing. Move the second tram by a bell and run the timetable checker again.

The Python checker implements these decisions independently from the MiniScript player. The [tests](../tests/test_timetable.py) include a missed crossing, an alternative route and conservation of riders.
