// frameadv
// PORT: the editor disk variant (EditorDisk) is dropped
//-------------------------------

initsettings[]
    188 0                               // gmaxval, gminval
end

frameadv.locals[35:i 10:m]
end
drawobjx.x := frameadv.locals[24]:i
metbufs.y := frameadv.locals[25]:i
height := frameadv.locals[26]:i         // wipe height (the original's IMAGE)
width := frameadv.locals[27]:i
compare.behind := frameadv.locals[6]:m2
metbufs.marked := frameadv.locals[7]:m2
addtomid := frameadv.locals[8]:m2       // add goes to the mid list (the original's self-modified jump)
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
setupflame.x := frameadv.locals[28]:i   // SETUPFLAME's flame frame (gamebg, assembled later)
setupflask.state := frameadv.locals[29]:i       // SETUPFLASK's bubble frame and potion type (gamebg)
setupflask.potion := frameadv.locals[30]:i
getinitobj.y := frameadv.locals[31]:i   // block in the screen at blue
getinitobj.id := frameadv.locals[32]:i
getinitobj.state := frameadv.locals[33]:i       // initial BLUESPEC
getinitobj.potion := frameadv.locals[34]:i      // and BLUEPOTION of a flask
getinitobj.ok := frameadv.locals[9]:m2  // it matters (the original's carry)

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
//-------------------------------
//
//  Fast screen redraw
//
//  Same general structure as SURE, but redraws only those
//  blocks specified by redraw buffers.
//
//-------------------------------
FAST()
    getprev()
    CALCBLUE.scrn = SCRNUM
    CALCBLUE()
    // If strength meter is in danger of being overwritten, mark it for redraw
    metbufs.y = 20
    metbufs3()
    redkidmeter = metbufs.marked
    // opponent meter too
    metbufs.y = 28
    metbufs2()
    redoppmeter = metbufs.marked
    // Draw o.s. characters first
    yindex = 30
    drawobjs()
    // Draw 3 rows of 10 blocks (L-R, T-B)
    rowno = 2
    : FAST.row()
end

FAST.row()
    Dy = BlockBot[rowno + 1]:i
    Ay = Dy - 3
    yindex = rowno * 10
    PRECED = PREV[rowno]:i
    spreced = sprev[rowno]:i
    sprecedflag = sprev[rowno]:m2
    getbelow()
    colno = 0
    : FAST.loop()
end

FAST.loop()
    XCO = colno * 4
    blockxco = XCO
    getobjid.y = yindex
    getobjid()
    objid = getobjid.id
    RedBlockFast()
    PRECED = objid
    spreced = state
    sprecedflag = stateflag
    yindex += 1
    colno += 1
    tmp0 = colno < 10
    tmp0 ? : FAST.loop()
    tmp0 = rowno == 0
    tmp0 ? : FAST.cont()
    rowno -= 1
    : FAST.row()
end

// Now draw bottom row of screen above (D-sections only)
FAST.cont()
    setback()
    rowno = 2
    Dy = 2
    Ay = -1
    yindex = 20
    PRECED = 0
    SURE.save[0]:i = scrnBelow
    SURE.save[1]:i = scrnBelowL
    scrnBelow = SCRNUM
    scrnBelowL = scrnLeft
    getbelow()
    tmp0 = scrnAbove == 0
    tmp0 ? : FAST.done()
    CALCBLUE.scrn = scrnAbove
    CALCBLUE()
    colno = 0
    : FAST.dloop()
end

FAST.dloop()
    blockxco = colno * 4
    XCO = blockxco
    getobjid.y = yindex
    getobjid1()
    objid = getobjid.id
    RedDFast()
    PRECED = objid
    spreced = state
    sprecedflag = stateflag
    yindex += 1
    colno += 1
    tmp0 = colno < 10
    tmp0 ? : FAST.dloop()
    : FAST.done()
end

FAST.done()
    scrnBelowL = SURE.save[1]:i
    scrnBelow = SURE.save[0]:i
    // Now draw comix (impact stars) & strength meters
    // draw comix (index = -1)
    yindex = -1
    drawobjs()
    // TODO updatemeters (GAMEBG)
    :
end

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
//-------------------------------
//
//  Partial block redraw (as specified by redraw buffers)
//
//-------------------------------
RedBlockFast()
    // is wipebuf marked?
    tmp0 = wipebuf[yindex]:i != 0
    tmp0 ? RedBlockFast.wipe()
    tmp0 = redbuf[yindex]:i != 0
    tmp0 ? : RedBlockFast.red()
    tmp0 = movebuf[yindex]:i != 0
    tmp0 ? RedBlockFast.move()
    : RedBlockFast.skipmove()
