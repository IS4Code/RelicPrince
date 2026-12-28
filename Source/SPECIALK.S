// specialk
specialk.locals[9:i 8:m]
end
keys.k := specialk.locals[0]:i
keys.slot := specialk.locals[1]:i
keys.request := specialk.locals[2]:i      // 1 = restart level, 2 = attract (for MainLoop)
freeze.last := specialk.locals[3]:i
freeze.count := specialk.locals[4]:i
clrjstk.i := specialk.locals[5]:i
addsound.x := specialk.locals[5]:i
keys.fresh := specialk.locals[0]:m2
keys.ctrl := specialk.locals[1]:m2
keys.loaded := specialk.locals[2]:m2
kread.l := specialk.locals[3]:m2
kread.r := specialk.locals[4]:m2
kread.u := specialk.locals[5]:m2
kread.d := specialk.locals[6]:m2
clrjstk.down := specialk.locals[7]:m2
addsound.n := specialk.locals[6]:i
cuesong.song := specialk.locals[7]:i
cuesong.count := specialk.locals[8]:i
/*
*-------------------------------
initAMtimer = 10 ;antimatter cheat key timer


POPside1 = $a9
POPside2 = $ad

FirstSideB = 3

*-------------------------------
min = 725 ;# frames per "minute"
  ;(actual frame rate approx. 11 fps)
sec = min/60
t = 60 ;game time limit

*-------------------------------
*  Key equates

CTRL = $60
ESC = $9b
DELETE = $7f
SHIFT = $20

*  Player control keys

kleft = "j"
kdown = "k"
kright = "l"
kupleft = "u"
kup = "i"
kupright = "o"

*  Special keys (legit)

kfreeze = ESC
krestart = "r"-CTRL
kabort = "a"-CTRL
ksound = "s"-CTRL
kmusic = "n"-CTRL
ksetkbd = "k"-CTRL
ksetjstk = "j"-CTRL
ksavegame = "g"-CTRL
kversion = "v"-CTRL
kreturn = "m"-CTRL ;editor disk only
kshowtime = " "
kflipx = "x"-CTRL
kflipy = "y"-CTRL

*  Special keys (development)

knextlevel = ")"
kclean = "m"-CTRL
kscreendump = "@"
kreload = "c"-CTRL
kreboot = "z"-CTRL
kforceredraw = "f"-CTRL
kblackout = "B"
kspeedup = "]"
kslowdown = "["
kantimatter = "q"-CTRL
kupone = "e"-CTRL
kautoman = "A"
kincstr = "S"
kdecstr = "D"
kincmax = "F"
kzapgard = "Z"
kplayback = "p"-CTRL
kskip5 = "+"
ktimeback = "<"
ktimefwd = ">"
ktimeup = "M"
kerasegame = "*"

*/
//-------------------------------
//
//  K E Y S
//
//  Detect & respond to keypresses
//
//  PORT: MS-DOS keyboard on /dev/kbd (scancodes); special keys act on fresh presses (keydown)
//
//-------------------------------
KEYS()
    SINGSTEP ? : freeze()
    : KEYS1()
end

// Wait for a keypress: ESC advances one frame, any other key resumes
freeze()
    countkeys()
    freeze.last = freeze.count
    : freeze.wait()
end

freeze.wait()
    env.update()
    countkeys()
    tmp0 = freeze.count > freeze.last
    freeze.last = freeze.count
    keys.k = 41
    keys.slot = 0
    keypress()
    keys.fresh ? : freeze.fradv()
    tmp0 ? : freeze.resume()
    : freeze.wait()
end

freeze.fradv()
    SINGSTEP = 1
    :
end

// ignore the keypress that breaks ESC
freeze.resume()
    SINGSTEP = 0
    : KREAD()
end

// Out: freeze.count = # of keys down
countkeys()
    freeze.count = 0
    block(512, 1, 1, 0, add, freeze.count, freeze.count, kbd[]:m2)
    :
end

KEYS1()
    // Keyboard control
    KREAD()
    // TODO secret codes (addkey, checkcodes), DevelKeys, TempDevel
    // Special keys
    : LegitKeys()
