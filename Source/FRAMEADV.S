// frameadv
// PORT: the editor disk variant (EditorDisk) is dropped
//-------------------------------

initsettings[]
    188 0                               // gmaxval, gminval
end

frameadv.locals[24:i 6:m]
end
index := frameadv.locals[0]:i
rowno := frameadv.locals[1]:i           // 0 = top row, 2 = bottom row
colno := frameadv.locals[2]:i           // 0 = leftmost column, 9 = rightmost
yindex := frameadv.locals[3]:i          // block # (0-29)
objid := frameadv.locals[4]:i
state := frameadv.locals[5]:i
stateflag := frameadv.locals[5]:m2      // BLUESPEC bit 7
Ay := frameadv.locals[6]:i
Dy := frameadv.locals[7]:i
gateposn := frameadv.locals[8]:i
gatebot := frameadv.locals[9]:i
xsave := frameadv.locals[10]:i
blockxco := frameadv.locals[11]:i
switches := frameadv.locals[12]:i
obj1 := frameadv.locals[13]:i
obj2 := frameadv.locals[14]:i
blockthr := frameadv.locals[15]:i
potion := frameadv.locals[16]:i         // BLUEPOTION of the block
// Arguments and results (the original's registers)
getobjid.y := frameadv.locals[17]:i
getobjid.id := frameadv.locals[18]:i
getloosey.state := frameadv.locals[19]:i
getloosey.flag := frameadv.locals[1]:m2
getloosey.y := frameadv.locals[20]:i
getpiecea.image := frameadv.locals[21]:i
checkc.visible := frameadv.locals[2]:m2
frameadv.y := frameadv.locals[22]:i
frameadv.t := frameadv.locals[23]:i
drawd.drawn := frameadv.locals[3]:m2

SURE.save[2:i]
end

//-------------------------------
//
//  Draw entire 10 x 3 screen from scratch
//
//-------------------------------
SURE()
    // clear screen
    genCLS = 1
    // draw on bg plane
    setback()
    // get 3 rightmost blocks of screen to left
    getprev()
    // get blueprint base addr
    CALCBLUE.scrn = SCRNUM
    CALCBLUE()
    // Draw 3 rows of 10 blocks (L-R, T-B)
    rowno = 2
    : SURE.row()
end

SURE.row()
    // get Y-coord for bottom of D-section
    Dy = BlockBot[rowno + 1]:i
    // & A-section
    Ay = Dy - 3
    yindex = rowno * 10
    // get objid & state of preceding block
    PRECED = PREV[rowno]:i
    spreced = sprev[rowno]:i
    sprecedflag = sprev[rowno]:m2
    // get 10 topmost blocks of screen below
    getbelow()
    colno = 0
    : SURE.loop()
end

SURE.loop()
    // get X-coord for A-section
    XCO = colno * 4
    blockxco = XCO
    // get object id# of current block
    getobjid.y = yindex
    getobjid()
    objid = getobjid.id
    // Redraw entire block
    RedBlockSure()
    // Move on to next block
    PRECED = objid
    spreced = state
    sprecedflag = stateflag
    yindex += 1
    colno += 1
    // ...until we've done 10 blocks
    tmp0 = colno < 10
    tmp0 ? : SURE.loop()
    // ...and 3 rows
    tmp0 = rowno == 0
    tmp0 ? : SURE.done()
    rowno -= 1
    : SURE.row()
end

// Now draw bottom row of screen above (D-sections only)
SURE.done()
    // bottom row of scrn above
    rowno = 2
    // get screen Y-coords
    Dy = 2
    Ay = -1
    yindex = 20
    PRECED = 0
    // save current values & pretend we're on screen above
    SURE.save[0]:i = scrnBelow
    SURE.save[1]:i = scrnBelowL
    scrnBelow = SCRNUM
    scrnBelowL = scrnLeft
    // Draw 10 blocks, L-R
    getbelow()
    CALCBLUE.scrn = scrnAbove
    CALCBLUE()
    colno = 0
    : SURE.dloop()
end

SURE.dloop()
    XCO = colno * 4
    blockxco = XCO
    // If screen above is null screen, draw a row of solid floorpieces
    getobjid.id = floor
    getobjid.y = yindex
    tmp0 = scrnAbove != 0
    tmp0 ? getobjid1()
    objid = getobjid.id
    // Draw D-section
    RedDSure()
    PRECED = objid
    spreced = state
    sprecedflag = stateflag
    yindex += 1
    colno += 1
    tmp0 = colno < 10
    tmp0 ? : SURE.dloop()
    // Restore original screen values
    scrnBelowL = SURE.save[1]:i
    scrnBelow = SURE.save[0]:i
    :
