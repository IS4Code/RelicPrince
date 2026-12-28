// ctrlsubs
// Arguments and results of the routines (the original's registers)
ctrlsubs.locals[36:i 6:m]
end
getadj.scrn := ctrlsubs.locals[0]:i
getadj.x := ctrlsubs.locals[1]:i
rdblock.scrn := ctrlsubs.locals[2]:i
rdblock.x := ctrlsubs.locals[3]:i
rdblock.y := ctrlsubs.locals[4]:i
rdblock.id := ctrlsubs.locals[5]:i
rdblock.index := ctrlsubs.locals[6]:i
getbasex.x := ctrlsubs.locals[7]:i
addcharx.dx := ctrlsubs.locals[8]:i
addcharx.x := ctrlsubs.locals[9]:i
getdist.d := ctrlsubs.locals[10]:i
getblockx.x := ctrlsubs.locals[11]:i
getblockx.block := ctrlsubs.locals[12]:i
getblocky.y := ctrlsubs.locals[13]:i
getblocky.block := ctrlsubs.locals[14]:i
indexblock.y := ctrlsubs.locals[15]:i
unindex.i := ctrlsubs.locals[16]:i
unindex.x := ctrlsubs.locals[17]:i
unindex.y := ctrlsubs.locals[18]:i
facedx.dx := ctrlsubs.locals[19]:i
jumpseq.n := ctrlsubs.locals[20]:i
cropchar.x := ctrlsubs.locals[21]:i
getedges.t := ctrlsubs.locals[22]:i
mark.value := ctrlsubs.locals[23]:i
cmpspace.id := ctrlsubs.locals[24]:i
cmpbarr.id := ctrlsubs.locals[25]:i
cmpbarr.code := ctrlsubs.locals[26]:i
getseq.v := ctrlsubs.locals[27]:i
getframe.n := ctrlsubs.locals[28]:i
indexblock.os := ctrlsubs.locals[0]:m2
quickfloor.half := ctrlsubs.locals[1]:m2
cmpspace.space := ctrlsubs.locals[2]:m2
cmpwall.id := ctrlsubs.locals[29]:i
getopdist.d := ctrlsubs.locals[30]:i     // fwd distance to opponent (-127 to 127)
checkledge.id := ctrlsubs.locals[31]:i
checkledge.state := ctrlsubs.locals[32]:i
checkledge.t := ctrlsubs.locals[33]:i
cmpwall.wall := ctrlsubs.locals[3]:m2
checkledge.ok := ctrlsubs.locals[4]:m2
getswordframe.n := ctrlsubs.locals[34]:i
decodeswim.image := ctrlsubs.locals[35]:i
// strength meter maximum
maxmaxstr := 10

/*
* ctrlsubs
org = $d000
 tr on
 lst off
*-------------------------------
*
*  PRINCE OF PERSIA
*  Copyright 1989 Jordan Mechner
*
*-------------------------------
*
*   Misc. subroutines relating to character control & movement
*
*-------------------------------
 org org

 jmp GETFRAME
 jmp GETSEQ
 jmp GETBASEX
 jmp GETBLOCKX
 jmp GETBLOCKXP

 jmp GETBLOCKY
 jmp GETBLOCKEJ
 jmp ADDCHARX
 jmp GETDIST
 jmp GETDIST1

 jmp GETABOVEBEH
 jmp RDBLOCK
 jmp RDBLOCK1
 jmp SETUPSWORD
 jmp GETSCRNS

 jmp ADDGUARDOBJ
 jmp OPJUMPSEQ
 jmp GETEDGES
 jmp INDEXCHAR
 jmp QUICKFG

 jmp CROPCHAR
 jmp GETLEFT
 jmp GETRIGHT
 jmp GETUP
 jmp GETDOWN

 jmp CMPSPACE
 jmp CMPBARR
 jmp ADDKIDOBJ
 jmp ADDSHADOBJ
 jmp ADDREFLOBJ

 jmp LOADKID
 jmp LOADSHAD
 jmp SAVEKID
 jmp SAVESHAD
 jmp SETUPCHAR

 jmp GETFRAMEINFO
 jmp INDEXBLOCK
 jmp MARKRED
 jmp MARKFRED
 jmp MARKWIPE

 jmp MARKMOVE
 jmp MARKFLOOR
 jmp UNINDEX
 jmp QUICKFLOOR
 jmp UNEVENFLOOR

 jmp MARKHALF
 jmp ADDSWORDOBJ
 jmp GETBLOCKYP
 jmp CHECKLEDGE
 jmp GET2INFRONT

 jmp CHECKSPIKES
 jmp RECHARGEMETER
 jmp ADDFCHARX
 jmp FACEDX
 jmp JUMPSEQ

 jmp GETBASEBLOCK
 jmp LOADKIDWOP
 jmp SAVEKIDWOP
 jmp GETOPDIST
 jmp LOADSHADWOP

 jmp SAVESHADWOP
 jmp BOOSTMETER
 jmp GETUNDERFT
 jmp GETINFRONT
 jmp GETBEHIND

 jmp GETABOVE
 jmp GETABOVEINF
 jmp CMPWALL

*-------------------------------
 lst
 put eq
 lst
 put gameeq
 lst
 put movedata
 lst
 put seqdata
 lst
 put soundnames
 lst off

*-------------------------------
 dum locals

tempright ds 1
ztemp ds 2
tempstate ds 1
]cutdir ds 1

 dend

*-------------------------------
*  Misc. data

plus1 db -1,1
minus1 db 1,-1

maxmaxstr = 10 ;strength meter maximum

thinner = 3

*/
//-------------------------------
//
//  R E A D   B L O C K
//
//  In:  rdblock.scrn, rdblock.x, rdblock.y (block, may be off screen)
//  Out: rdblock.id = objid, rdblock.index = block (0-29) in the screen at blue (from CALCBLUE),
//       tempscrn, tempblockx, tempblocky (the block's screen and position)
//
//-------------------------------
RDBLOCK()
    tempscrn = rdblock.scrn
    tempblockx = rdblock.x
    tempblocky = rdblock.y
    : RDBLOCK1()
