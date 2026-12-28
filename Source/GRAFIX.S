/*
* grafix
CopyProtect = 1
EditorDisk = 0
org = $400
 tr on
 lst off
 lstdo off
*-------------------------------
*
*  PRINCE OF PERSIA
*  Copyright 1989 Jordan Mechner
*
*-------------------------------
 org org

 jmp GR
 jmp DRAWALL
 jmp CONTROLLER
 jmp dispversion
 jmp SAVEBLUE

 jmp RELOADBLUE
 jmp MOVEMEM
 jmp BUTTONS ;ed
 jmp GTONE
 jmp SETCENTER

 jmp DIMCHAR
 jmp CVTX
 jmp ZEROPEEL
 jmp ZEROPEELS
 jmp PREAD

 jmp ADDPEEL
 jmp COPYSCRN
 jmp SNGPEEL
 jmp RND
 jmp CLS

 jmp LAY
 jmp FASTLAY
 jmp LAYRSAVE
 jmp LRCLS
 jmp FASTMASK

 jmp FASTBLACK
 jmp PEEL
 jmp GETWIDTH
 jmp COPY2000
 jmp COPY2000MA

 jmp SETFASTAUX
 jmp SETFASTMAIN
 jmp LOADLEVEL
 jmp ATTRACTMODE
 jmp XMINIT

 jmp XMPLAY
 jmp CUTPRINCESS
 jmp XTITLE
 jmp COPY2000AM
 jmp RELOAD

 jmp LOADSTAGE2
 jmp RELOAD
 jmp GETSELECT
 jmp GETDESEL
 jmp EDREBOOT ;ed

 jmp GOBUILD ;ed
 jmp GOGAME ;ed
 jmp WRITEDIR ;ed
 jmp READDIR ;ed
 jmp SAVELEVEL ;ed

 jmp SAVELEVELG ;ed
 jmp ADDBACK
 jmp ADDFORE
 jmp ADDMID
 jmp ADDMIDEZ

 jmp ADDWIPE
 jmp ADDMSG
 jmp SAVEGAME
 jmp LOADGAME
 jmp ZEROLSTS

 jmp SCREENDUMP
 jmp MINIT
 jmp MPLAY
 jmp SAVEBINFO
 jmp RELOADBINFO

 jmp INVERTY
 jmp NORMSPEED
 jmp ADDMIDEZO
 jmp CALCBLUE
 jmp ZERORED

 jmp XPLAYCUT
 jmp CHECKIIGS
 jmp FASTSPEED
 jmp MUSICKEYS
 jmp DOSTARTGAME

 jmp EPILOG
 jmp LOADALTSET
 jmp XMOVEMUSIC
 jmp WHOOP
VBLvect jmp VBLANK ;changed by InitVBLANK if IIc

 jmp VBLI ;VBL interrupt

*-------------------------------
 lst
 put eq
 lst
 put gameeq
 lst
 put soundnames
 lst off
*/
grafix.locals[10:i 1:m]
end
index := grafix.locals[0]:i
addlist.n := grafix.locals[1]:i
addmid.type := grafix.locals[3]:i
midtable := grafix.locals[4]:i          // chtable number of mid list images
dimchar.image := grafix.locals[5]:i
dimchar.table := grafix.locals[6]:i
dimchar.width := grafix.locals[7]:i
dimchar.height := grafix.locals[8]:i
cvtx.x := grafix.locals[9]:i
addmid.char := grafix.locals[0]:m2

/*
*-------------------------------
*  Apple soft switches

IOUDISoff = $c07f
IOUDISon = $c07e
DHIRESoff = $c05f
DHIRESon = $c05e
HIRESon = $c057
HIRESoff = $c056
PAGE2on = $c055
PAGE2off = $c054
MIXEDon = $c053
MIXEDoff = $c052
TEXTon = $c051
TEXToff = $c050
ALTCHARon = $c00f
ALTCHARoff = $c00e
ADCOLon = $c00d
ADCOLoff = $c00c
ALTZPon = $c009
ALTZPoff = $c008
RAMWRTaux = $c005
RAMWRTmain = $c004
RAMRDaux = $c003
RAMRDmain = $c002
ADSTOREon = $c001
ADSTOREoff = $c000
RWBANK2 = $c083
RWBANK1 = $c08b
USEROM = $c082

*-------------------------------
*  Key equates

CTRL = $60
ESC = $9b
DELETE = $7f
SHIFT = $20

ksound = "s"-CTRL
kmusic = "n"-CTRL

*-------------------------------
*  Joystick "center" width (increase for bigger center)

cwidthx = 10 ;15
cwidthy = 15 ;21

*-------------------------------
*  Addresses of character image tables
*  (Bank: 2 = main, 3 = aux)

chtabbank db 2,2,2,3,2,3,3

chtablist db #>chtable1,#>chtable2,#>chtable3,#>chtable4
 db #>chtable5,#>chtable6,#>chtable7

dummy db maxpeel,maxpeel
*/

