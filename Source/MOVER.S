// mover
mover.locals[24:i 3:m]
end
state := mover.locals[0]:i
stateflag := mover.locals[0]:m2          // bit 7 of state (spikes, loose floor, slicer)
mover.t := mover.locals[1]:i             // the original's temp1
linkindex := mover.locals[2]:i
pptype := mover.locals[3]:i
mobframe := mover.locals[4]:i
underFF := mover.locals[5]:i
tempnt := mover.locals[6]:i
bluey := mover.locals[7]:i               // block (0-29) of the screen at blue (the original's Y)
searchtrob.x := mover.locals[8]:i
savemob.x := mover.locals[9]:i
loadmob.x := mover.locals[10]:i
trigslicer.state := mover.locals[11]:i
trigslicer.flag := mover.locals[1]:m2
closeexit.scrn := mover.locals[12]:i
trigflask.scrn := mover.locals[12]:i
trigsword.scrn := mover.locals[12]:i
trigtorch.scrn := mover.locals[12]:i
getspikes.v := mover.locals[13]:i        // 0 = safe, 1 = sprung, 2 = springing
breakloose1.state := mover.locals[14]:i
breakloose1.flag := mover.locals[2]:m2
trigobj.id := mover.locals[15]:i
animobj.id := mover.locals[16]:i
getflameframe.s := mover.locals[17]:i
getflaskframe.f := mover.locals[18]:i
makespace.spec := mover.locals[19]:i
ANIMTRANS.src := mover.locals[20]:i
ANIMTRANS.dest := mover.locals[21]:i
shakem.y := mover.locals[22]:i
shakem1.x := mover.locals[23]:i
cleanflag := mover.locals[0]:m2
chcrush1.hit := mover.locals[1]:m2
trigflask.bit := mover.locals[1]:i

//-------------------------------
gatevel[]
    0 0 0 20 40 60 80 100 120
end

maxgatevel := 8

//-------------------------------
pptimer := 5                             // pressplate timer setting (min=3, max=30)
// (# cycles till plate pops up)

spiketimer := 15                         // spike timer setting (2-127), with stateflag set
// (# cycles till spikes retract)

slicetimer := 15                         // # cycles between slices

gatetimer := 238                         // gmaxval+50: # cycles gate stays open

loosetimer := 10                         // Ffalling: # cycles till floor detaches

// falling floor params

wiggletime := 4                          // # wiggling frames
FFaccel := 3
FFtermvel := 29
crumbletime := 2                         // # crumbling frames
crumbletime2 := 10
disappeartime := 2
FFheight := 17
CrushDist := 30

// wipe heights

loosewipe := 31                          // [might erase spikes]
spikewipe := 31
slicerwipe := 63
platewipe := 16

// for trdirec = 0,1,2 (down,up,upjam)
gateinc[]
    -1 4 4
end

exitinc := 4
emaxval := 172                           // 43*4

maxtr := 31                              // trobspace-1
maxmob := 15                             // mobspace-1

torchLast := 17
bubbLast := 8

//-------------------------------
//
// Search trans list for object (trloc,trscrn)
//
// In: numtrans, trloc, trscrn
// Out: searchtrob.x = index, 0 if not listed
//
//-------------------------------
searchtrob()
    searchtrob.x = numtrans
    : searchtrob.loop()
end

searchtrob.loop()
    tmp0 = searchtrob.x == 0
    tmp0 ? :
    tmp0 = trlocs[searchtrob.x]:i == trloc
    tmp1 = trscrns[searchtrob.x]:i == trscrn
    // found it
    tmp0:m2 *= tmp1:m2
    tmp0 ? :
    searchtrob.x -= 1
    : searchtrob.loop()
end

//-------------------------------
//
//  Add a new object to transition list
//  If it's already listed, just change trdirec to new value
//
//  In: trdirec, trloc, trscrn
//
//-------------------------------
addtrob()
    // Is object already listed?
    searchtrob()
    // Yes--just change direc
    tmp0 = searchtrob.x != 0
    tmp0 ? : addtrob.chdir()
    // It's not on the list - add it
    // too many objects--trigger fails
    tmp0 = numtrans == maxtr
    tmp0 ? :
    numtrans += 1
    trdirecs[numtrans]:i = trdirec
    trlocs[numtrans]:i = trloc
    trscrns[numtrans]:i = trscrn
    :
end

//  Object already listed - change direction
addtrob.chdir()
    trdirecs[searchtrob.x]:i = trdirec
    :
end

//-------------------------------
//
//  Add a MOB to MOB list
//
//-------------------------------
addamob()
    tmp0 = nummob == maxmob
    tmp0 ? :
    nummob += 1
    savemob.x = nummob
    : savemob()
end

//-------------------------------
//
//  S A V E / L O A D   M O B
//
//  In: savemob.x, loadmob.x
//
//-------------------------------
savemob()
    mobxs[savemob.x]:i = mobx
    mobys[savemob.x]:i = moby
    mobscrns[savemob.x]:i = mobscrn
    mobvels[savemob.x]:i = mobvel
    mobtypes[savemob.x]:i = mobtype
    moblevels[savemob.x]:i = moblevel
    :
end

loadmob()
    mobx = mobxs[loadmob.x]:i
    moby = mobys[loadmob.x]:i
    mobscrn = mobscrns[loadmob.x]:i
    mobvel = mobvels[loadmob.x]:i
    mobtype = mobtypes[loadmob.x]:i
    moblevel = moblevels[loadmob.x]:i
    :
end

//-------------------------------
//
//  Trigger slicer
//
//  In: bluey; trigslicer.state, trigslicer.flag = initial state
//
//-------------------------------
TRIGSLICER()
    BLUESPEC[blue + bluey]:m2 ? : TRIGSLICER.ok()
    tmp0 = BLUESPEC[blue + bluey]:i == 0
    tmp0 ? : TRIGSLICER.ok()
    // in mid-slice--don't interfere
    tmp0 = BLUESPEC[blue + bluey]:i < slicerRet
    tmp0 ? :
    : TRIGSLICER.ok()
end