end

RDBLOCK1()
    // handle offscreen references
    handler()
    // screen 0
    tmp0 = tempscrn == 0
    tmp0 ? : RDBLOCK1.nullscrn()
    CALCBLUE.scrn = tempscrn
    CALCBLUE()
    rdblock.index = tempblocky * 10
    rdblock.index += tempblockx
    rdblock.id = BLUETYPE[blue + rdblock.index]:i
    :
end

RDBLOCK1.nullscrn()
    rdblock.id = solidblock
    :
end

//  Handle offscreen block references
handler()
    tmp0 = tempblockx < 0
    tmp0 ? : handler.offleft()
    tmp0 = tempblockx >= 10
    tmp0 ? : handler.offrt()
    tmp0 = tempblocky < 0
    tmp0 ? : handler.offtop()
    tmp0 = tempblocky >= 3
    tmp0 ? : handler.offbot()
    :
end

handler.offtop()
    tempblocky += 3
    getadj.scrn = tempscrn
    GETUP()
    tempscrn = getadj.scrn
    : handler()
end

handler.offbot()
    tempblocky -= 3
    getadj.scrn = tempscrn
    GETDOWN()
    tempscrn = getadj.scrn
    : handler()
end

handler.offleft()
    tempblockx += 10
    getadj.scrn = tempscrn
    GETLEFT()
    tempscrn = getadj.scrn
    : handler()
end

handler.offrt()
    tempblockx -= 10
    getadj.scrn = tempscrn
    GETRIGHT()
    tempscrn = getadj.scrn
    : handler()
end
//-------------------------------
//
//  Get adjacent screen numbers
//
//  In:  getadj.scrn = original screen #
//  Out: getadj.scrn = adjacent screen #
//
//-------------------------------

GETLEFT()
    tmp0 = getadj.scrn == 0
    tmp0 ? :
    getadj.x = getadj.scrn * 4
    getadj.scrn = MAP[getadj.x + -4]:i
    :
end

GETRIGHT()
    tmp0 = getadj.scrn == 0
    tmp0 ? :
    getadj.x = getadj.scrn * 4
    getadj.scrn = MAP[getadj.x + -3]:i
    :
end

GETUP()
    tmp0 = getadj.scrn == 0
    tmp0 ? :
    getadj.x = getadj.scrn * 4
    getadj.scrn = MAP[getadj.x + -2]:i
    :
end

GETDOWN()
    tmp0 = getadj.scrn == 0
    tmp0 ? :
    getadj.x = getadj.scrn * 4
    getadj.scrn = MAP[getadj.x + -1]:i
    :
end

//-------------------------------
//
//  G E T   S C R E E N S
//
//  Get VisScrn's 8 surrounding screens from map
//  (Store in scrnAbove, scrnBelow, etc.)
//
//-------------------------------
GETSCRNS()
    getadj.scrn = VisScrn
    GETLEFT()
    scrnLeft = getadj.scrn
    getadj.scrn = VisScrn
    GETRIGHT()
    scrnRight = getadj.scrn
    getadj.scrn = VisScrn
    GETUP()
    scrnAbove = getadj.scrn
    getadj.scrn = VisScrn
    GETDOWN()
    scrnBelow = getadj.scrn
    // and diagonals
    getadj.scrn = scrnBelow
    GETLEFT()
    scrnBelowL = getadj.scrn
    getadj.scrn = scrnBelow
    GETRIGHT()
    scrnBelowR = getadj.scrn
    getadj.scrn = scrnAbove
    GETLEFT()
    scrnAboveL = getadj.scrn
    getadj.scrn = scrnAbove
    GETRIGHT()
    scrnAboveR = getadj.scrn
    :
end

//-------------------------------
//
//  G E T   B A S E   X
//
//  In: Char data; frame data
//  Out: getbasex.x = character's base X-coord
//
//-------------------------------
GETBASEX()
    // # pixels to count in from left edge of image
    addcharx.dx = Fdx - Ffoot
    // Add to CharX in direction char is facing
    ADDCHARX()
    getbasex.x = addcharx.x
    :
end

//-------------------------------
//  Add addcharx.dx to CharX in direction char is facing
//  In: addcharx.dx = # pixels to add (+ = fwd, - = bkwd)
//  Out: addcharx.x = new char X-coord
//-------------------------------
ADDCHARX()
    addcharx.x = CharX + addcharx.dx
    CharFace ? addcharx.x = CharX - addcharx.dx
    :
end

//-------------------------------
// Add addcharx.dx to FCharX in direction FChar is facing
//-------------------------------
ADDFCHARX()
    tmp0 = FCharFace == 0
    tmp0 ? FCharX += addcharx.dx
    FCharFace ? FCharX -= addcharx.dx
    :
end

//-------------------------------
// In: CharFace,CharBlockX,CharBlockY,CharScrn
// Out: Results of RDBLOCK for block underfoot/in front/etc.
//-------------------------------
GETUNDERFT()
    rdblock.x = CharBlockX
    rdblock.y = CharBlockY
    rdblock.scrn = CharScrn
    : RDBLOCK()
end

GETINFRONT()
    infrontx = CharBlockX + 1
    CharFace ? infrontx = CharBlockX - 1
    rdblock.x = infrontx
    rdblock.y = CharBlockY
    rdblock.scrn = CharScrn
    : RDBLOCK()
end

GET2INFRONT()
    rdblock.x = CharBlockX + 2
    CharFace ? rdblock.x = CharBlockX - 2
    rdblock.y = CharBlockY
    rdblock.scrn = CharScrn
    : RDBLOCK()
end

GETBEHIND()
    behindx = CharBlockX - 1
    CharFace ? behindx = CharBlockX + 1
    rdblock.x = behindx
    rdblock.y = CharBlockY
    rdblock.scrn = CharScrn
    : RDBLOCK()