//-------------------------------
//
//  A D D B A C K
//
//  Add an image to BACKGROUND image list
//
//  In: XCO, YCO, IMAGE (number in the background set), OPACITY
//
//-------------------------------
ADDBACK()
    addlist.n = bgCount + 1
    // list full (shouldn't happen)
    tmp0 = addlist.n >= maxback
    tmp0 ? :
    tmp0 = YCO < 0
    tmp0 ? :
    tmp0 = YCO >= ScrnLines
    tmp0 ? :
    bgX[bgCount]:i = XCO
    bgY[bgCount]:i = YCO
    bgIMG[bgCount]:i = IMAGE
    bgOP[bgCount]:i = OPACITY
    bgCount = addlist.n
    :
end
//-------------------------------
//
//  A D D F O R E
//
//  Add an image to FOREGROUND image list
//
//  In: same as ADDBACK
//
//-------------------------------
ADDFORE()
    addlist.n = fgCount + 1
    tmp0 = addlist.n >= maxfore
    tmp0 ? :
    tmp0 = YCO < 0
    tmp0 ? :
    tmp0 = YCO >= ScrnLines
    tmp0 ? :
    fgX[fgCount]:i = XCO
    fgY[fgCount]:i = YCO
    fgIMG[fgCount]:i = IMAGE
    fgOP[fgCount]:i = OPACITY
    fgCount = addlist.n
    :
end
/*
*-------------------------------
*
*  A D D M S G
*
*  Add an image to MESSAGE image list (uses bg tables)
*
*  In:  XCO, OFFSET, YCO, IMAGE (coded), OPACITY (bit 6 coded)
*
*-------------------------------
ADDMSG ldx msgX
 inx
 cpx #maxmsg
 bcs ]rts

 lda XCO
 sta msgX,X
 lda OFFSET
 sta msgOFF,X

 lda YCO
 sta msgY,X

 lda IMAGE
 sta msgIMG,X

 lda OPACITY
 sta msgOP,X

 stx msgX
]rts rts

*-------------------------------
*
*  A D D  W I P E
*
*  Add image to wipe list
*
*  In: XCO, YCO, height, width; A = color
*
*-------------------------------
ADDWIPE ldx wipeX
 inx
 cpx #maxwipe
 bcs ]rts

 sta wipeCOL,x
 lda blackflag ;TEMP
 beq :1 ;
 lda #$ff ;
 sta wipeCOL,x ;
:1
 lda XCO
 sta wipeX,x
 lda YCO
 sta wipeY,x

 lda height
 sta wipeH,x
 lda width
 sta wipeW,x

 stx wipeX
]rts rts

*/
//-------------------------------
//
//  A D D M I D
//
//  Add an image to MIDDLE image list
//
//  In: XCO, OFFSET, YCO, IMAGE, TABLE (number), OPACITY, FCharFace, FCharCU-CD-CL-CR
//      addmid.type: 0 = use fastlay (normal for floorpieces), 1 = use lay alone,
//                   2 = use lay with layrsave (normal for characters)
//      addmid.char: char tables (else bg tables)
//
//  PORT: TABLE is passed as midtable (a number), the drawing sets the symbol
//
//-------------------------------
ADDMID()
    addlist.n = midCount + 1
    tmp0 = addlist.n >= maxmid
    tmp0 ? :
    midTYP[midCount]:i = addmid.type
    midTYP[midCount]:m2 = addmid.char
    midX[midCount]:i = XCO
    midOFF[midCount]:i = OFFSET
    midY[midCount]:i = YCO
    midIMG[midCount]:i = IMAGE
    midTAB[midCount]:i = midtable
    midOP[midCount]:i = OPACITY
    // - left, + right --> + normal, - mirror
    midOP[midCount]:m2 = FCharFace == 0
    midCU[midCount]:i = FCharCU
    midCD[midCount]:i = FCharCD
    midCL[midCount]:i = FCharCL
    midCR[midCount]:i = FCharCR
    midCount = addlist.n
    :
end

//-------------------------------
//
//  ADDMID "E-Z" version
//
//  No offset, no mirroring, no cropping
//
//  In: XCO, YCO, IMAGE, OPACITY; addmid.type, addmid.char
//
//-------------------------------
ADDMIDEZ()
    OFFSET = 0
    : ADDMIDEZO()
end

ADDMIDEZO()
    addlist.n = midCount + 1
    tmp0 = addlist.n >= maxmid
    tmp0 ? :
    midTYP[midCount]:i = addmid.type
    midTYP[midCount]:m2 = addmid.char
    midX[midCount]:i = XCO
    midOFF[midCount]:i = OFFSET
    midY[midCount]:i = YCO
    midIMG[midCount]:i = IMAGE
    midTAB[midCount]:i = midtable
    midOP[midCount]:i = OPACITY
    midOP[midCount]:m2 = 0
    midCU[midCount]:i = 0
    midCL[midCount]:i = 0
    midCR[midCount]:i = 40
    midCD[midCount]:i = 192
    midCount = addlist.n
    :
end

