 tr on
 lst off
* eq
*-------------------------------
*
*  Equates
*
*-------------------------------
* PORT: load addresses and memory banks (main/aux, l.c.) dropped
*  Main l.c.

rw18 = $d000
peelbuf1 = $d000
peelbuf2 = $d800
hrtables = $e000
unpack = $ea00 ;game only
hires = $ee00
master = $f880

*  Auxmem

grafix = $400
tables = $e00
frameadv = $1290
redbufs = $5e00
menudata = $960f ;ed only
imlists = $ac00
endimspace = $b600
blueprnt = $b700

*  Aux l.c.

bluecopy = $d000 ;bank 1

*-------------------------------
*
* PORT: jump tables dropped, calls go by name (same for every "dum <module>" of ds 3 below)
*  Jump tables
*
*-------------------------------
 dum master

_firstboot ds 3
_loadlevel ds 3
_reload ds 3
_loadstage2 ds 3
 ds 3

_attractmode ds 3
_cutprincess ds 3
_savegame ds 3
_loadgame ds 3
_dostartgame ds 3

_epilog ds 3
_loadaltset ds 3
 ds 3 ;_screendump

 dum master ;ed

 ds 15

_edreboot ds 3
_gobuild ds 3
_gogame ds 3
_writedir ds 3
_readdir ds 3

_savelevel ds 3
_savelevelg ds 3
_screendump ds 3

* PORT: hires line address tables, dropped (screen is row-major RGBA)
 dum hrtables

YLO ds $c0
YHI ds $c0

 dum hires

_boot3 ds 3
_cls ds 3
_lay ds 3
_fastlay ds 3
_layrsave ds 3

_lrcls ds 3
_fastmask ds 3
_fastblack ds 3
_peel ds 3
_getwidth ds 3

_copy2000 ds 3
_copy2000aux ds 3
_setfastaux ds 3
_setfastmain ds 3
_copy2000ma ds 3

_copy2000am ds 3


 dum unpack

SngExpand ds 3
DblExpand ds 3
DeltaExpPop ds 3
_inverty ds 3
DeltaExpWipe ds 3

purple ds 3
prompt ds 3
blackout ds 3
clr ds 3
text ds 3

setdhires ds 3
fadein ds 3
loadsuper ds 3
fadeout ds 3

 dum grafix

gr ds 3
drawall ds 3
controller ds 3
 ds 3
saveblue ds 3

reloadblue ds 3
movemem ds 3
buttons ds 3
gtone ds 3
setcenter ds 3

dimchar ds 3
cvtx ds 3
zeropeel ds 3
zeropeels ds 3
pread ds 3

addpeel ds 3
copyscrn ds 3
sngpeel ds 3
rnd ds 3
cls ds 3

lay ds 3
fastlay ds 3
layrsave ds 3
lrcls ds 3
fastmask ds 3

fastblack ds 3
peel ds 3
getwidth ds 3
copy2000 ds 3
copy2000ma ds 3

setfastaux ds 3
setfastmain ds 3
loadlevel ds 3
attractmode ds 3
xminit ds 3

xmplay ds 3
cutprincess ds 3
xtitle ds 3
copy2000am ds 3
reload ds 3

loadstage2 ds 3
 ds 3
getselect ds 3
getdesel ds 3
edreboot ds 3 ;ed

gobuild ds 3 ;ed
gogame ds 3 ;ed
writedir ds 3 ;ed
readdir ds 3 ;ed
savelevel ds 3 ;ed

savelevelg ds 3 ;ed
addback ds 3
addfore ds 3
addmid ds 3
addmidez ds 3

addwipe ds 3
addmsg ds 3
savegame ds 3
loadgame ds 3
zerolsts ds 3

screendump ds 3
minit ds 3
mplay ds 3
savebinfo ds 3
reloadbinfo ds 3

inverty ds 3
normspeed ds 3
addmidezo ds 3
calcblue ds 3
zerored ds 3

xplaycut ds 3
checkIIGS ds 3
fastspeed ds 3
musickeys ds 3
dostartgame ds 3

epilog ds 3
loadaltset ds 3
xmovemusic ds 3
whoop ds 3
vblank ds 3

vbli ds 3

* PORT: redraw buffers count 2 for the two pages; with one screen a redraw flag (m2) per block may do, decide with FRAMEADV
 dum redbufs

 ds 60 ;unused