end

// Fresh press of key keys.k (scancode), remembered in keydown[keys.slot]
// Out: keys.fresh
keypress()
    keys.fresh = ^keydown[keys.slot]
    keydown[keys.slot] = kbd[keys.k]:m2
    keys.fresh *= kbd[keys.k]:m2
    :
end

//-------------------------------
//
//  L E G I T   K E Y S
//
//  ESC freeze, Ctrl-R attract, Ctrl-A restart level, Ctrl-G save, Ctrl-L load, space show time
//
//-------------------------------
LegitKeys()
    keys.ctrl = kbd[224]:m2 ^* kbd[228]:m2
    keys.k = 41
    keys.slot = 0
    keypress()
    keys.fresh ? : freeze()
    // R
    keys.k = 21
    keys.slot = 1
    keypress()
    keys.fresh *= keys.ctrl
    // in topctrl
    keys.fresh ? keys.request = 2
    // A
    keys.k = 4
    keys.slot = 2
    keypress()
    keys.fresh *= keys.ctrl
    keys.fresh ? keys.request = 1
    // TODO keyboard/joystick, sound and music on/off, version
    // Save/load game
    // G
    keys.k = 10
    keys.slot = 3
    keypress()
    keys.fresh *= keys.ctrl
    keys.fresh ? LegitKeys.save()
    // L
    keys.k = 15
    keys.slot = 4
    keypress()
    keys.fresh *= keys.ctrl
    keys.fresh ? env.load()
    // Show time left
    keys.k = 44
    keys.slot = 5
    keypress()
    keys.fresh ? timerequest = 3
    :
end

// PORT: a whole snapshot (the original's DoSaveGame keeps level, strength and time)
LegitKeys.save()
    env.save(keys.loaded)
    // a held Ctrl-L doesn't load again
    keys.loaded ? keydown[4] = 1
    keys.loaded = 0
    :
