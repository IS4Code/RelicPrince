// ctrl
ctrl.locals[2:i 1:m]
end
ztemp := ctrl.locals[0]:i
atemp := ctrl.locals[1]:i
trypickup.ok := ctrl.locals[0]:m2       // picked something up

//-------------------------------
//  Misc. changeable parameters

DeathVelocity := 33
OofVelocity := 22

grabreach := -8
// max Y-vel to grab ledge
grabspeed := 32
// increase to grab ledge earlier
grablead := 25
stuntime := 12

jumpupreach := 0
jumpupangle := -6

JumpBackThres := 6
StepOffFwd := 3
StepOffBack := 8

// to go en garde (facing fwd)
swordthres := 90
// " " (behind you)
swordthresN := -10
blockthres := 32
graceperiod := 9
gdpatience := 15

gclimbthres := 6

stairthres := 30

//-------------------------------
//
//  If he's passed thru floor plane, change CharBlockY
//  If floor is solid, stop him
//
//-------------------------------
falling()
    // Hasn't reached floor yet
    tmp0 = CharY < FloorY[CharBlockY + 1]:i
    tmp0 ? : fallon()
    // Character is passing thru floor plane
    // Check if there's solid floor underfoot
    GETUNDERFT()
    // Solid block is special case--reset him to either side of block
    tmp0 = rdblock.id == solidblock
    tmp0 ? InsideBlock()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : falling.thru()
    : hitflr()
end

// Fall thru floor plane
falling.thru()
    CharBlockY += 1
    :
end

//-------------------------------
//
//  C H E C K  F L O O R
//
//-------------------------------
CHECKFLOOR()
    // hanging?
    tmp0 = CharAction == 6
    tmp0 ? :
    // bumped?
    tmp0 = CharAction == 5
    tmp0 ? : CHECKFLOOR.bumped()
    // freefall
    tmp0 = CharAction == 4
    tmp0 ? : falling()
    tmp0 = CharAction == 3
    tmp0 ? : CHECKFLOOR.l3()
    // hanging
    tmp0 = CharAction == 2
    tmp0 ? :
    // 7, 0, or 1: on the ground
    : onground()
end

CHECKFLOOR.bumped()
    // crouched (e.g. on loose floor)
    tmp0 = CharPosn == 109
    tmp0 ? : onground()
    // dead
    tmp0 = CharPosn == 185
    tmp0 ? : onground()
    :
end

CHECKFLOOR.l3()
    tmp0 = CharPosn < 102
    tmp0 ? :
    tmp0 = CharPosn >= 106
    tmp0 ? :
    : fallon()
end

//-------------------------------
//
//  Floor stops him -- Choose appropriate landing
//
//-------------------------------
hitflr()
    // align char w/floor
    CharY = FloorY[CharBlockY + 1]:i
    GETUNDERFT()
    tmp0 = rdblock.id == spikes
    tmp0 ? : hitflr.hitspikes()
    // Has he landed too close to edge?
    GETINFRONT()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? hitflr.edge()
    : hitflr.cont()
end

hitflr.edge()
    // # pixels to edge (was 2)
    GETDIST()
    tmp0 = getdist.d >= 4
    tmp0 ? :
    // Yes--move him back a little
    addcharx.dx = -3
    ADDCHARX()
    CharX = addcharx.x
    :
end

hitflr.cont()
    // trigger slicers on this level
    ADDSLICERS()
    // dead before he hits the ground
    CharAlive ? : hitflr.alive()
    : hitflr.hdland()
end

hitflr.alive()
    // check block behind if dist>=12
    GETDIST()
    tmp0 = getdist.d >= 12
    tmp0 ? : hitflr.behind()
    : hitflr.nc()
end

hitflr.behind()
    GETBEHIND()
    tmp0 = rdblock.id == spikes
    tmp0 ? : hitflr.hitspikes()
    : hitflr.nc()
end

// what has he landed on?
hitflr.nc()
    GETUNDERFT()
    tmp0 = rdblock.id == spikes
    tmp0 ? : hitflr.hitspikes()
    : hitflr.notspikes()
end

// are spikes lethal?
hitflr.hitspikes()
    GETSPIKES()
    tmp0 = getspikes.v != 0
    tmp0 ? : DOIMPALE()
    : hitflr.notspikes()
end

hitflr.notspikes()
    tmp0 = CharYVel < OofVelocity
    tmp0 ? : hitflr.soft()
    tmp0 = CharYVel < DeathVelocity
    tmp0 ? : hitflr.med()
    : hitflr.hdland()
end

hitflr.hdland()
    decstr.n = 100
    DECSTR()
    : hitflr.hdland1()
end

hitflr.hdland1()
    addsound.n = Splat
    ADDSOUND()
    jumpseq.n = hardland
    : hitflr.doland()
end

hitflr.med()
    // shad lands easy
    tmp0 = CharID == 1
    tmp0 ? : hitflr.soft()
    // guards can't survive 2 stories
    tmp0 = CharID >= 2
    tmp0 ? : hitflr.hdland()
    decstr.n = 1
    DECSTR()
    decstr.lives ? : hitflr.medland1()
    : hitflr.hdland1()
end

hitflr.medland1()
    addsound.n = Splat
    ADDSOUND()
    jumpseq.n = medland
    : hitflr.doland()
end

hitflr.soft()
    // guard always lands en garde
    tmp0 = CharID >= 2
    tmp0 ? : hitflr.gd()
    CharSword ? : hitflr.gd()
    jumpseq.n = softland
    : hitflr.doland()
end

hitflr.gd()
    CharSword = 1
    jumpseq.n = landengarde
    : hitflr.doland()
end

hitflr.doland()
    JUMPSEQ()
    ANIMCHAR()
    CharYVel = 0
    :
end

//-------------------------------
//
//  Hasn't hit floor yet -- can he grab edge above?
//
//-------------------------------
fallon()
    // is button down & is he alive?
    tmp0:m2 = btn * CharAlive
    tmp0 ? : fallon.grab()
    :
end

// yes--can he grab edge?
fallon.grab()
    // no--falling too fast
    tmp0 = CharYVel >= grabspeed
    tmp0 ? :
    // not within grabbing range yet
    ztemp = CharY + grablead
    tmp0 = ztemp < FloorY[CharBlockY + 1]:i
    tmp0 ? :
    // Char is within vertical range, and button is down
    // Is there a ledge within reach?
    savekidx = CharX
    addcharx.dx = grabreach
    ADDCHARX()
    CharX = addcharx.x
    rereadblocks()
    // can you grab ledge? yes--do it
    fallon.test()
    checkledge.ok ? : fallon.doit()
    CharX = savekidx
    : rereadblocks()
