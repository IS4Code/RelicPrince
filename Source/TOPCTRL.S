// topctrl
topctrl.locals[1:i 1:m]
end
static.posn := topctrl.locals[0]:i
static.ok := topctrl.locals[0]:m2

initmaxstr := 3

// message #s
ContMsg := 2

deadenough := 4

//-------------------------------
//
//  PORT: entry point: devices and resources (the original's boot and disk loading), then RESTART at level 1
//
//-------------------------------
main()
    env.video(12, 280, 192, 4, 3)
    bind(screen, $r:/dev/screen)
    bind(kbd, $r:/dev/kbd)
    bind(levels.bluetype, $r:levels/bluetype)
    bind(levels.bluespec, $r:levels/bluespec)
    bind(levels.bluepotion, $r:levels/bluepotion)
    bind(levels.linkloc, $r:levels/linkloc)
    bind(levels.linkscrn, $r:levels/linkscrn)
    bind(levels.linkmap, $r:levels/linkmap)
    bind(levels.map, $r:levels/map)
    bind(levels.info, $r:levels/info)
    bind(levels.gdstart, $r:levels/gdstart)
    bind(bgtable.dun, $r:images/bg/dun)
    bind(bgtable.pal, $r:images/bg/pal)
    bind(chtab1, $r:images/ch/1)
    bind(chtab2, $r:images/ch/2)
    bind(chtab3, $r:images/ch/3)
    bind(chtab4.gd, $r:images/ch/4.gd)
    bind(chtab4.fat, $r:images/ch/4.fat)
    bind(chtab4.skel, $r:images/ch/4.skel)
    bind(chtab4.viz, $r:images/ch/4.viz)
    bind(chtab4.shad, $r:images/ch/4.shad)
    bind(chtab5, $r:images/ch/5)
    bind(chtab6.a, $r:images/ch/6.a)
    bind(chtab6.b, $r:images/ch/6.b)
    bind(chtab7, $r:images/ch/7)
    origstrength = initmaxstr
    level = 1
    NextLevel = 1
    : RESTART()
