/*
* hires
* PORT: hires byte/bit blitting, replaced by pixel operations on fractional RGBA (opacity modes, mirror, cutoffs)
org = $ee00
 tr on
 lst off
*-------------------------------
*
*  PRINCE OF PERSIA
*  Copyright 1989 Jordan Mechner
*
*-------------------------------
 org org

 jmp boot3
 jmp cls
 jmp lay
 jmp fastlay
 jmp layrsave

 jmp lrcls
 jmp fastmask
 jmp fastblack
 jmp peel
 jmp getwidth

 jmp copyscrnMM
 jmp copyscrnAA
 jmp SETFASTAUX
 jmp SETFASTMAIN
 jmp copyscrnMA

 jmp copyscrnAM
 jmp INVERTY

*-------------------------------
 put hrparams

*-------------------------------
boot3 = $f880 ;stage 3 boot

peelbuf1 = $d000
peelbuf2 = $d600

* Local vars

locals = $f0
locals2 = $18
*/

// Locals of the image routines
hires.locals[32:i 3:m]
end
lay.mode := hires.locals[0]:i           // and, ora, sta, eor, mask
lay.x0 := hires.locals[1]:i             // left pixel
lay.top := hires.locals[2]:i            // top line
lay.hdr := hires.locals[3]:i            // image header in TABLE
lay.width := hires.locals[4]:i          // pixels
lay.height := hires.locals[5]:i
lay.parity := hires.locals[6]:i         // colours by the left pixel's column parity
lay.pixels := hires.locals[7]:i         // RGBA rows in TABLE
lay.plane := hires.locals[8]:i          // and/mask plane offsets in the header
lay.last := hires.locals[9]:i           // rows [lay.row, lay.last) and columns [lay.col, lay.col + lay.len) visible
lay.row := hires.locals[10]:i
lay.col := hires.locals[11]:i
lay.len := hires.locals[12]:i
lay.x := hires.locals[13]:i             // left visible pixel on the screen
lay.y := hires.locals[14]:i
lay.s := hires.locals[15]:i             // source channel in TABLE
lay.d := hires.locals[16]:i             // destination channel in screen
fastblack.width := hires.locals[30]:i   // bytes
fastblack.height := hires.locals[31]:i
fastblack.white := hires.locals[2]:m2
lay.n := hires.locals[17]:i             // channels
lay.right := hires.locals[18]:i
lay.clipl := hires.locals[19]:i         // visible pixels [clipl, clipr), lines [clipt, clipb)
lay.clipr := hires.locals[20]:i
lay.clipt := hires.locals[21]:i
lay.clipb := hires.locals[22]:i
lay.bytes := hires.locals[23]:i         // width in bytes
lay.mirror := hires.locals[1]:m2

