// subs
subs.locals[6:i]
end
tempstate := subs.locals[2]:i
addtorches.y := subs.locals[3]:i
addslicers.y := subs.locals[3]:i
addslicers.end := subs.locals[4]:i
removeobj.potion := subs.locals[5]:i    // -1 = sword

mirscrn := 4
mirx := 4
miry := 0                               // also in topctrl, auto

/*
* subs
DemoDisk = 0
EditorDisk = 0
CheckTimer = 0
org = $e000
 tr on
 lst off
*-------------------------------
*
*   S  U  B  S
*
*-------------------------------
 org org

 jmp ADDTORCHES
 jmp DOFLASHON
 jmp PAGEFLIP
 jmp DEMO
 jmp SHOWTIME

 jmp DOFLASHOFF
 jmp LRCLSE
 jmp potioneffect
 jmp checkalert
 jmp reflection

 jmp ADDSLICERS
 jmp PAUSE
 jmp bonesrise
 jmp DEADENEMY
 jmp PLAYCUT

 jmp ADDLOWERSOUND
 jmp REMOVEOBJ
 jmp ADDFALL
 jmp SETINITIALS
 jmp STARTKID

 jmp STARTKID1
 jmp GRAVITY
 jmp INITIALGUARDS
 jmp MIRAPPEAR
 jmp CRUMBLE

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


POPside1 = $a9
POPside2 = $ad

* Message #s

LevelMsg = 1
ContMsg = 2
TimeMsg = 3

timemsgtimer = 20


*-------------------------------
 do CheckTimer
min = 180
 else
min = 1090 ;# frames per "minute"
 fin ;actual frame rate approx. 11 fps)

sec = min/60
t = 60 ;game time limit

*-------------------------------
ALTZPon = $c009
ALTZPoff = $c008
RAMWRTaux = $c005
RAMWRTmain = $c004
RAMRDaux = $c003
RAMRDmain = $c002

*-------------------------------
SceneCount ds 2

*-------------------------------
* Level 13 only:  When you enter, trigger loose floors on
* screen above
*-------------------------------
]rts rts

*/
//-------------------------------
// Level 13 only:  When you enter, trigger loose floors on
// screen above
//-------------------------------
CRUMBLE()
    tmp0 = level != 13
    tmp0 ? :
    tmp0 = VisScrn == 23
    tmp0 ? : CRUMBLE.l1()
    tmp0 = VisScrn != 16
    tmp0 ? :
    : CRUMBLE.l1()
end

// Trigger blocks 2-7 on bottom row of scrn above
CRUMBLE.l1()
    tempscrn = scrnAbove
    tempblocky = 2
    tempblockx = 7
    : CRUMBLE.loop()
end

CRUMBLE.loop()
    CRUMBLE.trigloose()
    tempblockx -= 1
    tmp0 = tempblockx >= 2
    tmp0 ? : CRUMBLE.loop()
    :
end

CRUMBLE.trigloose()
    RDBLOCK1()
    tmp0 = rdblock.id != loose
    tmp0 ? :
    // initial state -(rnd & 15) as a byte
    RND()
    breakloose1.state = rnd.v % 16
    breakloose1.flag = 0
    tmp0 = breakloose1.state != 0
    tmp0 ? : CRUMBLE.wiggle()
    : BREAKLOOSE1()
end

CRUMBLE.wiggle()
    breakloose1.state = 128 - breakloose1.state
    breakloose1.flag = 1
    : BREAKLOOSE1()
end

//-------------------------------
// Add all flasks & torches on VisScrn to trans list
// & swords
//-------------------------------
ADDTORCHES()
    CALCBLUE.scrn = VisScrn
    CALCBLUE()
    addtorches.y = 29
    : ADDTORCHES.loop()
end

ADDTORCHES.loop()
    bluey = addtorches.y
    trigtorch.scrn = VisScrn
    tmp0 = BLUETYPE[blue + bluey]:i == torch
    tmp0 ? TRIGTORCH()
    tmp0 = BLUETYPE[blue + bluey]:i == flask
    tmp0 ? TRIGFLASK()
    tmp0 = BLUETYPE[blue + bluey]:i == sword
    tmp0 ? TRIGSWORD()
    addtorches.y -= 1
    tmp0 = addtorches.y >= 0
    tmp0 ? : ADDTORCHES.loop()
    :