end
/*
org = $2000
EditorDisk = 0
FinalDisk = 1
DemoDisk = 0
ThreeFive = 1 ;3.5" disk?
 tr on
 lst off
*-------------------------------
*
*  PRINCE OF PERSIA
*  Copyright 1989 Jordan Mechner
*
*-------------------------------
 org org

 jmp START
 jmp RESTART
 jmp STARTRESUME
 jmp INITSYSTEM
 jmp showpage

 jmp showpage
 jmp GOATTRACT

*-------------------------------
 lst
 put eq
 lst
 put gameeq
 lst
 put seqdata
 lst
 put movedata
 lst
 put soundnames
 lst off

*-------------------------------
* 18-sector ID bytes

POPside1 = $a9
POPside2 = $ad

FirstSideB = 3 ;1st level on Side B
LastSideB = 14 ;& last

*-------------------------------
* Soft switches

ALTZPon = $c009
ALTZPoff = $c008
RAMWRTaux = $c005
RAMWRTmain = $c004
RAMRDaux = $c003
RAMRDmain = $c002
TEXTon = $c051
PAGE2off = $c054

kresurrect = "R"

*-------------------------------
* Misc. changeable parameters

initmaxstr = 3

BTLtimer = 20 ;back to life
wtlflash = 15 ;weightless

mousetimer = 150

*-------------------------------
* message #s

LevelMsg = 1
ContMsg = 2
TimeMsg = 3

leveltimer = 20 ;level message timer
contflash = 95
contoff = 15
deadenough = 4

*-------------------------------
* Mirror location

mirlevel = 4
mirscrn = 4
mirx = 4
miry = 0

*-------------------------------
*
*  Start a new game
*
*  In: A = level # (0 for demo, 1 for game)
*
*-------------------------------
START
 sta ALTZPon
 jsr StartGame
 jmp RESTART

*-------------------------------
*
*  Resume saved game
*
*-------------------------------
STARTRESUME
 sta ALTZPon
 lda #4 ;arbitrary value >1
 jsr StartGame
 jmp ResumeGame

*-------------------------------
*
*  Initialize system (Called from MASTER upon bootup)
*
*-------------------------------
INITSYSTEM
 sta ALTZPon

 jsr setcenter ;Center joystick

 jsr setfastaux ;bgtable in auxmem

 lda #FinalDisk!1
 sta develment

 jsr initgame

 ldx #0
 txa
:loop sta $0,x
 inx
 bne :loop

 sta ALTZPoff
 rts

*-------------------------------
*
*  Start a game
*
*  In: A = level # (0 for demo, 1 for new game, >1 for
*      resumed game)
*
*-------------------------------
StartGame
 sta level
 sta NextLevel

 cmp #1
 bne :notfirst
 lda #s_Danger
 ldx #25
 jsr cuesong ;Cue "Danger" theme if level 1
:notfirst

 lda #initmaxstr
 sta origstrength ;set initial strength

 jmp initgame

*-------------------------------
*
*  Resume saved game
*
*-------------------------------
ResumeGame
 do DemoDisk
 rts
 else

 jsr flipdisk ;Ask player to flip disk
 lda #POPside2
 sta BBundID ;& expect side 2 from now on

:cont jsr loadgame ;Load saved-game info from disk

 lda SavLevel ;Has a game been saved?
 bpl :ok ;Yes

* No game saved--start new game instead

 jsr flipdisk
 lda #POPside1
 sta BBundID

 lda #1
 sta level
 sta NextLevel
 jmp RESTART

* Restore strength & timer

:ok lda SavStrength
 sta origstrength

 lda SavTimer+1
 sta FrameCount+1
 lda SavTimer
 sta FrameCount

 lda SavNextMsg
 sta NextTimeMsg

* & resume from beginning of level

 lda #1
 sta timerequest ;show time remaining
 lda #$80
 sta yellowflag ;pass copy prot. test
 lda SavLevel
 sta level
 sta NextLevel
 jmp RESTART

 fin

*-------------------------------
*
* Initialize vars before starting game
*
*-------------------------------
initgame
 lda #0
 sta blackflag
 sta redrawflg
 sta inmenu
 sta inbuilder
 sta recheck0
 sta SINGSTEP
 sta ManCtrl
 sta vibes
 sta invert
 sta milestone
 sta timerequest
 sta FrameCount
 sta FrameCount+1
 sta NextTimeMsg

 lda #$ff
 sta MinLeft
 sta SecLeft

 lda #1 ;no delay
 sta SPEED
 rts

*/
//-------------------------------
//
//  R E S T A R T
//
//  Restart current level
//
//-------------------------------
RESTART()
    // load blueprint & image sets
    LOADLEVELX()
    // TODO setinitials, initialguards (set initial states as specified in blueprint)
    // Zero a lot of vars & tables
    VisScrn = 0
    exitopen = 0
    lightning = 0
    mergetimer = 0
    numtrans = 0
    nummob = 0
    EnemyAlert = 0
    createshad = 0
    stunned = 0
    heroic = 0
    ChgKidStr = 0
    // no opponent
    OppStrength = 0
    msgtimer = 0
    ZEROSOUND()
    ZEROPEELS()
    // initialize collision detection buffers
    initCDbuf()
    INITINPUT()
    gotsword = 1
    cutorder = -1
    // default opponent is guard
    ShadID = 2
    ShadNone = 1
    STARTKID()
    // Start Level 1 w/o sword
    tmp0 = level == 1
    tmp0 ? gotsword = 0
    // TODO level message, entrance slams shut
    // Generate & display first frame
    FirstFrame()
    : MainLoop()
end