/*
* OPACITY codes

and = 0
ora = 1
sta = 2
eor = 3 ;OR/shift/XOR
mask = 4 ;mask/OR

*-------------------------------
*
* Assume hires routines are called from auxmem
* (Exit with RAMRD, RAMWRT, ALTZP on)
*
*-------------------------------

cls jsr mainmem
 jsr CLS
 jmp auxmem

lay jsr mainmem
 jsr LAY
 jmp auxmem

fastlay
 jsr FASTLAY
 jmp auxmem

layrsave jsr mainmem
 jsr LAYRSAVE
 jmp auxmem

lrcls jsr mainmem
 jsr LRCLS
 jmp auxmem

fastmask
  jsr FASTMASK
 jmp auxmem

fastblack jsr mainmem
 jsr FASTBLACK
 jmp auxmem

peel
 jsr PEEL
 jmp auxmem

getwidth jsr mainmem
 jsr GETWIDTH
 jmp auxmem

copyscrnMM
 jsr mainmem ;r/w main
]copyscrn jsr COPYSCRN
 jmp auxmem

copyscrnAA
 jsr auxmem ;r/w aux
 jmp ]copyscrn

copyscrnMA
 sta $c002 ;read main
 sta $c005 ;write aux
 jmp ]copyscrn

copyscrnAM
 sta $c003 ;read aux
 sta $c004 ;write main
 jmp ]copyscrn

*-------------------------------
mainmem sta $c004 ;RAMWRT off
 sta $c002 ;RAMRD off
 rts

auxmem sta $c005 ;RAMWRT on
 sta $c003 ;RAMRD on
 rts

*-------------------------------
*
*  Parameters passed to hires routines:
*
*  PAGE        $00 = hires page 1, $20 = hires page 2
*  XCO         Screen X-coord (0=left, 39=right)
*  YCO         Screen Y-coord (0=top, 191=bottom)
*  OFFSET      # of bits to shift image right (0-6)
*  IMAGE       Image # in table (1-127)
*  TABLE       Starting address of image table (2 bytes)
*  BANK        Memory bank of table (2 = main, 3 = aux)
*  OPACITY     Bits 0-6:
*                0    AND
*                1    OR
*                2    STA
*                3    special XOR (OR/shift/XOR)
*                4    mask/OR
*              Bit 7: 0 = normal, 1 = mirror
*  LEFTCUT     Left edge of usable screen area
*                (0 for full screen)
*  RIGHTCUT    Right edge +1 of usable screen area
*                (40 for full screen)
*  TOPCUT      Top edge of usable screen area
*                (0 for full screen)
*  BOTCUT      Bottom edge +1 of usable screen area
*                (192 for full screen)
*
*-------------------------------
*
*  Image table format:
*
*  Byte 0:    width (# of bytes)
*  Byte 1:    height (# of lines)
*  Byte 2-n:  image bytes (read left-right, top-bottom)
*
*-------------------------------
*
*  To preserve the background behind an animated character,
*  call LAYERSAVE before LAYing down each character image.
*  Afterwards, call PEEL to "peel off" the character &
*  restore the original background.
*
*  Peel buffer stores background images sequentially, in
*  normal image table format, & is cleared after every frame.
*
*/
//-------------------------------
//
//  C L S
//
//  Clear screen to black
//
//-------------------------------
CLS()
    block(215040, 0, 1, copy, screen[]:f, 0.0)
    :
