// eq
//-------------------------------
//
//  Equates
//
//  (Load addresses, memory banks and jump tables are gone:
//  arrays are anchors, calls go by name.)
//
//-------------------------------

// Scratch values, not kept across calls
tmp[2:i 2:m 1:f 1:s]
end
tmp0 := tmp[0]
tmp1 := tmp[1]

//-------------------------------
//
//  Devices
//
//-------------------------------
// 280 x 192 pixels, RGBA
screen[]
end
ScrnPixels := 280
ScrnLines := 192

kbd[]
end

//-------------------------------
//
//  Redraw buffers
//
//-------------------------------
// PORT: counters of 2 for the two pages; with one screen a redraw flag (m2) per block may do, decide with FRAMEADV
/*
halfbuf ds 30
redbuf ds 30
fredbuf ds 30
floorbuf ds 30
wipebuf ds 30
movebuf ds 30
objbuf ds 30
whitebuf ds 30 ;PORT: wipe height in lines (i)
topbuf ds 10
*/

//-------------------------------
//
//  Level blueprint
//
//-------------------------------
// All levels as on the disk, a level's part at level * size
levels.bluetype[]
end
levels.bluespec[]
end
levels.bluepotion[]
end
levels.linkloc[]
end
levels.linkscrn[]
end
levels.linkmap[]
end
levels.map[]
end
levels.info[]
end
levels.gdstart[]
end

// Working blueprint of the current level
BLUETYPE[720:i 720:m]                   // objid; required floorpiece (m2)
end
BLUESPEC[720:i 720:m]                   // state or pattern by objid; bit 7 of spikes, loose floor, slicer (m2)
end
BLUEPOTION[720:i]                       // potion type of flasks
end
LINKLOC[256:i 256:m]                    // gate block; last gate of the plate (m2)
end
LINKSCRN[256:i]                         // gate screen
end
LINKMAP[256:i 256:m]                    // pressplate timer; controls no gate (m2)
end
MAP[96:i]                               // screens to the left, right, above, below of each screen, 0 = none
end

//-------------------------------
//
//  Blueprint info
//
//-------------------------------
INFO[4:i 1:m]
end
KidStartScrn := INFO[0]:i
KidStartBlock := INFO[1]:i
SwStartScrn := INFO[2]:i
SwStartBlock := INFO[3]:i
KidStartFace := INFO[0]:m2              // left

// PORT EXT: one guard per screen; a resizable list per screen would allow more
GDSTART[96:i 24:m]
end
GdStartBlock := &GDSTART[]:i            // >29 = no guard (PORT: m2 exists); only the row matters (CharY)
GdStartX := &GDSTART[24]:i              // 140-wide X
GdStartSeq := &GDSTART[48]:i            // PORT: sequence table address, 0-255 = default sequence or dead guard (AUTO)
GdStartProg := &GDSTART[72]:i
GdStartFace := &GDSTART[]:m2            // left

//-------------------------------
//
//  Image lists
//
//-------------------------------
// PORT EXT: fixed capacities could become resizable arrays
maxback := 200
maxfore := 100
/*
maxwipe = 20 ;x5
maxpeel = 46 ;x4
maxmid = 46 ;x11
maxobj = 20 ;x12
maxmsg = 32 ;x5
*/

// Counts of the lists (the original's element 0 of each X list)
imlists[6:i 1:m]
end
bgCount := imlists[0]:i
fgCount := imlists[1]:i
wipeCount := imlists[2]:i
midCount := imlists[3]:i
objCount := imlists[4]:i
msgCount := imlists[5]:i
genCLS := imlists[0]:m2                 // clear screen

bgX[200:i]
end
bgY[200:i]
end
bgIMG[200:i]
end
bgOP[200:i]
end

fgX[100:i]
end
fgY[100:i]
end
fgIMG[100:i]
end
fgOP[100:i]
end

/*
wipeX ds maxwipe
wipeY ds maxwipe
wipeH ds maxwipe
wipeW ds maxwipe
wipeCOL ds maxwipe
*/

// PORT: peel buffers save the background under sprites, x2 for the two pages; decide whether one screen still needs peeling
/*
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
*/

//-------------------------------
//
//  Hires parameters
//
//-------------------------------
hrparams[9:i 5:m 1:s]
end
XCO := hrparams[0]:i                    // byte column (7 pixels)
YCO := hrparams[1]:i                    // bottom line
OFFSET := hrparams[2]:i                 // pixel in the byte column (0-6)
IMAGE := hrparams[3]:i                  // image number in TABLE
OPACITY := hrparams[4]:i                // and, ora, sta, eor, mask
MIRROR := hrparams[4]:m2                // OPACITY bit 7
TABLE := hrparams[0]                    // image set (symbol)
TOPCUT := hrparams[5]:i
LEFTCUT := hrparams[6]:i
RIGHTCUT := hrparams[7]:i
BOTCUT := hrparams[8]:i
/*
PEELBUF ds 2 ;PORT: pointers into peel buffers -> indices
PEELIMG ds 2
PEELXCO ds 1
PEELYCO ds 1
*/

//-------------------------------
//
//  Global vars
//
//-------------------------------
// PORT: joystick dropped (MS-DOS keyboard controls); keep the derived direction/button state
/*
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
*/
globals[15:i 15:m]
end
SCRNUM := globals[0]:i
blue := globals[1]:i                    // index of SCRNUM's first block in the blueprint (BlueType, BlueSpec)
/*
CUTTIMER ds 1
*/
PRECED := globals[2]:i                  // objid of the preceding block
spreced := globals[3]:i                 // its state
sprecedflag := globals[3]:m2
scrnLeft := globals[4]:i
scrnRight := globals[5]:i
scrnAbove := globals[6]:i
scrnBelow := globals[7]:i
scrnBelowL := globals[8]:i
scrnAboveL := globals[9]:i
scrnAboveR := globals[10]:i
scrnBelowR := globals[11]:i
/*
kbdX ds 1
kbdY ds 1
joyX ds 1
joyY ds 1
btn ds 1
butt ds 1
*/

// objids and states of the preceding screen's rightmost blocks
PREV[3:i]
end
sprev[3:i 3:m]
end
/*
sortX ds $10
*/
// objids and states of the row below, 1 block to the left
BELOW[10:i]
end
SBELOW[10:i 10:m]
end

//-------------------------------
//
//  Pages 2-3
//
//-------------------------------
/*
soundon ds 1
joyon ds 1
develment ds 1
keypress ds 1
keydown ds 1
*/
level := globals[12]:i
/*
pausetemp ds 1
recheck0 ds 1
*/

//-------------------------------
//
//  Misc. constants
//
//-------------------------------
ScrnWidth := 140
ScrnHeight := 192

ScrnLeft := 58
ScrnRight := 197                        // ScrnLeft+ScrnWidth-1
ScrnTop := 0
ScrnBottom := 191                       // ScrnTop+ScrnHeight-1

// Opacity modes
and := 0
ora := 1
sta := 2
eor := 3
mask := 4