//-------------------------------
//
//  Main loop
//
//-------------------------------
MainLoop()
    RND()
    ChgKidStr = 0
    ChgOppStr = 0
    // Strobe kbd & jstk
    STROBE()
    // PORT: Ctrl-A (restart level), Ctrl-R (attract, TODO GOATTRACT: restarts the level too)
    tmp0 = keys.request != 0
    tmp0 ? : MainLoop.request()
    // TODO demokeys
    misctimers()
    // Determine what next frame should look like
    NextFrame()
    // Draw next frame & show it
    FrameAdv()
    env.update()
    FrameCount += 1
    // TODO playback (Play sounds)
    // & zero sound table
    ZEROSOUND()
    // Play music
    songcues()
    // TODO continue until we change levels (LoadNextLevel)
    : MainLoop()
end

MainLoop.request()
    keys.request = 0
    : RESTART()
end
/*

*-------------------------------
*
* Load next level
*
* In: NextLevel = # of next level
*     level = # of current level
*
* Out: level = NextLevel
*
*-------------------------------
LoadNextLevel
 lda NextLevel
 cmp #14
 beq LoadNext1
 lda #1
 sta timerequest ;show time remaining

LoadNext1
 lda MaxKidStr
 sta origstrength ;save new strength level
 lda #0
 sta milestone

 do EditorDisk
 lda level
 sta NextLevel
 jmp RESTART
 fin

* NextLevel must be in range 1 - LastSideB

 lda NextLevel
 cmp #LastSideB+1
 bcs :illegal
 cmp #1
 bcs :2
:illegal lda level ;Illegal value--restart current level
 sta NextLevel
 jmp RESTART

* Load from correct side of disk

:2 ldx #POPside2
 cmp #FirstSideB
 bcs :1
 ldx #POPside1
:1 cpx BBundID ;do we need to flip disk?
 beq :ok ;no
 stx BBundID ;yes
 jsr flipdisk

:ok lda NextLevel
 sta level ;set new level
 cmp #2
 beq :cut1
 cmp #4
 beq :cut2
 cmp #6
 beq :cut3
 cmp #8
 beq :cut8
 cmp #9
 beq :cut4
 cmp #12
 beq :cut5 ;Princess cuts before certain levels

:cont jmp RESTART ;Start new level

* Princess cuts before certain levels

:cut1 lda #1
]pcut pha
:repeat jsr cutprincess ;cut to princess's room...
 jsr setrecheck0
 jsr recheckyel ;if wrong-disk error, recheck track 0
 bne :repeat ;& repeat
 pla
 jsr playcut ;& play cut #1
 jmp :cont

:cut2 lda #2
 bne ]pcut
:cut3 lda #3
 bne ]pcut
:cut4 lda #4
 bne ]pcut
:cut5 lda #5
 bne ]pcut
:cut8 lda #8
 bne ]pcut

*/
//-------------------------------
//
//  N E X T   F R A M E
//
//  Determine what next frame should look like
//
//  In: All data reflects last (currently displayed) frame.
//
//-------------------------------
NextFrame()
    // Update all MOBs (falling floors)
    ANIMMOBS()
    // Animate transitional objects
    ANIMTRANS()
    // TODO bonesrise, checkalert
    // Update kid
    DoKid()
    // TODO DoShad, checkstrike, checkstab, addsfx, chgmeters
    // Has kid moved offscreen?
    CUTCHECK()
    // If so, prepare to cut to new screen
    PrepCut()
    // TODO cutguard, level 0/6/12 specials, keeptime, showtime, time's up
    :
end

//-------------------------------
//
//  F R A M E   A D V A N C E
//
//  Draw new frame & show it
//
//-------------------------------
FrameAdv()
    // set by PrepCut
    tmp0 = cutplan != 0
    tmp0 ? : DoCleanCut()
    // Update current screen... (PORT: no page flip)
    : DoFast()
end

//-------------------------------
//
//  F I R S T   F R A M E
//
//  Generate & display first frame
//
//-------------------------------
FirstFrame()
    cutscrn = KidScrn
    PrepCut()
    : DoCleanCut()
end