end
/*
FAST
 jsr getprev

 lda SCRNUM
 jsr calcblue

 lda #0
 ldy #20
 jsr metbufs3 ;If strength meter is in danger of
 sta redkidmeter ;being overwritten, mark it for redraw

 lda #0
 ldy #28
 jsr metbufs2
 sta redoppmeter ;opponent meter too

 lda #30
 sta yindex
 jsr drawobjs ;Draw o.s. characters first

*  Draw 3 rows of 10 blocks (L-R, T-B)

 ldy #2
:row sty rowno

 lda BlockBot+1,y
 sta Dy
 sec
 sbc #3
 sta Ay

 lda Mult10,y
 sta yindex

 lda PREV,y
 sta PRECED
 lda sprev,y
 sta spreced

 jsr getbelow

 lda #0
 sta colno

:loop asl
 asl
 sta XCO
 sta blockxco

 ldy yindex
 jsr getobjid
 sta objid

 jsr RedBlockFast

 lda objid
 sta PRECED
 lda state
 sta spreced

 inc yindex
 inc colno

 lda colno
 cmp #10
 bcs :nextln
 jmp :loop

:nextln ldy rowno
 beq :cont
 dey
 jmp :row

* Now draw bottom row of screen above (D-sections only)

:cont jsr setback

 ldy #2
 sty rowno

 lda #2
 sta Dy
 lda #-1
 sta Ay

 lda Mult10,y
 sta yindex

 lda #0
 sta PRECED

 lda scrnBelow
 pha
 lda scrnBelowL
 pha

 lda SCRNUM
 sta scrnBelow
 lda scrnLeft
 sta scrnBelowL

 jsr getbelow

 lda scrnAbove
 beq :done
 jsr calcblue

 lda #0
 sta colno
:dloop
 asl
 asl
 sta blockxco
 sta XCO

 ldy yindex
 jsr getobjid1
 sta objid

 jsr RedDFast

 lda objid
 sta PRECED
 lda state
 sta spreced

 inc yindex
 inc colno

 lda colno
 cmp #10
 bcc :dloop

:done
 pla
 sta scrnBelowL
 pla
 sta scrnBelow

* Now draw comix (impact stars) & strength meters

 lda #$ff
 sta yindex
 jsr drawobjs ;draw comix (index = -1)

 do EditorDisk
 lda inbuilder
 bne ]rts
 fin

 jmp updatemeters
*/

//-------------------------------
//
//  Redraw entire block
//
//-------------------------------
RedBlockSure()
    // C-section of piece below & to left
    drawc()
    drawmc()
    // B-section of piece to left
    drawb()
    drawmb()
    // D-section
    drawd()
    drawmd()
    // A-section
    drawa()
    drawma()
    // A-section frontpiece
    // (Note: This is necessary in case we do a layersave before we get to f.g. plane)
    : drawfrnt()
end

//-------------------------------
//
// Redraw entire D-section
//
//-------------------------------
RedDSure()
    drawc()
    drawmc()
    drawb()
    drawd()
    drawmd()
    : drawfrnt()
end
/*
*-------------------------------
*
*  Partial block redraw (as specified by redraw buffers)
*
*-------------------------------
RedBlockFast
 lda wipebuf,y ;is wipebuf marked?
 beq :skipwipe ;no--skip it
 sec
 sbc #1
 sta wipebuf,y ;decrement wipebuf

 jsr wipesq ;& wipe this block!

 ldy yindex

:skipwipe
 lda redbuf,y
 beq :skipred
 sec
 sbc #1
 sta redbuf,y

 jsr setback
 jsr RedBlockSure

 ldy yindex
 bpl :skipmove

:skipred
 lda movebuf,y
 beq :skipmove
 sec
 sbc #1
 sta movebuf,y

 jsr setback
 jsr drawmc
 jsr drawmb
 jsr drawma

 ldy yindex

:skipmove
 lda floorbuf,y
 beq :skipfloor
 sec
 sbc #1
 sta floorbuf,y

 jsr setmid
 jsr drawfloor

 ldy yindex
 bpl :skiphalf

:skipfloor
 lda halfbuf,y
 beq :skiphalf
 sec
 sbc #1
 sta halfbuf,y

 jsr setmid
 jsr drawhalf

 ldy yindex

:skiphalf
 lda objbuf,y
 beq :skipobj

 lda #0
 sta objbuf,y

 jsr drawobjs ;draw all objects in this block

 lda blockxco
 sta XCO

 ldy yindex

:skipobj
 lda fredbuf,y
 beq :skipfred
 sec
 sbc #1
 sta fredbuf,y

 jsr drawfrnt

 ldy yindex

:skipfred
]rts rts

*-------------------------------
*
*  Partial D-section redraw
*
*-------------------------------
RedDFast
 ldy colno
 lda topbuf,y ;is topbuf marked?
 beq :skip ;no--skip it
 sec
 sbc #1
 sta topbuf,y

 jsr wiped
 jsr drawc
 jsr drawmc
 jsr drawb
 jsr redrawd ;(both bg and fg)
 jsr drawmd
 jsr drawfrnt
:skip
]rts rts

*-------------------------------
*
*  Draw objects
*
*  Draw object/s with index # = yindex
*  (Add appropriate images to mid list)
*
*-------------------------------
drawobjs

* Go through obj list looking for objINDX = yindex

 lda objX
 beq :rts

 ldy #0 ;y = sort list index
 ldx #1 ;x = object list index

:loop lda objINDX,x
 cmp yindex
 bne :next
;Found a match--add object to sort list
 txa
 iny
 sta sortX,y

:next inx
 cpx objX
 bcc :loop
 beq :loop

 cpy #0
 beq :rts
 sty sortX ;# of objects in sort list

* Sort them into back-to-front order

 jsr sortlist

* Transfer sorted objects from obj list to mid list

 ldx #1
:loop2
 stx xsave

 lda sortX,x
 tax ;obj list index

 jsr drawobjx ;draw object #x

 ldx xsave
 inx
 cpx sortX
 bcc :loop2
 beq :loop2
;Done
:rts rts
*/

//-------------------------------
//
//  Get objids & states of 3 rightmost blocks
//  of left-neighboring screen
//
//  Out: PREV/sprev [0-2]
//
//-------------------------------
getprev()
    tmp0 = SCRNUM == 0
    tmp0 ? : getprev.isnull()
    tmp0 = scrnLeft == 0
    tmp0 ? : getprev.blackscrn()
    : getprev.cont()
end