end

// Align char with block
fallon.doit()
    GETDIST()
    addcharx.dx = getdist.d
    ADDCHARX()
    CharX = addcharx.x
    CharY = FloorY[CharBlockY + 1]:i
    CharYVel = 0
    jumpseq.n = fallhang
    JUMPSEQ()
    ANIMCHAR()
    stunned = stuntime
    :
end

fallon.test()
    GETABOVE()
    blockid = rdblock.id
    GETABOVEINF()
    : CHECKLEDGE()
end

//-------------------------------
//  Is there floor underfoot?  If not, start to fall

onground()
    // no need to check
    Fcheck ? : onground.check()
    :
end

onground.check()
    GETUNDERFT()
    // If "inside" block, bump him outside
    tmp0 = rdblock.id == solidblock
    tmp0 ? InsideBlock()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : onground.space()
    :
end

// Level 12: Phantom bridge
onground.space()
    tmp0 = level != 12
    tmp0 ? : startfall()
    tmp0 = mergetimer >= 0
    tmp0 ? : startfall()
    tmp0 = CharBlockY != 0
    tmp0 ? : startfall()
    tmp0 = CharScrn == 2
    tmp0 ? : onground.bridge()
    tmp0 = CharScrn != 13
    tmp0 ? : startfall()
    tmp0 = tempblockx < 6
    tmp0 ? : startfall()
    : onground.bridge()
end

// Create floorboards on the fly
onground.bridge()
    BLUETYPE[blue + rdblock.index]:i = floor
    INDEXBLOCK()
    mark.value = 2
    MARKWIPE()
    MARKRED()
    indexblock.y += 1
    MARKWIPE()
    : MARKRED()
end

//-------------------------------
//  No floor underfoot--commence falling

startfall()
    rjumpflag = 0
    // so you can grab on
    CharSword = 0
    // # of floor just below your feet
    CharBlockY += 1
    ADDSLICERS()
    // upcoming frame (the one we're about to replace with first frame of falling seq)
    rjumpflag = CharPosn
    jumpseq.n = stepfall
    // run-16
    tmp0 = CharPosn == 13
    tmp0 ? jumpseq.n = stepfall2
    // standjump-19
    tmp0 = CharPosn == 26
    tmp0 ? jumpseq.n = jumpfall
    // runjump-11
    tmp0 = CharPosn == 44
    tmp0 ? jumpseq.n = rjumpfall
    tmp0 = CharPosn >= 81
    tmp1 = CharPosn < 86
    tmp0:m2 *= tmp1:m2
    tmp0 ? : startfall.hdropfall()
    // from fighting stance
    tmp0 = CharPosn >= 150
    tmp1 = CharPosn < 180
    tmp0:m2 *= tmp1:m2
    tmp0 ? : startfall.fight()
    : startfall.doit()
end

startfall.hdropfall()
    addcharx.dx = 5
    ADDCHARX()
    CharX = addcharx.x
    rereadblocks()
    jumpseq.n = stepfall2
    : startfall.doit()
end

startfall.fight()
    tmp0 = CharID < 2
    tmp0 ? : startfall.player()
    // did gd step off fwd or bkwd?
    tmp0 = CharXVel < 0
    tmp0 ? : startfall.fb()
    droppedout = 0
    jumpseq.n = efightfallfwd
    : startfall.doit()
end

startfall.fb()
    jumpseq.n = efightfall
    : startfall.doit()
end

startfall.player()
    // for guard's benefit
    droppedout = 1
    jumpseq.n = fightfall
    : startfall.doit()
end

startfall.doit()
    JUMPSEQ()
    // advance 1 frame into fall
    ANIMCHAR()
    rereadblocks()
    GETUNDERFT()
    cmpwall.id = rdblock.id
    CMPWALL()
    // If "inside" block, bump him outside
    cmpwall.wall ? : InsideBlock()
    GETINFRONT()
    cmpwall.id = rdblock.id
    CMPWALL()
    cmpwall.wall ? : CDpatch()
    :
end

CDpatch()
    // running jump?
    tmp0 = rjumpflag != 44
    tmp0 ? : CDpatch.patchX()
    // dist >= 6...we're OK
    GETDIST()
    tmp0 = getdist.d >= 6
    tmp0 ? : CDpatch.patchX()
    jumpseq.n = patchfall
    JUMPSEQ()
    ANIMCHAR()
    : rereadblocks()
end

CDpatch.patchX()
    addcharx.dx = -1
    ADDCHARX()
    CharX = addcharx.x
    : rereadblocks()
end

//-------------------------------
//
// Char is "inside" a block--bump him outside
// (hopefully the same side from which he entered)
//
// Change Char X & return rdblock results
//
//-------------------------------
InsideBlock()
    // to EOB
    GETDIST()
    tmp0 = getdist.d >= 8
    tmp0 ? : InsideBlock.bumpback()
    GETINFRONT()
    tmp0 = rdblock.id == solidblock
    tmp0 ? : InsideBlock.bumpback()
    // to EOB
    GETDIST()
    addcharx.dx = getdist.d + 4
    : InsideBlock.reland()
end

InsideBlock.reland()
    ADDCHARX()
    CharX = addcharx.x
    // reposition char
    rereadblocks()
    : GETUNDERFT()
end

InsideBlock.bumpback()
    GETBEHIND()
    tmp0 = rdblock.id == solidblock
    tmp0 ? : InsideBlock.screwed()
    GETDIST()
    addcharx.dx = 7 - getdist.d
    : InsideBlock.reland()
end

// we're screwed; bump 2 back (what the hell)
InsideBlock.screwed()
    GETDIST()
    addcharx.dx = -7 - getdist.d
    : InsideBlock.reland()
end
/*

*-------------------------------
*
*  S H A D O W   C O N T R O L
*
*-------------------------------
SHADCTRL
 lda CharID
 cmp #24 ;mouse?
 bne :1
 jmp AutoCtrl

:1 lda CharLife
 bpl :dead
;Has char's life run out?
 lda OppStrength
 bne :cont
 lda #0
 sta CharLife
 jsr deadenemy

:dead lda CharID
 cmp #1 ;shadow man?
 bne :cont
 jmp VanishChar

:cont lda ManCtrl
 bne :manualctrl

 jsr AutoCtrl

 jmp GenCtrl

* Manual ctrl: enemy controlled by deselected device

:manualctrl
 jsr LoadDesel

 jsr getdesel

 jsr clrjstk

 jsr UserCtrl

 jmp SaveDesel

*/
//-------------------------------
//
//  P L A Y E R   C O N T R O L
//
//-------------------------------
PLAYERCTRL()
    // Has kid's strength run out?
    tmp0 = KidStrength == 0
    tmp0:m2 *= CharAlive
    tmp0 ? PLAYERCTRL.die()
    tmp0 = stunned != 0
    tmp0 ? stunned -= 1
    tmp0 = level == 0
    tmp0 ? : PLAYERCTRL.demo()
    // Character controlled by selected device
    // load jstk-push flags for selected device
    LOADSELECT()
    // get current input from selected device
    GETSELECT()
    // clear appropriate jstk-push flags
    CLRJSTK()
    UserCtrl()
    // save updated jstk-push flags
    : SAVESELECT()
