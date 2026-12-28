// coll
coll.locals[12:i 6:m 2:s]
end
ztemp := coll.locals[0]:i
tempobjid := coll.locals[1]:i
tempstate := coll.locals[2]:i
getfwddist.d := coll.locals[3]:i        // size of "careful step" forward (0-14 pixels)
getfwddist.to := coll.locals[4]:i       // what you're stepping up to (0 = edge, 1 = barrier, 2 = clear)
getfwddist.id := coll.locals[5]:i       // objid of that block
bar.x := coll.locals[6]:i               // barrier edge (getleftbar, getrightbar)
dbarr.d := coll.locals[7]:i             // distance to barrier (- if behind char)
collide.d := coll.locals[8]:i
AdjustScrn.x := coll.locals[9]:i
CHECKBARR.x := coll.locals[10]:i
cutdir := coll.locals[11]:i
CollFace := coll.locals[0]:m2           // collision direction left
checkcoll.hit := coll.locals[1]:m2      // the original's carry
bar.clear := coll.locals[2]:m2          // no barrier
gatebarr.bars := coll.locals[3]:m2
checkslice.sliced := coll.locals[4]:m2
getcdata.l := coll.locals[5]:m2
getcdata.SN := coll.locals[0]           // buffers filled by getCData
getcdata.CD := coll.locals[1]

//-------------------------------
//  Distance in pixels from either edge of block to barrier
//  BarL + BarR + BarWidth == 14
//
//  Indexed by barrier code:
//  0 = clear, 1 = panel/gate, 2 = flask, 3 = mirror/slicer
//  4 = block
BarL[]
    0 12 2 0 0
end
BarR[]
    0 0 9 11 0
end

//-------------------------------
DeathVelocity := 33
OofVelocity := 22

// higher = more generous
gatemargin := 6

//-------------------------------
//
//  C H E C K  B A R R I E R
//
//  Check for collisions with vertical barriers
//
//-------------------------------
CHECKBARR()
    // "no-collision" flag
    collidedL = 0
    collidedR = 0
    // Check for situations where character is temporarily "collision-proof": turning?
    tmp0 = CharAction == 7
    tmp0 ? :
    // Initialize CD/SN buffers
    // (Copy "lastframe" data from "thisframe", "above", or "below"; init "thisframe" with FF)
    BlockYthis = CharBlockY
    initCDbufs()
    BlockYlast = BlockYthis
    // Get beginning & end of range
    getblockx.x = CDRightEj
    GETBLOCKXP()
    // Last (rightmost) block in range +1 (PORT: below 0 was a large byte)
    endrange = getblockx.block + 2
    tmp0 = endrange > 11
    tmp1 = endrange < 0
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? endrange = 11
    getblockx.x = CDLeftEj
    GETBLOCKXP()
    // First (leftmost) block in range
    begrange = getblockx.block - 1
    // Get CD & SN data for every block in range [begrange..endrange] on this level (BlockYthis) and on levels below & above
    // This level...
    blocky = BlockYthis
    getcdata.SN:s = SNthisframe
    getcdata.CD:s = CDthisframe
    getCData()
    // Level below...
    blocky = BlockYthis + 1
    getcdata.SN:s = SNbelow
    getcdata.CD:s = CDbelow
    getCData()
    // ...and level above
    blocky = BlockYthis - 1
    getcdata.SN:s = SNabove
    getcdata.CD:s = CDabove
    getCData()
    // Got new data... now compare thisframe with lastframe
    // If a nybble has changed from 0 to 1, we have a collision.
    CHECKBARR.x = 9
    : CHECKBARR.loop2()
end

CHECKBARR.loop2()
    // no data for this frame, or no corresponding data for last frame
    tmp0 = SNthisframe[CHECKBARR.x]:i == SNlastframe[CHECKBARR.x]:i
    tmp1 = SNthisframe[CHECKBARR.x]:m2 ^* SNlastframe[CHECKBARR.x]:m2
    tmp1:m2 =^
    tmp0:m2 *= tmp1:m2
    tmp0 ? CHECKBARR.compare()
    CHECKBARR.x -= 1
    tmp0 = CHECKBARR.x >= 0
    tmp0 ? : CHECKBARR.loop2()
    :
end

CHECKBARR.compare()
    // L edge of barr first
    tmp0:m2 = ^CDlastframe[CHECKBARR.x]:m2
    tmp0:m2 *= CDthisframe[CHECKBARR.x]:m2
    tmp0 ? CHECKBARR.hitL()
    // R edge of barr
    tmp0:m2 = ^CDlastframe[CHECKBARR.x + 10]:m2
    tmp0:m2 *= CDthisframe[CHECKBARR.x + 10]:m2
    tmp0 ? CHECKBARR.hitR()
    :