end
/*

*-------------------------------
*
*  D E V E L O P M E N T - O N L Y   K E Y S
*
*-------------------------------
DevelKeys
 lda develment ;development flag
 beq ]rts

 jsr checkcodes ;secret codes

 lda keypress
 cmp #kclean
 bne :1
 lda #0
 sta develment
 rts
:1
]rts rts

*-------------------------------
* Temp development keys
* (remove for final version)
*-------------------------------
TempDevel
 do DebugKeys

 lda develment ;development flag
 beq ]rts

 lda keypress
 cmp #kforceredraw
 bne :10
 lda #2
 sta redrawflg
 lda #0
 sta blackflag
 rts

:10 cmp #kblackout
 bne :9
 lda blackflag
 eor #$ff
 sta blackflag
]rts rts

:9 cmp #kantimatter
 bne :17
 lda #initAMtimer
 sta AMtimer
 rts

:17 cmp #kincstr
 bne :20
 inc ChgKidStr
 inc ChgOppStr
 rts

:20 cmp #kincmax
 bne :36
 jmp boostmeter

:36 cmp #knextlevel
 bne :28
 inc NextLevel
 rts

:28 cmp #kskip5
 bne :30
 lda level
 clc
 adc #5
 sta NextLevel
 rts
:30

* keys 0-9

 lda keypress
 cmp #"0"
 bcc :non
 cmp #"9"+1
 bcs :non
 sec
 sbc #"0"
 sta guardprog
]sk1 jmp gtone

* non-numeric keys

:non cmp #kreload
 bne :8
 jsr preload
 lda #2
 sta redrawflg
 jsr reload
 jmp postload

* speed up/slow down delay loop

:8 cmp #kspeedup
 bne :13
 lda SPEED
 cmp #5
 bcc :12
 sec
 sbc #4
 sta SPEED
 jmp ]sk1
:12 lda #1 ;fastest
 sta SPEED
]rts rts

:13 cmp #kslowdown
 bne :14
 jsr gtone
 lda SPEED
 clc
 adc #4
 sta SPEED
 rts

* Screen dump

:14 cmp #kscreendump
 bne :15
 lda PAGE
 jmp screendump

:15 cmp #kupone
 bne :19
 lda KidY
 sec
 sbc #63 ;BlockHeight
 sta KidY
 dec KidBlockY
 rts

:19 cmp #kdecstr
 bne :21
 dec ChgKidStr
]rts rts

:21 cmp #kautoman
 bne :23
 lda ManCtrl
 eor #$ff
 sta ManCtrl
 rts

* Change levels

:23
 cmp #kplayback
 bne :24
 lda #1
 sta level
 lda #2
 sta NextLevel
 rts

:24 cmp #ktimeback
 bne :31
 lda #-2
:chgtime clc
 adc FrameCount+1
 sta FrameCount+1
 rts

:31 cmp #ktimefwd
 bne :32
 lda #2
 bne :chgtime

:32 cmp #kerasegame
 bne :33
 lda #$ff
 sta SavLevel
 jmp DoSaveGame

:33 cmp #ktimeup
 bne :34
 lda #$ff
 sta FrameCount+1
 rts

:34
 fin
]rts rts

*-------------------------------
* Temporarily change BBundID to reload code & data from side 1

postload
]sm lda #$a9
 sta BBundID
 rts

preload
 lda BBundID
 sta ]sm+1
 lda #POPside1
 sta BBundID
 rts

*-------------------------------
*
* A D D K E Y
*
* In: A = key value
*
*-------------------------------
addkey
 ldx keybufptr ;index to last key entry
 inx
 cpx #keybuflen
 bcc :ok
 ldx #0 ;wrap around
:ok stx keybufptr

 sta keybuf,x
]rts rts

*-------------------------------
*
*  C H E C K   C O D E S
*
*  Only work in devel mode
*
*-------------------------------
checkcodes
 do FinalDisk
 rts
 else

 lda #C_boost
 ldx #>C_boost
 jsr checkcode
 bne :1
 jsr boostmeter
 lda MaxKidStr
 sta origstrength
 rts

:1 lda #C_restore
 ldx #>C_restore
 jsr checkcode
 bne :2
 jmp rechargemeter

:2 lda #C_zap2
 ldx #>C_zap2
 jsr checkcode
 bne :3
;zap guard down to 0
 lda #0
 sec
 sbc OppStrength
 sta ChgOppStr
 rts

:3 lda #C_zap1
 ldx #>C_zap1
 jsr checkcode
 bne :4
 ;zap guard down to 1
 lda #1
 sec
 sbc OppStrength
 sta ChgOppStr
 rts

:4 lda #C_tina
 ldx #>C_tina
 jsr checkcode
 bmi :5
 lda #14
 sta NextLevel
 jsr shortentime
 rts
:5
]rts rts
 fin

*-------------------------------
*
* Compare keybuf sequence against code sequence
*
* In: A-X = code sequence address lo-hi
* Return A = 0 if it matches, else ff
*
*-------------------------------
checkcode
 sta :smod+1
 stx :smod+2

 ldx keybufptr ;last key entry
 ldy #0 ;last char of code seq
:loop
:smod lda $ffff,y ;smod
 beq ]rts ;0 = code seq delimiter
 cmp keybuf,x
 beq :match
 cmp #"A" ;alpha?
 bcc :fail
 cmp #"Z"+1
 bcs :fail
 ora #$20 ;yes--try LC too
 cmp keybuf,x
 bne :fail

:match iny
 dex
 bpl :loop
 ldx #keybuflen-1 ;wrap around
 bpl :loop

:fail lda #$ff
]rts rts

*-------------------------------
*
* Key sequence codes
*
* Use all caps; LC will be accepted too
*
*-------------------------------
C_skip rev "SKIP"
 db 0

 do FinalDisk
 else

C_devel rev "POP"
 db 0
C_go0 rev "GO0"
 db 0
C_go1 rev "GO1"
 db 0
C_zap2 rev "ZAP"
 db 0
C_boost rev "BOOST"
 db 0
C_restore rev "R"
 db 0
C_zap1 rev "Z"
 db 0
C_tina rev "TINA"
 db 0

 fin

*/
//-------------------------------
//
//  K R E A D
//
//  Keyboard player control
//
//  (Register a keypress for as long as key is held down)
//
//  PORT: MS-DOS keys: arrows, Home/PgUp (up-left/up-right), keypad 1-9, shift = button;
//  keys held together add up
//
//  Out: kbdX, kbdY, BTN0
//
//-------------------------------
KREAD()
    // left, home, keypad 7, 4, 1
    kread.l = kbd[80]:m2 ^* kbd[74]:m2 ^* kbd[95]:m2 ^* kbd[92]:m2 ^* kbd[89]:m2
    // right, page up, keypad 9, 6, 3
    kread.r = kbd[79]:m2 ^* kbd[75]:m2 ^* kbd[97]:m2 ^* kbd[94]:m2 ^* kbd[91]:m2
    // up, home, page up, keypad 7, 8, 9
    kread.u = kbd[82]:m2 ^* kbd[74]:m2 ^* kbd[75]:m2 ^* kbd[95]:m2 ^* kbd[96]:m2 ^* kbd[97]:m2
    // down, keypad 1, 2, 3, 5
    kread.d = kbd[81]:m2 ^* kbd[89]:m2 ^* kbd[90]:m2 ^* kbd[91]:m2 ^* kbd[93]:m2
    kbdX = kread.r - kread.l
    kbdY = kread.d - kread.u
    BTN0 = kbd[225]:m2 ^* kbd[229]:m2
    :