halfbuf ds 30
redbuf ds 30
fredbuf ds 30
floorbuf ds 30
wipebuf ds 30
movebuf ds 30
objbuf ds 30
whitebuf ds 30 ;PORT: wipe height in lines (i)
topbuf ds 10

* PORT: editor only, dropped
 dum menudata ;ed only

menutype ds 30
menuspec ds 30
menubspec ds 30

 dum frameadv

sure ds 3
fast ds 3
getinitobj ds 3

* PORT: precomputed divisions for byte/offset addressing (x/7, x mod 7, blocks); with pixel X they may become plain arithmetic
 dum tables

ByteTable ds $100
OffsetTable ds $100
BlockTable ds $100
PixelTable ds $100
Mult10 ds $10
Mult7 ds $10
Mult30 ds $40
BlockEdge ds 20
BlockTop ds 5
BlockBot ds 5
FloorY ds 5
BlockAy ds 5

 dum blueprnt

BLUETYPE ds 24*30 ;PORT: objid (bits 0-4, i) + reqmask bit 5 (m2, loose floor that must not fall); bits 6-7 (secmask) unused
BLUESPEC ds 24*30 ;PORT: meaning per objid (state, pattern, LINKLOC index, potion type + frame, slicer smear, loose wiggle); split per meaning in C#, plus default state for level reset
LINKLOC ds 256 ;PORT: split: gate block i (bits 0-4), gate screen low bits (5-6), last entry m2 (bit 7); $FF = no gate (m2)
LINKMAP ds 256 ;PORT: split: timer i (bits 0-4), gate screen high bits (5-7); gate screen becomes one i
MAP ds 24*4 ;PORT: screen numbers i, 0 = none
INFO ds 256

*-------------------------------
*
*  Blueprint info
*
*-------------------------------
 dum INFO

 ds 64 ;PORT: editor reserved, dropped
KidStartScrn ds 1
KidStartBlock ds 1
KidStartFace ds 1 ;PORT: m2 left (-1) / right (0)
 ds 1
SwStartScrn ds 1
SwStartBlock ds 1
 ds 1
* PORT EXT: one guard per screen; a resizable list per screen would allow more
GdStartBlock ds 24 ;PORT: >29 = no guard (m2 exists); only the row matters (CharY)
GdStartFace ds 24 ;PORT: m2 left/right
GdStartX ds 24 ;PORT: i, 140-wide X
GdStartSeqL ds 24 ;PORT: with GdStartSeqH a 16-bit sequence pointer -> one i (sequence position)
GdStartProg ds 24
GdStartSeqH ds 24 ;PORT: 0 = default sequence or dead guard (AUTO) -> m2

*-------------------------------
*
*  Image lists
*
*-------------------------------
* PORT EXT: fixed capacities could become resizable arrays
* PORT: image lists: X in bytes + OFF -> one pixel X (i, 280 wide); OP -> mode i + mirror m2 (bit 7) + layrsave m2 (bit 6, msgOP); IMG + table -> image reference
maxback = 200 ;x4
maxfore = 100 ;x4
maxwipe = 20 ;x5
maxpeel = 46 ;x4
maxmid = 46 ;x11
maxobj = 20 ;x12
maxmsg = 32 ;x5

 dum imlists

genCLS ds 1

bgX ds maxback
bgY ds maxback
bgIMG ds maxback
bgOP ds maxback

fgX ds maxfore
fgY ds maxfore
fgIMG ds maxfore
fgOP ds maxfore

wipeX ds maxwipe
wipeY ds maxwipe
wipeH ds maxwipe
wipeW ds maxwipe
wipeCOL ds maxwipe

* PORT: peel buffers save the background under sprites, x2 for the two pages; decide whether one screen still needs peeling
peelX ds maxpeel*2
peelY ds maxpeel*2
peelIMGL ds maxpeel*2
peelIMGH ds maxpeel*2

midX ds maxmid
midOFF ds maxmid
midY ds maxmid
midIMG ds maxmid
midOP ds maxmid
midTYP ds maxmid
midCU ds maxmid
midCD ds maxmid
midCL ds maxmid
midCR ds maxmid
midTAB ds maxmid