end

// decrement wipebuf & wipe this block!
RedBlockFast.wipe()
    wipebuf[yindex]:i -= 1
    : wipesq()
end

RedBlockFast.red()
    redbuf[yindex]:i -= 1
    setback()
    RedBlockSure()
    : RedBlockFast.skipmove()
end

RedBlockFast.move()
    movebuf[yindex]:i -= 1
    setback()
    drawmc()
    drawmb()
    : drawma()
end

RedBlockFast.skipmove()
    tmp0 = floorbuf[yindex]:i != 0
    tmp0 ? : RedBlockFast.floor()
    tmp0 = halfbuf[yindex]:i != 0
    tmp0 ? RedBlockFast.half()
    : RedBlockFast.skiphalf()
end

RedBlockFast.floor()
    floorbuf[yindex]:i -= 1
    setmid()
    drawfloor()
    : RedBlockFast.skiphalf()
end

RedBlockFast.half()
    halfbuf[yindex]:i -= 1
    setmid()
    : drawhalf()
end

RedBlockFast.skiphalf()
    tmp0 = objbuf[yindex]:i != 0
    tmp0 ? RedBlockFast.obj()
    tmp0 = fredbuf[yindex]:i != 0
    tmp0 ? RedBlockFast.fred()
    :
end

// draw all objects in this block
RedBlockFast.obj()
    objbuf[yindex]:i = 0
    drawobjs()
    XCO = blockxco
    :
end

RedBlockFast.fred()
    fredbuf[yindex]:i -= 1
    : drawfrnt()
end

//-------------------------------
//
//  Partial D-section redraw
//
//-------------------------------
RedDFast()
    // is topbuf marked?
    tmp0 = topbuf[colno]:i == 0
    tmp0 ? :
    topbuf[colno]:i -= 1
    wiped()
    drawc()
    drawmc()
    drawb()
    // (both bg and fg)
    redrawd()
    drawmd()
    : drawfrnt()
end

//-------------------------------
//
//  Draw objects
//
//  Draw object/s with index # = yindex
//  (Add appropriate images to mid list)
//
//-------------------------------
drawobjs()
    // Go through obj list looking for objINDX = yindex
    sortCount = 0
    frameadv.y = 0
    : drawobjs.loop()
end

drawobjs.loop()
    tmp0 = frameadv.y >= objCount
    tmp0 ? : drawobjs.found()
    tmp0 = objINDX[frameadv.y]:i == yindex
    // Found a match--add object to sort list
    tmp0 ? drawobjs.add()
    frameadv.y += 1
    : drawobjs.loop()
end

drawobjs.add()
    sortX[sortCount]:i = frameadv.y
    sortCount += 1
    :
end

drawobjs.found()
    tmp0 = sortCount == 0
    tmp0 ? :
    // Sort them into back-to-front order
    sortlist()
    // Transfer sorted objects from obj list to mid list
    xsave = 0
    : drawobjs.loop2()
end

drawobjs.loop2()
    tmp0 = xsave >= sortCount
    tmp0 ? :
    // draw object #x
    drawobjx.x = sortX[xsave]:i
    drawobjx()
    xsave += 1
    : drawobjs.loop2()
end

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
//-------------------------------
//
//  L O A D   O B J E C T
//
//  Load vars with object data
//
//  In:  drawobjx.x = object table index
//  Out: XCO, OFFSET, YCO, IMAGE, midtable,
//       FCharX, FCharY, FCharFace, FCharCU-CD-CL-CR
//
//-------------------------------
loadobj()
    FCharX = objX[drawobjx.x]:i
    cvtx.x = FCharX
    CVTX()
    FCharY = objY[drawobjx.x]:i
    YCO = FCharY
    IMAGE = objIMG[drawobjx.x]:i
    midtable = objTAB[drawobjx.x]:i
    FCharFace = objFACE[drawobjx.x]:m2
    FCharCU = objCU[drawobjx.x]:i
    FCharCD = objCD[drawobjx.x]:i
    FCharCL = objCL[drawobjx.x]:i
    FCharCR = objCR[drawobjx.x]:i
    :
end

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
    addtomid ? : addmidezfast()
    : ADDBACK()
end

addmidezfast()
    addmid.type = UseFastlay
    addmid.char = 0
    : ADDMIDEZ()
end

setback()
    addtomid = 0
    :
end

setmid()
    addtomid = 1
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
//-------------------------------
//
//  D R A W   F L O O R
//
//-------------------------------
drawfloor()
    // empty space to left?
    tmp0 = PRECED != 0
    tmp0 ? :
    : drawfloor.drawflr()