//-------------------------------
//
//  D O   K I D
//
//  Update kid
//
//-------------------------------
DoKid()
    // Load kid as character (w/opponent)
    LOADKIDWOP()
    rereadblocks()
    // TODO unholy (If shadowman dies, kid dies)
    // Detect & act on commands from player
    ctrlplayer()
    // TODO invert (screen flips back rightside up when you're dead)
    wtlessflash()
    // Skip all this if kid is on null screen:
    tmp0 = CharScrn == 0
    tmp0 ? : SAVEKID()
    // Get next frame from sequence table
    ANIMCHAR()
    // Adjust Y-velocity, add falling velocity
    GRAVITY()
    ADDFALL()
    SETUPCHAR()
    rereadblocks()
    GETEDGES()
    // TODO firstguard (Check for collision w/guard)
    // Check for collisions w/vertical barriers
    CHECKBARR()
    // React to collisions detected above
    COLLISIONS()
    // Knocked to side by closing gate?
    CHECKGATE()
    // Is there floor underfoot?  If not, fall
    CHECKFLOOR()
    // Is kid stepping on a pressure plate?
    // If so, add pressplate (& whatever it triggers) to trans list.
    CHECKPRESS()
    // Trigger spikes?
    CHECKSPIKES()
    // impaled by spikes?
    CHECKIMPALE()
    // sliced by slicer?
    CHECKSLICE()
    // shake loose floors
    shakeloose()
    // Save all changes to char data
    : SAVEKID()
end
/*

*-------------------------------
*
*  D O   S H A D
*
*  Update shadowman (or other opponent)
*
*-------------------------------
DoShad
 lda ShadFace
 cmp #86 ;PORT: 86 = no character (exists m2)
 beq ]rts ;"no character" code

 jsr LoadShadwOp
 jsr rereadblocks

 jsr unholy

 jsr ShadCtrl ;Opponent control module

 lda CharScrn
 cmp VisScrn
 bne :os

 jsr animchar

 lda CharX
 cmp #ScrnLeft-14
 bcc :os
 cmp #ScrnRight+14
 bcs :os ;Skip all this if char is offscreen

 jsr gravity
 jsr addfall

 jsr setupchar
 jsr rereadblocks
 jsr getedges

 jsr enemycoll

 jsr  checkfloor
 jsr  checkpress
 jsr checkspikes
 jsr checkimpale
  jsr checkslice2

:os jmp SaveShad

*/
//-------------------------------
//
//  Add all visible characters to object table
//
//-------------------------------
addchars()
    // TODO reflection, shadowman
    addchars.kid()
    // TODO checkmeters
    :
end

// Draw kid
addchars.kid()
    tmp0 = KidScrn == 0
    tmp0 ? :
    tmp0 = KidScrn != VisScrn
    tmp0 ? :
    // Add kid to obj table
    setupkid()
    // TODO setupcomix (impact star), setupsword
    :
end

//-------------------------------
//
//  S E T   U P   K I D
//
//  Add kid to object table
//  Crop edges, index char, mark fredbuf/floorbuf
//
//-------------------------------
setupkid()
    LOADKID()
    rereadblocks()
    // TODO delay loop if CharPosn = 0
    SETUPCHAR()
    UNEVENFLOOR()
    GETEDGES()
    INDEXCHAR()
    QUICKFG()
    QUICKFLOOR()
    CROPCHAR()
    // add kid to obj table
    : ADDKIDOBJ()
end
/*

*-------------------------------
*
*  S E T   U P   S H A D
*
*  Add shadowman to obj table
*
*-------------------------------
setupshad
 jsr LoadShad
 jsr rereadblocks

 jsr setupchar
 jsr unevenfloor

 jsr getedges
 jsr indexchar
 jsr quickfg
 jsr quickfloor
 jsr cropchar

 lda CharID
 cmp #1 ;Shadowman?
 bne :1 ;no
 lda level
 cmp #mirlevel
 bne :2
 lda CharScrn
 cmp #mirscrn
 bne :2
 lda #mirx ;Clip shadman at L as he jumps out of mirror
 asl
 asl
 clc
 adc #1
 sta FCharCL
:2 jmp addshadobj

:1 jmp addguardobj

*/
//-------------------------------
//
//  Cut to new screen
//
//  DoCleanCut: Show frame only when complete
//  PORT: one screen: the background is drawn, then the characters, shown at the next env.update
//
//-------------------------------
DoCleanCut()
    drawbg()
    // add chars
    : DoFast()