end
/*

*-------------------------------
*
* In: A = length of pause (1-256)
*
*-------------------------------
PAUSE
:outer pha
 ldx #0
:loop dex
 bne :loop
 pla
 sec
 sbc #1
 bne :outer
]rts rts

*-------------------------------
*
*  F L A S H
*
*  Has a traumatic incident occured this frame?
*  If so, do lightning flash
*
*-------------------------------
DOFLASHON
 jsr lrclse

 jsr vblank

 lda $c054
 lda $c056 ;show lores
 rts

*-------------------------------
DOFLASHOFF
 jsr vblank

 lda PAGE
 bne :1

 lda $c055
:1 lda $c057 ;show hires

 rts

*-------------------------------
*
* Clear lo-res screen only if we need to
*
* In: A = byte value
*
*------------------------------
LRCLSE
 cmp scrncolor ;last scrncolor
 beq ]rts

 jmp lrcls

*/
//-------------------------------
// Add all slicers on CharBlockY to trans list
//-------------------------------
// # frames out of sync
slicersync := 3

ADDSLICERS()
    tempstate = slicetimer
    CALCBLUE.scrn = CharScrn
    CALCBLUE()
    tmp0 = CharBlockY < 0
    tmp0 ? :
    tmp0 = CharBlockY >= 3
    tmp0 ? :
    addslicers.y = CharBlockY * 10
    addslicers.end = addslicers.y + 10
    : ADDSLICERS.loop()
end

ADDSLICERS.loop()
    bluey = addslicers.y
    tmp0 = BLUETYPE[blue + bluey]:i == slicer
    tmp0 ? ADDSLICERS.check()
    addslicers.y += 1
    tmp0 = addslicers.y < addslicers.end
    tmp0 ? : ADDSLICERS.loop()
    :
end

ADDSLICERS.check()
    tmp0 = BLUESPEC[blue + bluey]:i == 0
    tmp0 ? : ADDSLICERS.ok()
    // in mid-slice--leave it alone
    tmp0 = BLUESPEC[blue + bluey]:i < slicerRet
    tmp0 ? :
    : ADDSLICERS.ok()
end

ADDSLICERS.ok()
    // keep the flag
    trigslicer.flag = BLUESPEC[blue + bluey]:m2
    trigslicer.state = tempstate
    // trigger slicer
    TRIGSLICER()
    : getnextstate()
end

getnextstate()
    tempstate -= slicersync
    tmp0 = tempstate >= slicerRet
    tmp0 ? :
    // slicetimer+1-slicerRet
    tempstate += 10
    :