end

// We have collision w/ L edge (block # 0-9)
CHECKBARR.hitL()
    collideL = CHECKBARR.x
    collidedL = 1
    :
end

// collision w/ R edge
CHECKBARR.hitR()
    collideR = CHECKBARR.x
    collidedR = 1
    :
end

//-------------------------------
//
//  G E T  C D A T A
//
//  Get "thisframe" data for specified blocky
//  In: getcdata.SN, getcdata.CD (buffers to fill)
//
//-------------------------------
getCData()
    getblockx.block = begrange
    // left edge of block
    GETBLOCKEJ()
    // perspective
    blockedge = getblockx.x + angle
    bufindex = begrange
    : getCData.loop()
end

getCData.loop()
    // First compare L edge of barr with R edge of char
    rdblock.scrn = CharScrn
    rdblock.x = bufindex
    rdblock.y = blocky
    // Get left edge of barrier
    getleftbar()
    getcdata.l = bar.x < CDRightEj
    tmp1:m2 = ^bar.clear
    getcdata.l *= tmp1:m2
    // Now compare R edge of barr with L edge of char
    rdblock.scrn = CharScrn
    rdblock.x = bufindex
    rdblock.y = blocky
    // Get right edge of barrier (= means R of R)
    getrightbar()
    tmp0 = bar.x > CDLeftEj
    tmp1:m2 = ^bar.clear
    tmp0:m2 *= tmp1:m2
    // tempblockx guaranteed 0-9 by rdblock
    getcdata.CD[tempblockx]:m2 = getcdata.l
    getcdata.CD[tempblockx + 10]:m2 = tmp0
    // screen #
    getcdata.SN[tempblockx]:i = tempscrn
    getcdata.SN[tempblockx]:m2 = 0
    blockedge += 14
    // PORT: the original looped until equal, wrapping past 255 when begrange > endrange
    bufindex += 1
    tmp0 = bufindex < endrange
    tmp0 ? : getCData.loop()
    :
end

//-------------------------------
//
//  I N I T   C D B U F S
//
//  Initialize SN and CD buffers
//  (Take "lastframe" data from "thisframe", "above", or "below";
//  init "thisframe" with FF)
//
//-------------------------------
initCDbufs()
    ztemp = BlockYthis - BlockYlast
    // same BlockY as last frame (or a whole screen apart)? yes--copy data from "thisframe"
    tmp0 = ztemp == 0
    tmp1 = ztemp == 3
    tmp0:m2 ^*= tmp1:m2
    tmp1 = ztemp == -3
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : initCDbufs.usethis()
    // BlockY has changed--copy data from "above" or "below"
    tmp0 = ztemp == -1
    tmp1 = ztemp == 2
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : initCDbufs.useabove()
    block(10, copy, SNlastframe[]:i, SNbelow[]:i)
    block(10, copy, SNlastframe[]:m2, SNbelow[]:m2)
    block(20, copy, CDlastframe[]:m2, CDbelow[]:m2)
    : initCDbufs.clear()
end

initCDbufs.useabove()
    block(10, copy, SNlastframe[]:i, SNabove[]:i)
    block(10, copy, SNlastframe[]:m2, SNabove[]:m2)
    block(20, copy, CDlastframe[]:m2, CDabove[]:m2)
    : initCDbufs.clear()
end

initCDbufs.usethis()
    block(10, copy, SNlastframe[]:i, SNthisframe[]:i)
    block(10, copy, SNlastframe[]:m2, SNthisframe[]:m2)
    block(20, copy, CDlastframe[]:m2, CDthisframe[]:m2)
    : initCDbufs.clear()
end

// ...and initialize SN buffers with no data
initCDbufs.clear()
    block(10, 0, 1, copy, SNthisframe[]:m2, 1_2)
    block(10, 0, 1, copy, SNabove[]:m2, 1_2)
    block(10, 0, 1, copy, SNbelow[]:m2, 1_2)
    :
end

//-------------------------------
//
//  G E T   L E F T   B A R
//
//  Get X-coord of left edge of barrier
//
//  In:  rdblock.x, rdblock.y, rdblock.scrn
//       blockedge
//
//  Out: bar.x = screen X-coord (140)
//       bar.clear if this block is no barrier (bar.x = 255)
//
//-------------------------------
getleftbar()
    // get block ID
    RDBLOCK()
    // barrier code #
    cmpbarr.id = rdblock.id
    CMPBARR()
    bar.clear = cmpbarr.code == 0
    // barr dist from L edge of block
    bar.x = blockedge + BarL[cmpbarr.code]:i
    bar.clear ? bar.x = 255
    :
end