// screen to left
getprev.cont()
    CALCBLUE.scrn = scrnLeft
    CALCBLUE()
    getobjid.y = 9
    getprev.get()
    getobjid.y = 19
    getprev.get()
    getobjid.y = 29
    : getprev.get()
end

getprev.get()
    getobjid1()
    frameadv.y = getobjid.y / 10
    PREV[frameadv.y]:i = getobjid.id
    sprev[frameadv.y]:i = state
    sprev[frameadv.y]:m2 = stateflag
    :
end

// this scrn is null screen
getprev.isnull()
    tmp0 = scrnLeft != 0
    tmp0 ? : getprev.cont()
    : getprev.blackscrn()
end

// screen to left is null scrn
getprev.blackscrn()
    block(3, 0, 1, copy, PREV[]:i, solidblock)
    block(3, 0, 1, copy, sprev[]:i, 0)
    block(3, 0, 1, copy, sprev[]:m2, 0)
    :
end

//-------------------------------
//
//  Get objids & states of 10 blocks in row below,
//  1 block to left
//
//  In:  rowno
//  Out: BELOW/SBELOW [0-9]
//
//-------------------------------
getbelow()
    tmp0 = rowno < 2
    tmp0 ? : getbelow.onscr()
    // Looking below bottom row
    tmp0 = scrnBelow == 0
    tmp0 ? : getbelow.belowblack()
    CALCBLUE.scrn = scrnBelow
    CALCBLUE()
    // skip rmost
    getobjid.y = 8
    : getbelow.loop()
end

getbelow.loop()
    getobjid()
    frameadv.y = getobjid.y + 1
    BELOW[frameadv.y]:i = getobjid.id
    SBELOW[frameadv.y]:i = state
    SBELOW[frameadv.y]:m2 = stateflag
    getobjid.y -= 1
    tmp0 = getobjid.y >= 0
    tmp0 ? : getbelow.loop()
    : getbelow.cont1()
end

getbelow.cont1()
    // screen to l.l. is black
    tmp0 = scrnBelowL == 0
    tmp0 ? : getbelow.llblack()
    CALCBLUE.scrn = scrnBelowL
    CALCBLUE()
    // u.r. block
    getobjid.y = 9
    getobjid()
    BELOW[0]:i = getobjid.id
    SBELOW[0]:i = state
    SBELOW[0]:m2 = stateflag
    : getbelow.done()
end

// restore SCRNUM
getbelow.done()
    CALCBLUE.scrn = SCRNUM
    : CALCBLUE()
end

// "ONSCREEN": Looking below top or middle row
getbelow.onscr()
    BELOW[0]:i = PREV[rowno + 1]:i
    SBELOW[0]:i = sprev[rowno + 1]:i
    SBELOW[0]:m2 = sprev[rowno + 1]:m2
    getobjid.y = yindex + 10
    frameadv.y = 1
    : getbelow.loop1()
end

getbelow.loop1()
    getobjid()
    BELOW[frameadv.y]:i = getobjid.id
    SBELOW[frameadv.y]:i = state
    SBELOW[frameadv.y]:m2 = stateflag
    getobjid.y += 1
    frameadv.y += 1
    tmp0 = frameadv.y < 10
    tmp0 ? : getbelow.loop1()
    :
end

// Look below null screen
getbelow.belowblack()
    block(9, 0, 1, copy, BELOW[1]:i, 1)
    : getbelow.cont1()
end

getbelow.llblack()
    BELOW[0]:i = solidblock
    // sorry Lance!
    tmp0 = level == 12
    tmp0 ? BELOW[0]:i = space
    : getbelow.done()
end
/*
*-------------------------------
*
*  L O A D   O B J E C T
*
*  Load vars with object data
*
*  In:  x = object table index
*       X, OFF, Y, IMG, FACE, TYP, CU, CD, CL, CR, TAB
*
*  Out: XCO, OFFSET, YCO, IMAGE, TABLE
*       FCharFace, FCharCU-CD-CL-CR
*       A = objTYP
*
*-------------------------------
loadobj
 lda objX,x
 sta FCharX
 sta XCO

 lda objOFF,x
 sta OFFSET

 lda objY,x
 sta FCharY
 sta YCO

 lda objIMG,x
 sta IMAGE

 lda objTAB,x
 sta TABLE

 lda objFACE,x
 sta FCharFace

 lda objCU,x
 sta FCharCU
 lda objCD,x
 sta FCharCD
 lda objCL,x
 sta FCharCL
 lda objCR,x
 sta FCharCR

 lda objTYP,x
]rts rts
*/

//-------------------------------
//
//  D R A W   F R O N T
//
//-------------------------------
drawfrnt()
    // special case
    tmp0 = PRECED == gate
    tmp0 ? DrawGateBF()
    tmp0 = objid == slicer
    tmp0 ? : drawslicerf()
    IMAGE = fronti[objid]:i
    tmp0 = objid == flask
    tmp0 ? drawfrnt.isflask()
    tmp0 = IMAGE == 0
    tmp0 ? :
    YCO = fronty[objid]:i + Ay
    XCO = frontx[objid]:i + blockxco
    tmp0 = objid >= archtop2
    tmp0 ? : drawfrnt.store()
    tmp0 = BGset1 == 1
    tmp0 ? : drawfrnt.ndunj()
    // for dungeon bg set
    tmp0 = objid == posts
    tmp0 ? : drawfrnt.store()
    : drawfrnt.ndunj()
end

// Potion types 2-4, 6-7 have the special flask
drawfrnt.isflask()
    tmp0 = potion >= 2
    tmp1 = potion != 5
    tmp0:m2 *= tmp1:m2
    tmp0 ? IMAGE = specialflask
    :
end