end

drawfloor.drawflr()
    addamask()
    adda()
    drawma()
    : drawd()
end

//-------------------------------
//
//  D R A W   H A L F
//
//  Special version of "drawfloor" for climbup
//
//-------------------------------
drawhalf()
    tmp0 = PRECED != 0
    tmp0 ? :
    // empty space to left -- mask & draw "A" section
    tmp0 = objid == floor
    tmp0 ? : drawhalf.flr()
    tmp0 = objid == torch
    tmp0 ? : drawhalf.flr()
    tmp0 = objid == dpressplate
    tmp0 ? : drawhalf.flr()
    tmp0 = objid == exit
    tmp0 ? : drawhalf.flr()
    // if there's no halfpiece for this objid, redraw full floorpiece
    tmp0 = BGset1 != 1
    tmp0 ? : drawfloor.drawflr()
    tmp0 = objid == posts
    tmp0 ? : drawhalf.post()
    tmp0 = objid == archbot
    tmp0 ? : drawhalf.post()
    : drawfloor.drawflr()
end

drawhalf.post()
    drawhalf.sub()
    IMAGE = CUpost
    : drawhalf.cont()
end

drawhalf.flr()
    drawhalf.sub()
    IMAGE = CUpiece
    : drawhalf.cont()
end

drawhalf.cont()
    OPACITY = ora
    addany()
    : drawd()
end

drawhalf.sub()
    IMAGE = CUmask
    XCO = blockxco
    YCO = Ay
    // quick trick for dpressplate
    tmp0 = objid == dpressplate
    tmp0 ? YCO += 1
    OPACITY = and
    : addany()
end

//-------------------------------
//
//  S H O R T   W I P E
//
//  In: yindex
//
//-------------------------------
wipesq()
    height = whitebuf[yindex]:i
    : wipesq.wipe()
end

wipesq.wipe()
    width = 4
    XCO = blockxco
    YCO = Dy
    addwipe.height = height
    addwipe.width = width
    : ADDWIPE()
end

//-------------------------------
//
// Wipe D-section
//
//-------------------------------
wiped()
    tmp0 = objid == pillartop
    tmp0 ? :
    tmp0 = objid == panelwif
    tmp0 ? :
    tmp0 = objid == panelwof
    tmp0 ? :
    tmp0 = objid == solidblock
    tmp0 ? :
    height = 3
    : wipesq.wipe()
end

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
    // no flame on leftmost torch
    tmp0 = blockxco == 0
    tmp0 ? :
    XCO = blockxco
    YCO = Ay
    setupflame.x = spreced
    // in gamebg
    SETUPFLAME()
    tmp0 = IMAGE == 0
    tmp0 ? :
    : ADDBACK()
end

//-------------------------------
//  Draw flask A (bubbles)
//-------------------------------
drawflaska()
    XCO = blockxco
    YCO = Ay
    setupflask.state = state
    setupflask.potion = potion
    // in gamebg
    SETUPFLASK()
    addmid.type = UseLay
    addmid.char = 0
    : ADDMIDEZO()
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
//-------------------------------
//
//  Draw object #x
//  (Add appropriate images to mid table)
//
//  In: drawobjx.x = object table index
//
//-------------------------------
drawobjx()
    // Load vars with object data
    loadobj()
    // PORT: TypeFF is the m2 flag (MOBs), objTYP holds mobtype then
    objTYP[drawobjx.x]:m2 ? : DrawFF()
    tmp0 = objTYP[drawobjx.x]:i == TypeKid
    tmp1 = objTYP[drawobjx.x]:i == TypeReflect
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DRAWKID()
    tmp0 = objTYP[drawobjx.x]:i == TypeShad
    tmp0 ? : DRAWSHAD()
    tmp0 = objTYP[drawobjx.x]:i == TypeSword
    tmp1 = objTYP[drawobjx.x]:i == TypeComix
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : DRAWSWORD()
    tmp0 = objTYP[drawobjx.x]:i == TypeGd
    tmp0 ? : DRAWGUARD()
    :
end

//-------------------------------
// Draw Falling Floor
//-------------------------------
DrawFF()
    // normal
    FCharFace = 1
    // mobframe # (use as temp store)
    FCharImage = IMAGE
    // background tables
    addmid.char = 0
    // A-section
    YCO = FCharY - 3
    IMAGE = maska[floor]:i
    OPACITY = and
    addmid.type = UseLayrsave
    ADDMID()
    IMAGE = loosea[FCharImage]:i
    OPACITY = ora
    addmid.type = UseLay
    ADDMID()
    // D-section
    IMAGE = loosed[FCharImage]:i
    YCO = FCharY
    OPACITY = sta
    addmid.type = UseLayrsave
    ADDMID()
    // B-section (PORT: XCO from CVTX; the original's FCharX was the byte column)
    XCO += 4
    YCO = FCharY - 4
    IMAGE = looseb
    OPACITY = ora
    addmid.type = UseLayrsave
    : ADDMID()