end

GETABOVE()
    abovey = CharBlockY - 1
    rdblock.y = abovey
    rdblock.x = CharBlockX
    rdblock.scrn = CharScrn
    : RDBLOCK()
end

GETABOVEINF()
    infrontx = CharBlockX + 1
    CharFace ? infrontx = CharBlockX - 1
    rdblock.x = infrontx
    abovey = CharBlockY - 1
    rdblock.y = abovey
    rdblock.scrn = CharScrn
    : RDBLOCK()
end

GETABOVEBEH()
    behindx = CharBlockX - 1
    CharFace ? behindx = CharBlockX + 1
    rdblock.x = behindx
    abovey = CharBlockY - 1
    rdblock.y = abovey
    rdblock.scrn = CharScrn
    : RDBLOCK()
end

//-------------------------------
//
//  G E T   D I S T A N C E
//
//  In: Char data
//  Out: getdist.d = # of pixels (0-13) to add to CharX to move
//       char base X-coord to end of current block
//
//-------------------------------
GETDIST()
    GETBASEX()
    getblockx.x = getbasex.x
    : GETDIST1()
end

// In: getblockx.x
GETDIST1()
    GETBLOCKXP()
    getdist.d = 13 - OFFSET
    CharFace ? getdist.d = OFFSET
    :
end

//-------------------------------
//
//  G E T   B L O C K   E D G E
//
//  In:  getblockx.block = block # (-5 to 14)
//  Out: getblockx.x = screen X-coord of left edge
//
//-------------------------------
GETBLOCKEJ()
    getblockx.x = getblockx.block * 14
    getblockx.x += ScrnLeft
    :
end

//-------------------------------
//
//  G E T   B L O C K   X
//
//  In:  getblockx.x = X-coord
//  Out: getblockx.block = # of the 14-pixel-wide block within which
//           this pixel falls (0-9 onscreen)
//       OFFSET = pixel within this block
//
//  - Use GETBLOCKXP for objects on center plane
//  - Use GETBLOCKX for absolute X-coords & foreground plane
//
//  PORT: BlockTable/PixelTable computed: blocks start at ScrnLeft = 58 = 2 + 4 * 14
//
//-------------------------------
GETBLOCKXP()
    getblockx.x -= angle
    : GETBLOCKX()
end

GETBLOCKX()
    OFFSET = getblockx.x - 2
    getblockx.block = OFFSET / 14
    // Floored division
    tmp0 = OFFSET < 0
    tmp0 ? getblockx.block -= 1
    OFFSET = getblockx.block * 14
    OFFSET = getblockx.x - 2 - OFFSET
    tmp0 = OFFSET >= 14
    tmp0 ? GETBLOCKX.fix()
    getblockx.block -= 4
    :
end

// An exact negative multiple was floored once too far
GETBLOCKX.fix()
    OFFSET -= 14
    getblockx.block += 1
    :
end

//-------------------------------
//
//  G E T   B L O C K   Y
//
//  In: getblocky.y = screen Y-coord
//  Out: getblocky.block = block y (3 = o.s. below, -1 above)
//
//  - Use GETBLOCKYP for objects on center plane
//  - Use GETBLOCKY for absolute Y-coords & foreground plane
//
//-------------------------------
GETBLOCKY()
    getblocky.block = 3
    : GETBLOCKY.loop()
end

GETBLOCKY.loop()
    tmp0 = getblocky.y >= BlockTop[getblocky.block + 1]:i
    tmp0 ? :
    getblocky.block -= 1
    tmp0 = getblocky.block >= 0
    tmp0 ? : GETBLOCKY.loop()
    :
end

GETBLOCKYP()
    getblocky.block = 3
    : GETBLOCKYP.loop()
end

GETBLOCKYP.loop()
    tmp0 = getblocky.y >= FloorY[getblocky.block + 1]:i
    tmp0 ? :
    getblocky.block -= 1
    tmp0 = getblocky.block >= 0
    tmp0 ? : GETBLOCKYP.loop()
    :
end

//-------------------------------
//
//  I N D E X   B L O C K
//
//  Index (tempblockx,tempblocky)
//  Return indexblock.y = block # (0-29) and indexblock.os clear if block is onscreen
//         indexblock.y = 0 to 9 and indexblock.os if block is on screen above
//         indexblock.y = 30 and indexblock.os if block is o.s.
//
//-------------------------------
INDEXBLOCK()
    indexblock.os = 1
    tmp0 = tempblocky < 0
    tmp0 ? : INDEXBLOCK.above()
    indexblock.y = 30
    tmp0 = tempblocky >= 3
    tmp0 ? :
    tmp0 = tempblockx < 0
    tmp0 ? :
    tmp0 = tempblockx >= 10
    tmp0 ? :
    indexblock.y = tempblocky * 10
    indexblock.y += tempblockx
    indexblock.os = 0
    :
end

INDEXBLOCK.above()
    indexblock.y = tempblockx
    :
end

//-------------------------------
//
//  U N I N D E X
//
//  In: unindex.i = block index (0-29)
//  Out: unindex.x = blockx, unindex.y = blocky
//
//-------------------------------
UNINDEX()
    unindex.y = unindex.i / 10
    unindex.x = unindex.i % 10
    :
end

//-------------------------------
//
//  G E T   B A S E   B L O C K
//
//  In: Char data
//  Out: CharBlockX
//
//-------------------------------
GETBASEBLOCK()
    GETBASEX()
    getblockx.x = getbasex.x
    GETBLOCKXP()
    CharBlockX = getblockx.block
    :
end

//-------------------------------
//
//  F A C E   D X
//
//  In: CharFace; facedx.dx
//  Out: facedx.dx if char is facing right, -facedx.dx if facing left
//
//-------------------------------
FACEDX()
    CharFace ? facedx.dx =- facedx.dx
    :
end