drawfrnt.ndunj()
    tmp0 = objid == solidblock
    tmp0 ? : drawfrnt.isblock()
    : maddfore()
end

// Special handling for block
drawfrnt.isblock()
    frameadv.y = state
    tmp0 = state >= numblox
    tmp0 ? frameadv.y = 0
    IMAGE = blockfr[frameadv.y]:i
    : drawfrnt.store()
end

// Pieces that go to byte boundaries can be STA'd w/o masking
drawfrnt.store()
    OPACITY = sta
    : ADDFORE()
end

//-------------------------------
// Draw Gate B Front
// (only if kid is to the left of bars)
//-------------------------------
DrawGateBF()
    tmp0 = rowno != KidBlockY
    tmp0 ? :
    // is kid in gate block?
    frameadv.t = colno - 1
    tmp0 = frameadv.t != KidBlockX
    tmp0 ? :
    tmp0 = scrnRight == KidScrn
    tmp0 ? :
    // draw gate bars over char
    : drawgatebf()
end

//-------------------------------
//
//  D R A W   M O V A B L E   ' B '
//
//-------------------------------
drawmb()
    // check for special cases
    tmp0 = PRECED == gate
    // draw B-section of moving gate
    tmp0 ? : drawgateb()
    tmp0 = PRECED == spikes
    tmp0 ? : drawspikeb()
    tmp0 = PRECED == loose
    tmp0 ? : drawlooseb()
    tmp0 = PRECED == torch
    tmp0 ? : drawtorchb()
    tmp0 = PRECED == exit
    tmp0 ? : drawexitb()
    :
end

//-------------------------------
//
//  D R A W  M O V A B L E  ' C '
//
//-------------------------------
drawmc()
    // is there a piece here?
    tmp0 = objid == space
    tmp0 ? : drawmc.ok()
    tmp0 = objid == panelwof
    tmp0 ? : drawmc.ok()
    tmp0 = objid == pillartop
    tmp0 ? : drawmc.ok()
    // if yes, its A-section will cover up the C-section of the piece below
    :
end

drawmc.ok()
    // objid of piece below & to left
    tmp0 = BELOW[colno]:i != gate
    tmp0 ? :
    // That piece is a gate--special case (movable c)
    : drawgatec()
end

//-------------------------------
//
//  Draw C-section (if visible)
//
//-------------------------------
drawc()
    checkc()
    checkc.visible ? : drawc.vis()
    :
end

drawc.vis()
    // OR C-section of piece below & to left
    dodrawc()
    // Mask B-section of piece to left
    : domaskb()
end

//-------------------------------
//
//  checkc.visible if C-section is visible, else hidden
//
//-------------------------------
checkc()
    // Does this space contain solid floorpiece?
    checkc.visible = objid == space
    tmp0 = objid == pillartop
    checkc.visible ^*= tmp0
    tmp0 = objid == panelwof
    checkc.visible ^*= tmp0
    tmp0 = objid >= archtop1
    checkc.visible ^*= tmp0
    :
end

//-------------------------------
//
//  Draw C-section of piece below & to left
//
//-------------------------------
dodrawc()
    // objid of piece below & to left
    frameadv.t = BELOW[colno]:i
    tmp0 = frameadv.t == solidblock
    tmp0 ? : dodrawc.isblock()
    IMAGE = piecec[frameadv.t]:i
    // piece has no c-section
    tmp0 = IMAGE == 0
    tmp0 ? :
    // special panel handling
    tmp0 = IMAGE == panelc0
    tmp0 ? : dodrawc.ispanel()
    : dodrawc.cont()
end

dodrawc.cont()
    XCO = blockxco
    YCO = Dy
    OPACITY = ora
    : addany()
end

// Special panel handling
dodrawc.ispanel()
    frameadv.y = SBELOW[colno]:i
    // # of different panels
    tmp0 = frameadv.y >= numpans
    tmp0 ? :
    IMAGE = panelc[frameadv.y]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    : dodrawc.cont()
end

dodrawc.isblock()
    frameadv.y = SBELOW[colno]:i
    tmp0 = frameadv.y >= numblox
    tmp0 ? frameadv.y = 0
    IMAGE = blockc[frameadv.y]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    : dodrawc.cont()
end

//-------------------------------
//
//  Mask B-section of piece to left
//
//-------------------------------
domaskb()
    IMAGE = maskb[PRECED]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    YCO = Dy
    OPACITY = and
    : addany()
end

//-------------------------------
//
//  Draw B-section of piece to left
//
//-------------------------------
drawb()
    // B-section hidden by solid block
    tmp0 = objid == solidblock
    tmp0 ? :
    tmp0 = PRECED == space
    tmp0 ? : drawb.isspace()
    tmp0 = PRECED == floor
    tmp0 ? : drawb.isfloor()
    tmp0 = PRECED == solidblock
    tmp0 ? : drawb.isblock()
    IMAGE = pieceb[PRECED]:i
    tmp0 = IMAGE == 0
    tmp0 ? : drawb.stripe()
    // special panel handling
    tmp0 = IMAGE == panelb0
    tmp0 ? : drawb.ispanel()
    // draw regular B-section
    drawb.cont1()
    : drawb.stripe()
end

// Add stripe (palace bg set only)
drawb.stripe()
    tmp0 = BGset1 != 1
    tmp0 ? :
    IMAGE = bstripe[PRECED]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    YCO = Ay - 32
    : drawb.cont2()
end

// Special panel handling
drawb.ispanel()
    tmp0 = spreced >= numpans
    tmp0 ? :
    IMAGE = panelb[spreced]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    : drawb.cont1()
end