end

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

*/
//-------------------------------
//
//  Sort objects in sort list into back-to-front order
//  (Foremost object should be at bottom of list)
//
//-------------------------------
sortlist()
    // no switches yet this pass
    switches = 0
    // start at bottom of list
    xsave = sortCount - 1
    : sortlist.loop()
end

sortlist.loop()
    // at top of list? yes--pass complated
    tmp0 = xsave <= 0
    tmp0 ? : sortlist.attop()
    // Is obj[X] in front of obj[X-1]?
    compare()
    // No--switch objects
    compare.behind ? sortlist.switch()
    // move up in list
    xsave -= 1
    : sortlist.loop()
end

sortlist.switch()
    obj1 = sortX[xsave]:i
    sortX[xsave]:i = sortX[xsave + -1]:i
    sortX[xsave + -1]:i = obj1
    switches = 1
    :
end

// At top of list--pass completed
sortlist.attop()
    // Any switches this pass? Yes--do it again
    tmp0 = switches != 0
    tmp0 ? : sortlist()
    // No switches made--objects are in order
    :
end

//-------------------------------
//
//  Compare object [xsave] with object [xsave-1]
//
//  If X is IN FRONT OF X-1, or if it doesn't matter, compare.behind = 0;
//  If X is BEHIND X-1, compare.behind = 1 (switch 'em).
//
//-------------------------------
compare()
    // obj index [X], [X-1]
    obj1 = sortX[xsave]:i
    obj2 = sortX[xsave + -1]:i
    compare.behind = 0
    // enemy is always in front
    tmp0 = objTYP[obj1]:i == TypeShad
    tmp0 ? :
    compare.behind = objY[obj1]:i > objY[obj2]:i
    :
end
/*

*/
//-------------------------------
//
//  Get initial state of object
//
//  In: getinitobj.y (block in the screen at blue)
//
//  Out: getinitobj.ok if it matters, then getinitobj.state (and getinitobj.potion for a flask)
//
//-------------------------------
GETINITOBJ()
    getinitobj.id = BLUETYPE[blue + getinitobj.y]:i
    : getinitobj1()
end

getinitobj1()
    getinitobj.ok = 1
    tmp0 = getinitobj.id == gate
    tmp0 ? : getinitobj1.okgate()
    tmp0 = getinitobj.id == loose
    tmp0 ? : getinitobj1.okloose()
    tmp0 = getinitobj.id == flask
    tmp0 ? : getinitobj1.okflask()
    // if it isn't a gadget, leave it alone
    getinitobj.ok = 0
    :
end

// 1=gate up, 2=gate down, etc.
getinitobj1.okgate()
    getinitobj.state = BLUESPEC[blue + getinitobj.y]:i
    getinitobj.state = initsettings[getinitobj.state + -1]:i
    :
end

// loose floor
getinitobj1.okloose()
    getinitobj.state = 0
    :
end

// PORT: the level file holds the potion # in the low bits; the original shifted it into the type field (5x asl),
// so the type is the stored value mod 8 and the bubble frame starts at 0
getinitobj1.okflask()
    getinitobj.potion = BLUESPEC[blue + getinitobj.y]:i % 8
    getinitobj.state = 0
    :
end
/*

*/
//-------------------------------
// Is any redraw buffer marked for metbufs.y and the next 1 or 2 blocks? (metbufs.marked)
metbufs3()
    metbufs.marked = 0
    mbsub()
    metbufs.y += 1
    : metbufs2.cont()
end

metbufs2()
    metbufs.marked = 0
    : metbufs2.cont()
end

metbufs2.cont()
    mbsub()
    metbufs.y += 1
    : mbsub()
end

mbsub()
    tmp0 = redbuf[metbufs.y]:i != 0
    metbufs.marked ^*= tmp0
    tmp0 = floorbuf[metbufs.y]:i != 0
    metbufs.marked ^*= tmp0
    tmp0 = halfbuf[metbufs.y]:i != 0
    metbufs.marked ^*= tmp0
    tmp0 = fredbuf[metbufs.y]:i != 0
    metbufs.marked ^*= tmp0
    tmp0 = wipebuf[metbufs.y]:i != 0
    metbufs.marked ^*= tmp0
    :
end