end

//-------------------------------
//
//  D R A W   B G
//
//  Clear screen & draw background
//
//-------------------------------
drawbg()
    cutplan = 0
    // min # of frames between cuts
    CUTTIMER = 2
    // draw b.g. w/o chars
    DoSure()
    // TODO markmeters
    :
end

//-------------------------------
//
//  D O   S U R E
//
//  Clear screen and redraw entire b.g. from scratch
//
//-------------------------------
DoSure()
    SCRNUM = VisScrn
    // zero image lists
    ZEROLSTS()
    // Assemble image lists
    SURE()
    // Zero peel buffers and redraw buffers (for next DoFast call)
    ZEROPEELS()
    ZERORED()
    // Dump contents of image lists to screen
    : DRAWALL()
end

//-------------------------------
//
//  D O  F A S T
//
//  Do a fast screen update
//  (Redraw objects and as little of b.g. as possible)
//
//-------------------------------
DoFast()
    // zero image lists
    ZEROLSTS()
    SCRNUM = VisScrn
    objCount = 0
    // Add MOBS to object list
    ADDMOBS()
    // Add characters to object list (incl. strength meters)
    addchars()
    // Assemble image lists (including objects from obj list and necessary portions of bg)
    FAST()
    // TODO dispmsg (Superimpose message)
    // Dump contents of image lists to screen
    : DRAWALL()
end
/*

*-------------------------------
*
*  Lightning flashes
*
*-------------------------------
flashon
 lda lightning
 beq :1
 lda lightcolor
 bne :2
:1 lda ChgKidStr
 bpl ]rts
 lda #$11 ;Flash red if kid's been hurt
:2 jmp doflashon

flashoff
 lda lightning
 beq :1
 dec lightning
 bpl :2

:1 lda ChgKidStr
 bpl ]rts
:2 jmp doflashoff

*/
//-------------------------------
//
//  Initialize collision detection buffers
//
//-------------------------------
initCDbuf()
    // PORT: the original's $ff = no data
    block(10, 0, 1, copy, SNlastframe[]:m2, 1)
    block(10, 0, 1, copy, SNthisframe[]:m2, 1)
    block(10, 0, 1, copy, SNbelow[]:m2, 1)
    block(10, 0, 1, copy, SNabove[]:m2, 1)
    BlockYlast = -1
    :
end
//-------------------------------
//
//  Prepare to cut to new screen
//
//-------------------------------
PrepCut()
    // never cut to screen 0
    tmp0 = cutscrn == 0
    tmp0 ? :
    // If cutscrn = VisScrn, we don't need to cut
    tmp0 = cutscrn == VisScrn
    tmp0 ? :
    VisScrn = cutscrn
    // TODO Level 14, screen 5 is princess's room--you win! (YouWin)
    cutplan = 1
    // Get neighboring screen #s
    GETSCRNS()
    LOADKID()
    ADDSLICERS()
    ADDTORCHES()
    // Activate slicers, torches, etc.
    CRUMBLE()
    // TODO addguard (Add guard (if any))
    :
end

/*

*-------------------------------
*
*  Time's up--you lose
*
*-------------------------------
YouLose
 jsr cutprincess ;cut to princess's room...
 lda #6
 jsr playcut ;& play cut #6

 jmp GOATTRACT ;go to title sequence

*-------------------------------
*
*  You win
*
*-------------------------------
YouWin jsr cutprincess
 lda #7
 jsr playcut ;Play cut #7
 jmp epilog ;Play epilog (& hang)

*/
//-------------------------------
//
//  Control player
//
//  In/out: Char vars
//
//-------------------------------
ctrlplayer()
    // If char is on screen 0, kill him off
    kill0()
    // Control player
    PLAYERCTRL()
    // If char is still alive, return
    CharAlive ? :
    // When player dies, CharLife is set to 0.
    // Inc CharLife until = #deadenough; then put up message
    static.posn = CharPosn
    cold()
    // wait till char has stopped moving
    static.ok ? : ctrlplayer.dead()
    :