drawb.isblock()
    frameadv.y = spreced
    tmp0 = spreced >= numblox
    tmp0 ? frameadv.y = 0
    IMAGE = blockb[frameadv.y]:i
    tmp0 = IMAGE == 0
    tmp0 ? : drawb.isfloor()
    : drawb.cont1()
end

drawb.isfloor()
    frameadv.y = spreced
    // numbpans+1
    tmp0 = spreced > numbpans
    tmp0 ? frameadv.y = 0
    IMAGE = floorb[frameadv.y]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    YCO = floorby[frameadv.y]:i + Ay
    : drawb.cont2()
end

drawb.isspace()
    tmp0 = spreced > numbpans
    tmp0 ? :
    IMAGE = spaceb[spreced]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    YCO = spaceby[spreced]:i + Ay
    : drawb.cont2()
end

// Draw regular B-section
drawb.cont1()
    YCO = pieceby[PRECED]:i + Ay
    : drawb.cont2()
end

drawb.cont2()
    XCO = blockxco
    OPACITY = ora
    : addany()
end

//-------------------------------
//
//  Draw D-section
//
//-------------------------------
redrawd()
    drawd()
    drawd.drawn ? : ADDFORE()
    :
end

drawd()
    drawd.drawn = 0
    OPACITY = sta
    tmp0 = objid == solidblock
    tmp0 ? : drawd.isblock()
    // Do we need to mask this D-section?
    tmp0 = objid == panelwof
    tmp0 ? OPACITY = ora
    IMAGE = pieced[objid]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    : drawd.cont1()
end

drawd.cont1()
    XCO = blockxco
    YCO = Dy
    addany()
    drawd.drawn = 1
    :
end

// Block handling
drawd.isblock()
    frameadv.y = state
    tmp0 = state >= numblox
    tmp0 ? frameadv.y = 0
    IMAGE = blockd[frameadv.y]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    : drawd.cont1()
end

//-------------------------------
//
//  D R A W   ' A '
//
//  (1) If piece to left has intrusive B-section (e.g., panel):
//      MASK A-section
//  (2) OR A-section
//
//-------------------------------
drawa()
    tmp0 = PRECED == archtop1
    tmp0 ? : drawa.special()
    tmp0 = PRECED == panelwif
    tmp1 = PRECED == panelwof
    tmp0:m2 ^*= tmp1:m2
    tmp1 = PRECED == pillartop
    tmp0:m2 ^*= tmp1:m2
    tmp1 = PRECED == solidblock
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? addamask()
    : adda()
end

drawa.special()
    tmp0 = objid != panelwof
    tmp0 ? : adda()
    // arch ends to L of panel
    IMAGE = archpanel
    : adda1()
end

//-------------------------------
// PORT: "add" was a jump to addback or addmidezfast, set by setback and setmid; renamed, since add is an intrinsic
addany()
    // TODO setmid (addmidezfast)
    : ADDBACK()
end

setback()
    :
end

maddfore()
    OPACITY = mask
    ADDFORE()
    OPACITY = ora
    : ADDFORE()
end

addamask()
    IMAGE = maska[objid]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    XCO = blockxco
    YCO = Ay
    OPACITY = and
    : addany()
end

adda()
    getpiecea()
    IMAGE = getpiecea.image
    // nothing here
    tmp0 = IMAGE == 0
    tmp0 ? :
    : adda1()
end

adda1()
    XCO = blockxco
    YCO = pieceay[objid]:i + Ay
    OPACITY = ora
    : addany()
end

//-------------------------------
//
//  D R A W   M O V A B L E   ' A '
//
//-------------------------------
drawma()
    tmp0 = objid == spikes
    tmp0 ? : drawspikea()
    tmp0 = objid == slicer
    tmp0 ? : drawslicera()
    tmp0 = objid == flask
    tmp0 ? : drawflaska()
    tmp0 = objid == sword
    tmp0 ? : drawsworda()
    :
end

//-------------------------------
//
// D R A W   M O V A B L E  ' D '
//
//-------------------------------
drawmd()
    tmp0 = objid == loose
    tmp0 ? : drawloosed()
    :
end
/*
*-------------------------------
*
*  D R A W   F L O O R
*
*-------------------------------
drawfloor
 lda PRECED ;empty space to left?
 bne ]rts
]drawflr
 jsr addamask
 jsr adda
 jsr drawma
 jmp drawd

*-------------------------------
*
*  D R A W   H A L F
*
*  Special version of "drawfloor" for climbup
*
*-------------------------------
drawhalf
 lda PRECED
 bne ]rts

* empty space to left -- mask & draw "A" section

 ldx objid
 cpx #floor
 beq :flr
 cpx #torch
 beq :flr
 cpx #dpressplate
 beq :flr
 cpx #exit
 beq :flr

 lda BGset1
 cmp #1 ;pal?
 bne ]drawflr ;if there's no halfpiece for this objid,
;redraw full floorpiece
 cpx #posts
 beq :post
 cpx #archbot
 bne ]drawflr

:post jsr :sub
 lda #CUpost
 bne :cont

:flr jsr :sub
 lda #CUpiece
:cont sta IMAGE
 lda #ora
 sta OPACITY
 jsr add
 jmp drawd

:sub lda #CUmask
 sta IMAGE
 lda blockxco
 sta XCO
 lda Ay
 sta YCO
 ldx objid
 cpx #dpressplate
 bne :1
 inc YCO ;quick trick for dpressplate
:1 lda #and
 sta OPACITY
 jmp add

*-------------------------------
*
*  S H O R T   W I P E
*
*  In: Y = buffer index
*
*-------------------------------
wipesq
 lda whitebuf,y
]wipe sta height

 lda #4
 sta width

 lda blockxco
 sta XCO

 lda Dy
 sta YCO

 lda #$80
 jmp addwipe
]rts rts

*-------------------------------
*
* Wipe D-section
*
*-------------------------------
wiped
 lda objid
 cmp #pillartop
 beq ]rts
 cmp #panelwif
 beq ]rts
 cmp #panelwof
 beq ]rts
 cmp #block
 beq ]rts

 lda #3
 jmp ]wipe
*/