end
/*
*-------------------------------
*
*  L O - R E S   C L S
*
*  Clear lo-res/text screen (page 1)
*
*  In: A = color
*
*-------------------------------

LRCLS LDY #$F7
:2 STA $400,Y
 STA $500,Y
 STA $600,Y
 STA $700,Y
 DEY
 CPY #$7F
 BNE :3
 LDY #$77
:3 CPY #$FF
 BNE :2
 RTS

*-------------------------------
*
*  S E T   I M A G E
*
*  In: TABLE (2 bytes), IMAGE (image #)
*  Out: IMAGE = image start address (2 bytes)
*
*-------------------------------

setimage lda IMAGE
 asl
 sec
 sbc #1

 tay
 lda (TABLE),y
 sta IMAGE

 iny
 lda (TABLE),y
 sta IMAGE+1

 rts

*-------------------------------
*
*  G E T   W I D T H
*
*  In: BANK, TABLE, IMAGE
*  Out: A = width, X = height
*
*-------------------------------
GETWIDTH
 lda BANK
 sta :RAMRD+1

:RAMRD sta $c003

 jsr setimage

 ldy #1
 lda (IMAGE),y ;height
 tax

 dey
 lda (IMAGE),y ;width
 rts

*-------------------------------
*
*  P R E P R E P
*
*  In: IMAGE, XCO, YCO
*
*-------------------------------

PREPREP

* Save IMAGE, XCO, YCO

 LDA IMAGE
 STA IMSAVE
 LDA XCO
 STA XSAVE
 LDA YCO
 STA YSAVE

* Get image data start address

 lda BANK
 sta :RAMRD+1

:RAMRD sta $c003

 jsr setimage

* Read first two bytes (width, height) of image table

 LDY #0
 LDA (IMAGE),Y
 STA WIDTH

 INY
 LDA (IMAGE),Y
 STA HEIGHT

 LDA IMAGE
 CLC
 ADC #2
 STA IMAGE
 BCC :3
 INC IMAGE+1

:3 sta $c002 ;RAMRD off (read mainmem)

]rts rts

*-------------------------------
*
*  C R O P
*
*  In:  Results of PREPREP (XCO, YCO, HEIGHT, WIDTH)
*       Screen area cutoffs (LEFTCUT, RIGHTCUT, TOPCUT, BOTCUT)
*
*  Out:
*
*  TOPEDGE   Top line -1
*  VISWIDTH  Width, in bytes, of visible (onscreen) portion
*               of image
*  XCO       X-coord of leftmost visible byte of image
*               (must be 0-39)
*  YCO       Y-coord of lowest visible line of image
*               (must be 0-191)
*  OFFLEFT   # of bytes off left edge
*  OFFRIGHT  # of bytes off right edge (including carry byte)
*  RMOST     # of bytes off right edge (excluding carry byte)
*
*  Return - if entire image is offscreen, else +
*
*-------------------------------
CROP

* (1) Crop top & bottom

 lda YCO
 cmp BOTCUT
 bcs :botoff ;Bottom o.s.

* Bottom is onscreen--check top

 sec
 sbc HEIGHT ;top line -1
 cmp #191
 bcc :topok ;Top is onscreen

 lda TOPCUT ;Top is offscreen
 sec
 sbc #1
 sta TOPEDGE
 jmp :done

:topok sta TOPEDGE ;Top line -1 (0-191)

 lda TOPCUT ;top line of image area (forced mask)
 beq :done ;no top cutoff

 sec
 sbc #1
 cmp TOPEDGE
 bcc :done

 sta TOPEDGE
 bcs :done

* Bottom is o.s.--advance IMAGE pointer past o.s. portion

:botoff ;A = YCO
 sec
 sbc HEIGHT
 clc
 adc #1 ;top line
 cmp BOTCUT
 bcs :cancel ;Entire shape is o.s.
 sec
 sbc #1
 sta TOPEDGE ;top line -1

 ldx YCO
:loop
 lda IMAGE
 clc
 adc WIDTH
 sta IMAGE
 bcc :1
 inc IMAGE+1
:1
 dex
 cpx BOTCUT
 bcs :loop

 stx YCO

* (2) Crop sides

:done
 lda XCO
 bmi :leftoff
 cmp LEFTCUT
 bcs :leftok ;XCO >= LEFTCUT

* XCO < LEFTCUT: left edge is offscreen

:leftoff
 lda LEFTCUT
 sec
 sbc XCO
 sta OFFLEFT ;Width of o.s. portion

 lda WIDTH
 sec
 sbc OFFLEFT
 bmi :cancel ;Entire image is o.s. -- skip it
 sta VISWIDTH ;Width of onscreen portion (can be 0)

 lda LEFTCUT
 sta XCO

* Assume image is <=40 bytes wide --> right edge is onscreen

 lda #0
 sta OFFRIGHT
 sta RMOST
 rts

* Left edge is onscreen; what about right edge?

:leftok ;A = XCO
 cmp RIGHTCUT ;normally 40
 bcs :cancel ;Entire image is o.s. - skip it

 clc
 adc WIDTH ;rightmost byte +1
 cmp RIGHTCUT
 bcc :bothok ;Entire image is onscreen

 sec
 sbc RIGHTCUT
 sta RMOST ;Width of o.s. portion

 clc
 adc #1
 sta OFFRIGHT ;+1

 lda RIGHTCUT
 sec
 sbc XCO
 sta VISWIDTH ;Width of onscreen portion

 lda #0
 sta OFFLEFT
 rts

:bothok lda WIDTH
 sta VISWIDTH

 lda #0
 sta OFFLEFT
 sta OFFRIGHT
 sta RMOST
 rts

:cancel lda #-1 ;Entire image is o.s. - skip it
]rts rts

*-------------------------------
*
* Shift offset 1 bit right or left
* (for special XOR)
*
* In/out: X = offset
*
*-------------------------------
shiftoffset
 cpx #6
 bcs :left

 inx
 rts

:left dex
]rts rts

*/
//-------------------------------
//
//  L A Y
//
//  General image routine: offset, mirroring, cutoffs
//
//  In: XCO, OFFSET, YCO, IMAGE, TABLE, OPACITY (mask = mask/OR), MIRROR,
//      LEFTCUT, RIGHTCUT (bytes), TOPCUT, BOTCUT (lines)
//
//-------------------------------
LAY()
    lay.mode = OPACITY
    lay.mirror = MIRROR
    lay.setup()
    tmp0 = lay.mode == mask
    tmp0 ? : LAY.mask()
    : lay()
end