objINDX ds maxobj
objX ds maxobj
objOFF ds maxobj
objY ds maxobj
objIMG ds maxobj
objFACE ds maxobj
objTYP ds maxobj
objCU ds maxobj
objCD ds maxobj
objCL ds maxobj
objCR ds maxobj
objTAB ds maxobj

msgX ds maxmsg
msgOFF ds maxmsg
msgY ds maxmsg
msgIMG ds maxmsg
msgOP ds maxmsg

*-------------------------------
*
*  Zero page
*
*-------------------------------
*  $00-17: Hires parameters
*-------------------------------
 dum $00

PAGE ds 1 ;PORT: dropped (no pages)
XCO ds 1 ;PORT: byte column 0-39 -> pixel X i with OFFSET
YCO ds 1
OFFSET ds 1
IMAGE ds 2 ;PORT: image number, or image pointer while drawing (height/width alias it)
OPACITY ds 1 ;PORT: mode i (and/ora/sta/eor/mask) + mirror m2 (bit 7) + layrsave m2 (bit 6)
TABLE ds 2 ;PORT: image table pointer -> table reference (symbol)
PEELBUF ds 2 ;PORT: pointers into peel buffers -> indices
PEELIMG ds 2
PEELXCO ds 1
PEELYCO ds 1
TOPCUT ds 1
LEFTCUT ds 1
RIGHTCUT ds 1
BANK ds 1 ;PORT: dropped (aux/main)
BOTCUT ds 1

height = IMAGE
width = IMAGE+1

*-------------------------------
*  $18-3f: Global vars
*-------------------------------
 dum $18

* PORT: joystick dropped (MS-DOS keyboard controls); keep the derived direction/button state
JSTKX ds 1
JSTKY ds 1
BTN0 ds 1
BTN1 ds 1
BUTT0 ds 1
BUTT1 ds 1
JSTKUP ds 1
b0down ds 1
b1down ds 1
SINGSTEP ds 1
blackflag ds 1
SCRNUM ds 1
BlueType ds 2 ;PORT: pointer to the screen's 30 bytes -> screen index i
BlueSpec ds 2 ;PORT: same as BlueType
CUTTIMER ds 1
PRECED ds 1
spreced ds 1
PREV ds 3
sprev ds 3
scrnLeft ds 1
scrnRight ds 1
scrnAbove ds 1
scrnBelow ds 1
scrnBelowL ds 1
scrnAboveL ds 1
scrnAboveR ds 1
scrnBelowR ds 1
kbdX ds 1
kbdY ds 1
joyX ds 1
joyY ds 1
btn ds 1
butt ds 1

*-------------------------------
*
*  Pages 2-3
*
*-------------------------------
 dum $200

* PORT: editor/builder flags dropped (always 0)
inmenu ds 1
inbuilder ds 1
ineditor ds 1
soundon ds 1
* PORT: joystick calibration, dropped
jctr ds 2
jthres1x ds 1
jthres1y ds 1
jthres2x ds 1
jthres2y ds 1
jvert ds 1
jhoriz ds 1
jbtns ds 1
joyon ds 1
develment ds 1
keypress ds 1
keydown ds 1
IIGS ds 1 ;PORT: dropped

 dum $3c0

sortX ds $10
BELOW ds $10
SBELOW ds $10

 dum $3f0

* PORT: disk locations and drive ids, dropped
bluepTRK ds 1
bluepREG ds 1
binfoTRK ds 1
binfoREG ds 1
level ds 1
BBundID ds 1
redherring2 ds 1 ;PORT: copy protection, dropped
pausetemp ds 1
recheck0 ds 1

 dend

*-------------------------------
*
*  Misc. constants
*
*-------------------------------
ScrnWidth = 140
ScrnHeight = 192

ScrnLeft = 58
ScrnRight = ScrnLeft+ScrnWidth-1
ScrnTop = 0
ScrnBottom = ScrnTop+ScrnHeight-1

secmask = %11000000 ;PORT: unused
reqmask = %00100000 ;PORT: BLUETYPE bit 5 -> m2
idmask = %00011111 ;PORT: BLUETYPE objid -> i

* PORT: opacity modes -> pixel operations on fractional RGBA (functions shaped like a future native blit)
and = 0
ora = 1
sta = 2
eor = 3
mask = 4

 lst off