//-------------------------------
//  D R A W  L O O S E  F L O O R  " D "
//-------------------------------
drawloosed()
    getloosey.state = state
    getloosey.flag = stateflag
    getloosey()
    IMAGE = loosed[getloosey.y]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    XCO = blockxco
    YCO = Dy
    OPACITY = sta
    : addany()
end

//-------------------------------
//  D R A W  L O O S E  F L O O R  " B "
//-------------------------------
drawlooseb()
    getloosey.state = spreced
    getloosey.flag = sprecedflag
    getloosey()
    IMAGE = looseb
    YCO = looseby[getloosey.y]:i + Ay
    OPACITY = ora
    : addany()
end

//-------------------------------
//
// Get piece "A"
//
// In: state; objid
// Out: getpiecea.image = A-section image #
//
//-------------------------------
getpiecea()
    tmp0 = objid == loose
    tmp0 ? : getpiecea.isloose()
    getpiecea.image = piecea[objid]:i
    :
end

getpiecea.isloose()
    getloosey.state = state
    getloosey.flag = stateflag
    getloosey()
    getpiecea.image = loosea[getloosey.y]:i
    :
end

//-------------------------------
//
// Get loose floor index
//
// In: getloosey.state, getloosey.flag (wiggling)
// Out: getloosey.y = index
//
//-------------------------------
getloosey()
    getloosey.y = getloosey.state
    getloosey.flag ? : getloosey.wiggle()
    :
end

getloosey.wiggle()
    tmp0 = getloosey.state > Ffalling
    tmp0 ? getloosey.y = 1
    :
end

//-------------------------------
//  Draw spikes A
//-------------------------------
drawspikea()
    // flag clear --> frame #, set --> spikes extended
    frameadv.y = state
    stateflag ? frameadv.y = spikeExt
    IMAGE = spikea[frameadv.y]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    XCO = blockxco
    YCO = Ay - 1
    OPACITY = ora
    : addany()
end

//-------------------------------
//  Draw spikes B
//-------------------------------
drawspikeb()
    frameadv.y = spreced
    sprecedflag ? frameadv.y = spikeExt
    IMAGE = spikeb[frameadv.y]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    XCO = blockxco
    YCO = Ay - 1
    OPACITY = ora
    : addany()
end

//-------------------------------
//  Draw torch B (flame)
//-------------------------------
drawtorchb()
    // TODO flame (setupflame in GAMEBG)
    :
end

//-------------------------------
//  Draw flask A (bubbles)
//-------------------------------
drawflaska()
    // TODO bubbles (setupflask in GAMEBG, mid list)
    :
end

//-------------------------------
//  Draw sword A
//-------------------------------
drawsworda()
    IMAGE = swordgleam0
    tmp0 = state == 1
    tmp0 ? IMAGE = swordgleam1
    XCO = blockxco
    YCO = Ay
    OPACITY = sta
    : addany()
end

//-------------------------------
//  Draw slicer A
//-------------------------------
drawslicera()
    frameadv.y = state
    // fully retracted
    tmp0 = state >= slicerRet
    tmp0 ? frameadv.y = slicerRet
    xsave = slicerseq[frameadv.y]:i - 1
    XCO = blockxco
    YCO = Ay
    // flag set = smeared
    IMAGE = slicerbot[xsave]:i
    stateflag ? IMAGE = slicerbot2[xsave]:i
    tmp0 = IMAGE != 0
    tmp0 ? drawslicera.bottom()
    IMAGE = slicertop[xsave]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    YCO = Ay - slicergap[xsave]:i
    OPACITY = ora
    : addany()
end

drawslicera.bottom()
    OPACITY = ora
    : addany()
end

//-------------------------------
// Draw slicer front
//-------------------------------
drawslicerf()
    frameadv.y = state
    // fully retracted
    tmp0 = state >= slicerRet
    tmp0 ? frameadv.y = slicerRet
    xsave = slicerseq[frameadv.y]:i - 1
    XCO = blockxco
    YCO = Ay
    IMAGE = slicerfrnt[xsave]:i
    tmp0 = IMAGE == 0
    tmp0 ? :
    : maddfore()
end

//-------------------------------
// Draw exit "b" (stairs)
//-------------------------------
drawexitb()
    IMAGE = stairs
    YCO = Ay - 12
    // can't protrude off R
    tmp0 = blockxco >= 36
    tmp0 ? :
    XCO = blockxco + 1
    OPACITY = sta
    // assume it's an entrance
    tmp0 = SCRNUM != KidStartScrn
    tmp0 ? addany()
    // draw door, bottom to top
    blockthr = Dy - 67
    // topmost usable line
    tmp0 = blockthr < 0
    tmp0 ? :
    // gateposn := spreced/4
    gateposn = spreced / 4
    YCO = Ay - 14 - gateposn
    // for CROPCHAR
    doortop = YCO
    : drawexitb.loop()
end

drawexitb.loop()
    IMAGE = doormask
    OPACITY = and
    addany()
    IMAGE = door
    OPACITY = ora
    addany()
    YCO -= 4
    tmp0 = YCO >= blockthr
    tmp0 ? : drawexitb.loop()
    // repair top
    // Technically part of C-section but who cares
    YCO = Ay - 64
    tmp0 = YCO < 0
    tmp0 ? :
    IMAGE = toprepair
    OPACITY = sta
    : addany()