//-------------------------------
//
//  J U M P S E Q
//
//  Jump to some other point in sequence table
//  In: jumpseq.n = sequence # (1-127)
//
//-------------------------------
JUMPSEQ()
    CharSeq = seqtab[jumpseq.n + -1]:i
    :
end

//  Similar routine for Opponent
OPJUMPSEQ()
    OpSeq = seqtab[jumpseq.n + -1]:i
    :
end

//-------------------------------
//
//  I N D E X   C H A R
//
//  In: Char data; GETEDGES results
//  Out: FCharIndex = character block index
//
//-------------------------------
INDEXCHAR()
    tmp0 = CharAction != 1
    tmp0 ? : INDEXCHAR.blocks()
    // If CharAction = 1 (on solid ground) use leftblock/bottomblock
    tempblocky = bottomblock
    tempblockx = leftblock
    : INDEXCHAR.cont()
end

// else use CharBlockX/Y
INDEXCHAR.blocks()
    tempblocky = CharBlockY
    tempblockx = CharBlockX
    : INDEXCHAR.cont()
end

INDEXCHAR.cont()
    // if falling or climbing up
    tmp0 = CharPosn >= 135
    tmp1 = CharPosn < 149
    tmp0:m2 *= tmp1:m2
    tmp1 = CharPosn == 2
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 3
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 4
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharPosn == 6
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? tempblockx -= 1
    INDEXBLOCK()
    FCharIndex = indexblock.y
    :
end

//-------------------------------
//
//  S E T   U P   C H A R
//
//  Set up character for FRAMEADV
//  In: Char data
//  Out: FChar data
//
//  Translate char data into the form "addchar" expects
//  (Decode image #; get actual 280 x 192 screen coords)
//
//-------------------------------
SETUPCHAR()
    // (can call cropchar later)
    zerocrop()
    GETFRAMEINFO()
    FCharFace = CharFace
    // get FCharImage & Table (PORT: decoded already)
    FCharImage = Fimage
    FCharTable = Ftable
    // A := CharX + Fdx, in a different coord system, X := 2X
    addcharx.dx = Fdx
    ADDCHARX()
    FCharX = addcharx.x - ScrnLeft
    FCharX *= 2
    FCharY = Fdy + CharY
    FCharY -= ScrnTop
    // Odd pixel flag and facing match --> odd X-coord
    tmp0 = Fodd == FCharFace
    tmp0 ? FCharX += 1
    :
end
//-------------------------------
//
//  S E T   U P   S W O R D
//
//  In: Char & FChar data
//
//  If character's sword is visible, add it to obj table
//
//-------------------------------
SETUPSWORD()
    // live guard's sword is always visible
    tmp0 = CharID == 2
    tmp0:m2 *= CharAlive
    tmp0 ? : SETUPSWORD.show()
    // sheathing
    tmp0 = CharPosn >= 229
    tmp1 = CharPosn < 238
    tmp0:m2 *= tmp1:m2
    tmp0 ? : SETUPSWORD.show()
    CharSword ? : SETUPSWORD.show()
    :
end

SETUPSWORD.show()
    // no sword for this frame
    tmp0 = Fsword == 0
    tmp0 ? :
    getswordframe.n = Fsword
    getswordframe()
    tmp0 = swordtab[framepoint]:i == 0
    tmp0 ? :
    // get FCharImage & Table
    decodeswim.image = swordtab[framepoint]:i
    decodeswim()
    Fdx = swordtab[framepoint + 1]:i
    Fdy = swordtab[framepoint + 2]:i
    // FCharX += Fdx
    addcharx.dx = Fdx
    ADDFCHARX()
    FCharY += Fdy
    : ADDSWORDOBJ()
end
//-------------------------------
//
//  G E T   F R A M E
//
//  In: getframe.n = frame # (1-based)
//  Out: framepoint = the frame's first integer in FRAMESET (its flags at framepoint / 2)
//
//-------------------------------
// Kid uses main char set
GETFRAME()
    FRAMESET:s = Fdef
    : getfindex()
end

// Enemy uses alt set 1
getaltframe1()
    FRAMESET:s = altset1
    : getfindex()
end

// Princess & Vizier use alt set 2
getaltframe2()
    FRAMESET:s = altset2
    : getfindex()
end

getfindex()
    framepoint = getframe.n - 1
    framepoint *= 6
    :
end
//-------------------------------
//
// getswordframe
//
// In: getswordframe.n = frame #
// Out: framepoint (in swordtab)
//
//-------------------------------
getswordframe()
    framepoint = getswordframe.n - 1
    framepoint *= 3
    :
end
/*

*-------------------------------
*
* Decode char image
*
* In:  Fimage, Fsword (encoded)
*
* Out: FCharImage (image #, 0-127)
*      FCharTable (table #, 0-7)
*
*-------------------------------
* PORT: decoded in C# (FRAMEDEF.S fields); timebomb is copy protection
decodeim
 lda Fimage
 and #%10000000 ;bit 2 of table #
 sta ztemp

 lda Fsword
 and #%11000000 ;bits 0-1 of table #

 lsr
 adc ztemp
 lsr
 lsr
 lsr
 lsr
 lsr
 sta FCharTable

 lda Fimage
 and #$7f
 ora timebomb ;must be 0!
 sta FCharImage

 rts

*/
//-------------------------------
//
// Decode sword image
//
// In: decodeswim.image = image #
//
// Out: FCharImage, FCharTable
//
//-------------------------------
decodeswim()
    FCharImage = decodeswim.image
    // chtable3
    FCharTable = 2
    :