end
/*

*-------------------------------
*
*  Special animation lists for princess's room
*
*-------------------------------
ptorchx db 13,25,-1
ptorchoff db 0,6
ptorchy db 113,113
ptorchstate db 1,6
ptorchcount ds 1
psandcount ds 1
pstarcount ds 4

*-------------------------------
*
*  Burn torches (Princess's room)
*
*-------------------------------
pburn
 ldx ptorchcount ;last torch burned
 inx
 lda ptorchx,x
 bpl :ok
 ldx #0
:ok stx ptorchcount
 lda ptorchx,x
 sta XCO
 lda ptorchoff,x
 sta OFFSET
 lda ptorchy,x
 sta YCO
 lda ptorchstate,x
 jsr getflameframe
 sta ptorchstate,x
 tax
 jsr psetupflame
 jmp lay  ;<---DIRECT HIRES CALL

*-------------------------------
*
* Flow sand
*
*-------------------------------
pflow
 ldx psandcount
 bmi ]rts ;no hourglass yet
 inx
 cpx #3
 bcc :ok
 ldx #0
:ok stx psandcount
 ldy GlassState
 jmp flow ;<---Contains direct hires call

*-------------------------------
*
* Twinkle stars
*
*-------------------------------
pstars
 ldx #3
:loop lda pstarcount,x
 beq :ok
 dec pstarcount,x
 bne :ok
 txa
 pha
 jsr twinkle ;turn it off
 pla
 tax
:ok dex
 bpl :loop

* New twinkle?

 jsr rnd
 cmp #10
 bcs ]rts
 jsr rnd
 and #3
 clc
 adc #5 ;A = rnd length of twinkle (5-8)
 pha
 jsr rnd
 jsr rnd
 and #3
 tax ;X = rnd star # (0-3)
 pla
 sta pstarcount,x
 jmp twinkle ;<---Contains direct hires call

*-------------------------------
*
*  P A G E F L I P
*
*-------------------------------
* PORT: page flipping dropped (one screen, presented by env.update)
PAGEFLIP
 jsr normspeed ;IIGS
 lda PAGE
 bne :1

 lda #$20
 sta PAGE
 lda $C054 ;show page 1

:3 lda $C057 ;hires on
 lda $C050 ;text off
 lda vibes
 beq :rts
 lda $c05e
]rts rts
:rts lda $c05f
 rts

:1 lda #0
 sta PAGE
 lda $C055 ;show page 2
 jmp :3

*-------------------------------
*
*  Play pre-recorded "princess" scenes
*
*  In: A = scene #
*
*-------------------------------
AddrL db #PlayCut0,#PlayCut1,#PlayCut2,#PlayCut3
 db #PlayCut4,#PlayCut5,#PlayCut6,#PlayCut7
 db #PlayCut8
AddrH db #>PlayCut0,#>PlayCut1,#>PlayCut2,#>PlayCut3
 db #>PlayCut4,#>PlayCut5,#>PlayCut6,#>PlayCut7
 db #>PlayCut8

PLAYCUT
 pha
 jsr initit
 pla
 tax

 do 0 ;temp
 jmp PlayCut4
 fin

 lda AddrL,x
 sta :sm+1
 lda AddrH,x
 sta :sm+2
:sm jsr $FFFF ;self-mod

 lda #1
 sta SPEED
]rts rts

*-------------------------------
 do DemoDisk
PlayCut8
PlayCut4
PlayCut7
 brk
 else
*-------------------------------
* Cut #8: Princess sends out mouse
*-------------------------------
PlayCut8
 jsr getglass
 jsr addglass

 jsr startP8
 jsr SaveShad
 jsr startM8
 jsr SaveKid

 lda #20
 jsr play

 lda #Mleave
 jsr mjumpseq
 lda #20
 jsr play

 lda #Prise
 jsr pjumpseq

 lda #20
 jsr play

 lda #0
 sta KidPosn ;mouse disappears
 ldx #50
 lda #s_Heartbeat
 jmp PlaySongX

*-------------------------------
* Cut #4: Mouse returns to princess
*-------------------------------
PlayCut4
 jsr getglass
 jsr addglass

 jsr startP4
 jsr SaveShad
 jsr startM4
 jsr SaveKid
 lda #5
 jsr play

 lda #Pcrouch
 jsr pjumpseq
 lda #9
 jsr play

 lda #Mraise
 jsr mjumpseq

 lda #58
 jmp play

*-------------------------------
* Happy ending
*-------------------------------
PlayCut7
 lda #8
 sta SPEED

 lda #1
 sta soundon
 sta musicon ;they must listen!!

 jsr startP7
 jsr SaveShad
 lda #8
 jsr play

 jsr startK7
 jsr SaveKid
 lda #8
 jsr play

 lda #Pembrace
 jsr pjumpseq
 lda #5
 jsr play

 lda #runstop
 jsr vjumpseq
 lda #2
 jsr play

 lda #0
 sta KidPosn ;kid disappears on frame 8 of embrace

 lda #9
 jsr play

 lda  #s_Embrace
 jsr  PlaySong

 jsr startM7
 jsr SaveKid ;mouse runs in

 lda #12
 jsr play

 lda #Mclimb
 jsr mjumpseq

 lda #30
 jmp play

 fin

*-------------------------------
* Tragic ending
*-------------------------------
PlayCut6
 lda #22
 sta SPEED
 ldx #8 ;empty hourglass
 jsr addglass
 lda #2
 jsr play
 lda #s_Tragic
 jsr PlaySong
 lda #100
 jmp play

*-------------------------------
* Princess cut #5
*-------------------------------
PlayCut5
 jsr getglass
 cpx #7
 bcs Ominous ;sand is almost out--go for it
 jmp PlayCut1

Ominous
 jsr getglass
 jsr addglass

 jsr startP5
 jsr SaveShad

 lda #2
 jsr play

 ldx #50
 lda #s_Heartbeat
 jsr PlaySongX

 lda #Palert
 jsr pjumpseq ;princess hears something...
 lda #12
 jsr play

 ldx #20
 lda #s_Danger
 jmp PlaySongX

*-------------------------------
* Princess cut #2 (lying down)
*-------------------------------
PlayCut2
 jsr getglass
 jsr addglass

 jsr startP2
 jsr SaveShad

 lda #2
 jsr play

 ldx #50
 lda #s_Heartbeat
 jsr PlaySongX
]rts rts

*-------------------------------
* Princess cut #1 (standing)
*-------------------------------
PlayCut1
PlayCut3
 jsr getglass
 jsr addglass

 jsr startP1
 jsr SaveShad

 lda #2
 jsr play

 ldx #50
 lda #s_Timer
 jmp PlaySongX

*-------------------------------
* Opening titles scene
*-------------------------------
PlayCut0
 jsr startV0
 jsr SaveKid
 jsr startP0 ;put chars in starting posn
 jsr SaveShad

 lda #2
 jsr play ;animate 2 frames

 lda #s_Princess
 ldx #8
 jsr PlaySongI

 lda #5
 jsr play

 lda #Palert
 jsr pjumpseq ;princess hears something...
 lda #9
 jsr play
 lda #s_Squeek
 ldx #0
 jsr PlaySongI ;door squeaks...

 lda #7
 sta SPEED

 lda #5
 jsr play
 lda #Vapproach
 jsr vjumpseq
 lda #6
 jsr play
 lda #Vstop
 jsr vjumpseq
 lda #4
 jsr play ;vizier enters
 lda #s_Vizier
 ldx #12
 jsr PlaySongI
 lda #4
 jsr play

 lda #Vapproach
 jsr vjumpseq
 lda #30
 jsr play
 lda #Vstop
 jsr vjumpseq
 lda #4
 jsr play ;stops in front of princess
 lda #s_Buildup
 ldx #25
 jsr PlaySongI

 lda #Vraise ;raises arms
 jsr vjumpseq
 lda #1
 jsr play
 lda #Pback
 jsr pjumpseq
 lda #13
 jsr play
 ldx #0
 jsr addglass1 ;hourglass appears
 lda #5
 sta lightning
 lda #$ff
 sta lightcolor

 lda #12
 sta SPEED
 lda #5
 jsr play
 lda #0
 sta psandcount ;sand starts flowing
 lda #s_Magic
 ldx #8
 jsr PlaySongI

 lda #7
 sta SPEED
 lda #Vexit
 jsr vjumpseq
 lda #17
 jsr play
 ldx #1
 jsr addglass1 ;glass starts to fill
 lda #12
 jsr play
 lda #Pslump
 jsr pjumpseq
 lda #28
 jsr play

 lda #12
 sta SPEED
 lda #s_StTimer
 ldx #20
 jmp PlaySongI

*-------------------------------
* Add hourglass to scene
* In: X = state
*-------------------------------
addglass
 lda #0
 sta psandcount ;start sand flowing
addglass1
 stx GlassState
 lda #2
 sta redrawglass
]rts rts

*-------------------------------
* In: A = song #
*     X = # cycles to play if sound is off
*-------------------------------
PlaySongX
 tay
 lda soundon
 and musicon
 bne :1
 txa
 jmp play
:1 tya ;falls thru to PlaySong

*-------------------------------
*
* Play Song (Princess's room)
*
* Button press ends song
*
* In: A = song #
*
*-------------------------------
PlaySong
 jsr minit
 jsr swpage
:loop lda #1
 jsr strobe
 lda $c061
 ora $c062
 ora keypress
 bmi :interrupt
 jsr pburn
 jsr pstars
 jsr pflow
 jsr mplay
 cmp #0
 bne :loop
:interrupt
 jmp swpage

*-------------------------------
*
* Play Song (Princess's room--Interruptible)
*
* Key or button press starts a new game
*
* In: A = song #
*     X = # cycles to play if sound is off
*
*-------------------------------
PlaySongI
 tay
 lda soundon
 and musicon
 bne :1
 txa
 beq ]rts
 jmp play
:1 tya

 jsr minit
 jsr swpage
:loop jsr musickeys
 cmp #$80
 bcs :interrupt
 jsr pburn
 jsr pstars
 jsr pflow
 jsr mplay
 cmp #0
 bne :loop
 jmp swpage
:interrupt
 jmp dostartgame

*-------------------------------
*  Switch hires pages for duration of song

swpage
 lda PAGE
 eor #$20
 sta PAGE
]rts rts

*-------------------------------
flashon
 lda lightning
 beq ]rts
 lda lightcolor
 jmp doflashon

flashoff
 lda lightning
 beq ]rts
 dec lightning
 jmp doflashoff

*-------------------------------
*
*  Playback loop (simplified version of main loop in TOPCTRL)
*
*  In: A = sequence length (# of frames)
*
*-------------------------------
play
 sta SceneCount
playloop
 jsr rnd

 lda SPEED
 jsr pause

 jsr strobe ;strobe kbd & jstk

 lda level
 bne :notdemo
 jsr demokeys
 bpl :cont
 lda #1
 jmp dostartgame ;interrupted--start a new game

:notdemo lda $c061
 ora $c062
 ora keypress
 bmi ]rts ;key or button to end scene

:cont jsr NextFrame ;Determine what next frame should look like

 jsr flashon

 jsr FrameAdv ;Update hidden page to reflect new reality
;& show it
 jsr flashoff

 lda soundon
 beq :1
 jsr playback ;play back sound fx
 jsr zerosound
:1
; jsr songcues

 dec SceneCount
 bne playloop
 rts

*-------------------------------
NextFrame
 jsr DoKid ;kid/vizier/mouse

 jsr DoShad ;always princess

]rts rts

*-------------------------------
FrameAdv
 jsr DoFast

 jsr vblank

 jmp PageFlip

*-------------------------------
DoKid
 jsr LoadKid
 lda CharPosn
 beq ]rts

 jsr ctrlkidchar

 jsr animchar ;Get next frame from sequence table

 jsr SaveKid ;Save all changes to char data

]rts rts

*-------------------------------
DoShad
 jsr LoadShadwOp
 lda CharPosn
 beq ]rts

 jsr ctrlshadchar

 jsr animchar

 jmp SaveShad

*-------------------------------
ctrlkidchar
 rts

ctrlshadchar
 rts

*-------------------------------
DoFast

* Set up image lists

 jsr zerolsts

 lda redrawglass
 beq :3
 dec redrawglass
 ldx GlassState
 jsr drawglass ;hourglass
:3
 jsr LoadKid ;can be kid or vizier
 lda CharPosn
 beq :1
 jsr setupchar
 lda #30
 sta FCharIndex
 jsr addkidobj
:1
 jsr LoadShad ;always princess
 lda CharPosn
 beq :2
 jsr setupchar
 lda #30
 sta FCharIndex
 jsr addkidobj
 jsr pmask ;kludge to mask face & hair
:2
 jsr fast ;get char/objs into mid table

 jsr drawpost ;big white post

* Draw to screen

 jsr pburn
 jsr pburn ;first put down 2 torch flames
 jsr pstars ;& twinkle stars

 jsr drawall ;...then draw the rest

 jmp pflow ;& flow sand

]rts rts

*-------------------------------
*
* Jumpseq for princess & vizier
*
* In: A = sequence #
*
*-------------------------------
pjumpseq
 pha
 jsr LoadShad
 pla
 jsr jumpseq
 jmp SaveShad

kjumpseq
mjumpseq
vjumpseq
 pha
 jsr LoadKid
 pla
 jsr jumpseq
 jmp SaveKid

*-------------------------------
*
* Put characters in starting position for scene
*
*-------------------------------
floorY = 151

* mouse runs to princess

startM8
 jsr startM4
 lda #144
 sta CharX
 lda #Mstop
 jsr jumpseq
 jmp animchar

startM4
 lda #24
 sta CharID
 lda #199
 sta CharX
 lda #floorY+1
 sta CharY
 lda #-1
 sta CharFace

 lda #Mscurry
 jsr jumpseq
 jmp animchar

* princess w/mouse

startP8
 jsr startP0
 lda #130
 sta CharX
 lda #floorY+3
 sta CharY
 lda #Pstroke
 jsr jumpseq
 jmp animchar

startP4
 jsr startP1
 lda #142
 sta CharX
 lda #floorY+3
 sta CharY
 lda #Pstand
 jsr jumpseq
 jmp animchar

startP5
 jsr startP0
 lda #160
 sta CharX
 rts

startP2
 jsr startP0
 lda #89
 sta CharX
 lda #floorY
 sta CharY

 lda #Plie
 jsr jumpseq
 jmp animchar

startP1
 jsr startP0
 lda #0
 sta CharFace
 rts

startP7
 jsr startP0
 lda #136
 sta CharX
 lda #floorY-2
 sta CharY
 lda #Pwaiting
 ldx #1
 cpx purpleflag ;PORT: copy protection, dropped
 beq :ok
 lda #120 ;crash (copy protect)
:ok jsr jumpseq
 jmp animchar

startM7
 jsr startM4
 lda #floorY-2
 sta CharY
 rts

startP0
 lda #5
 sta CharID

 lda #120
 sta CharX
 lda #floorY
 sta CharY

 lda #-1
 sta CharFace

 lda #Pstand
 jsr jumpseq
 jmp animchar

startV0
 lda #6
 sta CharID

 lda #197
 sta CharX
 lda #floorY
 sta CharY

 lda #-1
 sta CharFace

 lda #Vstand
 jsr jumpseq
 jmp animchar

startK7
 lda #0
 sta CharID

 lda #198
 sta CharX
 lda #floorY-2
 sta CharY

 lda #-1
 sta CharFace

 lda #startrun
 jsr jumpseq
 jmp animchar

*-------------------------------
* Demo commands
*-------------------------------
EndProg = -2
EndDemo = -1
Ctr = 0
Fwd = 1
Back = 2
Up = 3
Down = 4
Upfwd = 5
Press = 6
Release = 7

*-------------------------------
DemoProg1 ;up to fight w/1st guard
 db 0,Ctr
 db 1,Fwd
 db 13,Ctr
 db 30,Fwd ;start running...
 db 37,Upfwd ;jump 1st pit
 db 47,Ctr
 db 48,Fwd ;& keep running
d1 = 65
 db d1,Ctr ;stop
 db d1+8,Back ;look back...
 db d1+10,Ctr
 db d1+34,Back
 db d1+35,Ctr
d2 = 115
 db d2,Upfwd ;jump 2nd pit
 db d2+13,Press ;& grab ledge
 db d2+21,Up
 db d2+42,Release
 db d2+43,Ctr
 db d2+44,Fwd
 db d2+58,Down
 db d2+62,Ctr
 db d2+63,Fwd
 db d2+73,Ctr
d3 = 193
 db d3,Fwd
 db d3+12,Ctr
 db d3+40,EndDemo

*-------------------------------
*
*  D  E  M  O
*
*  Controls kid's movements during self-running demo
*
*  (Called from PLAYERCTRL)
*
*-------------------------------
DEMO
 lda #DemoProg1
 ldx #>DemoProg1
 jmp AutoPlayback

*-------------------------------
*
* Init princess cut
*
*-------------------------------
initit
 lda #" "
 sta scrncolor ;?
 lda #0
 sta vibes
 sta redrawglass
 sta KidPosn
 sta ShadPosn
 sta ptorchcount
 ldx #3
:loop sta pstarcount,x
 dex
 bpl :loop

 lda #-1 ;no hourglass yet
 sta psandcount

 lda #12
 sta SPEED

 jsr zeropeels
 jsr zerored
 jsr zerosound
]rts rts

*-------------------------------
*
* Get hourglass state (based on time left)
*
* In: FrameCount
* Out: X = glass state
*
*-------------------------------
getglass
 jsr getminleft
 ldx #7
 lda MinLeft
 cmp #6
 bcc :got
 dex
 cmp #$11
 bcc :got
 dex
 cmp #$21
 bcc :got
 dex
 cmp #$41
 bcc :got
 dex
:got
]rts rts

*-------------------------------
*
* Show time if requested
* (& constant time display during final minute)
*
* In: timerequest (0 = no, 1-2 = auto, 3 = from kbd,)
*     4 = Vizier dead)
*
*-------------------------------
SHOWTIME
 lda timerequest
 beq ]rts
 lda KidLife
 bpl ]rts

 jsr getminleft

 lda MinLeft
 cmp #2
 bcs :normal
 lda SecLeft
 beq :timeup

* Countdown during final minute

 lda level
 cmp #14
 bcs :normal
 bcc :showsec ;stop countdown when clock stops

:timeup
 lda timerequest
 cmp #3
 bcc ]rts ;Once t=0, show time only on kbd request

:normal
 lda msgtimer
 bne ]rts ;wait till other msgs are gone

 lda #TimeMsg
 sta message
 lda #timemsgtimer
 ldx timerequest
 cpx #4
 bcc :norm
:delay lda #timemsgtimer+5 ;delay 5 cycles
:norm sta msgtimer

 lda #0
 sta timerequest
]rts rts

:showsec
 lda SecLeft
 cmp #2
 bcc :nomsg

 lda message
 cmp #TimeMsg
 beq :2
 lda msgtimer
 bne ]rts
 lda #TimeMsg
 sta message
:2 lda #1
 sta timerequest
 lda #1
 sta msgtimer
 rts
:nomsg lda #0
 sta timerequest
 sta msgtimer
 rts

*/
//-------------------------------
// Add lowering-gate sound (only when gate is visible)
// In: state (MOVER)
//-------------------------------
ADDLOWERSOUND()
    // alt frames
    tmp0:i = state % 2
    tmp0 = tmp0:i == 0
    tmp0 ? :
    tmp0 = level != 3
    tmp0 ? : ADDLOWERSOUND.n()
    // Exception: Level 3, screen 2
    tmp0 = trscrn == 2
    tmp0 ? : ADDLOWERSOUND.y()
    : ADDLOWERSOUND.n()