// Between slices--OK to trigger
TRIGSLICER.ok()
    trloc = bluey
    BLUESPEC[blue + bluey]:i = trigslicer.state
    BLUESPEC[blue + bluey]:m2 = trigslicer.flag
    trscrn = VisScrn
    trdirec = 1
    // add slicer to trans list
    : addtrob()
end

//-------------------------------
//
// Close exit
// (Open it all the way & let it slam shut)
//
// In: bluey, closeexit.scrn
//
//-------------------------------
CLOSEEXIT()
    trloc = bluey
    trscrn = closeexit.scrn
    // all the way open
    BLUESPEC[blue + bluey]:i = emaxval
    // coming down fast
    trdirec = 3
    // add to trans list
    : addtrob()
end

//-------------------------------
// In: rdblock results
SMASHMIRROR()
    BLUESPEC[blue + rdblock.index]:i = 86
    :
end

//-------------------------------
//
// Trigger flask
//
// In: bluey, trigflask.scrn
//
//-------------------------------
TRIGFLASK()
    trloc = bluey
    trscrn = trigflask.scrn
    trdirec = 1
    // Get rnd starting frame
    RND()
    mover.t = rnd.v % 8
    // frame |= t, as frame + t - (frame & t), bit by bit
    trigflask.bit = 1
    TRIGFLASK.and()
    trigflask.bit = 2
    TRIGFLASK.and()
    trigflask.bit = 4
    TRIGFLASK.and()
    BLUESPEC[blue + bluey]:i += mover.t
    : addtrob()
end

TRIGFLASK.and()
    tmp0:i = BLUESPEC[blue + bluey]:i / trigflask.bit
    tmp0:i %= 2
    tmp1:i = mover.t / trigflask.bit
    tmp1:i %= 2
    tmp0:i *= tmp1:i * trigflask.bit
    mover.t -= tmp0:i
    :
end

//-------------------------------
//
// Trigger sword
//
// In: bluey, trigsword.scrn
//
//-------------------------------
TRIGSWORD()
    trloc = bluey
    trscrn = trigsword.scrn
    trdirec = 1
    RND()
    BLUESPEC[blue + bluey]:i = rnd.v % 32
    : addtrob()
end

//-------------------------------
//
// Trigger torch
//
// In: bluey, trigtorch.scrn
//
//-------------------------------
TRIGTORCH()
    trloc = bluey
    trscrn = trigtorch.scrn
    trdirec = 1
    // Get rnd starting frame
    RND()
    BLUESPEC[blue + bluey]:i = rnd.v % 16
    : addtrob()
end

//-------------------------------
//
//  Trigger spikes
//
//  In: rdblock results
//
//-------------------------------
TRIGSPIKES()
    bluey = rdblock.index
    // Flag set: spikes are fully extended (or jammed)
    BLUESPEC[blue + bluey]:m2 ? : TRIGSPIKES.extended()
    // State = 0: spikes are fully retracted--spring 'em
    tmp0 = BLUESPEC[blue + bluey]:i == 0
    tmp0 ? : TRIGSPIKES.ready()
    // Nonzero, flag clear: spikes are in motion
    :
end

// reset timer to max value
TRIGSPIKES.extended()
    // jammed
    tmp0 = BLUESPEC[blue + bluey]:i == 127
    tmp0 ? :
    BLUESPEC[blue + bluey]:i = spiketimer
    :
end

// Spring spikes
TRIGSPIKES.ready()
    trdirec = 1
    : TRIGSPIKES.cont()
end

TRIGSPIKES.cont()
    trloc = bluey
    // from rdblock
    trscrn = tempscrn
    // add spikes to trans list
    addtrob()
    redspikes()
    // TEMP
    addsound.n = GateDown
    : ADDSOUND()
end

//-------------------------------
//
// Jam spikes (& remove from trans list)
//
// In: Same as TRIGSPIKES
//
//-------------------------------
JAMSPIKES()
    bluey = rdblock.index
    BLUESPEC[blue + bluey]:i = 127
    BLUESPEC[blue + bluey]:m2 = 1
    // stop object
    trdirec = -1
    : TRIGSPIKES.cont()
end

//-------------------------------
//
// Get spike status: 0 = safe, 1 = sprung, 2 = springing
//
// In: rdblock results
//
//-------------------------------
GETSPIKES()
    bluey = rdblock.index
    getspikes.v = 0
    BLUESPEC[blue + bluey]:m2 ? : GETSPIKES.sprung()
    // fully retracted
    tmp0 = BLUESPEC[blue + bluey]:i == 0
    tmp0 ? :
    // safe: retracted or retracting
    tmp0 = BLUESPEC[blue + bluey]:i >= spikeExt
    tmp0 ? :
    getspikes.v = 2
    :
end

GETSPIKES.sprung()
    // jammed (body impaled on them)?
    tmp0 = BLUESPEC[blue + bluey]:i == 127
    tmp0 ? :
    getspikes.v = 1
    :
end

//-------------------------------
//
//  Break off section of loose floor
//
//  In: rdblock results; breakloose1.state, breakloose1.flag = initial state
//
//-------------------------------
BREAKLOOSE()
    breakloose1.state = 1
    breakloose1.flag = 0
    : BREAKLOOSE1()
end

BREAKLOOSE1()
    bluey = rdblock.index
    // required floorpiece? yes--blocked below
    BLUETYPE[blue + bluey]:m2 ? :
    // wiggling
    BLUESPEC[blue + bluey]:m2 ? : BREAKLOOSE1.ok()
    // already triggered
    tmp0 = BLUESPEC[blue + bluey]:i != 0
    tmp0 ? :
    : BREAKLOOSE1.ok()
end

BREAKLOOSE1.ok()
    BLUESPEC[blue + bluey]:i = breakloose1.state
    BLUESPEC[blue + bluey]:m2 = breakloose1.flag
    trloc = bluey
    // from rdblock
    trscrn = tempscrn
    // down
    trdirec = 0
    // add floor to trans list
    addtrob()
    : redloose()
end

//-------------------------------
//
//  Depress pressplate
//
//  In: results of RDBLOCK
//     (tempblockx-y, tempscrn refer to pressplate)
//
//-------------------------------
PUSHPP()
    bluey = rdblock.index
    // pressplate/upressplate/rubble
    pptype = BLUETYPE[blue + bluey]:i
    : pushpp1()