end

//-------------------------------
//  D R A W   G A T E   " C "
//-------------------------------
drawgatec()
    YCO = Dy
    // mask out triangular area
    IMAGE = gatecmask
    OPACITY = and
    addany()
    // gate state
    frameadv.y = SBELOW[colno]:i
    tmp0 = frameadv.y >= gmaxval
    tmp0 ? frameadv.y = gmaxval
    gateposn = frameadv.y / 4
    // (state/4) mod 8
    frameadv.y = gateposn % 8
    IMAGE = gate8c[frameadv.y]:i
    OPACITY = ora
    : addany()
end

//-------------------------------
//
//  D R A W   G A T E   " B "
//
//  Lay down (STA) the gate in sections, bottom
//  to top.  The bottom piece has two blank lines that
//  erase its trail as the gate rises.
//  Topmost section has 8 separate shapes, 1-8 pixels high.
//
//-------------------------------
setupdgb()
    // topmost line of B-section
    blockthr = Dy - 62
    frameadv.y = spreced
    tmp0 = frameadv.y >= gmaxval
    tmp0 ? frameadv.y = gmaxval
    // gateposn:= state/4 + 1 (gatebottom height off floor)
    gateposn = frameadv.y / 4
    gateposn += 1
    // gatebottom YCO
    gatebot = Ay - gateposn
    :
end

//-------------------------------
drawgatebf()
    setupdgb()
    // Gate bottom
    OPACITY = ora
    // no 2 blank lines at bottom
    YCO = gatebot - 2
    IMAGE = gatebotORA
    ADDFORE()
    // Middle pieces
    IMAGE = gateB1
    YCO = gatebot - 12
    : drawgatebf.loop()
end

drawgatebf.loop()
    tmp0 = YCO < 0
    tmp0 ? :
    tmp0 = YCO >= ScrnLines
    tmp0 ? :
    // grill mid piece is 8 lines high--will it stick up out of block area?
    frameadv.t = YCO - 7
    tmp0 = frameadv.t < 0
    tmp0 ? :
    tmp0 = frameadv.t < blockthr
    tmp0 ? :
    // no, we're still safe--keep going
    ADDFORE()
    YCO -= 8
    // Skip top piece to save a little time
    tmp0 = YCO == 0
    tmp0 ? :
    : drawgatebf.loop()
end

//-------------------------------
drawgateb()
    setupdgb()
    // First, draw bottom piece
    frameadv.t = gatebot + 12
    // over floor/wall boundary?
    tmp0 = frameadv.t < Ay
    tmp0 ? : drawgateb.storit()
    // Bottom piece is partly below floor line -- STA won't work.
    // We need to redraw b.g., then OR gate bottom on top.
    restorebot()
    // no 2 blank lines at bottom
    YCO = gatebot - 2
    IMAGE = gatebotORA
    OPACITY = ora
    ADDBACK()
    : drawgateb.cont()
end

//  Gate is above floor line -- STA it
drawgateb.storit()
    YCO = gatebot
    IMAGE = gatebotSTA
    OPACITY = sta
    ADDBACK()
    : drawgateb.cont()
end

//  Next, draw as many middle pieces as we need to make up rest of grill
drawgateb.cont()
    OPACITY = sta
    IMAGE = gateB1
    YCO = gatebot - 12
    : drawgateb.loop()
end

drawgateb.loop()
    tmp0 = YCO < 0
    tmp0 ? :
    tmp0 = YCO >= ScrnLines
    tmp0 ? :
    // grill mid piece is 8 lines high--will it stick up out of block area?
    frameadv.t = YCO - 7
    tmp0 = frameadv.t < 0
    tmp0 ? : drawgateb.done()
    tmp0 = frameadv.t < blockthr
    tmp0 ? : drawgateb.done()
    // no, we're still safe--keep going
    ADDBACK()
    frameadv.t = YCO - 8
    tmp0 = frameadv.t == 0
    tmp0 ? : drawgateb.done()
    YCO = frameadv.t
    : drawgateb.loop()
end

// now add final piece at top
drawgateb.done()
    // desired height (0-8 pixels)
    frameadv.t = YCO - blockthr
    frameadv.t += 1
    tmp0 = frameadv.t <= 0
    tmp0 ? :
    tmp0 = frameadv.t >= 9
    tmp0 ? :
    IMAGE = gate8b[frameadv.t + -1]:i
    : ADDBACK()
end

//-------------------------------
restorebot()
    IMAGE = pieceb[gate]:i
    YCO = pieceby[gate]:i + Ay
    XCO = blockxco
    OPACITY = sta
    addany()
    checkc()
    checkc.visible ? dodrawc()
    : drawa()