end
//-------------------------------
//
//  G E T   E D G E S
//
//  Get edges of character image (140-res) and blocks it touches
//
//-------------------------------
GETEDGES()
    dimchar.image = FCharImage
    dimchar.table = FCharTable
    // image width & height
    DIMCHAR()
    imheight = dimchar.height
    // width in pixels, rounded (bytes * 7 half pixels)
    imwidth = dimchar.width * 7
    imwidth += 1
    imwidth /= 2
    // convert back to 140-res (floored)
    leftej = FCharX + 2000
    leftej /= 2
    leftej += -1000
    leftej += ScrnLeft
    // (If facing LEFT, X-coord is leftmost pixel of LEFTMOST byte
    // of image; if facing RIGHT, leftmost pixel of RIGHTMOST byte.)
    tmp0 = FCharFace == 0
    tmp0 ? leftej -= imwidth
    rightej = leftej + imwidth
    topej = FCharY - imheight
    topej += 1
    tmp0 = topej < 0
    tmp0 ? topej = 0
    getblocky.y = topej
    GETBLOCKY()
    // if o.s., call it -1
    tmp0 = getblocky.block == 3
    tmp0 ? getblocky.block = -1
    topblock = getblocky.block
    // if o.s., call it 3
    getblocky.y = FCharY
    GETBLOCKY()
    bottomblock = getblocky.block
    // leftmost affected block
    getblockx.x = leftej
    GETBLOCKX()
    leftblock = getblockx.block
    // rightmost affected block
    getblockx.x = rightej
    GETBLOCKX()
    rightblock = getblockx.block
    // get leading edge (for collision detection); thin: 3 pixels thinner on both sides
    getedges.t = 0
    Fthin ? getedges.t = thinner
    CDLeftEj = leftej + getedges.t
    CDRightEj = rightej - getedges.t
    :
end

//===============================
//
//  Q U I C K   F L O O R
//
//  Mark for redraw whatever floorpieces character might be
//  impinging on
//
//  In: CharData; GETEDGES results
//
//===============================
QUICKFLOOR()
    tmp0 = CharPosn >= 135
    tmp1 = CharPosn < 149
    tmp0:m2 *= tmp1:m2
    tmp0 ? : QUICKFLOOR.climbup()
    tmp0 = CharAction == 1
    tmp0 ? : QUICKFLOOR.ground()
    tmp0 = CharAction == 2
    tmp1 = CharAction == 3
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharAction == 4
    tmp0:m2 ^*= tmp1:m2
    tmp1 = CharAction == 6
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : QUICKFLOOR.fall()
    :
end

QUICKFLOOR.ground()
    tmp0 = CharPosn < 78
    tmp0 ? :
    tmp0 = CharPosn < 80
    tmp0 ? : QUICKFLOOR.fall()
    :
end

QUICKFLOOR.fall()
    quickfloor.half = 0
    : QUICKFLOOR.cont1()
end

QUICKFLOOR.climbup()
    quickfloor.half = 1
    : QUICKFLOOR.cont1()
end

// Mark floorbuf/halfbuf for up to 6 affected blocks
// Start with rightblock, work left to leftblock
QUICKFLOOR.cont1()
    tempblockx = rightblock
    : QUICKFLOOR.loop()
end

QUICKFLOOR.loop()
    markul()
    tmp0 = tempblockx == leftblock
    tmp0 ? :
    tempblockx -= 1
    tmp0 = tempblockx >= 0
    tmp0 ? : QUICKFLOOR.loop()
    :
end

// mark upper & lower blocks for this blockx
markul()
    tempblocky = bottomblock
    // lower block
    INDEXBLOCK()
    marksm()
    tmp0 = topblock == bottomblock
    tmp0 ? :
    tempblocky = topblock
    // upper block
    INDEXBLOCK()
    : marksm()
end

// PORT: the original's self-modified jsr to markfloor or markhalf
marksm()
    mark.value = 2
    quickfloor.half ? : MARKHALF()
    : MARKFLOOR()
end

//-------------------------------
//
//  Q U I C K  F G
//
//  Mark for redraw any f.g. elements char (or his sword)
//  might be impinging on
//
//  In: Char data; left/right/top/bottomblock
//
//-------------------------------
QUICKFG()
    // Quick fix to cover sword
    CharSword ? QUICKFG.sword()
    tempblocky = bottomblock
    : QUICKFG.outloop()
end

QUICKFG.sword()
    CharFace ? leftblock -= 1
    tmp0 = CharFace == 0
    tmp0 ? rightblock += 1
    :
end

QUICKFG.outloop()
    tempblockx = rightblock
    : QUICKFG.loop()
end

QUICKFG.loop()
    INDEXBLOCK()
    mark.value = 3
    MARKFRED()
    tmp0 = tempblockx == leftblock
    tmp0 ? : QUICKFG.end()
    tempblockx -= 1
    tmp0 = tempblockx >= 0
    tmp0 ? : QUICKFG.loop()
    : QUICKFG.end()
end

QUICKFG.end()
    tmp0 = tempblocky == topblock
    tmp0 ? :
    tempblocky -= 1
    tmp0 = tempblocky >= 0
    tmp0 ? : QUICKFG.outloop()
    :
end

//-------------------------------
//
//  C R O P   C H A R A C T E R
//
//  In: FChar data as set by "setframe"
//      leftej,rightej, etc. as set by "getedges"
//
//  Out: FCharCL/CR/CU/CD
//
//-------------------------------
CROPCHAR()
    // If char is climbing stairs, mask door
    tmp0 = CharPosn >= 224
    tmp1 = CharPosn < 229
    tmp0:m2 *= tmp1:m2
    tmp0 ? : CROPCHAR.stairs()
    // If char is under solid (a&b) floor, crop top
    rdblock.x = leftblock
    rdblock.y = topblock
    rdblock.scrn = CharScrn
    RDBLOCK()
    tmp0 = rdblock.id == solidblock
    tmp0 ? : CROPCHAR.l1()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : CROPCHAR.not()
    : CROPCHAR.l1()
end

CROPCHAR.stairs()
    // set by drawexitb
    frameadv.t = doortop + 2
    tmp0 = frameadv.t >= FCharY
    // temp! (PORT: the original showed a debug page)
    tmp0 ? :
    FCharCU = frameadv.t
    :
end