end

ADDLOWERSOUND.n()
    tmp0 = trscrn != scrnLeft
    tmp0 ? : ADDLOWERSOUND.l1()
    // visible to left
    tmp0:i = trloc % 10
    tmp0 = tmp0:i == 9
    tmp0 ? : ADDLOWERSOUND.y()
    :
end

ADDLOWERSOUND.l1()
    tmp0 = trscrn != VisScrn
    tmp0 ? :
    tmp0:i = trloc % 10
    tmp0 = tmp0:i == 9
    tmp0 ? :
    : ADDLOWERSOUND.y()
end

ADDLOWERSOUND.y()
    addsound.n = LoweringGate
    : ADDSOUND()
end

//-------------------------------
//
// Remove object
//
// In: rdblock results; removeobj.potion = lastpotion
//
//-------------------------------
REMOVEOBJ()
    lastpotion = removeobj.potion
    clrbtn = 1
    // remove object
    BLUETYPE[blue + rdblock.index]:i = floor
    BLUETYPE[blue + rdblock.index]:m2 = 0
    BLUESPEC[blue + rdblock.index]:i = 0
    BLUESPEC[blue + rdblock.index]:m2 = 0
    BLUEPOTION[blue + rdblock.index]:i = 0
    // TEMP
    height = 35
    indexblock.y = rdblock.index
    indexblock.os = 0
    mark.value = 2
    MARKWIPE()
    : MARKRED()