end

PLAYERCTRL.die()
    CharAlive = 0
    CharLife = 0
    :
end

PLAYERCTRL.demo()
    DemoCtrl()
    : GENCTRL()
end

DemoCtrl()
    tmp0 = milestone != 0
    tmp0 ? : DemoCtrl.finish()
    // TODO AutoCtrl as guardprog 10 then 11 when en garde, else demo (SUBS)
    :
end

DemoCtrl.finish()
    clrall()
    clrbtn = 0
    clrF = -1
    // run o.s.
    JSTKX = -1
    :
end
//-------------------------------
UserCtrl()
    CharFace ? : GENCTRL()
    // If char is facing right, reverse JSTK & clrF/clrB
    FACEJSTK()
    GENCTRL()
    : FACEJSTK()
end

//-------------------------------
clrall()
    block(4, 0, 1, copy, clr[]:i, 0)
    :
end

//-------------------------------
//
//  G E N E R A L   C O N T R O L
//
//  In: Raw input
//        JSTKX (- fwd, + back, 0 center)
//        JSTKY (- up, + down, 0 center)
//        btn (down)
//      Smart input
//        clrF-B-U-D-btn (- = fresh press)
//
//  Set clr = 1 after using a press
//
//-------------------------------
GENCTRL()
    CharAlive ? : GENCTRL.alive()
    // Dead character (If he's standing, collapse)
    tmp0 = CharPosn == 15
    tmp1 = CharPosn == 166
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 158
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 171
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : GENCTRL.drop()
    :
end

GENCTRL.drop()
    jumpseq.n = dropdead
    : JUMPSEQ()
end

// Live character
GENCTRL.alive()
    // is char in mid-bump? or falling?
    tmp0 = CharAction == 5
    tmp1 = CharAction == 4
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : clrall()
    // in fighting mode?
    CharSword ? : FightCtrl()
    // kid or shadowman?
    tmp0 = CharID >= 2
    tmp0 ? : GuardCtrl()
    // First question: what is char doing now? (previous frame #)
    tmp0 = CharPosn == 15
    tmp0 ? : standing()
    tmp0 = CharPosn == 48
    tmp0 ? : turning()
    // turn7-8-9/crouch
    tmp0 = CharPosn >= 50
    tmp1 = CharPosn < 53
    tmp0:m2 *= tmp1:m2
    tmp0 ? : standing()
    // run4-5-6
    tmp0 = CharPosn < 4
    tmp0 ? : starting()
    // starting to jump up
    tmp0 = CharPosn >= 67
    tmp1 = CharPosn < 70
    tmp0:m2 *= tmp1:m2
    tmp0 ? : stjumpup()
    // run8-17
    tmp0 = CharPosn < 15
    tmp0 ? : arunning()
    // jumphang22-34
    tmp0 = CharPosn >= 87
    tmp1 = CharPosn < 100
    tmp0:m2 *= tmp1:m2
    tmp0 ? : hanging()
    // crouching?
    tmp0 = CharPosn == 109
    tmp0 ? : crouching()
    :
end

//-------------------------------
// Similar routine for guard

GuardCtrl()
    // standing?
    tmp0 = CharPosn == 166
    tmp0 ? : GuardCtrl.alert()
    :
end

GuardCtrl.alert()
    tmp0 = clrD >= 0
    tmp0 ? :
    tmp0 = clrF < 0
    tmp0 ? : DoEngarde()
    clrD = 1
    jumpseq.n = alertturn
    : JUMPSEQ()
end

//-------------------------------
// Char is en garde (CharSword)

FightCtrl()
    // Must be on level ground (Action = 1)
    tmp0 = CharAction >= 2
    tmp1 = CharAction < 0
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? :
    // If Enemy Alert is over, put away your sword
    // unless you're standing on loose floor
    GETUNDERFT()
    tmp0 = rdblock.id == loose
    tmp0 ? : FightCtrl.skip()
    tmp0 = EnemyAlert < 2
    tmp0 ? : FightCtrl.dropgd()
    : FightCtrl.skip()
end

// If opponent is behind you, turn to face him
FightCtrl.skip()
    // fwd distance to opponent
    GETOPDIST()
    tmp0 = getopdist.d >= 0
    tmp1 = getopdist.d < swordthres
    tmp0:m2 *= tmp1:m2
    tmp0 ? : FightCtrl.onalert()
    tmp0 = getopdist.d >= swordthres
    tmp0 ? : FightCtrl.dropgd()
    // overlapping
    tmp0 = getopdist.d >= -4
    tmp0 ? : FightCtrl.onalert()
    : DoTurnEng()
end

// Enemy out of range--drop your guard
// (kid & shadman only)
FightCtrl.dropgd()
    tmp0 = CharID == 0
    tmp0 ? heroic = 0
    // guard: remain en garde
    tmp0 = CharID >= 2
    tmp0 ? : FightCtrl.onalert()
    // wait for ready posn
    tmp0 = CharPosn != 171
    tmp0 ? :
    CharSword = 0
    jumpseq.n = resheathe
    : JUMPSEQ()
end

// Remain en garde
FightCtrl.onalert()
    // successful block?
    tmp0 = CharPosn == 161
    tmp0 ? : FightCtrl.blocked()
    // Fresh button press to strike
    tmp0 = clrbtn < 0
    tmp0 ? : FightCtrl.bts()
    : FightCtrl.nostrike()
end

// yes--restrike or retreat?
FightCtrl.blocked()
    tmp0 = clrbtn < 0
    tmp0 ? : FightCtrl.bts()
    jumpseq.n = retreat
    : JUMPSEQ()
end

FightCtrl.bts()
    tmp0 = CharID == 0
    tmp0 ? gdtimer = gdpatience
    DoStrike()
    // struck
    tmp0 = clrbtn == 1
    tmp0 ? :
    : FightCtrl.nostrike()
end