// Special case (more lenient): if char is jumping up to touch ceiling
CROPCHAR.l1()
    tmp0 = CharAction != 0
    tmp0 ? : CROPCHAR.l10()
    tmp0 = CharPosn == 79
    tmp0 ? : CROPCHAR.l2()
    tmp0 = CharPosn == 81
    tmp0 ? : CROPCHAR.l2()
    : CROPCHAR.l10()
end

// Otherwise, both left & right topblocks must be solid
CROPCHAR.l10()
    rdblock.x = rightblock
    rdblock.y = topblock
    rdblock.scrn = CharScrn
    RDBLOCK()
    tmp0 = rdblock.id == solidblock
    tmp0 ? : CROPCHAR.l2()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : CROPCHAR.not()
    : CROPCHAR.l2()
end

CROPCHAR.l2()
    cropchar.x = CharBlockY + 1
    tmp0 = cropchar.x == 1
    tmp0 ? : CROPCHAR.ok()
    tmp0 = BlockTop[cropchar.x]:i >= FCharY
    tmp0 ? : CROPCHAR.not()
    frameadv.t = BlockTop[cropchar.x]:i - floorheight
    tmp0 = frameadv.t >= topej
    tmp0 ? : CROPCHAR.not()
    : CROPCHAR.ok()
end

CROPCHAR.ok()
    FCharCU = BlockTop[cropchar.x]:i
    topej = FCharCU
    : CROPCHAR.not()
end

// If char is standing left of a panel, crop R
// Char is considered "left" if CDLeftEj falls within panel block
CROPCHAR.not()
    getblockx.x = CDLeftEj
    GETBLOCKX()
    blockx = getblockx.block
    rdblock.x = blockx
    rdblock.y = CharBlockY
    rdblock.scrn = CharScrn
    RDBLOCK()
    tmp0 = rdblock.id == panelwof
    tmp1 = rdblock.id == panelwif
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : CROPCHAR.r()
    : CROPCHAR.nor()
end

// Char's foot is within panel block
// Special case: If character is hanging R, we don't need to check his head
CROPCHAR.r()
    CharFace ? : CROPCHAR.cont()
    tmp0 = CharAction == 2
    // yes--hanging R
    tmp0 ? : CROPCHAR.r2()
    : CROPCHAR.cont()
end

// Check block to right of char's head
CROPCHAR.cont()
    rdblock.x = blockx
    rdblock.y = topblock
    rdblock.scrn = CharScrn
    RDBLOCK()
    tmp0 = rdblock.id == solidblock
    tmp1 = rdblock.id == panelwof
    tmp0:m2 ^*= tmp1:m2
    tmp1 = rdblock.id == panelwif
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? : CROPCHAR.r2()
    : CROPCHAR.nor()
end

// Also a panel -- make a wall
CROPCHAR.r2()
    FCharCR = tempblockx * 4
    FCharCR += 4
    :
end

// Is char standing to L of solid block?
// (i.e. does CDRightEj fall within block?)
CROPCHAR.nor()
    getblockx.x = CDRightEj
    GETBLOCKX()
    blockx = getblockx.block
    rdblock.x = blockx
    rdblock.y = CharBlockY
    rdblock.scrn = CharScrn
    RDBLOCK()
    tmp0 = rdblock.id != solidblock
    tmp0 ? :
    // Foot is under block--what about head?
    rdblock.x = blockx
    rdblock.y = topblock
    rdblock.scrn = CharScrn
    RDBLOCK()
    tmp0 = rdblock.id != solidblock
    tmp0 ? :
    // Also a panel -- make a wall
    tmp0 = tempscrn != CharScrn
    tmp0 ? :
    FCharCR = tempblockx * 4
    :
end

//-------------------------------
//
//  Z E R O   C R O P
//
//-------------------------------
zerocrop()
    FCharCU = 0
    FCharCL = 0
    FCharCR = 40
    FCharCD = 192
    :
end

//===============================
//
//  C O M P A R E   S P A C E
//
//  Is it a space (can you pass thru)?
//  NOTE: Solid block is considered a space (it has no floor)
//
//  In: cmpspace.id = objid
//  Out: cmpspace.space
//
//===============================
CMPSPACE()
    cmpspace.space = cmpspace.id == space
    tmp1 = cmpspace.id == pillartop
    cmpspace.space ^*= tmp1
    tmp1 = cmpspace.id == panelwof
    cmpspace.space ^*= tmp1
    tmp1 = cmpspace.id == solidblock
    cmpspace.space ^*= tmp1
    tmp1 = cmpspace.id >= archtop1
    cmpspace.space ^*= tmp1
    :
end

//===============================
//
//  C O M P A R E   B A R R I E R
//
//  Is it a barrier?
//  In: cmpbarr.id = objid
//  Out: cmpbarr.code = 0 if clear, else barrier code #
//
//===============================
CMPBARR()
    cmpbarr.code = 0
    // panel/gate
    tmp0 = cmpbarr.id == panelwif
    tmp0 ? cmpbarr.code = 1
    tmp0 = cmpbarr.id == panelwof
    tmp0 ? cmpbarr.code = 1
    tmp0 = cmpbarr.id == gate
    tmp0 ? cmpbarr.code = 1
    // mirror/slicer
    tmp0 = cmpbarr.id == mirror
    tmp0 ? cmpbarr.code = 3
    tmp0 = cmpbarr.id == slicer
    tmp0 ? cmpbarr.code = 3
    // block
    tmp0 = cmpbarr.id == solidblock
    tmp0 ? cmpbarr.code = 4
    :
end

//-------------------------------
//
// Is it a wall?
// (Solid block, or panel if you're facing L)
//
// In: cmpwall.id = objid
// Out: cmpwall.wall
//
//-------------------------------
CMPWALL()
    cmpwall.wall = cmpwall.id == solidblock
    CharFace ? : CMPWALL.left()
    :
end

CMPWALL.left()
    tmp1 = cmpwall.id == panelwif
    cmpwall.wall ^*= tmp1
    tmp1 = cmpwall.id == panelwof
    cmpwall.wall ^*= tmp1
    :