//-------------------------------
//
//  G E T   R I G H T   B A R
//
//  Get right edge of barrier, 0 if clear
//
//-------------------------------
getrightbar()
    RDBLOCK()
    cmpbarr.id = rdblock.id
    CMPBARR()
    bar.clear = cmpbarr.code == 0
    // barr dist from R edge of block
    bar.x = blockedge + 13
    bar.x -= BarR[cmpbarr.code]:i
    bar.clear ? bar.x = 0
    :
end

//-------------------------------
//
//  C O L L I S I O N S
//
//  If a collision was detected, act on it
//
//  In: collideL/R (collidedL/R: a collision occurred), 0-9 refers to block in
//      which collision occurred
//
//  (CollideL is collision with LEFT EDGE of barrier
//  CollideR is collision with RIGHT EDGE of barrier)
//
//-------------------------------
COLLISIONS()
    // antimatter timer
    tmp0 = AMtimer != 0
    tmp0 ? : COLLISIONS.antimatter()
    // Check for situations where we let character pass thru barrier (e.g., climbing up onto ledge)
    // hanging?
    tmp0 = CharAction == 2
    tmp0 ? :
    tmp0 = CharAction == 6
    tmp0 ? :
    // climbing?
    tmp0 = CharPosn >= 135
    tmp1 = CharPosn < 149
    tmp0:m2 *= tmp1:m2
    tmp0 ? :
    collidedL ? : COLLISIONS.left()
    collidedR ? : COLLISIONS.right()
    :
end

// PORT: the speaker click ($c030) dropped
COLLISIONS.antimatter()
    AMtimer -= 1
    :
end

COLLISIONS.left()
    collX = collideL
    : leftcoll()
end

COLLISIONS.right()
    collX = collideR
    : rightcoll()
end

//-------------------------------
//
//  R I G H T   C O L L I S I O N
//
//-------------------------------
rightcoll()
    // if in fighting mode, waive front-facing requirement
    CharSword ? : rightcoll.l1()
    CharFace ? : rightcoll.l1()
    :
end

rightcoll.l1()
    checkcoll1()
    checkcoll.hit ? : rightcoll.hit()
    :
end

rightcoll.hit()
    rdblock.scrn = tempscrn
    rdblock.x = tempblockx
    rdblock.y = tempblocky
    // edge of barr
    getrightbar()
    // dist to char
    collide.d = bar.x - CDLeftEj
    // right
    CollFace = 0
    : collide()
end

//-------------------------------
//
//  L E F T   C O L L I S I O N
//
//-------------------------------
leftcoll()
    CharSword ? : leftcoll.l1()
    CharFace ? :
    : leftcoll.l1()
end

leftcoll.l1()
    checkcoll1()
    checkcoll.hit ? : leftcoll.hit()
    :
end

leftcoll.hit()
    rdblock.scrn = tempscrn
    rdblock.x = tempblockx
    rdblock.y = tempblocky
    getleftbar()
    // - dist to char
    collide.d = bar.x - CDRightEj
    // left
    CollFace = 1
    : collide()
end

//-------------------------------
//
// Call CHECKCOLL for block collX
//
// In: CD data; collX = blockx
//
//-------------------------------
checkcoll1()
    tempblockx = collX
    tempblocky = CharBlockY
    tmp0 = CharBlockY < 0
    tmp0 ? tempblocky += 3
    tmp0 = CharBlockY >= 3
    tmp0 ? tempblocky -= 3
    tempscrn = SNthisframe[collX]:i
    RDBLOCK1()
    : CHECKCOLL()
end

//-------------------------------
//
//  C H E C K   C O L L
//
//  In: RDBLOCK results (rdblock.id = objid)
//
//  Out: tempblockx,tempblocky,tempscrn
//       checkcoll.hit if collision (and blockedge)
//
//-------------------------------
CHECKCOLL()
    checkcoll.hit = 0
    // flask is not really a barrier
    tmp0 = rdblock.id == flask
    tmp0 ? :
    tmp0 = rdblock.id == gate
    tmp0 ? : CHECKCOLL.isgate()
    tmp0 = rdblock.id == slicer
    tmp0 ? : CHECKCOLL.isslicer()
    tmp0 = rdblock.id == mirror
    tmp0 ? : CHECKCOLL.ismirror()
    : CHECKCOLL.c1()
end

// You can pass thru mirror from R only if you take a running jump
CHECKCOLL.ismirror()
    // must be kid
    tmp0 = CharID != 0
    tmp0 ? : CHECKCOLL.c1()
    tmp0 = CharPosn < 39
    tmp0 ? : CHECKCOLL.c1()
    tmp0 = CharPosn >= 44
    tmp0 ? : CHECKCOLL.c1()
    CharFace ? : CHECKCOLL.smash()
    : CHECKCOLL.c1()
end