end

pushpp1()
    // LINKLOC index
    linkindex = BLUESPEC[blue + bluey]:i
    // plate is permanently down
    tmp0 = LINKMAP[linkindex]:i == 31
    tmp0 ? :
    // plate is temporarily down--just restart timer
    tmp0 = LINKMAP[linkindex]:i >= 2
    tmp0 ? : pushpp1.starttimer()
    //  Fresh plate has been stepped on--reset timer
    // put plate down for the count
    LINKMAP[linkindex]:i = pptimer
    trloc = bluey
    // from rdblock1
    trscrn = tempscrn
    trdirec = 1
    // add to trans list
    addtrob()
    // add plate to redraw list
    redplate()
    alertguard = 1
    addsound.n = PlateDown
    ADDSOUND()
    // trigger something?
    : trigger()
end

// plate is already down--just restart timer
// (& retrigger gates)
pushpp1.starttimer()
    LINKMAP[linkindex]:i = pptimer
    : trigger()
end

//-------------------------------
//
// Jam pressplate (dead weight)
//
// In: Same as PUSHPP
//
//-------------------------------
JAMPP()
    bluey = rdblock.index
    pptype = BLUETYPE[blue + bluey]:i
    tmp0 = pptype == pressplate
    tmp0 ? : JAMPP.l1()
    BLUETYPE[blue + bluey]:i = floor
    BLUETYPE[blue + bluey]:m2 = 0
    BLUESPEC[blue + bluey]:i = 0
    pptype = rubble
    : pushpp1()
end

JAMPP.l1()
    BLUETYPE[blue + bluey]:i = dpressplate
    BLUETYPE[blue + bluey]:m2 = 0
    : pushpp1()
end

//-------------------------------
//
//  We just pushed a pressplate -- did we trigger something?
//
//  In: linkindex, pptype
//
//-------------------------------
trigger()
    // linked to nothing
    LINKMAP[linkindex]:m2 ? :
    // get block # and screen # of gadget to trigger
    trloc = LINKLOC[linkindex]:i
    trscrn = LINKSCRN[linkindex]:i
    CALCBLUE.scrn = trscrn
    CALCBLUE()
    bluey = trloc
    trigobj.id = BLUETYPE[blue + bluey]:i
    // call appropriate trigger routine
    trigobj()
    // trigger fails
    tmp0 = trdirec >= 0
    // add gadget to transition list
    tmp0 ? addtrob()
    tmp0:m2 = LINKLOC[linkindex]:m2
    linkindex += 1
    tmp0 ? :
    : trigger()
end

//-------------------------------
//
//  Trigger object
//
//  In: trigobj.id, bluey
//  Out: trdirec (-1 if trigger fails)
//
//-------------------------------
trigobj()
    tmp0 = trigobj.id == gate
    tmp0 ? : triggate()
    tmp0 = trigobj.id == exit
    tmp0 ? : openexit()
    :
end

//-------------------------------
//
// Open exit
//
//-------------------------------
openexit()
    trdirec = 1
    // Exit can only open, not close
    tmp0 = BLUESPEC[blue + bluey]:i != 0
    tmp0 ? trdirec = -1
    :
end

//-------------------------------
//
//  Trigger gate
//
//  In: bluey, pptype
//  Out: trdirec
//
//-------------------------------
triggate()
    // current gate position
    state = BLUESPEC[blue + bluey]:i
    tmp0 = pptype == upressplate
    tmp0 ? : triggate.raise()
    tmp0 = pptype == rubble
    tmp0 ? : triggate.jam()
    // Lower gate
    // at bottom? yes--trigger fails
    tmp0 = state == gminval
    tmp0 ? : stopobj()
    // no--lower it: down fast
    trdirec = 3
    :
end

// open & jam
triggate.jam()
    trdirec = 2
    tmp0 = state < gmaxval
    tmp0 ? :
    // "jammed open" state
    BLUESPEC[blue + bluey]:i = 255
    : stopobj()
end

// open
triggate.raise()
    trdirec = 1
    // jammed
    tmp0 = state == 255
    tmp0 ? : stopobj()
    tmp0 = state < gmaxval
    tmp0 ? :
    // reset timer
    BLUESPEC[blue + bluey]:i = gatetimer
    : stopobj()
end

//-------------------------------
//
//  Animate transitional objects
//  (Advance each object to next frame in animation table)
//
//-------------------------------
ANIMTRANS()
    trobcount = 0
    // # objs in trans (0-maxtr)
    tmp0 = numtrans == 0
    tmp0 ? :
    cleanflag = 0
    ANIMTRANS.src = numtrans
    : ANIMTRANS.loop()
end

ANIMTRANS.loop()
    tempnt = ANIMTRANS.src
    // animate obj #x
    animobj()
    // has object stopped? yes--mark it for deletion & set cleanup flag
    tmp0 = trdirec < 0
    tmp0 ? : ANIMTRANS.stopped()
    // save direction change if any
    trdirecs[tempnt]:i = trdirec
    : ANIMTRANS.next()
end

ANIMTRANS.stopped()
    cleanflag = 1
    trdirecs[tempnt]:i = -1
    : ANIMTRANS.next()
end

ANIMTRANS.next()
    ANIMTRANS.src = tempnt - 1
    tmp0 = ANIMTRANS.src != 0
    tmp0 ? : ANIMTRANS.loop()
    cleanflag ? : ANIMTRANS.clean()
    :
end

//  Delete all stopped objects (trdirec = -1)
//  (i.e., copy entire list back onto
//  itself, omitting stopped objects)
ANIMTRANS.clean()
    // source index (assume numtrans > 0)
    ANIMTRANS.src = 1
    // dest index
    ANIMTRANS.dest = 0
    : ANIMTRANS.dloop()
end

ANIMTRANS.dloop()
    tmp0 = trdirecs[ANIMTRANS.src]:i != -1
    tmp0 ? ANIMTRANS.keep()
    ANIMTRANS.src += 1
    tmp0 = ANIMTRANS.src <= numtrans
    tmp0 ? : ANIMTRANS.dloop()
    numtrans = ANIMTRANS.dest
    :
end