end

ctrlplayer.dead()
    // cue death music
    tmp0 = CharLife == 0
    tmp0 ? deathsong()
    tmp0 = CharLife >= deadenough
    tmp0 ? : ctrlplayer.deadenough()
    CharLife += 1
    :
end

ctrlplayer.deadenough()
    // Your death ends demo
    tmp0 = level == 0
    tmp0 ? : ctrlplayer.gameover()
    // wait for song to finish before putting up msg
    tmp0 = SongCue != 0
    tmp0 ? :
    // TODO if you die with time = 0, you lose (YouLose, keeptime)
    // Otherwise: "Press Button to Continue"
    tmp0 = message != ContMsg
    tmp1 = msgtimer == 0
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? ctrlplayer.contmsg()
    // End game when msgtimer = 1
    tmp0 = msgtimer == 1
    tmp0 ? : ctrlplayer.gameover()
    // Button press restarts level
    BTN0 ? : RESTART()
    :
end

// Put up continue message
ctrlplayer.contmsg()
    message = ContMsg
    msgtimer = 255
    :
end

// TODO GOATTRACT (title sequence); restarts the level for now
ctrlplayer.gameover()
    : RESTART()
end
//-------------------------------
//
// Play death song
//
//-------------------------------
deathsong()
    // if opponent was shadowman
    tmp0 = ShadID == 1
    tmp0 ? : deathsong.shad()
    // was kid engaged in battle at time of death? yes--"heroic death" music
    tmp0 = heroic != 0
    tmp0 ? : deathsong.heroic()
    // no--"accidental death" music
    cuesong.song = s_Accid
    : deathsong.cue()
end

deathsong.shad()
    cuesong.song = s_Shadow
    : deathsong.cue()
end

deathsong.heroic()
    cuesong.song = s_Heroic
    : deathsong.cue()
end

deathsong.cue()
    cuesong.count = 255
    : CUESONG()
end
//-------------------------------
//
// If char is on screen 0, kill him off
//
//-------------------------------
kill0()
    CharAlive ? : kill0.alive()
    :
end

kill0.alive()
    tmp0 = CharScrn != 0
    tmp0 ? :
    addsound.n = Splat
    ADDSOUND()
    decstr.n = 100
    DECSTR()
    msgtimer = 0
    CharAlive = 0
    CharLife = 0
    CharPosn = 185
    :
end
/*

*-------------------------------
*
* Go to attract mode
*
*-------------------------------
GOATTRACT
 do DemoDisk
 else

 lda BBundID
 cmp #POPside1 ;does he need to flip disk?
 beq :ok ;no

 do ThreeFive
 else
 lda BGset1
 bpl :flip
 ldx #4
 jsr LoadLevelX ;get "FLIP DISK" msg into memory
 fin

:flip jsr flipdisk ;ask him to flip disk

 fin

 lda #POPside1
 sta BBundID

:ok jmp attractmode

*/
//-------------------------------
//
// Shake loose floors
//
//-------------------------------
shakeloose()
    tmp0 = jarabove < 0
    tmp0 ? : shakeloose.below()
    tmp0 = jarabove != 0
    tmp0 ? : shakeloose.above()
    :
end

shakeloose.below()
    jarabove = 0
    shakem.y = CharBlockY
    // shake every loose floorboard on level
    : SHAKEM()
end

shakeloose.above()
    jarabove = 0
    shakem.y = CharBlockY + -1
    : SHAKEM()