CHECKCOLL.smash()
    SMASHMIRROR()
    // set flag
    createshad = -1
    :
end

// Is slicer closed? no (or smeared)--pass thru
CHECKCOLL.isslicer()
    tmp0 = BLUESPEC[blue + rdblock.index]:i != slicerExt
    tmp0:m2 ^*= BLUESPEC[blue + rdblock.index]:m2
    tmp0 ? :
    : CHECKCOLL.c1()
end

// Is gate low enough to bar you? (no collision--pass thru barrier)
CHECKCOLL.isgate()
    gatebarr()
    gatebarr.bars ? : CHECKCOLL.c1()
    :
end

// Yes, collision--get blockedge & return hit
CHECKCOLL.c1()
    getblockx.block = tempblockx
    GETBLOCKEJ()
    AdjustScrn.x = getblockx.x
    AdjustScrn()
    blockedge = AdjustScrn.x + angle
    checkcoll.hit = 1
    :
end

//-------------------------------
//
// AdjustScrn
//
// In:  tempscrn, VisScrn
//      scrnLeft/Right/BelowL/BelowR
//      AdjustScrn.x = X-coord on tempscrn
//
// Out: AdjustScrn.x = X=coord on VisScrn
//
//-------------------------------
AdjustScrn()
    tmp0 = tempscrn == VisScrn
    tmp0 ? :
    tmp0 = tempscrn == scrnLeft
    tmp1 = tempscrn == scrnBelowL
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : AdjustScrn.osL()
    tmp0 = tempscrn == scrnRight
    tmp1 = tempscrn == scrnBelowR
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : AdjustScrn.osR()
    :
end

AdjustScrn.osR()
    AdjustScrn.x += ScrnWidth
    :
end

AdjustScrn.osL()
    AdjustScrn.x -= ScrnWidth
    :
end

//-------------------------------
//
//  C O L L I D E
//
//  In: collide.d = distance from barrier to character
//      CollFace = coll direction left
//      tempblockx,y,scrn set for collision block
//
//-------------------------------
collide()
    // dead? yes--let him finish falling (or whatever)
    CharAlive ? : collide.alive()
    :
end

collide.alive()
    // impaled? yes--ignore collision
    tmp0 = CharPosn == 177
    tmp0 ? :
    CharX += collide.d
    // In midair or on the ground?
    RDBLOCK1()
    CollFace ? : collide.l0()
    : collide.faceL()
end

// If this block has no floor, use the one in front of it
collide.l0()
    tmp0 = rdblock.id == solidblock
    tmp0 ? : collide.l2()
    : collide.l1()
end

collide.l2()
    tempblockx -= 1
    : collide.l3()
end

// Panelwof is only a problem when facing L
collide.faceL()
    tmp0 = rdblock.id == panelwof
    tmp1 = rdblock.id == panelwif
    tmp0:m2 ^*= tmp1:m2
    tmp1 = rdblock.id == solidblock
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : collide.l4()
    : collide.l1()
end

collide.l4()
    tempblockx += 1
    tmp0 = tempscrn != 0
    tmp0 ? : collide.l3()
    tmp0 = tempblockx != 10
    tmp0 ? : collide.l3()
    // screen 0 block 10 = CharScrn block 0
    tempscrn = CharScrn
    tempblockx = 0
    : collide.l3()
end

collide.l3()
    RDBLOCK1()
    : collide.l1()
end

collide.l1()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : AirBump()
    : GroundBump()
end

//-------------------------------
// Bump into barrier w/o floor
AirBump()
    addcharx.dx = -4
    ADDCHARX()
    CharX = addcharx.x
    // already falling? yes--just rebound off wall
    tmp0 = CharAction == 4
    tmp0 ? : AirBump.rebound()
    jumpseq.n = bumpfall
    JUMPSEQ()
    ANIMCHAR()
    : BumpSound()
end

AirBump.rebound()
    CharXVel = 0
    : BumpSound()
end

BumpSound()
    alertguard = 1
    addsound.n = SmackWall
    : ADDSOUND()
end

//-------------------------------
// Bump into barrier w/floor
GroundBump()
    // no airbump if en garde
    CharSword ? : GroundBump.skipair()
    ztemp = FloorY[CharBlockY + 1]:i - CharY
    // constant (PORT: below the floor was a large byte)
    tmp0 = ztemp >= 15
    tmp1 = ztemp < 0
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : AirBump()
    : GroundBump.skipair()
end

GroundBump.skipair()
    CharY = FloorY[CharBlockY + 1]:i
    tmp0 = CharYVel >= OofVelocity
    tmp0 ? : GroundBump.fast()
    CharYVel = 0
    // dead when he hits the wall
    CharAlive ? : GroundBump.alive()
    tmp0 = CharLife == 0
    tmp0 ? :
    : GroundBump.alive()