// mask/OR: clear under the image and its outline, then OR it on (the original's LayMask)
LAY.mask()
    lay()
    lay.mode = ora
    : lay()
end

// Left pixel and clip area; mirrored images end at XCO (the original moves XCO left by the width)
lay.setup()
    lay.x0 = XCO * 7
    lay.x0 += OFFSET
    lay.mirror ? lay.setup.mirror()
    lay.clipl = LEFTCUT * 7
    lay.clipr = RIGHTCUT * 7
    tmp0 = lay.clipr > ScrnPixels
    tmp0 ? lay.clipr = ScrnPixels
    lay.clipt = TOPCUT
    lay.clipb = BOTCUT
    tmp0 = lay.clipb > ScrnLines
    tmp0 ? lay.clipb = ScrnLines
    :
end

lay.setup.mirror()
    lay.hdr = IMAGE * 10
    lay.right = TABLE[lay.hdr]:i
    lay.x0 -= lay.right
    :
end

//-------------------------------
//
//  L A Y E R S A V E
//
//  Save the screen under an image (one byte wider, for the offset) in the peel buffer
//
//  In:  Same as for LAY, plus PEELBUF
//  Out: PEELBUF (updated), PEELIMG (-1 = nothing saved), PEELXCO, PEELYCO, PEELW, PEELH
//
//-------------------------------
LAYRSAVE()
    lay.mirror = MIRROR
    lay.setup()
    PEELIMG = -1
    lay.hdr = IMAGE * 10
    lay.width = TABLE[lay.hdr]:i
    tmp0 = lay.width == 0
    tmp0 ? :
    lay.height = TABLE[lay.hdr + 1]:i
    // Byte-aligned, with the extra byte to the right
    lay.x = lay.x0 - OFFSET
    lay.right = lay.x + lay.width
    lay.right += 7
    lay.top = YCO - lay.height
    lay.top += 1
    tmp0 = lay.x < lay.clipl
    tmp0 ? lay.x = lay.clipl
    tmp0 = lay.right > lay.clipr
    tmp0 ? lay.right = lay.clipr
    tmp0 = lay.top < lay.clipt
    tmp0 ? lay.top = lay.clipt
    lay.y = YCO + 1
    tmp0 = lay.y > lay.clipb
    tmp0 ? lay.y = lay.clipb
    PEELW = lay.right - lay.x
    PEELH = lay.y - lay.top
    tmp0 = PEELW <= 0
    tmp0 ? :
    tmp0 = PEELH <= 0
    tmp0 ? :
    PEELIMG = PEELBUF
    PEELXCO = lay.x
    PEELYCO = lay.top
    lay.n = PEELW * 4
    lay.row = 0
    : LAYRSAVE.loop()
end

LAYRSAVE.loop()
    tmp0 = lay.row >= PEELH
    tmp0 ? :
    lay.d = PEELYCO + lay.row
    lay.d *= ScrnPixels
    lay.d += PEELXCO
    lay.d *= 4
    block(lay.n, copy, peelbuf[PEELBUF]:f, screen[lay.d]:f)
    PEELBUF += lay.n
    lay.row += 1
    : LAYRSAVE.loop()
end

//-------------------------------
//
//  P E E L
//
//  Restore a saved underlayer
//
//  In: PEELIMG (start in peelbuf), PEELXCO, PEELYCO, PEELW, PEELH
//
//-------------------------------
PEEL()
    lay.n = PEELW * 4
    lay.s = PEELIMG
    lay.row = 0
    : PEEL.loop()
end

PEEL.loop()
    tmp0 = lay.row >= PEELH
    tmp0 ? :
    lay.d = PEELYCO + lay.row
    lay.d *= ScrnPixels
    lay.d += PEELXCO
    lay.d *= 4
    block(lay.n, copy, screen[lay.d]:f, peelbuf[lay.s]:f)
    lay.s += lay.n
    lay.row += 1
    : PEEL.loop()
end

//-------------------------------
//
//  F A S T L A Y
//
//  No offset - no mirroring - no clipping but the screen's
//
//  In: XCO, YCO, IMAGE, TABLE, OPACITY
//
//-------------------------------
FASTLAY()
    lay.mode = OPACITY
    : lay.fast()
end