// else didn't strike
// Down to lower your sword
FightCtrl.nostrike()
    tmp0 = clrD < 0
    tmp0 ? : FightCtrl.down()
    // Fwd to advance, up to block, back to retreat
    tmp0 = clrU < 0
    tmp0 ? : DoBlock()
    tmp0 = clrF < 0
    tmp0 ? : DoAdvance()
    tmp0 = clrB < 0
    tmp0 ? : DoRetreat()
    :
end

FightCtrl.down()
    // ready
    tmp0 = CharPosn == 158
    tmp1 = CharPosn == 170
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 171
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : FightCtrl.ready1()
    :
end

FightCtrl.ready1()
    clrD = 1
    CharSword = 0
    // for kid
    tmp0 = CharID == 0
    tmp0 ? : FightCtrl.kiddrop()
    // for shadman
    tmp0 = CharID == 1
    tmp0 ? : FightCtrl.sstand()
    // for guard
    jumpseq.n = goalertstand
    : JUMPSEQ()
end

FightCtrl.kiddrop()
    offguard = 1
    refract = graceperiod
    heroic = 0
    jumpseq.n = fastsheathe
    : JUMPSEQ()
end

FightCtrl.sstand()
    jumpseq.n = resheathe
    : JUMPSEQ()
end

//-------------------------------
DoTurnEng()
    jumpseq.n = turnengarde
    : JUMPSEQ()
end

//-------------------------------
DoBlock()
    // ready
    tmp0 = CharPosn == 158
    tmp1 = CharPosn == 170
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 171
    tmp0:m2 ^*= tmp1:m2
    // guy-2
    tmp1 = CharPosn == 168
    tmp0:m2 ^*= tmp1:m2
    // adv
    tmp1 = CharPosn == 165
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DoBlock.ready()
    // blocked strike
    tmp0 = CharPosn == 167
    tmp0 ? : DoBlock.l3()
    :
end

// From ready position: Block if appropriate
DoBlock.ready()
    // too far (or behind)
    GETOPDIST()
    tmp0 = getopdist.d >= blockthres
    tmp1 = getopdist.d < 0
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DoBlock.blockmiss()
    jumpseq.n = readyblock
    tmp0 = CharID == 0
    tmp0 ? : DoBlock.kid()
    // enemy sees kid 1 frame ahead (guy4)
    tmp0 = OpPosn == 152
    tmp0 ? : DoBlock.doit()
    :
end

DoBlock.kid()
    // 1 frame too early? yes--wait 1 frame
    tmp0 = OpPosn == 168
    tmp0 ? :
    // guy3, guy4, guy22
    tmp0 = OpPosn == 151
    tmp1 = OpPosn == 152
    tmp0:m2 ^*= tmp1:m2
    tmp1 = OpPosn == 162
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DoBlock.doit()
    // 1 frame too late? yes--skip 1 frame
    tmp0 = OpPosn == 153
    tmp0 ? : DoBlock.late()
    : DoBlock.blockmiss()
end

DoBlock.late()
    DoBlock.doit()
    : ANIMCHAR()
end

// Strike-to-block
DoBlock.l3()
    jumpseq.n = strikeblock
    : DoBlock.doit()
end

DoBlock.doit()
    clrU = 1
    : JUMPSEQ()
end

DoBlock.blockmiss()
    // enemy doesn't waste blocks
    tmp0 = CharID != 0
    tmp0 ? : DoRetreat()
    jumpseq.n = readyblock
    : DoBlock.doit()
end

//-------------------------------
DoStrike()
    // strike from ready posn
    tmp0 = CharPosn == 157
    tmp1 = CharPosn == 158
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 170
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 171
    tmp0:m2 ^*= tmp1:m2
    // from advance
    tmp1 = CharPosn == 165
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DoStrike.l1()
    // from missed block, from successful block
    tmp0 = CharPosn == 150
    tmp1 = CharPosn == 161
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DoStrike.l2()
    :
end

// kid is fast, others slow
DoStrike.l1()
    jumpseq.n = faststrike
    tmp0 = CharID != 0
    tmp0 ? jumpseq.n = strike
    : DoStrike.dostr()
end

DoStrike.l2()
    jumpseq.n = blocktostrike
    : DoStrike.dostr()
end

DoStrike.dostr()
    clrbtn = 1
    : JUMPSEQ()
end

//-------------------------------
DoRetreat()
    // from ready posn
    tmp0 = CharPosn == 158
    tmp1 = CharPosn == 170
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 171
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DoRetreat.l1()
    :
end

DoRetreat.l1()
    clrB = 1
    jumpseq.n = retreat
    : JUMPSEQ()
end

//-------------------------------
DoAdvance()
    tmp0 = CharPosn == 158
    tmp1 = CharPosn == 170
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 171
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DoAdvance.l1()
    :
end

// kid is faster
DoAdvance.l1()
    jumpseq.n = fastadvance
    tmp0 = CharID != 0
    tmp0 ? jumpseq.n = advance
    clrF = 1
    : JUMPSEQ()
end

//-------------------------------
//
//  S T A N D I N G
//
//-------------------------------
standing()
    // Fresh button click: pick up object?
    tmp0 = clrbtn < 0
    tmp0:m2 *= btn
    tmp0 ? : standing.click()
    : standing.noclick()
end

standing.click()
    TryPickup()
    // yes
    trypickup.ok ? :
    : standing.noclick()
end

// Shadman only: down & fwd to go en garde
standing.noclick()
    tmp0 = CharID == 0
    tmp0 ? : standing.kid()
    tmp0 = clrD < 0
    tmp1 = clrF < 0
    tmp0:m2 *= tmp1:m2
    tmp0 ? : DoEngarde()
    : standing.l1()
end

// If opponent is within range, go en garde
// (For kid only)
standing.kid()
    // no sword
    gotsword ? : standing.armed()
    : standing.l1()
end

standing.armed()
    tmp0 = offguard != 0
    tmp0 ? : standing.offg()
    : standing.notoffg()
end

// off guard--push btn to draw sword
standing.offg()
    btn ? : standing.notoffg()
    : standing.btnup()
end

standing.notoffg()
    tmp0 = EnemyAlert < 2
    tmp0 ? : standing.safe()
    // fwd distance to opponent
    GETOPDIST()
    tmp0 = getopdist.d >= swordthresN
    tmp1 = getopdist.d < swordthres
    tmp0:m2 *= tmp1:m2
    tmp0 ? : standing.danger()
    : standing.safe()
end

standing.danger()
    heroic = 1
    tmp0 = getopdist.d >= -6
    tmp1 = getopdist.d < 0
    tmp0:m2 *= tmp1:m2
    tmp0 ? : DoTurn()
    tmp0 = OpID != 1
    tmp0 ? : DoEngarde()
    tmp0 = OpAction == 3
    tmp0 ? : standing.safe()
    // let shadow land
    tmp0 = OpPosn >= 107
    tmp1 = OpPosn < 118
    tmp0:m2 *= tmp1:m2
    tmp0 ? : standing.safe()
    : DoEngarde()