end

// let checkfloor take care of it
GroundBump.fast()
    addcharx.dx = -5
    ADDCHARX()
    CharX = addcharx.x
    :
end

GroundBump.alive()
    // Is he en garde? yes--collide en garde
    CharSword ? : GroundBump.eng()
    // Should it be a hard or a soft bump? (last frame)
    // standjump-->hard
    tmp0 = CharPosn == 24
    tmp1 = CharPosn == 25
    tmp0:m2 ^*= tmp1:m2
    // runjump-->hard
    tmp1 = 43 > CharPosn > 39
    tmp0:m2 ^*= tmp1:m2
    // freefall-->hard
    tmp1 = 107 > CharPosn > 101
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : GroundBump.hard()
    jumpseq.n = bump
    JUMPSEQ()
    // soft bump sound?
    BumpSound()
    : ANIMCHAR()
end

GroundBump.hard()
    jumpseq.n = hardbump
    : GroundBump.doit()
end

GroundBump.doit()
    JUMPSEQ()
    ANIMCHAR()
    : BumpSound()
end

// Collide en garde
GroundBump.eng()
    tmp0 = CollFace == CharFace
    tmp0 ? : GroundBump.collback()
    jumpseq.n = bumpengfwd
    : GroundBump.doit()
end

// Char is en garde & trying to back into barrier
GroundBump.collback()
    jumpseq.n = bumpengback
    JUMPSEQ()
    // get new frame
    ANIMCHAR()
    addcharx.dx = 1
    ADDCHARX()
    CharX = addcharx.x
    :
end

//-------------------------------
//
//  G E T   F W D   D I S T
//
//  In: Char data
//
//  Out: getfwddist.d = size of "careful step" forward (0-14 pixels)
//       getfwddist.to = what you're stepping up to
//           (0 = edge, 1 = barrier, 2 = clear)
//       getfwddist.id = its objid
//       RDBLOCK results for that block
//
//-------------------------------
GETFWDDIST()
    // Get edges
    GETBASEBLOCK()
    SETUPCHAR()
    GETEDGES()
    // If this block contains barrier, get distance
    // read block underfoot
    GETUNDERFT()
    tempobjid = rdblock.id
    cmpbarr.id = rdblock.id
    CMPBARR()
    // This block is clear
    tmp0 = cmpbarr.code == 0
    tmp0 ? : GETFWDDIST.nextb()
    tempblockx = CharBlockX
    // dist to barrier
    DBarr()
    tmp0 = dbarr.d >= 0
    tmp0 ? : GETFWDDIST.tobarr()
    : GETFWDDIST.nextb()
end

// If next block contains barrier, get distance
GETFWDDIST.nextb()
    GETINFRONT()
    tempobjid = rdblock.id
    // Panelwof is special case if you're facing R
    tmp0 = rdblock.id == panelwof
    tmp1:m2 = ^CharFace
    tmp0:m2 *= tmp1:m2
    tmp0 ? : GETFWDDIST.toEOB()
    cmpbarr.id = rdblock.id
    CMPBARR()
    tmp0 = cmpbarr.code == 0
    tmp0 ? : GETFWDDIST.nobarr()
    tempblockx = infrontx
    DBarr()
    tmp0 = dbarr.d >= 0
    tmp0 ? : GETFWDDIST.tobarr()
    : GETFWDDIST.nobarr()
end

// If next block is dangerous (e.g., empty space) or sword or potion, step to end of this block
GETFWDDIST.nobarr()
    // read block in front
    GETINFRONT()
    tempobjid = rdblock.id
    // step to end of block
    tmp0 = rdblock.id == loose
    tmp0 ? : GETFWDDIST.toEOB()
    tmp0 = rdblock.id == pressplate
    tmp1 = rdblock.id == sword
    tmp0:m2 ^*= tmp1:m2
    tmp1 = rdblock.id == flask
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : GETFWDDIST.toEOB1()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : GETFWDDIST.toEOB()
    : GETFWDDIST.fullstep()
end

// All clear--take a full step forward
GETFWDDIST.fullstep()
    // natural step size
    getfwddist.d = 11
    // clear
    getfwddist.to = 2
    : GETFWDDIST.done()
end

// Step to end of block (no "testfoot")
GETFWDDIST.toEOB1()
    GETDIST()
    tmp0 = getdist.d == 0
    tmp0 ? : GETFWDDIST.fullstep()
    getfwddist.d = getdist.d
    getfwddist.to = 0
    : GETFWDDIST.done()
end

// Step to end of block
GETFWDDIST.toEOB()
    // # pixels to end of block (0-13)
    GETDIST()
    getfwddist.d = getdist.d
    // edge
    getfwddist.to = 0
    : GETFWDDIST.done()
