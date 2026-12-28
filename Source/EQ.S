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
ScrnChannels := 1120                    // ScrnPixels * 4 (RGBA)
ScrnLines := 192

kbd[]
end

//-------------------------------
//
//  Redraw buffers
//
//-------------------------------
// Counters per block: 0 = skip, else redraw and decrement
// PORT: counters of 2 were for the two pages; kept, so such a block is redrawn twice (harmless)
halfbuf[30:i]
end
redbuf[30:i]
end
fredbuf[30:i]
end
floorbuf[30:i]
end
wipebuf[30:i]
end
movebuf[30:i]
end
objbuf[30:i]
end
whitebuf[30:i]                          // wipe height in lines
end
topbuf[10:i]
end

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
INFO[5:i 1:m]
end
KidStartScrn := INFO[0]:i
KidStartBlock := INFO[1]:i
SwStartScrn := INFO[2]:i
SwStartBlock := INFO[3]:i
InfoScreens := INFO[4]:i                // number of screens + 1 (the original's INFO byte 0)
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
maxwipe := 20
maxpeel := 46
maxmid := 46
maxobj := 20
maxmsg := 32

// Counts of the lists (the original's element 0 of each X list)
imlists[7:i 1:m]
end
bgCount := imlists[0]:i
fgCount := imlists[1]:i
wipeCount := imlists[2]:i
midCount := imlists[3]:i
objCount := imlists[4]:i
msgCount := imlists[5]:i
peelCount := imlists[6]:i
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

wipeX[20:i]
end
wipeY[20:i]
end
wipeH[20:i]
end
wipeW[20:i]
end
wipeCOL[20:i]
end

// Peel list: underlayers saved by LAYRSAVE, restored the next frame
// PORT: one list (one screen) instead of one per page; pixel rectangles and their start in peelbuf
peelX[46:i]
end
peelY[46:i]
end
peelW[46:i]
end
peelH[46:i]
end
peelIMG[46:i]
end
peelbuf[400000:f]
end

// mid: TYP i 0 = fastlay, 1 = lay, 2 = layrsave, TYP m2 char tables (else bg); OP m2 mirrored
midX[46:i]
end
midOFF[46:i]
end
midY[46:i]
end
midIMG[46:i]
end
midOP[46:i 46:m]
end
midTYP[46:i 46:m]
end
midCU[46:i]
end
midCD[46:i]
end
midCL[46:i]
end
midCR[46:i]
end
midTAB[46:i]
end

// obj: X is FCharX (280-wide pixels); FACE m2 left; TYP m2 MOB (the original's TypeFF bit)
objINDX[20:i]
end
objX[20:i]
end
objOFF[20:i]
end
objY[20:i]
end
objIMG[20:i]
end
objFACE[20:m]
end
objTYP[20:i 20:m]
end
objCU[20:i]
end
objCD[20:i]
end
objCL[20:i]
end
objCR[20:i]
end
objTAB[20:i]
end

/*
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
hrparams[16:i 5:m 1:s]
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
PEELBUF := hrparams[9]:i                // first free channel in peelbuf
PEELIMG := hrparams[10]:i               // start of the saved underlayer, -1 = none
PEELXCO := hrparams[11]:i               // pixels
PEELYCO := hrparams[12]:i
PEELW := hrparams[13]:i
PEELH := hrparams[14]:i

//-------------------------------
//
//  Global vars
//
//-------------------------------
// PORT: joystick dropped (MS-DOS keyboard controls); the derived direction/button state stays
// JSTKX: -1 left (fwd when facing L), 1 right; JSTKY: -1 up, 1 down; btn: button down
input[4:i 13:m]
end
JSTKX := input[0]:i
JSTKY := input[1]:i
kbdX := input[2]:i
kbdY := input[3]:i
btn := input[0]:m2
SINGSTEP := input[1]:m2                 // frozen (single step)
// Special keys down at the last frame (fresh presses)
keydown := &input[2]:m2
BTN0 := input[12]:m2                    // button key down (shift)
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

// objids and states of the preceding screen's rightmost blocks
PREV[3:i]
end
sprev[3:i 3:m]
end
sortX[16:i]
end
sortCount := globals[13]:i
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