//-------------------------------
//
//  A D D P E E L
//
//  (Call immediately after layrsave)
//  Add newly generated image to peel list
//
//-------------------------------
ADDPEEL()
    // -1 is layersave's signal to skip it
    tmp0 = PEELIMG < 0
    tmp0 ? :
    tmp0 = peelCount >= maxpeel
    tmp0 ? :
    peelX[peelCount]:i = PEELXCO
    peelY[peelCount]:i = PEELYCO
    peelW[peelCount]:i = PEELW
    peelH[peelCount]:i = PEELH
    peelIMG[peelCount]:i = PEELIMG
    peelCount += 1
    :
end

//-------------------------------
//
//  D R A W A L L
//
//  Draw everything in image lists
//
//  This is the only routine that calls HIRES routines.
//
//-------------------------------
DRAWALL()
    // Do general stuff like cls
    DOGEN()
    // "Peel off" characters (using the peel list we set up last frame; PORT: 2 frames ago with two pages)
    tmp0 = blackflag != 0
    tmp0 ? : DRAWALL.nopeel()
    SNGPEEL()
    : DRAWALL.nopeel()
end

DRAWALL.nopeel()
    // Zero just-used peel list
    ZEROPEEL()
    // TODO DRAWWIPE
    // Draw background plane images
    DRAWBACK()
    // Draw middle plane images (& save underlayers to now-clear peel list)
    DRAWMID()
    // Draw foreground plane images
    DRAWFORE()
    // TODO DRAWMSG
    :
end

//-------------------------------
//
//  D O  G E N
//
//  Do general stuff like clear screen
//
//-------------------------------
DOGEN()
    genCLS ? CLS()
    :
end
/*
*-------------------------------
*
*  D R A W W I P E
*
*  Draw wipe list (using "fastblack")
*
*-------------------------------
DRAWWIPE
 lda wipeX ;# of images in list
 beq ]rts ;list is empty

 lda #1 ;start with image #1
:loop pha
 tax

 lda wipeH,x
 sta IMAGE ;height
 lda wipeW,x
 sta IMAGE+1 ;width
 lda wipeX,X
 sta XCO ;x-coord
 lda wipeY,X
 sta YCO ;y-coord
 lda wipeCOL,X
 sta OPACITY ;color
 jsr fastblack

 pla
 clc
 adc #1
 cmp wipeX
 bcc :loop
 beq :loop
]rts rts
*/

//-------------------------------
//
//  D R A W B A C K
//
//  Draw b.g. list (using fastlay)
//
//-------------------------------
DRAWBACK()
    index = 0
    : DRAWBACK.loop()
end

DRAWBACK.loop()
    tmp0 = index >= bgCount
    tmp0 ? :
    IMAGE = bgIMG[index]:i
    setbgimg()
    XCO = bgX[index]:i
    YCO = bgY[index]:i
    OPACITY = bgOP[index]:i
    FASTLAY()
    index += 1
    : DRAWBACK.loop()
end

//-------------------------------
//
//  D R A W F O R E
//
//  Draw foreground list (using fastmask/fastlay)
//
//-------------------------------
DRAWFORE()
    index = 0
    : DRAWFORE.loop()
end

DRAWFORE.loop()
    tmp0 = index >= fgCount
    tmp0 ? :
    IMAGE = fgIMG[index]:i
    setbgimg()
    XCO = fgX[index]:i
    YCO = fgY[index]:i
    // opacity
    tmp0 = fgOP[index]:i == mask
    tmp0 ? DRAWFORE.domask()
    tmp0 = fgOP[index]:i != mask
    tmp0 ? DRAWFORE.dolay()
    index += 1
    : DRAWFORE.loop()
end

DRAWFORE.domask()
    : FASTMASK()
end

// fastlay for everything else
DRAWFORE.dolay()
    OPACITY = fgOP[index]:i
    : FASTLAY()
end
//-------------------------------
//
//  S N G   P E E L
//
//  Draw peel list (in reverse order) using "peel"
//
//-------------------------------
SNGPEEL()
    index = peelCount
    : SNGPEEL.loop()
end

SNGPEEL.loop()
    tmp0 = index <= 0
    tmp0 ? :
    index -= 1
    PEELIMG = peelIMG[index]:i
    PEELXCO = peelX[index]:i
    PEELYCO = peelY[index]:i
    PEELW = peelW[index]:i
    PEELH = peelH[index]:i
    PEEL()
    : SNGPEEL.loop()
end

//-------------------------------
//
//  D R A W M I D
//
//  Draw middle list (floorpieces & characters)
//
//-------------------------------
DRAWMID()
    index = 0
    : DRAWMID.loop()
end

DRAWMID.loop()
    tmp0 = index >= midCount
    tmp0 ? :
    IMAGE = midIMG[index]:i
    XCO = midX[index]:i
    YCO = midY[index]:i
    OPACITY = midOP[index]:i
    MIRROR = midOP[index]:m2
    // char tables or bg tables
    midTYP[index]:m2 ? DRAWMID.usechar()
    tmp0 = midTYP[index]:m2 == 0
    tmp0 ? setbgimg()
    tmp0 = midTYP[index]:i == 0
    tmp0 ? DRAWMID.fastlay()
    tmp0 = midTYP[index]:i == 1
    tmp0 ? DRAWMID.lay()
    tmp0 = midTYP[index]:i == 2
    tmp0 ? DRAWMID.layrsave()
    index += 1
    : DRAWMID.loop()