end
/*

*-------------------------------
*
* If strength meters have changed, mark affected
* blocks for redraw
*
*-------------------------------
checkmeters
 lda ChgKidStr
 beq :1
 jsr MarkKidMeter

:1 lda ChgOppStr
 beq ]rts
 jmp MarkOppMeter

*-------------------------------
*
* Change strength meters as specified
*
*-------------------------------
chgmeters
 lda level
 cmp #12
 bne :cont
 lda OpID
 ora CharID
 cmp #1 ;kid vs. shadowman?
 bne :cont
 ;yes
 lda ChgKidStr
 bpl :1
 sta ChgOppStr
 bne :cont

:1 lda ChgOppStr
 bpl :cont
 sta ChgKidStr

* Kid's meter

:cont lda KidStrength
 clc
 adc ChgKidStr

 cmp MaxKidStr
 beq :ok1
 bcs :opp

:ok1 sta KidStrength

* Opponent's meter

:opp lda OppStrength
 clc
 adc ChgOppStr

 cmp MaxOppStr
 beq :ok2
 bcs ]rts

:ok2 sta OppStrength
]rts rts

*-------------------------------
*
* Slam player's entrance shut (add it to trans list)
*
*-------------------------------
entrance
 lda KidScrn
 jsr calcblue

 ldy #29

:loop lda (BlueType),y
 and #idmask ;PORT: objid
 cmp #exit
 bne :cont ;find player's entrance

 lda KidScrn
 jmp closeexit ;& return

:cont dey
 bpl :loop

]rts rts

*/
//-------------------------------
//
// Play song cues
//
//-------------------------------
songcues()
    tmp0 = SongCue == 0
    tmp0 ? :
    // no music in demo
    tmp0 = level == 0
    tmp0 ? :
    tmp0 = SongCount != 0
    tmp0 ? : songcues.cont()
    // when SongCount reaches 0, forget it
    SongCue = 0
    :
end

songcues.cont()
    SongCount -= 1
    // Play only one song once kid has reached stairs
    tmp0 = KidPosn == 0
    tmp1 = NextLevel == level
    tmp0:m2 *= tmp1:m2
    tmp0 ? :
    static.posn = KidPosn
    static()
    static.ok ? : songcues.kid()
    :
end

songcues.kid()
    ShadNone ? : songcues.ok()
    tmp0 = ShadScrn != VisScrn
    tmp0 ? : songcues.ok()
    static.posn = ShadPosn
    static()
    static.ok ? : songcues.ok()
    :
end

songcues.ok()
    // (set by animtrans if there are any slicers or other fast-moving objects
    // that it wouldn't look good to freeze)
    tmp0 = trobcount != 0
    tmp0 ? :
    tmp0 = nummob != 0
    tmp0 ? :
    // wait for no MOBs and no lightning
    tmp0 = lightning != 0
    tmp0 ? :
    tmp0 = mergetimer > 0
    tmp0 ? :
    tmp0 = mergetimer < 0
    tmp0 ? : songcues.play()
    // & no impact stars
    tmp0 = ChgKidStr != 0
    tmp1 = ChgOppStr != 0
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? :
    : songcues.play()
end

// TODO minimal animation (listtorches, burn) while the song plays (minit, mplay), clearjoy
// PORT: until music exists, the song ends at once
songcues.play()
    SongCue = 0
    :