end

standing.safe()
    offguard = 0
    : standing.l1()
end

standing.l1()
    btn ? : standing.btndown()
    : standing.btnup()
end

//-------------------------------
// Standing, button down

standing.btndown()
    tmp0 = clrB < 0
    tmp0 ? : DoTurn()
    tmp0 = clrU < 0
    tmp0 ? : standing.goup()
    tmp0 = clrD < 0
    tmp0 ? : standing.godown()
    tmp0 = JSTKX >= 0
    tmp0 ? :
    tmp0 = clrF < 0
    tmp0 ? : DoStepfwd()
    :
end

//-------------------------------
// Standing, button up

standing.btnup()
    tmp0 = clrF < 0
    tmp0 ? : DoStartrun()
    tmp0 = clrB < 0
    tmp0 ? : DoTurn()
    tmp0 = clrU < 0
    tmp0 ? : standing.goup()
    tmp0 = clrD < 0
    tmp0 ? : standing.godown()
    tmp0 = JSTKX < 0
    tmp0 ? : DoStartrun()
    :
end

//-------------------------------
// Standing, joystick up

// In front of open stairs?
standing.goup()
    GETUNDERFT()
    tmp0 = rdblock.id == exit
    tmp0 ? : standing.openstairs()
    GETBEHIND()
    tmp0 = rdblock.id == exit
    tmp0 ? : standing.openstairs()
    GETINFRONT()
    tmp0 = rdblock.id == exit
    tmp0 ? : standing.openstairs()
    : standing.nostairs()
end

standing.openstairs()
    ztemp = BLUESPEC[blue + rdblock.index]:i / 4
    tmp0 = ztemp < stairthres
    tmp0 ? : standing.nostairs()
    : Stairs()
end

// No -- normal control
standing.nostairs()
    tmp0 = JSTKX < 0
    tmp0 ? : DoStandjump()
    // Straight up...jump up & grab ledge if you can
    : DoJumpup()
end

//-------------------------------
// Standing, joystick down

standing.godown()
    clrD = 1
    // If facing edge, "down" means "step off"
    GETINFRONT()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : standing.cliff()
    : standing.notfwd()
end

standing.cliff()
    // not close enough to edge
    GETDIST()
    tmp0 = getdist.d >= StepOffFwd
    tmp0 ? : standing.notfwd()
    addcharx.dx = 5
    ADDCHARX()
    CharX = addcharx.x
    // move fwd
    : rereadblocks()
end

// If you're standing w/back to edge, down
// means "climb down & hang from ledge"
standing.notfwd()
    // no cliff behind you
    GETBEHIND()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : standing.behind()
    : DoCrouch()
end

standing.behind()
    // not close enough to edge
    GETDIST()
    tmp0 = getdist.d < StepOffBack
    tmp0 ? : DoCrouch()
    // Climb down & hang from ledge
    GETBEHIND()
    blockid = rdblock.id
    GETUNDERFT()
    CHECKLEDGE()
    checkledge.ok ? : standing.ledge()
    : DoCrouch()
end

standing.ledge()
    CharFace ? : standing.facingleft()
    : standing.succeed()
end

standing.facingleft()
    GETUNDERFT()
    tmp0 = rdblock.id != gate
    tmp0 ? : standing.succeed()
    ztemp = BLUESPEC[blue + rdblock.index]:i / 4
    tmp0 = ztemp < gclimbthres
    tmp0 ? : DoCrouch()
    : standing.succeed()
end

standing.succeed()
    GETDIST()
    addcharx.dx = getdist.d - 9
    ADDCHARX()
    CharX = addcharx.x
    jumpseq.n = climbdown
    : JUMPSEQ()
end

//-------------------------------
// Climb stairs

Stairs()
    // stairs block
    getblockx.block = tempblockx
    GETBLOCKEJ()
    CharX = getblockx.x + 10
    CharFace = 1
    jumpseq.n = climbstairs
    : JUMPSEQ()
end

//-------------------------------
//
//  C R O U C H I N G
//
//-------------------------------
crouching()
    // Fresh button click?
    tmp0 = clrbtn < 0
    tmp0 ? : crouching.click()
    : crouching.noclick()
end

crouching.click()
    TryPickup()
    trypickup.ok ? :
    : crouching.noclick()
end

// Still crouching?
crouching.noclick()
    tmp0 = JSTKY != 1
    tmp0 ? : crouching.rise()
    tmp0 = clrF >= 0
    tmp0 ? :
    clrF = 1
    jumpseq.n = crawl
    : JUMPSEQ()
end

crouching.rise()
    jumpseq.n = standup
    : JUMPSEQ()
end

//-------------------------------
//
//  S T A R T I N G
//
//  First few frames of "startrun"
//
//-------------------------------
starting()
    tmp0 = JSTKY < 0
    tmp1 = JSTKX < 0
    tmp0:m2 *= tmp1:m2
    tmp0 ? : DoStandjump()
    :
end

//-------------------------------
// First few frames of "jumpup"

stjumpup()
    tmp0 = JSTKX < 0
    tmp1 = clrF < 0
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DoStandjump()
    :
end

//-------------------------------
//
// T U R N I N G
//
//-------------------------------
turning()
    btn ? :
    tmp0 = JSTKX >= 0
    tmp0 ? :
    tmp0 = JSTKY < 0
    tmp0 ? :
    // Jstk still fwd--convert turn to turnrun
    jumpseq.n = turnrun
    : JUMPSEQ()
end

//-------------------------------
//
//  R U N N I N G
//
//-------------------------------
arunning()
    // jstk centered...stop running
    tmp0 = JSTKX == 0
    tmp0 ? : arunning.halt()
    // jstk back...turn around
    tmp0 = JSTKX > 0
    tmp0 ? : arunning.turnaround()
    // Jstk is forward... keep running
    // & wait for signal to runjump or diveroll
    // jstk up... take a running jump
    tmp0 = JSTKY < 0
    tmp0 ? : arunning.leap()
    // jstk down... running dive & roll
    tmp0 = clrD < 0
    tmp0 ? : arunning.diveroll()
    :
end

//  Running dive & roll
arunning.diveroll()
    clrD = 1
    jumpseq.n = rdiveroll
    : JUMPSEQ()
end

//  Running jump
arunning.leap()
    tmp0 = clrU >= 0
    tmp0 ? :
    : DoRunjump()
end

//  Stop running
arunning.halt()
    // run-10, run-14
    tmp0 = CharPosn == 7
    tmp1 = CharPosn == 11
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : arunning.rs()
    :