end
/*

*/
//-------------------------------
//
//  S E T  I N I T I A L S
//
//  Set initial states of gadgets
//
//-------------------------------
SETINITIALS()
    // number of screens +1
    SCRNUM = InfoScreens - 1
    : SETINITIALS.loop()
end

// for every screen
SETINITIALS.loop()
    DoScrn()
    SCRNUM -= 1
    tmp0 = SCRNUM != 0
    tmp0 ? : SETINITIALS.loop()
    :
end

//-------------------------------
DoScrn()
    CALCBLUE.scrn = SCRNUM
    CALCBLUE()
    getinitobj.y = 29
    : DoScrn.loop()
end

DoScrn.loop()
    GETINITOBJ()
    getinitobj.ok ? DoScrn.store()
    getinitobj.y -= 1
    tmp0 = getinitobj.y >= 0
    tmp0 ? : DoScrn.loop()
    :
end

// PORT: the whole byte was written, so the split flag clears too; a flask also gets its potion type
DoScrn.store()
    BLUESPEC[blue + getinitobj.y]:i = getinitobj.state
    BLUESPEC[blue + getinitobj.y]:m2 = 0
    tmp0 = getinitobj.id == flask
    tmp0 ? BLUEPOTION[blue + getinitobj.y]:i = getinitobj.potion
    :