lay.fast()
    lay.mirror = 0
    lay.x0 = XCO * 7
    lay.clipl = 0
    lay.clipr = ScrnPixels
    lay.clipt = 0
    lay.clipb = ScrnLines
    : lay()
end

//-------------------------------
//
//  Lay image
//
//  PORT: an image is decoded into RGBA rows (per mirroring and column parity, since hires colours depend on it)
//  and two planes per mirroring: and (white where on) and mask (black where on or next to on, the original's MASKTAB);
//  each mode is one native block per row: sta copies, ora takes the max, and & mask the min with their plane
//
//  In: lay.mode, lay.mirror, lay.x0, lay.clip*, YCO, IMAGE, TABLE
//
//-------------------------------
lay()
    lay.hdr = IMAGE * 10
    lay.width = TABLE[lay.hdr]:i
    lay.height = TABLE[lay.hdr + 1]:i
    // Missing image
    tmp0 = lay.width == 0
    tmp0 ? :
    lay.top = YCO - lay.height
    lay.top += 1
    // Clip columns [lay.col, lay.col + lay.len) and rows [lay.row, lay.last)
    lay.x = lay.x0
    lay.col = 0
    tmp0 = lay.x < lay.clipl
    tmp0 ? lay.clip.left()
    lay.right = lay.x0 + lay.width
    tmp0 = lay.right > lay.clipr
    tmp0 ? lay.right = lay.clipr
    lay.len = lay.right - lay.x
    tmp0 = lay.len <= 0
    tmp0 ? :
    lay.row = lay.clipt - lay.top
    tmp0 = lay.row < 0
    tmp0 ? lay.row = 0
    lay.last = lay.clipb - lay.top
    tmp0 = lay.last > lay.height
    tmp0 ? lay.last = lay.height
    tmp0 = lay.row >= lay.last
    tmp0 ? :
    lay.n = lay.len * 4
    // First channel on the screen and in the image's rows
    lay.d = lay.top + lay.row
    lay.d *= ScrnPixels
    lay.d += lay.x
    lay.d *= 4
    lay.s = lay.row * lay.width
    lay.s += lay.col
    lay.s *= 4
    // channels per image row
    lay.width *= 4
    lay.parity = lay.x0 % 2
    tmp0 = lay.parity < 0
    tmp0 ? lay.parity += 2
    lay.mirror ? lay.parity += 2
    lay.plane = 6
    lay.mirror ? lay.plane = 8
    lay.plane += lay.hdr
    tmp0 = lay.mode == sta
    tmp0 ? : lay.storing()
    tmp0 = lay.mode == ora
    tmp0 ? : lay.oring()
    tmp0 = lay.mode == and
    tmp0 ? : lay.anding()
    tmp0 = lay.mode == mask
    tmp0 ? : lay.masked()
    // TODO eor
    :
end

lay.clip.left()
    lay.col = lay.clipl - lay.x
    lay.x = lay.clipl
    :
end

// Copy the image's rows
lay.storing()
    lay.s += TABLE[lay.hdr + 2 + lay.parity]:i
    : lay.storing.loop()
end

lay.storing.loop()
    block(lay.n, copy, screen[lay.d]:f, TABLE[lay.s]:f)
    lay.d += ScrnChannels
    lay.s += lay.width
    lay.row += 1
    tmp0 = lay.row < lay.last
    tmp0 ? : lay.storing.loop()
    :
end

// Light the image's pixels (OR: brighter channels win)
lay.oring()
    lay.s += TABLE[lay.hdr + 2 + lay.parity]:i
    : lay.oring.loop()
end

lay.oring.loop()
    block(lay.n, max, screen[lay.d]:f, screen[lay.d]:f, TABLE[lay.s]:f)
    lay.d += ScrnChannels
    lay.s += lay.width
    lay.row += 1
    tmp0 = lay.row < lay.last
    tmp0 ? : lay.oring.loop()
    :
end

// Clear where the image is off
lay.anding()
    lay.s += TABLE[lay.plane]:i
    : lay.min.loop()
end

// Clear where the image or a horizontal neighbour is on
lay.masked()
    lay.s += TABLE[lay.plane + 1]:i
    : lay.min.loop()
end