end

GETFWDDIST.done()
    getfwddist.id = tempobjid
    :
end

// Step up to barrier
GETFWDDIST.tobarr()
    tmp0 = dbarr.d >= 14
    tmp0 ? : GETFWDDIST.fullstep()
    getfwddist.d = dbarr.d
    // barrier
    getfwddist.to = 1
    : GETFWDDIST.done()
end

//-------------------------------
//
// Get distance to barrier
//
// In: rdblock results; tempobjid
//     Must have called setupchar/getedges
// Out: dbarr.d = distance to barrier (- if barr is behind char)
//
//-------------------------------
DBarr()
    tmp0 = tempobjid != gate
    tmp0 ? : DBarr.ok()
    // treat gate as barrier only if down
    gatebarr()
    gatebarr.bars ? : DBarr.ok()
    : DBarr.clr()
end

DBarr.ok()
    getblockx.block = tempblockx
    GETBLOCKEJ()
    // L edge of this block
    blockedge = getblockx.x + angle
    CharFace ? : DBarr.checkL()
    : DBarr.checkR()
end

// Char facing R -- get distance to barrier
DBarr.checkR()
    // barrier code # of block ID
    cmpbarr.id = tempobjid
    CMPBARR()
    tmp0 = cmpbarr.code == 0
    tmp0 ? : DBarr.clr()
    // left edge of barr
    ztemp = blockedge + BarL[cmpbarr.code]:i
    // If -, barr is behind char
    dbarr.d = ztemp - CDRightEj
    :
end

DBarr.clr()
    dbarr.d = -1
    :
end

// Char facing L -- get distance to barr
DBarr.checkL()
    cmpbarr.id = tempobjid
    CMPBARR()
    tmp0 = cmpbarr.code == 0
    tmp0 ? : DBarr.clr()
    // R edge of barr
    ztemp = blockedge + 13
    ztemp -= BarR[cmpbarr.code]:i
    dbarr.d = CDLeftEj - ztemp
    :
end

//-------------------------------
//
//  A N I M   C H A R
//
//  Get next frame from sequence table;
//  update char data accordingly.
//  We're now ready to draw this frame.
//
//-------------------------------
ANIMCHAR()
    // get next element from seqtab & increment CharSeq
    GETSEQ()
    // frame # (0 included, a blank frame)
    tmp0 = getseq.v >= 0
    tmp0 ? : ANIMCHAR.frame()
    // "change x" instruction?
    tmp0 = getseq.v == chx
    tmp0 ? : ANIMCHAR.chx()
    tmp0 = getseq.v == chy
    tmp0 ? : ANIMCHAR.chy()
    tmp0 = getseq.v == aboutface
    tmp0 ? : ANIMCHAR.aboutface()
    tmp0 = getseq.v == goto
    tmp0 ? : ANIMCHAR.goto()
    tmp0 = getseq.v == up
    tmp0 ? : ANIMCHAR.up()
    tmp0 = getseq.v == down
    tmp0 ? : ANIMCHAR.down()
    tmp0 = getseq.v == act
    tmp0 ? : ANIMCHAR.act()
    tmp0 = getseq.v == setfall
    tmp0 ? : ANIMCHAR.setfall()
    tmp0 = getseq.v == ifwtless
    tmp0 ? : ANIMCHAR.ifwtless()
    tmp0 = getseq.v == jaru
    // jar floorboards above
    tmp0 ? jarabove = 1
    tmp0 = getseq.v == jard
    // jar floorboards below
    tmp0 ? jarabove = -1
    tmp0 = getseq.v == tap
    tmp0 ? : ANIMCHAR.tap()
    tmp0 = getseq.v == nextlevel
    tmp0 ? GoneUpstairs()
    tmp0 = getseq.v == effect
    tmp0 ? : ANIMCHAR.effect()
    // die and the rest: next
    : ANIMCHAR()
end

ANIMCHAR.frame()
    CharPosn = getseq.v
    :
end

// next element is delta-x
ANIMCHAR.chx()
    GETSEQ()
    addcharx.dx = getseq.v
    ADDCHARX()
    CharX = addcharx.x
    : ANIMCHAR()
end

ANIMCHAR.chy()
    GETSEQ()
    CharY += getseq.v
    : ANIMCHAR()
end

ANIMCHAR.aboutface()
    CharFace = ^CharFace
    : ANIMCHAR()
end

// PORT: the target is one element, a position
ANIMCHAR.goto()
    GETSEQ()
    CharSeq = getseq.v
    : ANIMCHAR()
end

ANIMCHAR.up()
    CharBlockY -= 1
    ADDSLICERS()
    : ANIMCHAR()
end