end

//-------------------------------
//
//  S T A R T   K I D
//
//  Put kid in his starting position
//
//-------------------------------
STARTKID()
    // TODO Level 3 milestone (put him just inside 1st gate)
    // in INFO
    CharScrn = KidStartScrn
    unindex.i = KidStartBlock
    UNINDEX()
    CharBlockX = unindex.x
    CharBlockY = unindex.y
    // put kid on starting block
    getblockx.block = CharBlockX
    GETBLOCKEJ()
    CharX = getblockx.x + angle
    CharX += 7
    CharFace = ^KidStartFace
    MaxKidStr = origstrength
    tmp0 = level == 0
    tmp0 ? MaxKidStr = 4
    KidStrength = MaxKidStr
    tmp0 = level == 1
    tmp0 ? : STARTKID.special1()
    tmp0 = level == 13
    tmp0 ? : STARTKID.special13()
    // Normal start: start in standing posn
    jumpseq.n = turn
    JUMPSEQ()
    : STARTKID1()
end

STARTKID.special1()
    // TODO slam gate shut (pushpp on screen 5, block 2, 0)
    jumpseq.n = stepfall
    JUMPSEQ()
    : STARTKID1()
end

// & for level 13
STARTKID.special13()
    jumpseq.n = running
    JUMPSEQ()
    : STARTKID1()