ANIMTRANS.keep()
    ANIMTRANS.dest += 1
    trdirecs[ANIMTRANS.dest]:i = trdirecs[ANIMTRANS.src]:i
    trlocs[ANIMTRANS.dest]:i = trlocs[ANIMTRANS.src]:i
    trscrns[ANIMTRANS.dest]:i = trscrns[ANIMTRANS.src]:i
    :
end

//-------------------------------
//
//  Animate TROB #tempnt
//
//-------------------------------
animobj()
    trloc = trlocs[tempnt]:i
    trscrn = trscrns[tempnt]:i
    trdirec = trdirecs[tempnt]:i
    // Find out what kind of object it is
    CALCBLUE.scrn = trscrn
    CALCBLUE()
    bluey = trloc
    // original state
    state = BLUESPEC[blue + bluey]:i
    stateflag = BLUESPEC[blue + bluey]:m2
    animobj.id = BLUETYPE[blue + bluey]:i
    // and branch to appropriate subroutine
    animobj.branch()
    BLUESPEC[blue + trloc]:i = state
    BLUESPEC[blue + trloc]:m2 = stateflag
    :
end

animobj.branch()
    tmp0 = animobj.id == torch
    tmp0 ? : animtorch()
    tmp0 = animobj.id == upressplate
    tmp1 = animobj.id == pressplate
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : animplate()
    tmp0 = animobj.id == spikes
    tmp0 ? : animspikes()
    tmp0 = animobj.id == loose
    tmp0 ? : animfloor()
    // (loose floor turns into space)
    tmp0 = animobj.id == space
    tmp0 ? : animspace()
    tmp0 = animobj.id == slicer
    tmp0 ? : animslicer()
    tmp0 = animobj.id == gate
    tmp0 ? : animgate()
    tmp0 = animobj.id == exit
    tmp0 ? : animexit()
    tmp0 = animobj.id == flask
    tmp0 ? : animflask()
    tmp0 = animobj.id == sword
    tmp0 ? : animsword()
    // obj is none of these--purge it from trans list!
    : stopobj()
end

//-------------------------------
//
// Animate exit
//
//-------------------------------
animexit()
    tmp0 = trdirec < 0
    tmp0 ? : redexit()
    // >= 3: coming down fast
    tmp0 = trdirec >= 3
    tmp0 ? : animexit.downfast()
    addsound.n = RaisingExit
    ADDSOUND()
    state += exitinc
    tmp0 = state >= emaxval
    tmp0 ? : animexit.stop()
    : redexit()
end

animexit.stop()
    stopobj()
    addsound.n = GateDown
    ADDSOUND()
    cuesong.song = s_Stairs
    cuesong.count = 15
    CUESONG()
    exitopen = 1
    MIRAPPEAR()
    : redexit()
end

// Exit coming down fast
animexit.downfast()
    tmp0 = trdirec < maxgatevel
    tmp0 ? trdirec += 1
    state -= gatevel[trdirec]:i
    tmp0 = state >= 0
    tmp0 ? : redexit()
    stopobj()
    state = 0
    addsound.n = GateSlam
    ADDSOUND()
    : redexit()
end

//-------------------------------
//
//  Animate gate
//
//-------------------------------
animgate()
    // gate has stopped
    tmp0 = trdirec < 0
    tmp0 ? : redgate()
    // trdirec >= 3: coming down fast
    tmp0 = trdirec >= 3
    tmp0 ? : animgate.downfast()
    // jammed open
    tmp0 = state == 255
    tmp0 ? : animgate.stop()
    state += gateinc[trdirec]:i
    // PORT: byte wrap
    tmp0 = state < 0
    tmp0 ? state = 255
    tmp0 = trdirec == 0
    tmp0 ? : animgate.goingdown()
    // stop at top
    tmp0 = state >= gmaxval
    tmp0 ? : animgate.attop()
    addsound.n = RaisingGate
    ADDSOUND()
    : redgate()
end

animgate.goingdown()
    tmp0 = state == gminval
    tmp0 ? : animgate.stop()
    // at top
    tmp0 = state >= gmaxval
    tmp0 ? : redgate()
    ADDLOWERSOUND()
    // mark gate for redrawing
    : redgate()
end

animgate.stop()
    stopobj()
    addsound.n = GateDown
    ADDSOUND()
    : redgate()
end

// Gate has reached top
// trdirec = 1: pause, then start to close again
// trdirec = 2: jam at top
animgate.attop()
    tmp0 = trdirec < 2
    tmp0 ? : animgate.tr1()
    // jammed-open value
    state = 255
    : animgate.stop()
end

animgate.tr1()
    state = gatetimer
    // down
    trdirec = 0
    :
end

// Down fast
animgate.downfast()
    // trdirec is velocity index
    tmp0 = trdirec < maxgatevel
    tmp0 ? trdirec += 1
    state -= gatevel[trdirec]:i
    tmp0 = state >= 0
    tmp0 ? : redgate()
    state = 0
    stopobj()
    addsound.n = GateSlam
    ADDSOUND()
    : redgate()
end

//-------------------------------
//
//  Animate pressplate
//
//-------------------------------
animplate()
    tmp0 = trdirec < 0
    tmp0 ? :
    // state = LINKLOC index
    mover.t = LINKMAP[state]:i - 1
    // PORT: byte wrap
    tmp0 = mover.t < 0
    tmp0 ? mover.t = 255
    LINKMAP[state]:i = mover.t % 32
    // timer stops at t=1
    tmp0 = mover.t >= 2
    tmp0 ? :
    addsound.n = PlateUp
    ADDSOUND()
    stopobj()
    // add obj to redraw buffer
    : redplate()
end

//-------------------------------
//
//  Animate slicer
//
//-------------------------------
animslicer()
    tmp0 = trdirec < 0
    tmp0 ? : animslicer.done()
    // stateflag preserved
    state += 1
    // wrap around
    tmp0 = state > slicetimer
    tmp0 ? state = 1
    // next frame #
    tmp0 = state == slicerExt
    tmp0 ? animslicer.clash()
    // is slicer on visible screen? no
    tmp0 = trscrn != VisScrn
    tmp0 ? : animslicer.os()
    unindex.i = trloc
    UNINDEX()
    // on same level as kid? no
    tmp0 = unindex.y != KidBlockY
    tmp0 ? : animslicer.os()
    KidAlive ? : animslicer.done()
    // If kid is dead, stop all unbloodied slicers
    stateflag ? : animslicer.done()
    : animslicer.os()