end

DRAWMID.usechar()
    midtable = midTAB[index]:i
    : setcharimg()
end

DRAWMID.fastlay()
    : FASTLAY()
end

// save underlayer in peel buffer & add to peel list, then lay down image
DRAWMID.layrsave()
    DRAWMID.setaddl()
    LAYRSAVE()
    ADDPEEL()
    : LAY()
end

DRAWMID.lay()
    DRAWMID.setaddl()
    : LAY()
end

// set additional params for lay
DRAWMID.setaddl()
    OFFSET = midOFF[index]:i
    LEFTCUT = midCL[index]:i
    RIGHTCUT = midCR[index]:i
    TOPCUT = midCU[index]:i
    BOTCUT = midCD[index]:i
    :
end
/*

*-------------------------------
*
*  D R A W M S G
*
*  Draw message list (using bg tables & lay)
*
*  OPACITY bit 6: 1 = layrsave, 0 = no layrsave
*
*-------------------------------
DRAWMSG
 lda msgX
 beq ]rts

 ldx #1
:loop stx index

 lda msgIMG,x
 sta IMAGE
 jsr setbgimg

 lda msgX,x
 sta XCO
 lda msgOFF,x
 sta OFFSET
 lda msgY,x
 sta YCO

 lda #0
 sta LEFTCUT
 sta TOPCUT
 lda #40
 sta RIGHTCUT
 lda #192
 sta BOTCUT

 lda msgOP,x
 sta OPACITY
 and #%01000000
 beq :1
* PORT: OPACITY bit 6 = layrsave flag -> m2
 lda OPACITY
 and #%10111111 ;bit 6 set: use layrsave
 sta OPACITY

 jsr layrsave
 jsr ADDPEEL

:1 jsr lay

 ldx index
 inx
 cpx msgX
 bcc :loop
 beq :loop
]rts rts
*/

//-------------------------------
//
//  S E T   B G   I M A G E
//
//  Out: TABLE = background image set
//
//-------------------------------
setbgimg()
    TABLE:s = BGTABLE
    :
end
//-------------------------------
//
//  S E T   C H A R   I M A G E
//
//  In: midtable = chtable # (0-7)
//  Out: TABLE = its image set
//
//-------------------------------
setcharimg()
    TABLE:s = chtables[midtable]:s
    :
end

//-------------------------------
//
//  D I M C H A R
//
//  Get dimensions of character
//  (Misc. routine for use by CTRL)
//
//  In: dimchar.image, dimchar.table
//  Out: dimchar.width (bytes), dimchar.height
//
//-------------------------------
DIMCHAR()
    TABLE:s = chtables[dimchar.table]:s
    dimchar.width = dimchar.image * 18
    dimchar.height = TABLE[dimchar.width + 1]:i
    dimchar.width = TABLE[dimchar.width]:i / 7
    :
end

//-------------------------------
//
//  C V T X
//
//  Convert X-coord from 280-res to byte/offset
//
//  In: cvtx.x (280-res, may be negative)
//  Out: XCO, OFFSET
//
//-------------------------------
CVTX()
    XCO = cvtx.x + 7000
    XCO /= 7
    XCO -= 1000
    OFFSET = XCO * 7
    OFFSET = cvtx.x - OFFSET
    :
end

//-------------------------------
//
//  Zero image lists (except peel lists)
//
//-------------------------------
ZEROLSTS()
    genCLS = 0
    wipeCount = 0
    bgCount = 0
    midCount = 0
    objCount = 0
    fgCount = 0
    msgCount = 0
    :
end
//-------------------------------
//
//  Zero peel list & buffer
//
//  PORT: one list instead of one per page
//
//-------------------------------
ZEROPEELS()
    peelCount = 0
    :
end

ZEROPEEL()
    peelCount = 0
    PEELBUF = 0
    :