end

//-------------------------------
FACEJSTK()
    // reverse jstk x
    JSTKX =- JSTKX
    // & switch clrF/clrB
    : swap(clrF, clrB)
end

//-------------------------------
//
//  Note: Jstk-push flags are saved as if back = R, fwd = L
//  (i.e., char is facing L)
//
//-------------------------------
SAVESELECT()
    : block(5, copy, clrSEL[]:i, clr[]:i)
end

//-------------------------------
LOADSELECT()
    : block(5, copy, clr[]:i, clrSEL[]:i)
end

//-------------------------------
SAVEDESEL()
    : block(5, copy, clrDESEL[]:i, clr[]:i)
end

//-------------------------------
LOADDESEL()
    : block(5, copy, clr[]:i, clrDESEL[]:i)
end

//-------------------------------
INITINPUT()
    block(5, 0, 1, copy, clrDESEL[]:i, 0)
    : block(5, 0, 1, copy, clrSEL[]:i, 0)
end

//-------------------------------
//
//  C L E A R   J O Y S T I C K
//
//  In/out: JSTKX, JSTKY, btn
//          clrF-B-U-D-btn
//
//  clr = 0: no press
//  clr = 1: used press
//  clr = -1: unused press
//
//  Assume char is facing L
//
//-------------------------------
//
//  Input consists of 5 "buttons": forward, back, up, down,
//  and the real button.  Each button has its own "clr" flag:
//  clrF,B,U,D & btn.
//
//  When ClrJstk sees a button down:
//    If clr = 1 or -1... leave it alone
//    If clr = 0... set clr = -1
//
//  When ClrJstk sees a button up:
//    If clr = 0 or -1... leave it alone
//    If clr = 1... set clr = 0
//
//  When GenCtrl acts on a button press, it sets clr = 1.
//
//-------------------------------
CLRJSTK()
    // jstk fwd?
    clrjstk.i = 0
    clrjstk.down = JSTKX < 0
    clrjstk()
    clrjstk.i = 1
    clrjstk.down = JSTKX == 1
    clrjstk()
    clrjstk.i = 2
    clrjstk.down = JSTKY < 0
    clrjstk()
    clrjstk.i = 3
    clrjstk.down = JSTKY == 1
    clrjstk()
    clrjstk.i = 4
    clrjstk.down = btn
    : clrjstk()
end