ANIMCHAR.down()
    CharBlockY += 1
    ADDSLICERS()
    : ANIMCHAR()
end

ANIMCHAR.act()
    GETSEQ()
    CharAction = getseq.v
    : ANIMCHAR()
end

ANIMCHAR.setfall()
    GETSEQ()
    CharXVel = getseq.v
    GETSEQ()
    CharYVel = getseq.v
    : ANIMCHAR()
end

// weightless? yes--branch, else skip the target
ANIMCHAR.ifwtless()
    tmp0 = weightless != 0
    tmp0 ? : ANIMCHAR.goto()
    CharSeq += 1
    : ANIMCHAR()
end

// sound #: 0 alert guard, 1 footstep, 2 smack wall (all alert the guard)
ANIMCHAR.tap()
    GETSEQ()
    tmp0 = getseq.v > 2
    tmp0 ? : ANIMCHAR()
    // TODO addsound Footstep (1), SmackWall (2)
    alertguard = 1
    : ANIMCHAR()
end

// effect #
ANIMCHAR.effect()
    GETSEQ()
    // TODO potioneffect (MISC) for effect 1
    : ANIMCHAR()
end

//-------------------------------
// Char has gone upstairs
// What do we do?
//-------------------------------
GoneUpstairs()
    // TODO cuesong s_Upstairs (s_Shadow on level 4, none on level 13)
    NextLevel += 1
    :
end

//-------------------------------
//
//  Sliced by slicer? (Does CD buf show char overlapping
//  with a closed slicer?)
//
//  In: Char data, CD data
//
//-------------------------------
CHECKSLICE()
    tempblocky = CharBlockY
    tempblockx = 9
    : CHECKSLICE.loop()
end

CHECKSLICE.loop()
    // char overlapping barr? (both edges)
    tmp0:m2 = CDthisframe[tempblockx]:m2 * CDthisframe[tempblockx + 10]:m2
    tmp0 ? : CHECKSLICE.overlap()
    : CHECKSLICE.ok()
end

// Yes--is it a slicer?
CHECKSLICE.overlap()
    tempscrn = SNthisframe[tempblockx]:i
    RDBLOCK1()
    tmp0 = rdblock.id != slicer
    tmp0 ? : CHECKSLICE.ok()
    // slicer closed? yes--slice!
    tmp0 = BLUESPEC[blue + rdblock.index]:i == slicerExt
    tmp0 ? : slicechar()
    // No--keep checking
    : CHECKSLICE.ok()
end

CHECKSLICE.ok()
    tempblockx -= 1
    tmp0 = tempblockx >= 0
    tmp0 ? : CHECKSLICE.loop()
    :
end

// Slice!
// In: rdblock results for slicer block
slicechar()
    // set hibit (smear)
    BLUESPEC[blue + rdblock.index]:m2 = 1
    // if already cut in half (e.g. by another slicer), leave him alone
    tmp0 = CharPosn == 178
    tmp0 ? :
    // edge of slicer block
    getblockx.block = tempblockx
    GETBLOCKEJ()
    CharX = getblockx.x + 7
    // align char w/slicer
    addcharx.dx = 8
    ADDCHARX()
    CharX = addcharx.x
    // align char w/floor
    CharY = FloorY[CharBlockY + 1]:i
    decstr.n = 100
    DECSTR()
    addsound.n = Splat
    ADDSOUND()
    jumpseq.n = halve
    JUMPSEQ()
    : ANIMCHAR()
end

//-------------------------------
//
//  Sliced by slicer?
//
//  (Use this routine for enemy, who has no CD data)
//
//  In: Char data; GETEDGES results
//
//-------------------------------
CHECKSLICE2()
    GETUNDERFT()
    // checkslice.sliced if sliced
    sliceq()
    checkslice.sliced ? :
    tempblockx += 1
    RDBLOCK1()
    : sliceq()
end

sliceq()
    checkslice.sliced = 0
    tmp0 = rdblock.id != slicer
    tmp0 ? :
    // slicer open
    tmp0 = BLUESPEC[blue + rdblock.index]:i != slicerExt
    tmp0 ? :
    getblockx.block = tempblockx
    GETBLOCKEJ()
    blockedge = getblockx.x + angle
    rdblock.scrn = tempscrn
    rdblock.x = tempblockx
    rdblock.y = tempblocky
    getleftbar()
    tmp0 = bar.x >= CDRightEj
    tmp0 ? :
    rdblock.scrn = tempscrn
    rdblock.x = tempblockx
    rdblock.y = tempblocky
    getrightbar()
    tmp0 = bar.x <= CDLeftEj
    tmp0 ? :
    RDBLOCK1()
    slicechar()
    checkslice.sliced = 1
    :
end