end

STARTKID1()
    CharY = FloorY[CharBlockY + 1]:i
    CharAlive = 1
    CharLife = 0
    // kid
    CharID = 0
    CharNone = 0
    CharXVel = 0
    CharYVel = 0
    waitingtojump = 0
    weightless = 0
    invert = 0
    jarabove = 0
    droppedout = 0
    CharSword = 0
    offguard = 0
    // get next frame
    ANIMCHAR()
    // TODO WTLESS level: kid falls into screen 17
    // save KidVars
    : SAVEKID()
end



TermVelocity := 33
AccelGravity := 3
WtlessTermVel := 4
WtlessGravity := 1

//-------------------------------
//
//  G R A V I T Y
//
//-------------------------------
GRAVITY()
    tmp0 = CharAction != 4
    tmp0 ? :
    tmp0 = weightless != 0
    tmp0 ? : GRAVITY.wtless()
    CharYVel += AccelGravity
    tmp0 = CharYVel > TermVelocity
    tmp0 ? CharYVel = TermVelocity
    :
end

GRAVITY.wtless()
    CharYVel += WtlessGravity
    tmp0 = CharYVel > WtlessTermVel
    tmp0 ? CharYVel = WtlessTermVel
    :
end

//-------------------------------
//
//  A D D   F A L L
//
//  Add falling velocity
//
//-------------------------------
ADDFALL()
    CharY += CharYVel
    // X-vel: freefall?
    tmp0 = CharAction != 4
    tmp0 ? :
    addcharx.dx = CharXVel
    ADDCHARX()
    CharX = addcharx.x
    : rereadblocks()