end
//===============================
//
//  Add characters to object table
//
//===============================
ADDKIDOBJ()
    addcharobj.type = TypeKid
    : ADDCHAROBJ()
end
/*

*-------------------------------
ADDREFLOBJ
 lda #TypeReflect
 jmp addcharobj

*-------------------------------
ADDSHADOBJ
 lda #TypeShad
 jmp addcharobj

*-------------------------------
ADDGUARDOBJ
 lda #TypeGd
 jmp addcharobj

*/
//-------------------------------
//
// Add sword to object table
// In: FChar data for character holding sword
//
//-------------------------------
ADDSWORDOBJ()
    addcharobj.type = TypeSword
    : ADDCHAROBJ()
end
//-------------------------------
//
//  G E T   S E Q
//
//  Out: getseq.v = next element of the sequence table; CharSeq advanced
//
//-------------------------------
GETSEQ()
    getseq.v = seqtab[CharSeq]:i
    CharSeq += 1
    :
end

//-------------------------------
//
//  G E T   F R A M E   I N F O
//
//  Get frame info for char (based on CharPosn)
//
//-------------------------------
GETFRAMEINFO()
    getframe.n = CharPosn
    // set framepoint
    GETFRAME()
    // if appropriate
    usealtsets()
    Fimage = FRAMESET[framepoint]:i
    Ftable = FRAMESET[framepoint + 1]:i
    Fsword = FRAMESET[framepoint + 2]:i
    Fdx = FRAMESET[framepoint + 3]:i
    Fdy = FRAMESET[framepoint + 4]:i
    Ffoot = FRAMESET[framepoint + 5]:i
    frameflags = framepoint / 2
    Fodd = FRAMESET[frameflags]:m2
    Fcheck = FRAMESET[frameflags + 1]:m2
    Fthin = FRAMESET[frameflags + 2]:m2
    :
end

//-------------------------------
//
// Use alternate character image sets
// (if appropriate)
//
// In: Char data; framepoint
// Out: framepoint
//
//-------------------------------
usealtsets()
    // kid uses main set, enemy uses alt set 1
    tmp0 = CharID == 0
    tmp0 ? :
    // mouse uses main set
    tmp0 = CharID == 24
    tmp0 ? :
    // princess & vizier use alt set 2
    tmp0 = CharID >= 5
    tmp0 ? : usealtsets.alt2()
    getframe.n = CharPosn
    tmp0 = CharID >= 2
    tmp0 ? usealtsets.falling()
    // frames 150-189: use altset
    tmp0 = getframe.n < 150
    tmp0 ? :
    tmp0 = getframe.n >= 190
    tmp0 ? :
    getframe.n -= 149
    : getaltframe1()
end

// frames 102-106 (falling): substitute 172-176 altset
usealtsets.falling()
    tmp0 = getframe.n < 102
    tmp0 ? :
    tmp0 = getframe.n >= 107
    tmp0 ? :
    getframe.n += 70
    :
end

usealtsets.alt2()
    getframe.n = CharPosn
    : getaltframe2()
end

//===============================
//
//  M A R K
//
//  In: mark.value (usually 2)
//      Results of INDEXBLOCK: indexblock.y, indexblock.os
//
//===============================
// top line from scrn above?
mark.os()
    tmp0 = indexblock.y >= 10
    tmp0 ? :
    topbuf[indexblock.y]:i = mark.value
    :
end

MARKRED()
    indexblock.os ? : mark.os()
    redbuf[indexblock.y]:i = mark.value
    :
end

MARKFRED()
    indexblock.os ? :
    fredbuf[indexblock.y]:i = mark.value
    :
end

MARKWIPE()
    indexblock.os ? :
    // if wipebuf is already marked, use larger of 2 whitebuf values
    tmp0 = wipebuf[indexblock.y]:i == 0
    tmp1 = height > whitebuf[indexblock.y]:i
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? whitebuf[indexblock.y]:i = height
    wipebuf[indexblock.y]:i = mark.value
    :
end

MARKMOVE()
    indexblock.os ? : mark.os()
    movebuf[indexblock.y]:i = mark.value
    :
end

MARKFLOOR()
    indexblock.os ? : mark.os()
    floorbuf[indexblock.y]:i = mark.value
    :
end

MARKHALF()
    indexblock.os ? : mark.os()
    halfbuf[indexblock.y]:i = mark.value
    :
end

//-------------------------------
//
//  Z E R O   R E D
//
//  zero redraw buffers
//
//-------------------------------
ZERORED()
    block(30, 0, 1, copy, redbuf[]:i, 0)
    block(30, 0, 1, copy, fredbuf[]:i, 0)
    block(30, 0, 1, copy, floorbuf[]:i, 0)
    block(30, 0, 1, copy, wipebuf[]:i, 0)
    block(30, 0, 1, copy, movebuf[]:i, 0)
    block(30, 0, 1, copy, objbuf[]:i, 0)
    block(30, 0, 1, copy, halfbuf[]:i, 0)
    block(10, 0, 1, copy, topbuf[]:i, 0)
    :
end

//-------------------------------
//
//  C H E C K L E D G E
//
//  In: blockid = block that must be clear;
//      rdblock results for block that must be ledge
//
//  Out: checkledge.ok if grabbable
//
//-------------------------------
CHECKLEDGE()
    checkledge.ok = 0
    checkledge.id = rdblock.id
    checkledge.state = BLUESPEC[blue + rdblock.index]:i
    // must be clear
    tmp0 = blockid == solidblock
    tmp0 ? :
    // CMPSPACE considers panel w/o floor to be clear--
    // but it isn't if char wants to grab floorpiece to right
    tmp0 = blockid == panelwof
    tmp1:m2 = ^CharFace
    tmp0:m2 *= tmp1:m2
    tmp0 ? :
    cmpspace.id = blockid
    CMPSPACE()
    cmpspace.space ? : CHECKLEDGE.clear()
    :