//-------------------------------
//
// Special situation: If char is standing directly under closing
// gate, it knocks him aside when it shuts.
//
// In: Char data, CD data
//
//-------------------------------
CHECKGATE()
    // turning
    tmp0 = CharAction == 7
    tmp0 ? : CHECKGATE.l1()
    // standing?
    tmp0 = CharPosn == 15
    tmp0 ? : CHECKGATE.l1()
    // crouching?
    tmp0 = CharPosn < 108
    tmp0 ? :
    tmp0 = CharPosn >= 111
    tmp0 ? :
    : CHECKGATE.l1()
end

CHECKGATE.l1()
    GETUNDERFT()
    tmp0 = rdblock.id == gate
    tmp0 ? : CHECKGATE.check()
    tempblockx -= 1
    RDBLOCK1()
    tmp0 = rdblock.id != gate
    tmp0 ? :
    : CHECKGATE.check()
end

// overlapping both this frame and last frame
CHECKGATE.check()
    tmp0:m2 = CDthisframe[tempblockx]:m2 * CDthisframe[tempblockx + 10]:m2 * CDlastframe[tempblockx]:m2 * CDlastframe[tempblockx + 10]:m2
    tmp0 ? : CHECKGATE.overlap()
    :
end

CHECKGATE.overlap()
    gatebarr()
    gatebarr.bars ? : CHECKGATE.bump()
    :
end

CHECKGATE.bump()
    BumpSound()
    // bump him left or right?
    collX = tempblockx
    GETUNDERFT()
    tmp0 = tempblockx == collX
    tmp0 ? : CHECKGATE.toleft()
    tmp0 = tempblockx > collX
    tmp0 ? : CHECKGATE.toright()
    : CHECKGATE.toleft()
end

CHECKGATE.toleft()
    CharX -= 5
    :
end

CHECKGATE.toright()
    CharX += 5
    :
end

//-------------------------------
//
// Return gatebarr.bars if gate bars you (the original's cc), else clear
//
//-------------------------------
gatebarr()
    ztemp = BLUESPEC[blue + rdblock.index]:i / 4
    ztemp += gatemargin
    gatebarr.bars = ztemp < imheight
    :
end

//-------------------------------
//
// Limited collision detection for enemies
// (backing into wall or gate while fighting)
//
//-------------------------------
ENEMYCOLL()
    // antimatter timer
    tmp0 = AMtimer != 0
    tmp0 ? :
    // must be on ground
    tmp0 = CharAction != 1
    tmp0 ? :
    // & alive & en garde
    tmp0:m2 = CharAlive * CharSword
    tmp0 ? : ENEMYCOLL.engarde()
    :
end

ENEMYCOLL.engarde()
    GETUNDERFT()
    tmp0 = rdblock.id == solidblock
    tmp1 = rdblock.id == panelwif
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : ENEMYCOLL.hit()
    tmp0 = rdblock.id == gate
    tmp0 ? : ENEMYCOLL.isgate()
    : ENEMYCOLL.l1()
end

ENEMYCOLL.isgate()
    gatebarr()
    gatebarr.bars ? : ENEMYCOLL.hit()
    : ENEMYCOLL.l1()
end

// If facing R, check block behind too
ENEMYCOLL.l1()
    CharFace ? :
    tempblockx -= 1
    RDBLOCK1()
    tmp0 = rdblock.id == panelwif
    tmp0 ? : ENEMYCOLL.hit()
    tmp0 = rdblock.id != gate
    tmp0 ? :
    gatebarr()
    gatebarr.bars ? : ENEMYCOLL.hit()
    :
end

// Char is en garde & trying to back into barrier
// Put him right at edge
ENEMYCOLL.hit()
    SETUPCHAR()
    // get edges
    GETEDGES()
    rdblock.scrn = tempscrn
    rdblock.x = tempblockx
    rdblock.y = tempblocky
    RDBLOCK()
    tempobjid = rdblock.id
    CHECKCOLL()
    checkcoll.hit ? : ENEMYCOLL.atedge()
    :
end

ENEMYCOLL.atedge()
    // get dist to barrier
    DBarr2()
    tmp0 = dbarr.d >= 0
    tmp0 ? :
    addcharx.dx = -dbarr.d
    ADDCHARX()
    CharX = addcharx.x
    jumpseq.n = bumpengback
    JUMPSEQ()
    // get new frame
    ANIMCHAR()
    : rereadblocks()
end

//-------------------------------
//
// Special version of DBarr for enemy collisions
//
// In: checkcoll results; tempobjid
//     Must have called setupchar/getedges
// Out: dbarr.d = distance to barrier (- if barr is behind char)
//
//-------------------------------
DBarr2()
    // Note: reversed from DBarr (char's back facing R)
    CharFace ? : DBarr.checkR()
    : DBarr.checkL()
end