end
/*

*-------------------------------
*
* Set initial guard posns for entire level (call once)
*
*-------------------------------
INITIALGUARDS
 ldy #24 ;screen #
:loop
 lda GdStartBlock-1,y
 cmp #30
 bcs :nogd
 jsr unindex ;A = blockx
 jsr getblockej
 clc
 adc #angle+7
 sta GdStartX-1,y
 lda #0
 sta GdStartSeqH-1,y

:nogd dey
 bne :loop
]rts rts

*-------------------------------
*
* Newly dead enemy--play music (or whatever)
*
* In: Char vars
*
*-------------------------------
DEADENEMY
 lda level
 beq :demo
 cmp #13
 beq :wingame

 lda CharID
 cmp #1
 beq ]rts ;shadow
 lda #s_Vict
 ldx #25
 jsr cuesong
]rts rts

:demo lda #1
 sta milestone ;start demo, part 2
 lda #0
 sta PreRecPtr
 sta PlayCount
 rts

:wingame lda #s_Upstairs
 ldx #25
 jsr cuesong

 lda #$ff ;white
 sta lightcolor
 lda #10
 sta lightning

 lda #1
 sta exitopen
 lda #4
 sta timerequest

 lda #24
 ldx #0
 ldy #0
 jsr rdblock
 jmp pushpp ;open exit

*/
//-------------------------------
//  Mirror appears (called by MOVER when exit opened)
//-------------------------------
MIRAPPEAR()
    tmp0 = level != 4
    tmp0 ? :
    rdblock.scrn = mirscrn
    rdblock.x = mirx
    rdblock.y = miry
    RDBLOCK()
    BLUETYPE[blue + rdblock.index]:i = mirror
    BLUETYPE[blue + rdblock.index]:m2 = 0
    :
end