end
/*

*-------------------------------
*
*  Joystick/keyboard routines
*
*-------------------------------
*
*  Get input from selected/deselected device
*
*  In: kbdX, kbdY, joyX, joyY, BTN0, BTN1, ManCtrl
*
*  Out: JSTKX, JSTKY, btn
*
*-------------------------------
GETSELECT
 lda joyon ;joystick selected?
 bne getjoy ;yes--use jstk
 beq getkbd ;no--use kbd

GETDESEL
 lda joyon
 bne getkbd
 beq getjoy

getjoy lda joyX
 sta JSTKX
 lda joyY
 sta JSTKY

 lda BTN1
 ldx ManCtrl ;When manual ctrl is on, btn 0 belongs
 bmi :1 ;to kbd and btn 1 to jstk.  With manual ctrl
 ora BTN0 ;off, btns can be used interchangeably.
:1 sta btn
 rts

getkbd lda kbdX
 sta JSTKX
 lda kbdY
 sta JSTKY

 lda BTN0
 ldx ManCtrl
 bmi :1
 ora BTN1
:1 sta btn
]rts rts

*-------------------------------
*
*  Read controller (jstk & buttons)
*
*  Out: joyX-Y, BTN0-1
*
*-------------------------------
CONTROLLER
 jsr JREAD ;read jstk

 jmp BREAD ;& btns

*-------------------------------
*
*  Read joystick
*
*  Out: joyX-Y
*
*  joyX: -1 = left, 0 = center, +1 = right
*  joyY: -1 = up, 0 = center, +1 = down
*
*-------------------------------
JREAD
 lda joyon
 beq ]rts
 jsr PREAD ;read game pots

 ldx #0
 jsr cvtpdl
 inx
 jsr cvtpdl

* Reverse joyY?

 lda jvert
 beq :1

 lda #0
 sec
 sbc joyY
 sta joyY

* Reverse joyX?

:1 lda jhoriz
 beq ]rts

 lda #0
 sec
 sbc joyX
 sta joyX
]rts rts

*-------------------------------
*
*  Read buttons
*
*  Out: BTN0-1
*
*-------------------------------
BREAD
 lda jbtns
 bne :1 ;buttons switched

 lda $c061
 ldx $c062
:2 sta BTN0
 stx BTN1
 rts

:1 ldx $c062
 lda $c061
 jmp :2

*-------------------------------
*
*  (Temp routine--for builder only)
*
*-------------------------------
BUTTONS
 do EditorDisk
 ldx BTN0 ;"raw"
 lda #0
 sta BUTT0
 lda b0down ;last button value
 stx b0down
 and #$80
 bne :rdbtn1
 stx BUTT0

:rdbtn1 ldx BTN1
 lda #0
 sta BUTT1
 lda b1down
 stx b1down
 and #$80
 bne :rdjup
 stx BUTT1

:rdjup lda joyY
 bmi ]rts
 lda #0
 sta JSTKUP ;jstk is not up--clear JSTKUP
 fin

]rts rts

*-------------------------------
*
*  Convert raw counter value (approx. 0-70) to -1/0/1
*
*  In: X = paddle # (0 = horiz, 1 = vert)
*
*-------------------------------
cvtpdl
 lda joyX,x
 cmp jthres1x,x
 bcs :1
 lda #-1
 bne :3
:1 cmp jthres2x,x
 bcs :2
 lda #0
 beq :3
:2 lda #1
:3 sta joyX,x
]rts rts

*-------------------------------
*
*  Read game pots
*
*  Out: Raw counter values (approx. 0-70) in joyX-Y
*
*-------------------------------
PREAD
 lda #0
 sta joyX
 sta joyY

 lda $c070 ;Reset timers

:loop ldx #1
:1 lda $c064,x ;Check timer input
 bpl :beat
 inc joyX,x ;Still high; increment counter
:nextpdl dex
 bpl :1

 lda $C064
 ora $C065
 bpl ]rts ;Both inputs low: we're done

 lda joyX
 ora joyY
 bpl :loop ;Do it again
]rts rts

:beat nop
 bpl :nextpdl ;Kill time

*-------------------------------
*
*  Select jstk & define current joystick posn as center
*
*  Out: jthres1-2x, jthres1-2y
*
*-------------------------------
SETCENTER
 jsr normspeed ;IIGS

 lda #$ff
 sta joyon ;Joystick on

 lda #0
 sta jvert
 sta jhoriz
 sta jbtns ;set normal params

 jsr PREAD ;get raw jstk values

 lda joyX
 ora joyY
 bmi :nojoy ;No joystick connected

 lda joyX
 sec
 sbc #cwidthx
 sta jthres1x
 lda joyX
 clc
 adc #cwidthx
 sta jthres2x

 lda joyY
 sec
 sbc #cwidthy
 sta jthres1y
 lda joyY
 clc
 adc #cwidthy
 sta jthres2y
 rts

:nojoy lda #0
 sta joyon
]rts rts

*-------------------------------
*
*  Move a block of memory
*
*  In: A < X.Y
*
*  20 < 40.60 means 2000 < 4000.5fffm
*  WARNING: If x >= y, routine will wipe out 64k
*
*-------------------------------
MOVEMEM sta ]dest+1
 stx ]source+1
 sty ]endsourc+1

 ldy #0
 sty ]dest
 sty ]source
 sty ]endsourc

:loop lda (]source),y
 sta (]dest),y
 iny
 bne :loop

 inc ]source+1
 inc ]dest+1
 lda ]source+1
 cmp ]endsourc+1
 bne :loop
 rts

*-------------------------------
*
*  G  T  O  N  E
*
*  Call this routine to confirm special-key presses
*  & any other time we want to bypass normal sound interface
*
*-------------------------------
SK1Pitch = 15
SK1Dur = 50

GTONE ldy #SK1Pitch
 ldx #>SK1Pitch
 lda #SK1Dur
 jmp tone

*-------------------------------
*
*  Whoop speaker (like RW18)
*
*-------------------------------
WHOOP
 ldy #0
:1 tya
 bit $c030
:2 sec
 sbc #1
 bne :2
 dey
 bne :1
]rts rts

*-------------------------------
*
*  Produce tone
*
*  In: y-x = pitch lo-hi
*      a = duration
*
*-------------------------------
tone
 sty :pitch
 stx :pitch+1
:outloop bit $c030
 ldx #0
:midloop ldy #0
:inloop iny
 cpy :pitch
 bcc :inloop
 inx
 cpx :pitch+1
 bcc :midloop
 sec
 sbc #1
 bne :outloop
 rts

:pitch ds 2

*-------------------------------
*
* Copy one hires page to the other
*
* In: PAGE = dest scrn (00/20)
*
*-------------------------------
COPYSCRN
 lda PAGE
 clc
 adc #$20
 sta IMAGE+1 ;dest addr
 eor #$60
 sta IMAGE ;org addr

 jmp copy2000

*-------------------------------
*
*  Generate random number
*
*  RNDseed := (5 * RNDseed + 23) mod 256
*
*-------------------------------
RND
* PORT: gameplay randomness: keep the LCG on m256
 lda RNDseed
 asl
 asl
 clc
 adc RNDseed
 clc
 adc #23
 sta RNDseed
]rts rts

*-------------------------------
*
*  Calls to hires & master routines
*
*  Hires & master routines are in main lc & use main zp;
*  rest of code uses aux lc, zp.
*
*-------------------------------
*
*  Master
*
*-------------------------------
LOADLEVEL sta ALTZPoff ;main l.c.
 jsr _loadlevel
 sta ALTZPon ;aux l.c.
 rts

ATTRACTMODE sta ALTZPoff
 jsr _attractmode
 sta ALTZPon
 rts

CUTPRINCESS sta ALTZPoff
 jsr _cutprincess
 sta ALTZPon
 rts

RELOAD sta ALTZPoff
 jsr _reload
 sta ALTZPon
 rts

LOADSTAGE2 sta ALTZPoff
 jsr _loadstage2
 sta ALTZPon
 rts

SAVEGAME sta ALTZPoff
 jsr _savegame
 sta ALTZPon
 rts

LOADGAME sta ALTZPoff
 jsr _loadgame
 sta ALTZPon
 rts

DOSTARTGAME sta ALTZPoff
 jmp _dostartgame

EPILOG sta ALTZPoff
 jmp _epilog

LOADALTSET sta ALTZPoff
 jsr _loadaltset
 sta ALTZPon
 rts

SCREENDUMP sta ALTZPoff
 jsr _screendump
 sta ALTZPon
 rts

*-------------------------------
*
* Edmaster (editor disk only)
*
*-------------------------------
 do EditorDisk

SAVELEVEL sta ALTZPoff
 jsr _savelevel
 sta ALTZPon
 rts

SAVELEVELG sta ALTZPoff
 jsr _savelevelg
 sta ALTZPon
 rts

READDIR sta ALTZPoff
 jsr _readdir
 sta ALTZPon
 rts

WRITEDIR sta ALTZPoff
 jsr _writedir
 sta ALTZPon
 rts

GOBUILD sta ALTZPoff
 jsr _gobuild
 sta ALTZPon
 rts

GOGAME sta ALTZPoff
 jsr _gogame
 sta ALTZPon
 rts

EDREBOOT sta ALTZPoff
 jsr _edreboot
 sta ALTZPon
 rts

 else
SAVELEVEL
SAVELEVELG
READDIR
WRITEDIR
GOBUILD
GOGAME
EDREBOOT rts
 fin

*-------------------------------
*
*  Hires
*
*-------------------------------
CLS jsr prehr
 sta ALTZPoff
 jsr _cls
 sta ALTZPon
 rts

LAY jsr prehr
 sta ALTZPoff
 jsr _lay
 sta ALTZPon
 rts

FASTLAY jsr prehr
 sta ALTZPoff
 jsr _fastlay
 sta ALTZPon
 rts

LAYRSAVE jsr prehr
 sta ALTZPoff
 jsr _layrsave
 sta ALTZPon
 jmp posthr

LRCLS sta scrncolor ;In: A = screen color
 sta ALTZPoff
 jsr _lrcls
 sta ALTZPon
 rts

FASTMASK jsr prehr
 sta ALTZPoff
 jsr _fastmask
 sta ALTZPon
 rts

FASTBLACK jsr prehr
 sta ALTZPoff
 jsr _fastblack
 sta ALTZPon
 rts

PEEL jsr prehr
 sta ALTZPoff
 jsr _peel
 sta ALTZPon
 rts

GETWIDTH jsr prehr
 sta ALTZPoff
 jsr _getwidth
 sta ALTZPon
 rts

COPY2000 jsr prehr
 sta ALTZPoff
 jsr _copy2000
 sta ALTZPon
 rts

COPY2000AM jsr prehr
 sta ALTZPoff
 jsr _copy2000am
 sta ALTZPon
 rts

COPY2000MA jsr prehr
 sta ALTZPoff
 jsr _copy2000ma
 sta ALTZPon
 rts

SETFASTAUX
 sta ALTZPoff
 jsr _setfastaux
 sta ALTZPon
 rts

SETFASTMAIN
 sta ALTZPoff
 jsr _setfastmain
 sta ALTZPon
 rts

INVERTY
 sta ALTZPoff
 jsr _inverty
 sta ALTZPon
 rts

*-------------------------------
*
*  Call sound routines (in aux l.c. bank 1)
*  Exit with bank 2 switched in
*
*-------------------------------
]bank1in bit RWBANK1
 bit RWBANK1
 rts

MINIT jsr ]bank1in
 jsr CALLMINIT
]bank2in bit RWBANK2
 bit RWBANK2
 rts

MPLAY jsr ]bank1in
 jsr CALLMPLAY
 jmp ]bank2in

*-------------------------------
*
*  Call aux l.c. routines from MASTER (main l.c.)
*
*-------------------------------
XMINIT sta ALTZPon
 jsr MINIT
 sta ALTZPoff
 rts

XMPLAY sta ALTZPon
 jsr MPLAY
 sta ALTZPoff
 rts

XTITLE sta ALTZPon
 jsr titlescreen
 sta ALTZPoff
 rts

XPLAYCUT sta ALTZPon
 jsr playcut ;in subs
 sta ALTZPoff
 rts

XMOVEMUSIC sta ALTZPon
 jsr movemusic ;in misc
 sta ALTZPoff
 rts

*-------------------------------
*
* Copy hires params from aux to main z.p.
*
* (Enter & exit w/ ALTZP on)
*
*-------------------------------
prehr
 ldx #$17
:loop sta ALTZPon ;aux zp
 lda $00,x
 sta ALTZPoff ;main zp
 sta $00,x
 dex
 bpl :loop
 sta ALTZPon
 rts

*-------------------------------
*
* Copy hires params from main to aux z.p.
*
* (Enter & exit w/ ALTZP on)
*
*-------------------------------
posthr
 ldx #$17
:loop sta ALTZPoff
 lda $00,x
 sta ALTZPon
 sta $00,x
 dex
 bpl :loop
]rts rts

*-------------------------------
*
*  Save master copy of blueprint in l.c. bank 1
*
*-------------------------------
SAVEBLUE
 jsr ]bank1in
 lda #>$d700
 ldx #>$b700
 ldy #>$b700+$900
 jsr movemem
 jmp ]bank2in

SAVEBINFO
 jsr ]bank1in
 lda #>$d000
 ldx #>$a600
 ldy #>$a600+$600
 jsr movemem
 jmp ]bank2in

*-------------------------------
*
* Reload master copy of blueprint from l.c. bank 1
*
*-------------------------------
RELOADBLUE
 jsr ]bank1in
 lda #>$b700
 ldx #>$d700
 ldy #>$d700+$900
 jsr movemem
 jmp ]bank2in

RELOADBINFO
 jsr ]bank1in
 lda #>$a600
 ldx #>$d000
 ldy #>$d000+$600
 jsr movemem
 jmp ]bank2in

*-------------------------------
*
*  Display lo-res page 1
*
*-------------------------------
GR jmp gtone ;temp!
*/