end

animslicer.clash()
    addsound.n = JawsClash
    : ADDSOUND()
end

// As soon as slicer is retracted, purge it from trans list
animslicer.os()
    tmp0 = state < slicerRet
    tmp0 ? : animslicer.done()
    stopobj()
    : animslicer.done()
end

animslicer.done()
    // retracted? yes--don't bother to redraw
    tmp0 = state >= slicerRet
    tmp0 ? :
    : redslicer()
end

//-------------------------------
//
// Animate flask
// (state = frame #; potion # in BLUEPOTION)
//
//-------------------------------
animflask()
    tmp0 = trdirec < 0
    tmp0 ? :
    tmp0 = trscrn != VisScrn
    tmp0 ? : stopobj()
    getflaskframe.f = state
    GETFLASKFRAME()
    state = getflaskframe.f
    : redflask()
end

//-------------------------------
//
// Animate gleaming sword
//
//-------------------------------
animsword()
    tmp0 = trscrn != VisScrn
    tmp0 ? : stopobj()
    state -= 1
    // PORT: byte wrap
    tmp0 = state < 0
    tmp0 ? state = 255
    tmp0 = state == 0
    tmp0 ? animsword.again()
    : redsword()
end

animsword.again()
    RND()
    state = rnd.v % 64
    state += 40
    :
end

//-------------------------------
//
// Animate torch
//
//-------------------------------
animtorch()
    tmp0 = trdirec < 0
    tmp0 ? :
    tmp0 = trscrn != VisScrn
    tmp0 ? : stopobj()
    getflameframe.s = state
    GETFLAMEFRAME()
    state = getflameframe.s
    : redtorch()
end

//-------------------------------
//
// Get flame frame
//
// In/out: getflameframe.s = state
//
//-------------------------------
GETFLAMEFRAME()
    RND()
    tmp0 = rnd.v == getflameframe.s
    tmp0 ? : GETFLAMEFRAME.next()
    tmp0 = rnd.v > torchLast
    tmp0 ? : GETFLAMEFRAME.next()
    : getflameframe.s = rnd.v
end

GETFLAMEFRAME.next()
    getflameframe.s += 1
    // wrap around
    tmp0 = getflameframe.s > torchLast
    tmp0 ? getflameframe.s = 0
    :
end

//-------------------------------
//
// Get flask frame
//
// In/out: getflaskframe.f = frame
//
//-------------------------------
GETFLASKFRAME()
    getflaskframe.f += 1
    tmp0 = getflaskframe.f > bubbLast
    tmp0 ? getflaskframe.f = 1
    :
end

//-------------------------------
//
// Animate spikes
//
//-------------------------------
animspikes()
    tmp0 = trdirec < 0
    tmp0 ? : redspikes()
    // Flag set: state is timer value
    stateflag ? : animspikes.timerloop()
    // Flag clear: state is BGDATA frame #
    mover.t = state
    state += 1
    // is extension complete? yes--start timer
    tmp0 = mover.t == spikeExt
    tmp0 ? : animspikes.starttimer()
    // is retraction complete?
    tmp0 = mover.t == spikeRet
    tmp0 ? animspikes.ready()
    : redspikes()
end

// yes--reset to "ready" state
animspikes.ready()
    state = 0
    : stopobj()
end

// Spike timer loop
animspikes.starttimer()
    state = spiketimer
    stateflag = 1
    : redspikes()
end

animspikes.timerloop()
    state -= 1
    tmp0 = state != 0
    tmp0 ? :
    // Time's up: first "retracting" frame
    state = spikeExt + 1
    stateflag = 0
    : redspikes()
end

//-------------------------------
//
// Animate loose floor
//
//-------------------------------
animfloor()
    tmp0 = trdirec < 0
    tmp0 ? : redloose()
    // When timer reaches max value & loose floor detaches:
    //  (1)  Change objid from "loose floor" to "empty space"
    //  (2)  Create a MOB to take over where TROB stopped
    state += 1
    // PORT: byte wrap (state 127 + 1 clears the flag, level 13)
    tmp0 = state == 128
    tmp0 ? animfloor.wrap()
    // floor is only wiggling
    stateflag ? : animfloor.wiggle()
    tmp0 = state < loosetimer
    tmp0 ? : redloose()
    // Timer has reached max value--detach floor
    makespace()
    state = makespace.spec
    stopobj()
    // and create new MOB
    unindex.i = trloc
    UNINDEX()
    mobx = unindex.x * 4
    moblevel = unindex.y
    moby = BlockBot[unindex.y + 1]:i
    mobscrn = trscrn
    mobvel = 0
    mobtype = 0
    addamob()
    : redloose()
end

animfloor.wrap()
    state = 0
    stateflag =^
    :
end

// Floor is only wiggling
animfloor.wiggle()
    tmp0 = level == 13
    tmp0 ? :
    tmp0 = state < wiggletime
    tmp0 ? : redloose()
    state = 0
    stateflag = 0
    // stop wiggling
    stopobj()
    : redloose()
end

animspace()
    stopobj()
    : redloose()
end

//-------------------------------
//
//  Stop object (set trdirec = -1)
//
//-------------------------------
stopobj()
    trdirec = -1
    :
end

//-------------------------------
// General redraw-object routine
//-------------------------------
redtrobj()
    check()
    mark.value = 2
    MARKRED()
    MARKWIPE()
    checkright()
    mark.value = 2
    MARKRED()
    : MARKWIPE()
end

//-------------------------------
// redraw torch/exit
//-------------------------------
redexit()
    : redtorch()
end

redtorch()
    checkright()
    mark.value = 2
    : MARKMOVE()
end

//-------------------------------
// redraw flask/sword
//-------------------------------
redsword()
    : redflask()
end

redflask()
    check()
    mark.value = 2
    : MARKMOVE()
end

//-------------------------------
// redraw loose floor
//-------------------------------
redloose()
    trobcount += 1
    height = loosewipe
    : redtrobj()
end