end
/*
*-------------------------------
*
*  Draw object #x
*  (Add appropriate images to mid table)
*
*  In: x = object table index
*
*-------------------------------
drawobjx
 jsr loadobj ;Load vars with object data
;A = object type
 cmp #TypeKid
 beq :kid
 cmp #TypeReflect
 bne :1
:kid jmp DrawKid

:1 cmp #TypeShad
 bne :2
 jmp DrawShad

:2 cmp #TypeFF ;PORT: TypeFF flag
 bne :3
 jmp DrawFF

:3 cmp #TypeSword
 beq :5
 cmp #TypeComix
 bne :4
:5 jmp DrawSword

:4 cmp #TypeGd
 bne :6
 jmp DrawGuard
:6
]rts rts

*-------------------------------
* Draw Falling Floor
*-------------------------------
DrawFF
 lda #-1 ;normal
 sta FCharFace

 lda IMAGE ;mobframe #
 sta FCharImage ;use as temp store

* A-section

 lda FCharY
 sec
 sbc #3
 sta YCO
 ldx #floor
 lda maska,x
 sta IMAGE
 lda #and
 sta OPACITY
 lda #UseLayrsave
 jsr addmid

 ldx FCharImage
 lda loosea,x
 sta IMAGE
 lda #ora
 sta OPACITY
 lda #UseLay
 jsr addmid

* D-section

 ldx FCharImage
 lda loosed,x
 sta IMAGE
 lda FCharY
 sta YCO
 lda #sta
 sta OPACITY
 lda #UseLayrsave
 jsr addmid

* B-section

 lda FCharX
 clc
 adc #4
 sta XCO

 lda FCharY
 sec
 sbc #4
 sta YCO

 lda #looseb
 sta IMAGE
 lda #ora
 sta OPACITY
 lda #UseLayrsave
 jmp addmid
*/

//-------------------------------
//
//  Get objid & state
//
//  In: getobjid.y (block in the screen at blue)
//
//  Out: getobjid.id = objid
//       state, stateflag, potion
//
//-------------------------------
getobjid()
    // null scrn has no blueprint
    tmp0 = SCRNUM == 0
    tmp0 ? : GOnull()
    : getobjid1()
end

// Use getobjid1 for screen #s other than SCRNUM
getobjid1()
    state = BLUESPEC[blue + getobjid.y]:i
    stateflag = BLUESPEC[blue + getobjid.y]:m2
    potion = BLUEPOTION[blue + getobjid.y]:i
    getobjid.id = BLUETYPE[blue + getobjid.y]:i
    tmp0 = getobjid.id == pressplate
    tmp0 ? : getobjid1.plate()
    tmp0 = getobjid.id == upressplate
    tmp0 ? : getobjid1.upp()
    :
end

// Handle depressed pressplate
getobjid1.plate()
    // LINKLOC index
    getobjid.id = pressplate
    tmp0 = LINKMAP[state]:i >= 2
    // plate depressed
    tmp0 ? getobjid.id = dpressplate
    :
end

// Handle depressed upressplate
getobjid1.upp()
    tmp0 = LINKMAP[state]:i < 2
    tmp0 ? :
    state = 0
    // depressed upp looks just like floor
    getobjid.id = floor
    :
end

// Null screen is black
GOnull()
    getobjid.id = space
    :
end
/*
*-------------------------------
*
* In builder: BlueSpec contains initial gadget settings
*
*-------------------------------
 do EditorDisk
getobjbldr
 lda (BlueType),y
 and #idmask ;PORT: objid
 pha
 jsr getinitobj1
 bcs :ok
 lda (BlueSpec),y
:ok sta state
 pla
 rts
 fin

*-------------------------------
*
*  Sort objects in sort list into back-to-front order
*  (Foremost object should be at bottom of list)
*
*-------------------------------
sortlist

:newpass
 lda #0
 sta switches ;no switches yet this pass

 ldx sortX ;start at bottom of list

:loop cpx #1 ;at top of list?
 beq :attop ;yes--pass complated

 stx xsave

 jsr compare ;Is obj[X] in front of obj[X-1]?

 ldx xsave

 bcc :ok ;Yes--continue
;No--switch objects
 lda sortX,x
 pha
 lda sortX-1,x
 sta sortX,x
 pla
 sta sortX-1,x ;switch [X] with [X-1]

:ok dex
 bne :loop ;move up in list

* At top of list--pass completed

:attop
 lda switches ;Any switches this pass?
 bne :newpass ;Yes--do it again

* No switches made--objects are in order

:rts rts

*-------------------------------
*
*  Compare object [xsave] with object [xsave-1]
*
*  If X is IN FRONT OF X-1, or if it doesn't matter, return cc;
*  If X is BEHIND X-1, return cs (switch 'em).
*
*-------------------------------
compare
 lda sortX,x
 sta obj1 ;obj index [X]
 lda sortX-1,x
 sta obj2 ;obj index [X-1]

 ldx obj1
 ldy obj2

 lda objTYP,x
 cmp #TypeShad
 beq :xinfront ;enemy is always in front

 lda objY,x
 cmp objY,y
 beq :same
 bcc :xinfront
 bcs :yinfront

:same
:xinfront clc
 rts

:yinfront sec
 rts

*-------------------------------
*
*  Get initial state of object
*
*  In: BlueType, BlueSpec, Y
*
*  Return cs if it matters, else cc
*
*-------------------------------
GETINITOBJ
 lda (BlueType),y
 and #idmask ;get objid PORT: objid

getinitobj1
 cmp #gate
 beq :okgate
 cmp #loose
 beq :okloose
 cmp #flask
 beq :okflask
 bne :skip ;if it isn't a gadget, leave it alone

:okgate lda (BlueSpec),y ;1=gate up, 2=gate down, etc.
 tax
 lda initsettings-1,x
 sec
 rts

:okloose lda #0 ;loose floor
 rts

:okflask lda (BlueSpec),y
 asl
 asl
 asl
 asl
 asl ;5x
 sec
 rts

:skip clc
]rts rts

*-------------------------------
metbufs3 jsr mbsub
 iny
metbufs2 jsr mbsub
 iny
mbsub ora redbuf,y
 ora floorbuf,y
 ora halfbuf,y
 ora fredbuf,y
 ora wipebuf,y
 rts

*-------------------------------
 lst
 ds 1
 usr $a9,3,$490,*-org
 lst off
*/