end

// Clear above -- is there a ledge in front?
// (must be a solid floorpiece with exposed ledge)
CHECKLEDGE.clear()
    tmp0 = checkledge.id == loose
    tmp0 ? : CHECKLEDGE.isloose()
    : CHECKLEDGE.notloose()
end

// floor is already loose?
// PORT: the original tested the state against the objid's bits (%1011)
CHECKLEDGE.isloose()
    checkledge.t = checkledge.state % 4
    tmp0 = checkledge.t != 0
    checkledge.t = checkledge.state / 8
    checkledge.t %= 2
    tmp1 = checkledge.t != 0
    tmp0:m2 ^*= tmp1:m2
    tmp0 ? :
    : CHECKLEDGE.notloose()
end

// panel w/floor can be grabbed only if facing right
CHECKLEDGE.notloose()
    tmp0 = checkledge.id == panelwif
    tmp0:m2 *= CharFace
    tmp0 ? :
    cmpspace.id = checkledge.id
    CMPSPACE()
    cmpspace.space ? :
    checkledge.ok = 1
    :
end

//-------------------------------
//
//  C H E C K   S P I K E S
//
//  Spikes spring out when char passes over them (at any
//  height).
//
//-------------------------------
CHECKSPIKES()
    getblockx.x = rightej
    GETBLOCKXP()
    tmp0 = getblockx.block < 0
    tmp0 ? :
    tempright = getblockx.block
    // for blockx = leftblock to rightblock
    getblockx.x = leftej
    GETBLOCKXP()
    blockx = getblockx.block
    : CHECKSPIKES.loop()
end

CHECKSPIKES.loop()
    CHECKSPIKES.sub()
    tmp0 = blockx >= tempright
    tmp0 ? :
    blockx += 1
    : CHECKSPIKES.loop()
end

CHECKSPIKES.sub()
    tempblockx = blockx
    tempblocky = CharBlockY
    tempscrn = CharScrn
    : CHECKSPIKES.l2()
end

CHECKSPIKES.l2()
    RDBLOCK1()
    tmp0 = rdblock.id == spikes
    tmp0 ? : TRIGSPIKES()
    cmpspace.id = rdblock.id
    CMPSPACE()
    cmpspace.space ? : CHECKSPIKES.again()
    :
end

CHECKSPIKES.again()
    // null scrn
    tmp0 = tempscrn == 0
    tmp0 ? :
    // wait till he's on same screen
    tmp0 = tempscrn != CharScrn
    tmp0 ? :
    // check 1 level below
    tempblocky += 1
    : CHECKSPIKES.l2()
end
//-------------------------------
//
//  Load and save character data (all of it, every type)
//
//-------------------------------
LOADKID()
    block(16, copy, Char[]:i, Kid[]:i)
    block(16, copy, Char[]:m2, Kid[]:m2)
    :
end

SAVEKID()
    block(16, copy, Kid[]:i, Char[]:i)
    block(16, copy, Kid[]:m2, Char[]:m2)
    :
end

LOADSHAD()
    block(16, copy, Char[]:i, Shad[]:i)
    block(16, copy, Char[]:m2, Shad[]:m2)
    :
end

SAVESHAD()
    block(16, copy, Shad[]:i, Char[]:i)
    block(16, copy, Shad[]:m2, Char[]:m2)
    :
end

//  Load kid w/ opponent
LOADKIDWOP()
    LOADKID()
    block(16, copy, Op[]:i, Shad[]:i)
    block(16, copy, Op[]:m2, Shad[]:m2)
    :
end

SAVEKIDWOP()
    SAVEKID()
    block(16, copy, Shad[]:i, Op[]:i)
    block(16, copy, Shad[]:m2, Op[]:m2)
    :
end

// Load shadowman w/ opponent
LOADSHADWOP()
    LOADSHAD()
    block(16, copy, Op[]:i, Kid[]:i)
    block(16, copy, Op[]:m2, Kid[]:m2)
    :
end

SAVESHADWOP()
    SAVESHAD()
    block(16, copy, Kid[]:i, Op[]:i)
    block(16, copy, Kid[]:m2, Op[]:m2)
    :
end

//-------------------------------
//
// Recharge strength meter to max
//
//-------------------------------
RECHARGEMETER()
    ChgKidStr = MaxKidStr - KidStrength
    :
end

//-------------------------------
//
// Boost strength meter max by 1 and recharge
//
//-------------------------------
BOOSTMETER()
    tmp0 = MaxKidStr < maxmaxstr
    tmp0 ? MaxKidStr += 1
    : RECHARGEMETER()
end

//-------------------------------
//
// Get distance between char & opponent
// (# pixels char must move fwd to reach opponent)
// If dist is greater than 127, return 127 (+ or -)
//
// Out: getopdist.d
//
//-------------------------------
// rough est of char width
estwidth := 13

GETOPDIST()
    // arbitrary large dist.
    getopdist.d = 127
    tmp0 = CharScrn != OpScrn
    tmp0 ? :
    // First, get OpX-CharX (abs. value <= 127)
    getopdist.d = OpX - CharX
    getopdist.d = min(getopdist.d, 127)
    getopdist.d = max(getopdist.d, -127)
    // If CharFace = left, negate
    CharFace ? getopdist.d =- getopdist.d
    // If chars are facing in opposite directions,
    // adjust by estimate of width of figure
    tmp0 = CharFace != OpFace
    tmp0 ? GETOPDIST.width()
    :
end

GETOPDIST.width()
    tmp0 = getopdist.d < 0
    tmp0 ? :
    tmp0 = getopdist.d >= 114
    tmp0 ? :
    getopdist.d += estwidth
    :
end
//-------------------------------
//
//  Adjust CharY for uneven floor
//
//-------------------------------
UNEVENFLOOR()
    GETUNDERFT()
    tmp0 = rdblock.id != dpressplate
    tmp0 ? :
    CharY += 1
    :
end