// One button: clr[clrjstk.i], clrjstk.down
clrjstk()
    // leave it set at -1
    tmp0 = clr[clrjstk.i]:i < 0
    tmp0 ? :
    // yes--if clr = 0, set clr = -1
    clrjstk.down ? : clrjstk.yes()
    // no--set clr = 0
    clr[clrjstk.i]:i = 0
    :
end

clrjstk.yes()
    tmp0 = clr[clrjstk.i]:i == 0
    tmp0 ? clr[clrjstk.i]:i = -1
    :
end

//-------------------------------
//
//  Z E R O S O U N D
//
//  Zero sound table
//
//-------------------------------
ZEROSOUND()
    // # sounds in table
    soundtable[0] = 0
    :
end

//-------------------------------
//
//  A D D S O U N D
//
//  Add sound to sound table
//
//  In: addsound.n = sound #
//
//-------------------------------
ADDSOUND()
    addsound.x = soundtable[0]
    // sound table full
    tmp0 = addsound.x >= maxsfx
    tmp0 ? :
    addsound.x += 1
    soundtable[addsound.x] = addsound.n
    // # sounds in table
    soundtable[0] = addsound.x
    :
end
/*

*-------------------------------
*
*  Demo keys (Call immediately after regular KEYS routine)
*
*  All keys interrupt demo except ESC and CTRL-S
*
*  Out: FF if interrupt, else 00
*
*-------------------------------
DEMOKEYS
 lda level
 bne :cont ;not in demo

 lda $c061
 ora $c062 ;button?
 bmi :interrupt
 lda keypress
 bpl :cont
 cmp #ESC
 beq :cont
 cmp #ksound
 beq :cont
:interrupt
 lda #$ff
 rts
:cont lda #0
 rts

*-------------------------------
*
* Special routine for use by BURN
*
* Make a list of visible torches--don't disturb trans list
*
*-------------------------------
maxtorches = 8

torchx ds maxtorches+1
torchy ds maxtorches+1
torchstate ds maxtorches+1
torchclip ds maxtorches+1

]numtorches = locals

torchcount ds 1

LISTTORCHES
 lda #0
 sta ]numtorches

 lda VisScrn
 jsr calcblue

 ldy #29

:loop jsr :sub

 ldx ]numtorches
 cpx #maxtorches
 bcs :max

 dey
 bpl :loop

 ldx ]numtorches
:max lda #$ff
 sta torchx,x
 sta torchcount ;start BURNing with torch #0
]rts rts

:sub lda (BlueType),y
 and #idmask ;PORT: objid
 cmp #torch
 bne ]rts
 lda fredbuf+1,y
 sta BOTCUT ;temp

 tya
 pha
 jsr unindex
;Out: A = tempblockx, X = tempblocky
 pha
 txa
 ldx ]numtorches
 tay
 lda BlockBot+1,y
 sec
 sbc #3
 sta torchy,x
 lda BOTCUT ;0 or non0
 sta torchclip,x
 pla
 clc
 adc #1
 cmp #10
 bcs ]rts
 asl
 asl
 sta torchx,x

 pla
 tay
 lda (BlueSpec),y
 sta torchstate,x

 inc ]numtorches
]rts rts

*-------------------------------
*
* B U R N
*
* Animate torch flames (for use while music is playing)
*
* NOTE--this routine bypasses normal graphics system
* and draws directly on the displayed page
* Leaves trans list, redraw buffers, etc. undisturbed
*
*-------------------------------
BURN
 lda torchx
 bmi ]rts ;no torches on this screen

 ldx torchcount ;last torch burned
 inx
 lda torchx,x
 bpl :ok ;torchx = $ff means "end of torch list"
 ldx #0 ;start again at beginning of list
:ok stx torchcount
 lda torchx,x
 sta XCO
 lda torchy,x
 sta YCO
 lda torchclip,x
 sta BOTCUT
 lda torchstate,x
 jsr getflameframe
 sta torchstate,x
 tax
 jsr setupflame
 lda BOTCUT
 bne :partial
:whole jmp fastlay  ;<---DIRECT HIRES CALL
]rts rts

* If bottom portion of flame would overlap with someone's
* head, clip it (use LAY)

:partial
 jsr initlay
 lda #0
 sta OFFSET
 lda YCO
 sec
 sbc #4
 sta BOTCUT
 jmp lay ;<---DIRECT HIRES CALL

*-------------------------------
*
* Get # of minutes (or seconds) left
*
* In: FrameCount (0-65535)
* Out: MinLeft (BCD byte: $00-99) = # of minutes left
*      SecLeft = # of seconds left (during final minute)
*
*-------------------------------
GETMINLEFT
 lda #0
 sta ]count
 sta ]count+1

 lda #min
 sta :sm1+1
 lda #>min
 sta :sm2+1
 jsr :sub ;get MinLeft
 sty MinLeft
 cpy #2
 bcs ]rts

* Final minute only: count seconds

 lda #59*min
 sta ]count
 lda #>59*min
 sta ]count+1

 lda #sec
 sta :sm1+1
 lda #>sec
 sta :sm2+1
 jsr :sub ;get SecLeft
 sty SecLeft
 rts

* Sub returns min/sec left

:sub ldy #$61 ;counter

:loop lda ]count+1
 cmp FrameCount+1
 bcc :1
 bne ]rts
 lda ]count
 cmp FrameCount
 bcs ]rts
:1
 lda ]count
 clc
:sm1 adc #min
 sta ]count
 lda ]count+1
:sm2 adc #>min
 sta ]count+1

 sed
 tya
 sec
 sbc #1
 cld
 tay
 bpl :loop
 ldy #0
]rts rts

*-------------------------------
timetable
:0 dw t-60*min
 dw t-55*min
 dw t-50*min
 dw t-45*min
 dw t-40*min
 dw t-35*min
 dw t-30*min
 dw t-25*min
 dw t-20*min
 dw t-15*min
:20 dw t-10*min
 dw t-5*min
 dw t-4*min
 dw t-3*min
 dw t-2*min
 dw t-1*min+1
 dw t*min+5 ;5 frames after t=0: game over
 dw 65535

nummsg = *-timetable

*-------------------------------
*
* Keep track of time remaining
*
*-------------------------------
]rts rts
KEEPTIME
; lda autopilot
; bne ]rts
 lda level
 beq ]rts ;not in demo or during playback

 lda KidLife
 bpl ]rts ;clock stops when kid is dead

* Inc frame counter

 inc FrameCount
 bne :1
 inc FrameCount+1
:1 bne :2
 lda #$ff
 sta FrameCount
 sta FrameCount+1 ;don't wrap around

* time for next message yet?

:2 ldy NextTimeMsg ;0-2-4 for 1st, 2nd, 3rd msgs
 cpy #nummsg
 bcs ]rts ;no more msgs
 lda FrameCount+1
 cmp timetable+1,y
 bcc ]rts ;not yet
 lda FrameCount
 cmp timetable,y
 bcc ]rts

* Yes--is this a convenient time to show msg?

 lda msgtimer
 bne ]rts ;wait till other msgs are gone

* Yes--show msg (& inc NextTimeMsg)

 inc NextTimeMsg
 inc NextTimeMsg

 lda #2
 sta timerequest
]rts rts

*-------------------------------
*
* Shorten remaining time to 15 minutes
* (e.g., 1st time player cheats by skipping a level)
*
*-------------------------------
SHORTENTIME
 ldy NextTimeMsg
 cpy #20
 bcs ]rts ;time is already short enough
 ldy #18
 sty NextTimeMsg
 lda timetable,y
 sta FrameCount
 lda timetable+1,y
 sta FrameCount+1
]rts rts

*/
//-------------------------------
//
// Cue song
//
// In: cuesong.song = song #
//     cuesong.count = # of cycles within which song must be played
//
//-------------------------------
CUESONG()
    SongCue = cuesong.song
    SongCount = cuesong.count
    :
end

//-------------------------------
//
//  Strobe keyboard
//
//  PORT: no joystick controller
//
//-------------------------------
STROBE()
    // Detect & respond to keypresses
    : KEYS()
end