lay.min.loop()
    block(lay.n, min, screen[lay.d]:f, screen[lay.d]:f, TABLE[lay.s]:f)
    lay.d += ScrnChannels
    lay.s += lay.width
    lay.row += 1
    tmp0 = lay.row < lay.last
    tmp0 ? : lay.min.loop()
    :
end

//-------------------------------
//
//  F A S T M A S K
//
//  Clear where the image or a horizontal neighbour is on
//
//-------------------------------
FASTMASK()
    lay.mode = mask
    : lay.fast()
end
/*
*-------------------------------
*
*  S E T F A S T   M A I N / A U X
*
*  Modify FASTLAY routines to expect image tables to
*  be in main/auxmem.  SETFAST need be called only once
*  (e.g., when switching between game & builder).
*
*-------------------------------
SETFASTMAIN
 lda #$02 ;RAMRD main
]setfast
 sta ]ramrd1+1
 sta ]ramrd2+1
 sta ]ramrd3+1
 sta ]ramrd4+1
 sta ]ramrd5+1
 rts

SETFASTAUX
 lda #$03 ;RAMRD aux
 bne ]setfast

*-------------------------------
*
*  F A S T B L A C K
*
*  Wipe a rectangular area to black2
*
*  Width/height passed in IMAGE/IMAGE+1
*  (width in bytes, height in pixels)
*
*-------------------------------
*/
//-------------------------------
//
//  F A S T B L A C K
//
//  Wipe a rectangular area to black2
//
//  In: XCO, YCO (bottom line), fastblack.width (bytes), fastblack.height (lines),
//      fastblack.white (the original's color $ff, else black)
//
//-------------------------------
FASTBLACK()
    lay.x = XCO * 7
    lay.n = fastblack.width * 28
    lay.y = YCO - fastblack.height
    lay.y += 1
    tmp0 = lay.y < 0
    tmp0 ? lay.y = 0
    lay.row = YCO
    tmp0 = lay.row >= ScrnLines
    tmp0 ? lay.row = ScrnLines + -1
    // PORT: clipped to the screen's right edge
    lay.right = ScrnPixels - lay.x
    lay.right *= 4
    tmp0 = lay.n > lay.right
    tmp0 ? lay.n = lay.right
    tmp0 = lay.n <= 0
    tmp0 ? :
    : FASTBLACK.loop()
end

FASTBLACK.loop()
    tmp0 = lay.y > lay.row
    tmp0 ? :
    lay.d = lay.y * ScrnPixels
    lay.d += lay.x
    lay.d *= 4
    fastblack.white ? FASTBLACK.white()
    tmp0:m2 = ^fastblack.white
    tmp0 ? block(lay.n, 0, 1, copy, screen[lay.d]:f, 0.0)
    lay.y += 1
    : FASTBLACK.loop()
end

FASTBLACK.white()
    block(lay.n, 0, 1, copy, screen[lay.d]:f, 1.0)
    :
end
/*

*-------------------------------
*
*  C O P Y   S C R E E N
*
*  Copy $2000 bytes
*
*  In: IMAGE+1 = dest scrn, IMAGE = org scrn
*      (use hi byte of actual memory address)
*
*-------------------------------
COPYSCRN
 lda IMAGE+1
 sta :dst1+2
 clc
 adc #$10
 sta :dst2+2

 lda IMAGE
 sta :org1+2
 adc #$10
 sta :org2+2

 ldx #$10

 ldy #0
:loop
:org1 lda $2000,y
:dst1 sta $4000,y

:org2 lda $3000,y
:dst2 sta $5000,y

 iny
 bne :loop

 inc :org1+2
 inc :org2+2
 inc :dst1+2
 inc :dst2+2

 dex
 bne :loop

 rts

*-------------------------------
* Invert Y-tables
*-------------------------------
INVERTY
 ldx #191 ;low line
 ldy #0 ;high line

* Switch low & high lines

:loop lda YLO,x
 pha
 lda YLO,y
 sta YLO,x
 pla
 sta YLO,y

 lda YHI,x
 pha
 lda YHI,y
 sta YHI,x
 pla
 sta YHI,y

* Move 1 line closer to ctr

 dex
 iny
 cpy #96
 bcc :loop
]rts rts

*-------------------------------
 lst
 ds 1
 usr $a9,1,$0000,*-org
 lst off
*/