//-------------------------------
// The following routines properly belong to FRAMEADV
// but have been moved here for lack of space
//-------------------------------
//
//  C A L C   B L U E
//
//  Given:  CALCBLUE.scrn, 1-24
//  Return: blue, index of the screen's first block in BLUETYPE and BLUESPEC
//
//  If 0...
//    In game: returns garbage (blue unchanged)
//    In builder: returns menu data (PORT: editor dropped)
//
//-------------------------------
CALCBLUE.scrn := grafix.locals[2]:i

CALCBLUE()
    tmp0 = CALCBLUE.scrn == 0
    tmp0 ? :
    blue = CALCBLUE.scrn - 1
    blue *= 30
    :
end

/*
*-------------------------------
*
*  Z E R O   R E D
*
*  zero redraw buffers
*
*-------------------------------
ZERORED
 lda #0
 ldy #29
:loop sta redbuf,y
 sta fredbuf,y
 sta floorbuf,y
 sta halfbuf,y
 sta wipebuf,y
 sta movebuf,y
 sta objbuf,y
 dey
 bpl :loop

 ldy #9
:loop2 sta topbuf,y
 dey
 bpl :loop2

 rts

*-------------------------------
*
* PORT: MSYS interface -> music player on /dev/waves
*  Routines to interface with MSYS (Music System II)
*
*-------------------------------
*
* Switch zero page
*
*-------------------------------
switchzp
 ldx #31
:loop ldy savezp,x
 lda $00,x
 sta savezp,x
 tya
 sta $00,x
 dex
 bpl :loop
 rts

*-------------------------------
*
*  Call MINIT
*
*  In: A = song #
*
*-------------------------------
CALLMINIT
 pha
 jsr switchzp
 pla
 jsr _minit
 jmp switchzp

*-------------------------------
*
*  Call MPLAY
*
*  Out: A = song #
*  (Most songs set song # = 0 when finished)
*
*-------------------------------
CALLMPLAY
 lda soundon
 and musicon
 beq :silent

 jsr switchzp
 jsr _mplay ;returns INDEX
 pha
 jsr switchzp
 pla
 rts

:silent lda #0
]rts rts

*-------------------------------
*
*  M U S I C   K E Y S
*
*  Call while music is playing
*
*  Esc to pause, Ctrl-S to turn sound off
*  Return A = ASCII value (FF for button)
*  Clear hibit if it's a key we've handled
*
*-------------------------------
MUSICKEYS
 lda $c000
 sta keypress
 bpl :nokey
 sta $c010

 cmp #ESC
 bne :cont
:froze lda $c000
 sta keypress
 bpl :froze
 sta $c010
 cmp #ESC
 bne :cont
 and #$7f
 rts

:cont cmp #ksound
 bne :3
 lda soundon
 eor #1
 sta soundon
:21 beq :2
 jsr gtone
:2 lda #0
 rts

:3 cmp #kmusic
 bne :1
 lda musicon
 eor #1
 sta musicon
 jmp :21

:nobtn lda keypress
 rts
:1
:nokey lda $c061
 ora $c062
 bpl :nobtn
 lda #$ff
]rts rts

*===============================
vblflag ds 1
*-------------------------------
*
* Wait for vertical blank (IIe/IIGS)
*
*-------------------------------
VBLANK
:loop1 lda $c019
 bpl :loop1
:loop lda $c019
 bmi :loop ;wait for beginning of VBL interval
]rts rts

*-------------------------------
*
* Wait for vertical blank (IIc)
*
*-------------------------------
VBLANKIIc
 cli ;enable interrupts

:loop1 bit vblflag
 bpl :loop1 ;wait for vblflag = 1
 lsr vblflag ;...& set vblflag = 0

:loop2 bit vblflag
 bpl :loop2
 lsr vblflag

 sei
 rts

* Interrupt jumps to ($FFFE) which points back to VBLI

VBLI
 bit $c019
 sta $c079 ;enable IOU access
 sta $c05b ;enable VBL int
 sta $c078 ;disable IOU access
 sec
 ror vblflag ;set hibit
:notvbl rti

*-------------------------------
*
* Initialize VBLANK vector with correct routine
* depending on whether or not machine is IIc
*
*-------------------------------
InitVBLANK
 lda $FBC0
 bne ]rts ;not a IIc--use VBLANK

 sta RAMWRTaux

 lda #VBLANKIIc
 sta VBLvect+1
 lda #>VBLANKIIc
 sta VBLvect+2

 sei ;disable interrupts
 sta $c079 ;enable IOU access
 sta $c05b ;enable VBL int
 sta $c078 ;disable IOU access

]rts rts

*-------------------------------
*
*  Is this a IIGS?
*
*  Out: IIGS (0 = no, 1 = yes)
*       If yes, set control panel to default settings
*       Exit w/RAM bank 2 switched in
*
*  Also initializes VBLANK routine
*
*-------------------------------
CHECKIIGS
 do EditorDisk
 else

 bit USEROM
 bit USEROM

 lda $FBB3
 cmp #6
 bne * ;II/II+/III--we shouldn't even be here
 sec
 jsr $FE1F
 bcs :notGS

 lda #1
 bne :set

:notGS lda #0
:set sta IIGS

 jsr InitVBLANK

 bit RWBANK2
 bit RWBANK2
]rts rts

*-------------------------------
*
*  Temporarily set fast speed (IIGS)
*
*-------------------------------
 xc
FASTSPEED
 lda IIGS
 beq ]rts

 lda #$80
 tsb $C036 ;fast speed
]rts rts

*-------------------------------
*
* Restore speed to normal (& bg & border to black)
*
*-------------------------------
NORMSPEED
 lda IIGS
 beq ]rts

 xc
 lda $c034
 and #$f0
 sta $c034 ;black border

 lda #$f0
 sta $c022 ;black bg, white text

 lda #$80
 trb $c036 ;normal speed
 xc off

 rts

*-------------------------------
*
*  Read control panel parameter (IIGS)
*
*  In: Y = location
*  Out: A = current setting
*
*-------------------------------
 xc
 xc
getparam
 lda IIGS
 beq ]rts

 clc
 xce
 rep $30
 pha
 phy
 ldx #$0C03
 hex 22,00,00,E1 ;jsl E10000
 pla
 sec
 xce
 tay
 rts

*-------------------------------
*
* Set control panel parameter (IIGS only)
*
* In: A = desired value, Y = location
*
*-------------------------------
setparam
 clc
 xce
 rep $30
 and #$ff
 pha
 phy
 ldx #$B03
 hex 22,00,00,E1 ;jsl E10000
 sec
 xce
 rts

 xc off

*-------------------------------
 lst
eof ds 1
 usr $a9,4,$0000,*-org
 lst off
*/