//-------------------------------
// redraw gate
//-------------------------------
redgate()
    // mark piece to right of gate
    checkright()
    mark.value = 2
    MARKMOVE()
    MARKFRED()
    // & piece to right of gate panel
    checkabover()
    mark.value = 2
    : MARKMOVE()
end

//-------------------------------
// redraw spikes
//-------------------------------
redspikes()
    trobcount += 1
    height = spikewipe
    : redtrobj()
end

//-------------------------------
// redraw slicer
//-------------------------------
redslicer()
    trobcount += 1
    height = slicerwipe
    check()
    mark.value = 2
    MARKRED()
    : MARKWIPE()
end

//-------------------------------
// redraw pressplate
//-------------------------------
redplate()
    height = platewipe
    : redtrobj()
end

//-------------------------------
//
//  Before marking a piece in redraw buffer,
//  check whether it's visible.
//
//  Out: indexblock.y = redbuf index, indexblock.os clear if piece is visible onscreen
//       (indexblock.y 0-9 and indexblock.os for the top line of the screen above)
//
//-------------------------------
checkno()
    indexblock.y = 30
    indexblock.os = 1
    :
end

// PORT: piece on no neighbouring screen marks nothing (the original's carry depended on screen numbers)
checkabove()
    tmp0 = trscrn != scrnAbove
    tmp0 ? : checkno()
    // if on top row, return 0-9 and os
    indexblock.y = trloc - 20
    indexblock.os = 1
    // PORT: byte wrap
    tmp0 = indexblock.y < 0
    tmp0 ? indexblock.y = 30
    :
end

//-------------------------------
//  Check (trscrn, trloc)
//-------------------------------
check()
    tmp0 = trscrn != VisScrn
    tmp0 ? : checkabove()
    indexblock.y = trloc
    indexblock.os = 0
    :
end

//-------------------------------
//  Check piece to left of (trscrn,trloc)
//-------------------------------
checkleft()
    tmp0 = trscrn != VisScrn
    tmp0 ? : checkleft.notonscrn()
    // piece is on this screen
    mover.t = trloc % 10
    tmp0 = mover.t == 0
    tmp0 ? : checkno()
    // yes--piece is visible
    indexblock.y = trloc - 1
    indexblock.os = 0
    :
end

checkleft.notonscrn()
    tmp0 = trscrn != scrnRight
    tmp0 ? : checkabove()
    // piece is on screen to right
    // mark corresponding right-edge piece on this screen
    // PORT: the original marks it for every piece of the screen to the right
    indexblock.y = trloc + 9
    indexblock.os = 0
    :
end

//-------------------------------
//  Check piece to right of (trscrn,trloc)
//-------------------------------
checkright()
    tmp0 = trscrn != VisScrn
    tmp0 ? : checkright.notonscrn()
    // piece is on this screen
    mover.t = trloc % 10
    tmp0 = mover.t == 9
    tmp0 ? : checkno()
    // yes
    indexblock.y = trloc + 1
    indexblock.os = 0
    :
end

checkright.notonscrn()
    tmp0 = trscrn != scrnLeft
    tmp0 ? : checkabove()
    // piece is on screen to left
    mover.t = trloc % 10
    tmp0 = mover.t != 9
    tmp0 ? : checkno()
    // mark corresponding left-edge piece on this screen
    indexblock.y = trloc - 9
    indexblock.os = 0
    :
end

//-------------------------------
//  Check piece above & to right of (trscrn,trloc)
//-------------------------------
checkabover()
    tmp0 = trscrn != VisScrn
    tmp0 ? : checkabover.notonscrn()
    // piece is on this screen
    // piece is on top row
    tmp0 = trloc < 10
    tmp0 ? : checkabover.top()
    mover.t = trloc % 10
    tmp0 = mover.t == 9
    tmp0 ? : checkno()
    // yes
    indexblock.y = trloc - 9
    indexblock.os = 0
    :
end

checkabover.top()
    indexblock.y = trloc + 1
    indexblock.os = 1
    :
end

checkabover.notonscrn()
    tmp0 = trscrn != scrnLeft
    tmp0 ? : checkabover.notonleft()
    // piece is on screen to left
    tmp0 = trloc == 9
    tmp0 ? : checkabover.yes0()
    tmp0 = trloc == 19
    tmp1 = trloc == 29
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : checkno()
    // mark corresponding left-edge piece on this screen
    indexblock.y = trloc - 19
    indexblock.os = 0
    :
end

checkabover.yes0()
    indexblock.y = 0
    indexblock.os = 1
    :
end

checkabover.notonleft()
    tmp0 = trscrn != scrnBelow
    tmp0 ? : checkabover.notbelow()
    // piece is on screen below
    tmp0 = trloc >= 9
    tmp0 ? : checkno()
    // yes--piece is on top row
    indexblock.y = trloc + 21
    indexblock.os = 0
    :
end

checkabover.notbelow()
    tmp0 = trscrn != scrnBelowL
    tmp0 ? : checkno()
    // piece is on scrn below & to left
    tmp0 = trloc != 9
    tmp0 ? : checkno()
    // yes--piece is in u.r.
    indexblock.y = 20
    indexblock.os = 0
    :
end

//-------------------------------
//
//  Update all MOBs (falling floors)
//
//-------------------------------
ANIMMOBS()
    // # MOBs in motion (0-maxmob)
    tmp0 = nummob == 0
    tmp0 ? :
    tempnt = nummob
    : ANIMMOBS.loop()
end

ANIMMOBS.loop()
    loadmob.x = tempnt
    loadmob()
    // animate MOB #x
    animmob()
    // did we just crush a character?
    checkcrush()
    savemob.x = tempnt
    savemob()
    tempnt -= 1
    tmp0 = tempnt != 0
    tmp0 ? : ANIMMOBS.loop()
    // Delete MOBs that have ceased to exist
    // source index (assume nummob > 0)
    ANIMTRANS.src = 1
    // dest index
    ANIMTRANS.dest = 0
    : ANIMMOBS.dloop()
end

ANIMMOBS.dloop()
    tmp0 = mobvels[ANIMTRANS.src]:i != -1
    tmp0 ? ANIMMOBS.keep()
    ANIMTRANS.src += 1
    tmp0 = ANIMTRANS.src <= nummob
    tmp0 ? : ANIMMOBS.dloop()
    nummob = ANIMTRANS.dest
    :