end

arunning.rs()
    clrall()
    clrF = 1
    jumpseq.n = runstop
    : JUMPSEQ()
end

//  Turn around & run the other way
arunning.turnaround()
    clrall()
    clrB = 1
    jumpseq.n = runturn
    : JUMPSEQ()
end

//-------------------------------
//
//  H A N G I N G
//
//-------------------------------
hanging()
    // can't climb up
    tmp0 = stunned != 0
    tmp0 ? : hanging.l9()
    // jstk up-->climb up
    tmp0 = JSTKY < 0
    tmp0 ? : hanging.mount()
    : hanging.l9()
end

hanging.l9()
    btn ? : hanging.hold()
    : hanging.release()
end

// If hanging on right-hand side of a panel
// or either side of block,
// switch to "hangstraight"
hanging.hold()
    // already hanging straight
    tmp0 = CharAction == 6
    tmp0 ? : hanging.cont()
    GETUNDERFT()
    tmp0 = rdblock.id == solidblock
    tmp0 ? : hanging.hangstrt()
    // left
    CharFace ? : hanging.panel()
    : hanging.cont()
end

hanging.panel()
    tmp0 = rdblock.id == panelwif
    tmp1 = rdblock.id == panelwof
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : hanging.hangstrt()
    : hanging.cont()
end

// If ledge crumbles away, fall with it
hanging.cont()
    GETABOVE()
    // still there? no
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : hanging.release()
    // just keep swinging
    :
end

hanging.hangstrt()
    jumpseq.n = hangstraight
    : JUMPSEQ()
end

//-------------------------------
// climb up (if you can)

hanging.mount()
    clrall()
    clrU = 1
    clrbtn = 1
    GETABOVE()
    tmp0 = rdblock.id == mirror
    tmp1 = rdblock.id == slicer
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : hanging.onmirror()
    tmp0 = rdblock.id == gate
    tmp0 ? : hanging.ongate()
    : hanging.succeed()
end

// can only mount mirror facing L
hanging.onmirror()
    CharFace ? : hanging.succeed()
    : hanging.fail()
end

// can only mount closed gate facing R
hanging.ongate()
    CharFace ? : hanging.gateleft()
    : hanging.succeed()
end

hanging.gateleft()
    ztemp = BLUESPEC[blue + rdblock.index]:i / 4
    tmp0 = ztemp < gclimbthres
    tmp0 ? : hanging.fail()
    : hanging.succeed()
end

hanging.succeed()
    jumpseq.n = climbup
    : JUMPSEQ()
end

hanging.fail()
    jumpseq.n = climbfail
    : JUMPSEQ()
end

//-------------------------------
hanging.release()
    // clrD = 1, all others = 0
    clrall()
    clrD = 1
    GETBEHIND()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : hanging.behindspace()
    : hanging.letdrop()
end

hanging.behindspace()
    GETUNDERFT()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : hanging.letfall()
    : hanging.letdrop()
end

hanging.letdrop()
    GETUNDERFT()
    tmp0 = rdblock.id == solidblock
    tmp0 ? : hanging.sheer()
    CharFace ? : hanging.panels()
    : hanging.clear()
end

hanging.panels()
    tmp0 = rdblock.id == panelwof
    tmp1 = rdblock.id == panelwif
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : hanging.sheer()
    : hanging.clear()
end

hanging.sheer()
    addcharx.dx = -7
    ADDCHARX()
    CharX = addcharx.x
    : hanging.clear()
end

hanging.clear()
    jumpseq.n = hangdrop
    : JUMPSEQ()
end

hanging.letfall()
    jumpseq.n = hangfall
    : JUMPSEQ()
end

//-------------------------------
//
//  D o  S t a r t r u n
//
//-------------------------------
DoStartrun()
    // If very close to a barrier, do a Stepfwd instead
    // (Exceptions: slicer & open gate)
    GETFWDDIST()
    // barrier? no
    tmp0 = getfwddist.to != 1
    tmp0 ? : DoStartrun.run()
    tmp0 = getfwddist.id == slicer
    tmp0 ? : DoStartrun.run()
    GETFWDDIST()
    tmp0 = getfwddist.d >= 8
    tmp0 ? : DoStartrun.run()
    tmp0 = clrF >= 0
    tmp0 ? :
    : DoStepfwd()
end

// ...start running
DoStartrun.run()
    jumpseq.n = startrun
    : JUMPSEQ()
end

DoTurn()
    clrall()
    clrB = 1
    // if enemy is behind you, draw as you turn
    jumpseq.n = turn
    gotsword ? : DoTurn.l1()
    : JUMPSEQ()
end

DoTurn.l1()
    tmp0 = EnemyAlert < 2
    tmp0 ? : JUMPSEQ()
    GETOPDIST()
    tmp0 = getopdist.d >= 0
    tmp0 ? : JUMPSEQ()
    // to EOB
    GETDIST()
    tmp0 = getdist.d < 2
    tmp0 ? : JUMPSEQ()
    // en garde
    CharSword = 1
    offguard = 0
    jumpseq.n = turndraw
    // ...turn around
    : JUMPSEQ()
end

// ...standing jump
DoStandjump()
    clrU = 1
    clrF = 1
    jumpseq.n = standjump
    : JUMPSEQ()
end

// ...standing dive & roll
DoSdiveroll()
    clrD = 1
    jumpseq.n = sdiveroll
    : JUMPSEQ()
end

DoCrouch()
    jumpseq.n = stoop
    JUMPSEQ()
    clrall()
    clrD = 1
    :
end

DoEngarde()
    clrall()
    clrF = 1
    clrbtn = 1
    // en garde
    CharSword = 1
    tmp0 = CharID == 0
    tmp0 ? offguard = 0
    jumpseq.n = engarde
    tmp0 = CharID >= 2
    tmp0 ? jumpseq.n = guardengarde
    : JUMPSEQ()
end

//-------------------------------
//
//  D o  J u m p u p
//
//  & grab ledge if you can
//
//-------------------------------
DoJumpup()
    clrall()
    clrU = 1
    GETABOVE()
    blockid = rdblock.id
    GETABOVEINF()
    // Can you jump up & grab ledge? yes--do it
    CHECKLEDGE()
    checkledge.ok ? : DoJumphang()
    GETABOVEBEH()
    blockid = rdblock.id
    GETABOVE()
    // could you do it if you were 1 space back? yes--move back & do it
    CHECKLEDGE()
    checkledge.ok ? : DoJumpup.jumpback()
    : DoJumphigh()
end

//-------------------------------
// Jump up & back to grab block directly overhead