end
/*

*-------------------------------
*
* Add additional sound fx
*
*-------------------------------
addsfx
 lda #167 ;blocked strike
 cmp KidPosn ;if char is striking...
 bne :1
 lda #SwordClash1
 bne :clash
:1 cmp ShadPosn
 bne :2
 lda #SwordClash2
:clash jmp addsound
:2
]rts rts

*-------------------------------
*
* Display message ("Press button to continue" or "Level #"
* or "# minutes left")
*
*-------------------------------
dispmsg
 lda msgtimer
 beq ]rts
 dec msgtimer

 lda KidLife
 bmi :alive

* Kid is dead -- message is "Press button to continue"

 lda msgtimer
 cmp #contoff
 bcc ]rts

 cmp #contflash
 bcs :steady

 and #7
 cmp #3
 bcs ]rts
 cmp #2
 bne :steady

 lda soundon
 bne :2
 jsr gtone ;if sound off
:2 lda #FlashMsg
 jsr addsound

:steady jmp continuemsg ;Kid is dead--superimpose continue msg

* Kid is alive -- message is "Level #" or "# Minutes"

:alive lda msgtimer
 cmp #leveltimer-2
 bcs ]rts

 lda message
 cmp #LevelMsg
 bne :1
 jmp printlevel

:1 cmp #TimeMsg
 bne ]rts
 jmp timeleftmsg

*-------------------------------
*
* Display "Turn disk over" and wait for button press
*
*-------------------------------
flipdisk
 do ThreeFive
 lda #1
 sta purpleflag ;pass copy-protect! PORT: copy protection, dropped
 rts
 fin

 do DemoDisk
 jmp GOATTRACT
 else

* 1st copy protection check

* PORT: copy protection, dropped
 lda redherring
 eor redherring2
 cmp #POPside1 ;passed 1st check?
 beq :1
 lda #POPside1
 sta BBundID
  jmp attractmode

* Passed copy protection--continue

:1 lda #" "
 jsr lrcls

 jsr zerolsts
 jsr zeropeels
 lda #1
 sta genCLS

 jsr flipdiskmsg

 jsr drawall

 jsr vblank
 jsr PageFlip

 lda $c010 ;clr kbd strobe
:loop
 lda $c061
 ora $c062
 ora $c000
 bpl :loop

 fin

* Flip to clr text scrn

showtext jsr vblank
 lda PAGE2off
 lda TEXTon
]rts rts

*/
//-------------------------------
//
// Is char static (standing still or dead)?
//
// In: static.posn = frame #
// Out: static.ok
//
//-------------------------------
static()
    static.ok = 1
    tmp0 = static.posn == 0
    tmp0 ? :
    // stand
    tmp0 = static.posn == 15
    tmp0 ? :
    // brandish sword
    tmp0 = static.posn == 229
    tmp0 ? :
    // crouching
    tmp0 = static.posn == 109
    tmp0 ? :
    // en garde
    tmp0 = static.posn == 171
    tmp0 ? :
    // alert stand (for gd.)
    tmp0 = static.posn == 166
    tmp0 ? :
    : cold()
end

// Is char dead (no longer moving)? Same in and out
cold()
    static.ok = 1
    // dead
    tmp0 = static.posn == 185
    tmp0 ? :
    // impaled
    tmp0 = static.posn == 177
    tmp0 ? :
    // halves
    tmp0 = static.posn == 178
    tmp0 ? :
    static.ok = 0
    :
end
/*

*-------------------------------
*
* Clear all jstk flags
*
*-------------------------------
clearjoy
 jsr LoadSelect
 lda #0
 sta clrF
 sta clrB
 sta clrU
 sta clrD
 jmp SaveSelect

*/
//-------------------------------
//
// Misc. timers
//
//-------------------------------
misctimers()
    tmp0 = mergetimer > 0
    tmp0 ? misctimers.merge()
    // TODO level 8: When you've spent a certain amount of time on
    // screen 16 once exit is open, mouse rescues you (mouserescue)
    :
end

misctimers.merge()
    mergetimer -= 1
    // goes from 1 to -1
    tmp0 = mergetimer == 0
    tmp0 ? mergetimer = -1
    :
end

//-------------------------------
//
//  Screen flashes towards end of weightlessness period
//
//-------------------------------
wtlessflash()
    tmp0 = weightless == 0
    tmp0 ? :
    weightless -= 1
    // TODO vibes (Screen flashes as weightlessness ends)
    :
end
/*

*-------------------------------
* yellow copy protection
* (call right before 1st princess cut)
* In: A = next level
*-------------------------------
yellowcheck
 cmp #2
 bne ]rts
 jsr showtext
 ldx #10
 jmp yellow ;in gamebg
 ;sets yellowflag ($7c) hibit

*-------------------------------
*
*  Temp development patch for screen redraw
*  (also used for invert Y)
*
*-------------------------------
develpatch
 do 0
 lda blackflag ;blackout?
 beq :1
 lda #1
 sta genCLS
 fin

:1 lda redrawflg ;forced redraw?
 beq ]rts
 dec redrawflg

 jsr markmeters
 jmp sure

*-------------------------------
 lst
 ds 1
 usr $a9,4,$a00,*-org
 lst off
*/