end

ANIMMOBS.keep()
    ANIMTRANS.dest += 1
    mobvels[ANIMTRANS.dest]:i = mobvels[ANIMTRANS.src]:i
    mobxs[ANIMTRANS.dest]:i = mobxs[ANIMTRANS.src]:i
    mobys[ANIMTRANS.dest]:i = mobys[ANIMTRANS.src]:i
    mobscrns[ANIMTRANS.dest]:i = mobscrns[ANIMTRANS.src]:i
    mobtypes[ANIMTRANS.dest]:i = mobtypes[ANIMTRANS.src]:i
    moblevels[ANIMTRANS.dest]:i = moblevels[ANIMTRANS.src]:i
    :
end

//-------------------------------
//
//   Animate current MOB
//
//-------------------------------
animmob()
    tmp0 = mobtype == 0
    tmp0 ? mobfloor()
    // is object stopping?
    tmp0 = mobvel < 0
    // yes
    tmp0 ? mobvel += 1
    :
end

//-------------------------------
//
//  Animate falling floor
//
//-------------------------------
mobfloor()
    tmp0 = mobvel < 0
    tmp0 ? :
    tmp0 = mobvel < FFtermvel
    tmp0 ? mobvel += FFaccel
    moby += mobvel
    // check for collision w/floor
    // on null screen? yes--fall on
    tmp0 = mobscrn == 0
    tmp0 ? : mobfloor.nullscrn()
    // negative? yes--fall on
    tmp0 = moby < 0
    tmp0 ? :
    tmp0 = moby < BlockAy[moblevel + 1]:i
    tmp0 ? :
    // Passing thru floor plane--what to do?
    // First see what's there
    tempblocky = moblevel
    tempblockx = mobx / 4
    tempscrn = mobscrn
    RDBLOCK1()
    // under falling floor
    underFF = rdblock.id
    tmp0 = underFF == space
    tmp0 ? : passthru()
    tmp0 = underFF != loose
    tmp0 ? : mobfloor.crash()
    // Lands on loose floor
    // Knock out loose floor & continue
    knockloose()
    : passthru()
end

// Lands on solid floor
mobfloor.crash()
    addsound.n = LooseCrash
    ADDSOUND()
    tempscrn = mobscrn
    tempblocky = moblevel
    // shake loose floors
    SHAKEM1()
    moby = BlockAy[moblevel + 1]:i
    mobvel = -crumbletime
    : makerubble()
end

// Falling on null screen
mobfloor.nullscrn()
    tmp0 = moby < 209
    tmp0 ? :
    // MOB has fallen off null screen--delete it
    mobvel = -disappeartime
    :
end

//-------------------------------
// Knock out loose floor
//-------------------------------
knockloose()
    bluey = rdblock.index
    makespace()
    BLUESPEC[blue + bluey]:i = makespace.spec
    BLUESPEC[blue + bluey]:m2 = 0
    mobvel /= 2
    // save this MOB
    savemob.x = tempnt
    savemob()
    // Create new MOB (add'l falling floor)
    moby += 6
    passthru()
    addamob()
    // Retrieve old MOB
    loadmob.x = tempnt
    loadmob()
    : markmob()
end

//-------------------------------
// Make space
// In: bluey; Out: makespace.spec = BlueSpec
//-------------------------------
makespace()
    // change objid to empty space
    BLUETYPE[blue + bluey]:i = space
    BLUETYPE[blue + bluey]:m2 = 0
    // pal? stripe
    makespace.spec = 0
    tmp0 = BGset1 == 1
    tmp0 ? makespace.spec = 1
    :
end

//-------------------------------
// Pass thru floor plane
//-------------------------------
passthru()
    moblevel += 1
    tmp0 = moblevel < 3
    tmp0 ? :
    // ... and onto next screen
    // (NOTE: moby may be negative)
    moby -= 192
    moblevel = 0
    getadj.scrn = mobscrn
    GETDOWN()
    mobscrn = getadj.scrn
    :
end

//-------------------------------
// Delete MOB & change objid of floorpiece it landed on
// If pressplate, trigger before reducing it to rubble
//-------------------------------
makerubble()
    tempblocky = moblevel
    tempblockx = mobx / 4
    tempscrn = mobscrn
    RDBLOCK1()
    bluey = rdblock.index
    tmp0 = rdblock.id == pressplate
    tmp0 ? : makerubble.pp()
    tmp0 = rdblock.id == upressplate
    tmp0 ? : makerubble.jampp()
    tmp0 = rdblock.id == floor
    tmp0 ? : makerubble.notpp()
    tmp0 = rdblock.id == spikes
    tmp0 ? : makerubble.notpp()
    tmp0 = rdblock.id == flask
    tmp0 ? : makerubble.notpp()
    tmp0 = rdblock.id == torch
    tmp0 ? : makerubble.notpp()
    // can't transform this piece into rubble
    :
end

makerubble.jampp()
    BLUETYPE[blue + bluey]:i = rubble
    BLUETYPE[blue + bluey]:m2 = 0
    : makerubble.pp()
end

// block lands on pressplate--crush pp & jam open all gates
makerubble.pp()
    PUSHPP()
    RDBLOCK1()
    bluey = rdblock.index
    : makerubble.notpp()
end

makerubble.notpp()
    BLUETYPE[blue + bluey]:i = rubble
    BLUETYPE[blue + bluey]:m2 = 0
    : markmob()
end

//-------------------------------
// Mark MOB
//-------------------------------
markmob()
    tmp0 = mobscrn != VisScrn
    tmp0 ? :
    height = loosewipe
    INDEXBLOCK()
    mark.value = 2
    MARKRED()
    MARKWIPE()
    tempblockx += 1
    INDEXBLOCK()
    mark.value = 2
    MARKRED()
    MARKFRED()
    : MARKWIPE()
end

//-------------------------------
//
//  Did falling floor crush anybody?
//
//-------------------------------
checkcrush()
    LOADKID()
    chcrush1()
    chcrush1.hit ? : checkcrush.crush()
    :
end

checkcrush.crush()
    crushchar()
    : SAVEKID()