DoJumpup.jumpback()
    // dist to front of block
    GETDIST()
    // too far to fudge
    tmp0 = getdist.d < JumpBackThres
    tmp0 ? : DoJumphigh()
    // floor behind you? no
    GETBEHIND()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : DoJumpedge()
    // "Jump back" to block behind you & then proceed as usual
    GETDIST()
    addcharx.dx = getdist.d - 14
    ADDCHARX()
    CharX = addcharx.x
    rereadblocks()
    : DoJumphang()
end

//-------------------------------
// Your back is to ledge -- so do a "jumpbackhang"

DoJumpedge()
    GETABOVE()
    // Get all the way back on this block
    GETDIST()
    addcharx.dx = getdist.d - 10
    ADDCHARX()
    CharX = addcharx.x
    // now jump
    jumpseq.n = jumpbackhang
    : JUMPSEQ()
end

//-------------------------------
DoJumphang()
    GETABOVEINF()
    //  Choose the jumphang sequence (Long/Med) that
    //  will bring us closest to edge, then fudge the X-coord
    //  to make it come out exactly
    // get distance to front of block (0-13)
    GETDIST()
    atemp = getdist.d
    tmp0 = atemp < 4
    tmp0 ? : DoJumphang.med()
    : DoJumphang.long()
end

// "Long" will add 4 to CharX
DoJumphang.long()
    addcharx.dx = atemp - 4
    ADDCHARX()
    CharX = addcharx.x
    jumpseq.n = jumphangLong
    : JUMPSEQ()
end

DoJumphang.med()
    GETFWDDIST()
    tmp0 = getfwddist.d >= 4
    tmp0 ? : DoJumphang.okmed()
    // close to wall? yes--step back & do Long
    tmp0 = getfwddist.to == 1
    tmp0 ? : DoJumphang.long()
    : DoJumphang.okmed()
end

DoJumphang.okmed()
    addcharx.dx = atemp
    ADDCHARX()
    CharX = addcharx.x
    jumpseq.n = jumphangMed
    : JUMPSEQ()
end

//-------------------------------
//
//  D o  R u n  J u m p
//
//  Calibrate jump so that foot will push off at edge.
//
//-------------------------------
// projected change in CharX
RJChange := 4
// # blocks you can look ahead
RJLookahead := 1
// required leading distance in pixels
RJLeadDist := 14
// # pixels we're willing to fudge back
RJMaxFujBak := 8
// and forward
RJMaxFujFwd := 2

DoRunjump()
    // must be in full run
    tmp0 = CharPosn < 7
    tmp0 ? :
    // Count # of blocks to edge
    // (Use actual CharX)
    // block counter
    bufindex = 0
    addcharx.dx = RJChange
    ADDCHARX()
    // projected CharX
    ztemp = addcharx.x
    getblockx.x = ztemp
    GETBLOCKXP()
    blockx = getblockx.block
    : DoRunjump.loop()
end

DoRunjump.loop()
    blockx += 1
    CharFace ? blockx -= 2
    rdblock.x = blockx
    rdblock.y = CharBlockY
    rdblock.scrn = CharScrn
    RDBLOCK()
    tmp0 = rdblock.id == spikes
    tmp0 ? : DoRunjump.done()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : DoRunjump.done()
    bufindex += 1
    tmp0 = bufindex <= RJLookahead
    tmp0 ? : DoRunjump.loop()
    // no edge in sight--jump anyway
    : DoRunjump.noedge()
end

// Calculate # of pixels to end of floor
DoRunjump.done()
    // # pixels to end of block
    getblockx.x = ztemp
    GETDIST1()
    // # of blocks to end of floor -> # of pixels to end of floor
    atemp = bufindex * 14
    atemp += getdist.d
    // difference between actual dist to edge and distance covered by RunJump
    atemp -= RJLeadDist
    // move back a little & jump, or fwd a little & jump
    ztemp = atemp + RJMaxFujBak
    tmp0 = ztemp >= 0
    tmp1 = atemp < RJMaxFujFwd
    tmp0:m2 *= tmp1:m2
    tmp0 ? : DoRunjump.ok()
    // still too far away--wait till next frame
    tmp0 = atemp >= RJMaxFujFwd
    tmp0 ? :
    // He jumped too late; he'll miss edge
    // But let's make it look good anyway
    atemp = -3
    : DoRunjump.ok()
end

DoRunjump.ok()
    addcharx.dx = atemp + RJChange
    ADDCHARX()
    CharX = addcharx.x
    : DoRunjump.noedge()
end

// No edge in sight -- just do any old long jump
DoRunjump.noedge()
    clrall()
    clrU = 1
    jumpseq.n = runjump
    : JUMPSEQ()
end

//-------------------------------
//
//  D o  S t e p  F o r w a r d
//
//-------------------------------
DoStepfwd()
    clrF = 1
    clrbtn = 1
    // distance to step (0-13)
    GETFWDDIST()
    tmp0 = getfwddist.d == 0
    tmp0 ? : DoStepfwd.l1()
    : DoStepfwd.l2()
end

DoStepfwd.l2()
    // non-0 value
    CharRepeat = getfwddist.d
    jumpseq.n = getfwddist.d + stepfwd1 + -1
    : JUMPSEQ()
end

DoStepfwd.l1()
    // If barrier, step thru
    tmp0 = getfwddist.to == 1
    tmp0 ? : DoStepfwd.thru()
    // First time, test w/foot
    tmp0 = CharRepeat == 0
    tmp0 ? : DoStepfwd.thru()
    CharRepeat = 0
    jumpseq.n = testfoot
    : JUMPSEQ()
end

// Second time, step off edge
DoStepfwd.thru()
    getfwddist.d = 11
    : DoStepfwd.l2()
end

//-------------------------------
//
//  D o  J u m p  H i g h
//
//-------------------------------
DoJumphigh()
    clrall()
    clrU = 1
    GETFWDDIST()
    // barrier?
    tmp0 = getfwddist.d < 4
    tmp1 = getfwddist.to == 1
    tmp0:m2 *= tmp1:m2
    tmp0 ? DoJumphigh.back()
    facedx.dx = jumpupreach
    FACEDX()
    ztemp = facedx.dx
    // assume char standing still
    GETBASEX()
    // get X-coord at which hand touches ceiling
    getblockx.x = getbasex.x + jumpupangle
    getblockx.x += ztemp
    GETBLOCKX()
    rdblock.x = getblockx.block
    rdblock.y = CharBlockY - 1
    rdblock.scrn = CharScrn
    // read this block
    RDBLOCK()
    tmp0 = rdblock.id == solidblock
    tmp0 ? : DoJumphigh.touch()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : DoJumphigh.high()
    : DoJumphigh.touch()