end

// Out: chcrush1.hit if crush
chcrush1()
    chcrush1.hit = 0
    // on same screen as char?
    tmp0 = mobscrn != CharScrn
    tmp0 ? :
    // same blockx?
    mover.t = mobx / 4
    tmp0 = mover.t != CharBlockX
    tmp0 ? :
    // mob is below char altogether (PORT: negative moby is a large byte)
    tmp0 = moby < 0
    tmp0 ? :
    tmp0 = moby >= CharY
    tmp0 ? :
    mover.t = CharY - CrushDist
    // PORT: byte wrap
    tmp0 = mover.t < 0
    tmp0 ? :
    tmp0 = mover.t >= moby
    tmp0 ? :
    // crush!
    chcrush1.hit = 1
    :
end

//-------------------------------
//
//  Crush char with falling block
//  (Ordered by ANIMMOB)
//
//-------------------------------
crushchar()
    tmp0 = level == 13
    tmp0 ? : crushchar.l1()
    tmp0 = CharPosn < 5
    tmp0 ? : crushchar.l1()
    // running-->escape
    tmp0 = CharPosn < 15
    tmp0 ? :
    : crushchar.l1()
end

crushchar.l1()
    tmp0 = CharAction < 2
    tmp0 ? : crushchar.ground()
    tmp0 = CharAction == 7
    tmp0 ? : crushchar.ground()
    :
end

// Action code 0,1,7 -- on ground
crushchar.ground()
    // align w/floor
    CharY = FloorY[CharBlockY + 1]:i
    decstr.n = 1
    DECSTR()
    decstr.lives ? : crushchar.hurt()
    // temp
    jumpseq.n = hardland
    : JUMPSEQ()
end

crushchar.hurt()
    tmp0 = CharPosn == 109
    tmp0 ? :
    jumpseq.n = crush
    : JUMPSEQ()
end

//-------------------------------
//
//  Add all visible MOBs to object table (to be drawn later)
//
//-------------------------------
ADDMOBS()
    // # objs in motion (0-maxmob)
    tmp0 = nummob == 0
    tmp0 ? :
    tempnt = nummob
    : ADDMOBS.loop()
end

ADDMOBS.loop()
    loadmob.x = tempnt
    loadmob()
    // Add this MOB
    tmp0 = mobtype == 0
    tmp0 ? ATM()
    tempnt -= 1
    tmp0 = tempnt != 0
    tmp0 ? : ADDMOBS.loop()
    :
end

//-------------------------------
//
//  Add this MOB to obj table (if visible)
//
//-------------------------------
ATM()
    // Is floorpiece visible onscreen?
    tmp0 = mobscrn != VisScrn
    tmp0 ? : ATM.ok2()
    // 17 is generous estimate of image height (PORT: negative moby is a large byte)
    tmp0 = moby < 0
    tmp0 ? :
    tmp0 = moby < 209
    tmp0 ? : ATM.ok()
    :
end

ATM.ok2()
    // not on screen below
    tmp0 = mobscrn != scrnBelow
    tmp0 ? :
    tmp0 = moby < -17
    tmp0 ? :
    tmp0 = moby >= 17
    tmp0 ? :
    // (this change won't be saved)
    moby += 192
    : ATM.ok()
end

ATM.ok()
    // Get block #; index char
    // return blocky (0-3)
    getblocky.y = moby
    GETBLOCKY()
    tempblocky = getblocky.block
    tempblockx = mobx / 4
    INDEXBLOCK()
    FCharIndex = indexblock.y
    // Mark floorbuf & fredbuf of affected blocks to R
    tempblockx += 1
    // block to R
    INDEXBLOCK()
    mark.value = 2
    MARKFLOOR()
    MARKFRED()
    // highest affected blocky
    getblocky.y = moby - FFheight
    GETBLOCKY()
    tmp0 = getblocky.block != tempblocky
    tmp0 ? ATM.ur()
    // Get frame #
    mobframe = Ffalling
    // add MOB to object table
    : addmobobj()
end

ATM.ur()
    tempblocky = getblocky.block
    // block to U.R.
    INDEXBLOCK()
    mark.value = 2
    MARKFLOOR()
    : MARKFRED()
end

//-------------------------------
//
//  Add MOB to object table
//
//  In: mob data
//
//-------------------------------
addmobobj()
    tmp0 = objCount >= maxobj
    tmp0 ? :
    drawobjx.x = objCount
    objCount += 1
    // 0 = falling floor
    objTYP[drawobjx.x]:i = mobtype
    objTYP[drawobjx.x]:m2 = 1
    // PORT: X in 280-res pixels
    objX[drawobjx.x]:i = mobx * 7
    objOFF[drawobjx.x]:i = 0
    objY[drawobjx.x]:i = moby
    objIMG[drawobjx.x]:i = mobframe
    objCU[drawobjx.x]:i = 0
    objCL[drawobjx.x]:i = 0
    objCR[drawobjx.x]:i = 40
    objCD[drawobjx.x]:i = 192
    : SETOBJINDX()
end

//-------------------------------
//
// Shake floors
//
// In: shakem.y = CharBlockY
//
//-------------------------------
SHAKEM()
    tmp0 = level == 13
    tmp0 ? :
    tempblocky = shakem.y
    tempscrn = VisScrn
    : SHAKEM1()
end

SHAKEM1()
    shakem1.x = 9
    : SHAKEM1.loop()
end

SHAKEM1.loop()
    tempblockx = shakem1.x
    RDBLOCK1()
    tmp0 = rdblock.id == loose
    tmp0 ? shakeit()
    shakem1.x -= 1
    tmp0 = shakem1.x >= 0
    tmp0 ? : SHAKEM1.loop()
    :
end

//-------------------------------
// Shake loose floor
//-------------------------------
shakeit()
    bluey = rdblock.index
    // already wiggling
    BLUESPEC[blue + bluey]:m2 ? :
    // active
    tmp0 = BLUESPEC[blue + bluey]:i != 0
    tmp0 ? :
    BLUESPEC[blue + bluey]:m2 = 1
    trloc = bluey
    // from rdblock
    trscrn = tempscrn
    trdirec = 1
    // add floor to trans list
    : addtrob()
end