end

DoJumphigh.back()
    addcharx.dx = getfwddist.d - 3
    ADDCHARX()
    CharX = addcharx.x
    :
end

// no ceiling above
DoJumphigh.high()
    jumpseq.n = highjump
    : JUMPSEQ()
end

// touch ceiling (& don't forget to crop top)
DoJumphigh.touch()
    jumpseq.n = jumpup
    : JUMPSEQ()
end

rereadblocks()
    GETFRAMEINFO()
    : GETBASEBLOCK()
end

//-------------------------------
//
//  Is character stepping on a pressure plate?
//  or on loose floor?
//
//-------------------------------
CHECKPRESS()
    // 87-99: jumphang22-34
    tmp0 = CharPosn >= 87
    tmp1 = CharPosn < 100
    tmp0:m2 *= tmp1:m2
    tmp0 ? : CHECKPRESS.hanging()
    // 135-140: climb up/down
    tmp0 = CharPosn >= 135
    tmp1 = CharPosn < 141
    tmp0:m2 *= tmp1:m2
    tmp0 ? : CHECKPRESS.hanging()
    // turning, bumped
    tmp0 = CharAction == 7
    tmp1 = CharAction == 5
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : CHECKPRESS.ground()
    tmp0 = CharAction == 0
    tmp1 = CharAction == 1
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : CHECKPRESS.ground()
    :
end

// Action code 7, 0 or 1: on the ground
CHECKPRESS.ground()
    // jumpup/touch ceiling
    tmp0 = CharPosn == 79
    tmp0 ? : CHECKPRESS.touchceil()
    // foot isn't touching floor
    Fcheck ? : CHECKPRESS.standing()
    :
end

//  Standing on a pressplate?
CHECKPRESS.standing()
    GETUNDERFT()
    : CHECKPRESS.checkit()
end

CHECKPRESS.checkit()
    tmp0 = rdblock.id == upressplate
    tmp1 = rdblock.id == pressplate
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : CHECKPRESS.plate()
    tmp0 = rdblock.id == loose
    tmp0 ? : CHECKPRESS.breakfloor()
    :
end

// dead weight
CHECKPRESS.plate()
    CharAlive ? : PUSHPP()
    : JAMPP()
end

CHECKPRESS.breakfloor()
    alertguard = 1
    : BREAKLOOSE()
end

//  Hanging on a pressplate?
CHECKPRESS.hanging()
    GETABOVE()
    : CHECKPRESS.checkit()
end

// Jumping up to touch ceiling?
CHECKPRESS.touchceil()
    GETABOVE()
    tmp0 = rdblock.id == loose
    tmp0 ? : BREAKLOOSE()
    :
end

//-------------------------------
//
//  C H E C K   I M P A L E
//
//  Impalement by running or jumping onto spikes
//  (Impalement by landing on spikes is covered by
//  CHECKFLOOR:falling)
//
//-------------------------------
CHECKIMPALE()
    rdblock.x = CharBlockX
    rdblock.y = CharBlockY
    rdblock.scrn = CharScrn
    RDBLOCK()
    // not spikes
    tmp0 = rdblock.id != spikes
    tmp0 ? :
    tmp0 = CharPosn < 7
    tmp0 ? :
    tmp0 = CharPosn < 15
    tmp0 ? : CHECKIMPALE.running()
    // runjump-10, standjump-19
    tmp0 = CharPosn == 43
    tmp1 = CharPosn == 26
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : CHECKIMPALE.jumpland()
    :
end

// must be springing
CHECKIMPALE.running()
    GETSPIKES()
    tmp0 = getspikes.v >= 2
    tmp0 ? : DOIMPALE()
    :
end

// are spikes lethal?
CHECKIMPALE.jumpland()
    GETSPIKES()
    tmp0 = getspikes.v != 0
    tmp0 ? : DOIMPALE()
    :
end

//-------------------------------
// Impale char on spikes
//
// In: rdblock results
//-------------------------------
DOIMPALE()
    JAMSPIKES()
    // align char w/floor
    CharY = FloorY[CharBlockY + 1]:i
    // edge of spikes
    getblockx.block = tempblockx
    GETBLOCKEJ()
    CharX = getblockx.x + 10
    // center char on spikes
    addcharx.dx = 8
    ADDCHARX()
    CharX = addcharx.x
    CharYVel = 0
    addsound.n = Impaled
    ADDSOUND()
    decstr.n = 100
    DECSTR()
    jumpseq.n = impale
    JUMPSEQ()
    : ANIMCHAR()
end

//-------------------------------
//
//  Pick up object
//  Out: trypickup.ok if picked up
//
//-------------------------------
TryPickup()
    trypickup.ok = 0
    GETUNDERFT()
    tmp0 = rdblock.id == flask
    tmp1 = rdblock.id == sword
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : TryPickup.under()
    : TryPickup.l1()
end

TryPickup.under()
    GETBEHIND()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? :
    // move char 1 block back
    addcharx.dx = -14
    ADDCHARX()
    CharX = addcharx.x
    rereadblocks()
    : TryPickup.l1()
end

TryPickup.l1()
    GETINFRONT()
    tmp0 = rdblock.id == flask
    tmp1 = rdblock.id == sword
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : TryPickup.pickup()
    :
end

TryPickup.pickup()
    PickItUp()
    trypickup.ok = 1
    :
end

//-------------------------------
//
// Pick something up
//
// In: rdblock results for object block ("infront")
//
//-------------------------------
PickItUp()
    // crouch first, then pick up obj
    tmp0 = CharPosn == 109
    tmp0 ? : PickItUp.ok()
    GETFWDDIST()
    // right at edge
    tmp0 = getfwddist.to != 2
    tmp0 ? PickItUp.fwd()
    CharFace ? : DoCrouch()
    // put char within reach of obj
    addcharx.dx = -2
    ADDCHARX()
    CharX = addcharx.x
    : DoCrouch()
end

PickItUp.fwd()
    addcharx.dx = getfwddist.d
    ADDCHARX()
    CharX = addcharx.x
    :
end

PickItUp.ok()
    tmp0 = rdblock.id == sword
    tmp0 ? : PickItUp.takesword()
    // potion # (0-7)
    removeobj.potion = BLUEPOTION[blue + rdblock.index]:i
    REMOVEOBJ()
    // pick up & drink potion
    jumpseq.n = drinkpotion
    : JUMPSEQ()
end

PickItUp.takesword()
    // sword
    removeobj.potion = -1
    REMOVEOBJ()
    // pick up, brandish & sheathe sword
    jumpseq.n = pickupsword
    : JUMPSEQ()
end
