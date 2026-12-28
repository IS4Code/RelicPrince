// gameeq
//-------------------------------
//
//  Equates
//
//  (Load addresses and jump tables are gone.)
//
//-------------------------------

//-------------------------------
//
//  Image sets
//
//-------------------------------
// Background images of both bgtables, bgtable2's image n as 128 + n
bgtable.dun[]
end
bgtable.pal[]
end

//-------------------------------
//
//  Character data
//
//-------------------------------
// PORT: 16 bytes copied whole by LoadKid/SaveKid etc.; one layout per character, fields at the original offsets
// i: Posn 0, X 1, Y 2, BlockX 4, BlockY 5, Action 6, XVel 7, YVel 8, Seq 9, Scrn 11, Repeat 12, ID 13, Life 15 (time since death)
// m: Face 3 (left), None 0 (the original's Face = 86), Sword 14 (drawn), Life 15 (alive)
Char[16:i 16:m]
end
CharPosn := Char[0]:i                   // frame number (15 = standing)
CharX := Char[1]:i                      // 140-wide with 58-pixel margins; PORT: check where byte wrap is relied upon
CharY := Char[2]:i
CharFace := Char[3]:m2                  // left
CharNone := Char[0]:m2                  // nonexistent character (the original's CharFace = 86)
CharBlockX := Char[4]:i                 // 0-9
CharBlockY := Char[5]:i                 // 0-2, -1 and 3 off screen
CharAction := Char[6]:i                 // action code (-1 dead, 0-7, see SEQTABLE.S)
CharXVel := Char[7]:i
CharYVel := Char[8]:i
CharSeq := Char[9]:i                    // PORT: sequence pointer -> position in the sequence table
CharScrn := Char[11]:i                  // 0 = none
CharRepeat := Char[12]:i                // 0 = already tested with the foot; PORT: check values -> m2?
CharID := Char[13]:i                    // 0 kid, 1 shadow, 2 guard/vizier, 4 skeleton, 5 princess, 6 vizier, 24 mouse
CharSword := Char[14]:m2                // drawn (the original's 2; PORT: check other values)
CharLife := Char[15]:i                  // time since death (0-127)
CharAlive := Char[15]:m2                // the original's CharLife = -1

Op[16:i 16:m]
end
OpPosn := Op[0]:i
OpX := Op[1]:i
OpFace := Op[3]:m2
OpAction := Op[6]:i
OpSeq := Op[9]:i
OpScrn := Op[11]:i
OpID := Op[13]:i
Kid[16:i 16:m]
end
KidPosn := Kid[0]:i
KidX := Kid[1]:i
KidY := Kid[2]:i
KidFace := Kid[3]:m2
KidNone := Kid[0]:m2
KidBlockX := Kid[4]:i
KidBlockY := Kid[5]:i
KidAction := Kid[6]:i
KidScrn := Kid[11]:i
KidLife := Kid[15]:i
KidAlive := Kid[15]:m2

Shad[16:i 16:m]
end
ShadPosn := Shad[0]:i
ShadX := Shad[1]:i
ShadY := Shad[2]:i
ShadFace := Shad[3]:m2
ShadNone := Shad[0]:m2
ShadBlockY := Shad[5]:i
ShadAction := Shad[6]:i
ShadSeq := Shad[9]:i
ShadScrn := Shad[11]:i
ShadID := Shad[13]:i
ShadSword := Shad[14]:m2
ShadLife := Shad[15]:i
ShadAlive := Shad[15]:m2

//-------------------------------
//
//  Game globals
//
//-------------------------------
gameglobals[8:i 4:m 2:s]
end
VisScrn := gameglobals[0]:i
doortop := gameglobals[1]:i             // for CROPCHAR
BGset1 := gameglobals[2]:i              // 1 = palace, else dungeon
BGset2 := gameglobals[3]:i
CHset := gameglobals[4]:i
BGTABLE := gameglobals[0]:s             // background image set of BGset1


//-------------------------------
//
//  Game globals
//
//-------------------------------
// PORT: invert (upside down), weightless, gotsword etc. are flags or counters kept as in the original for now
game[53:i 3:m]
end
CDLeftEj := game[0]:i
CDRightEj := game[1]:i
CUTTIMER := game[2]:i
ChgKidStr := game[3]:i
ChgOppStr := game[4]:i
EnemyAlert := game[5]:i
FrameCount := game[6]:i
GuardColor := game[7]:i
KidStrength := game[8]:i
MaxKidStr := game[9]:i
NextLevel := game[10]:i
OppStrength := game[11]:i
abovey := game[12]:i
backtolife := game[13]:i
behindx := game[14]:i
blockx := game[15]:i
bottomblock := game[16]:i
cutorder := game[17]:i
cutplan := game[18]:i
cutscrn := game[19]:i
droppedout := game[20]:i
exitopen := game[21]:i
framepoint := game[22]:i
frameflags := game[23]:i
imheight := game[24]:i
imwidth := game[25]:i
infrontx := game[26]:i
jarabove := game[27]:i
leftblock := game[28]:i
leftej := game[29]:i
lightning := game[30]:i
mergetimer := game[31]:i
msgtimer := game[32]:i
nummob := game[33]:i
numtrans := game[34]:i
offguard := game[35]:i
origstrength := game[36]:i
redkidmeter := game[37]:i
redoppmeter := game[38]:i
rightblock := game[39]:i
rightej := game[40]:i
stunned := game[41]:i
tempblockx := game[42]:i
tempblocky := game[43]:i
tempscrn := game[44]:i
topblock := game[45]:i
topej := game[46]:i
waitingtojump := game[47]:i
weightless := game[48]:i
heroic := game[49]:i
createshad := game[50]:i
blackflag := game[51]:i
invert := game[52]:i
alertguard := game[0]:m2
gotsword := game[1]:m2
RNDseed := game[2]:m256                 // RND's LCG state

// Joystick-push flags of the selected device, as if the char faced L (CLRJSTK)
// 0 = no press, 1 = used press, -1 = unused press
clr[5:i]
end
clrF := clr[0]:i
clrB := clr[1]:i
clrU := clr[2]:i
clrD := clr[3]:i
clrbtn := clr[4]:i
clrSEL[5:i]
end
clrDESEL[5:i]
end

// Control and collision globals
control[32:i 6:m]
end
collX := control[0]:i
blockid := control[1]:i
blocky := control[2]:i
savekidx := control[3]:i
endrange := control[4]:i
begrange := control[5]:i
bufindex := control[6]:i
blockedge := control[7]:i
collideL := control[8]:i                // block 0-9 of the collision with a barrier's L edge
collideR := control[9]:i
AMtimer := control[10]:i
rjumpflag := control[11]:i
refract := control[12]:i
gdtimer := control[13]:i
guardprog := control[14]:i
milestone := control[15]:i
BlockYthis := control[16]:i
BlockYlast := control[17]:i
MaxOppStr := control[18]:i
justblocked := control[19]:i
lastpotion := control[20]:i
tempright := control[21]:i
distfallen := control[22]:i
SongCue := control[23]:i                // song # to play, 0 = none
SongCount := control[24]:i              // # of cycles within which song must be played
message := control[25]:i
timerequest := control[26]:i
NextTimeMsg := control[27]:i
MinLeft := control[28]:i
SecLeft := control[29]:i
collidedL := control[0]:m2              // collideL valid (the original's collideL >= 0)
collidedR := control[1]:m2
ManCtrl := control[2]:m2                // opponent under manual control

// Collision detection buffers per block 0-9 (COLL)
// SN: screen, m2 no data (the original's $ff); CD: m2 barrier's L edge left of char's R edge at 0-9,
// barrier's R edge right of char's L edge at 10-19 (the original's nybbles; both = overlapping)
SNthisframe[10:i 10:m]
end
SNlastframe[10:i 10:m]
end
SNbelow[10:i 10:m]
end
SNabove[10:i 10:m]
end
CDthisframe[20:m]
end
CDlastframe[20:m]
end
CDbelow[20:m]
end
CDabove[20:m]
end

// Character as drawn (FCharX: 280-res pixels; FCharFace left)
FCharVars[9:i 1:m]
end
FCharImage := FCharVars[0]:i
FCharX := FCharVars[1]:i
FCharY := FCharVars[2]:i
FCharIndex := FCharVars[3]:i
FCharCU := FCharVars[4]:i
FCharCD := FCharVars[5]:i
FCharCL := FCharVars[6]:i
FCharCR := FCharVars[7]:i
FCharTable := FCharVars[8]:i
FCharFace := FCharVars[0]:m2

// Current frame, decoded (see FRAMEDEF.S); FRAMESET is Fdef, altset1 or altset2
Fvars[6:i 3:m 1:s]
end
Fimage := Fvars[0]:i
Ftable := Fvars[1]:i
Fsword := Fvars[2]:i
Fdx := Fvars[3]:i
Fdy := Fvars[4]:i
Ffoot := Fvars[5]:i
Fodd := Fvars[0]:m2
Fcheck := Fvars[1]:m2
Fthin := Fvars[2]:m2
FRAMESET := Fvars[0]

// Character image sets, chtable1-7 (the guards' and princess's by CHset)
chtab1[]
end
chtab2[]
end
chtab3[]
end
chtab4.gd[]
end
chtab4.fat[]
end
chtab4.skel[]
end
chtab4.viz[]
end
chtab4.shad[]
end
chtab5[]
end
chtab6.a[]
end
chtab6.b[]
end
chtab7[]
end
// By table number 0-7
chtables[8:s]
end

//-------------------------------
//
//  Misc. data
//
//-------------------------------
floorheight := 15
angle := 7
thinner := 3
UseFastlay := 0
UseLay := 1
UseLayrsave := 2
TypeKid := 0
TypeShad := 1
TypeGd := 2
TypeSword := 3
TypeReflect := 4
TypeComix := 5

//-------------------------------
//
//  Transitional objects (TROBs) and moving objects (MOBs)
//  Element 0 of each list is the current object
//
//-------------------------------
// PORT EXT: fixed list sizes (trobspace, mobspace) could become resizable
trobspace := 32
mobspace := 16
maxsfx := 32

mobtables[225:i]
end
trlocs := &mobtables[0]:i               // block (0-29)
trscrns := &mobtables[32]:i             // screen (1-24)
trdirecs := &mobtables[64]:i            // direction (meaning per object); -1 = stopped, removed next cycle
mobxs := &mobtables[96]:i               // byte column (0-39)
mobys := &mobtables[112]:i
mobscrns := &mobtables[128]:i
mobvels := &mobtables[144]:i
mobtypes := &mobtables[160]:i           // 0 = falling floor (only type)
moblevels := &mobtables[176]:i          // row (0-2)
soundtable := &mobtables[192]:i
trobcount := mobtables[224]:i
trloc := mobtables[0]:i
trscrn := mobtables[32]:i
trdirec := mobtables[64]:i
mobx := mobtables[96]:i
moby := mobtables[112]:i
mobscrn := mobtables[128]:i
mobvel := mobtables[144]:i
mobtype := mobtables[160]:i
moblevel := mobtables[176]:i

//-------------------------------
//
//  Not ported yet
//
//-------------------------------
/*
* PORT: original savegame (level, strength, timer); env.save replaces it ("save less" later)
 dum savedgame

SavLevel ds 1
SavStrength ds 1
SavMaxed ds 1
SavTimer ds 2
 ds 1
SavNextMsg ds 1

locals = $e8

*-------------------------------
*  $40-e7: Game globals
*-------------------------------
 dum $40

* PORT: character data, 16 bytes copied whole by LoadKid/SaveKid etc.; keep one array layout per character (fields at the same index in each type's block) so copies stay block copies
Char ds $10
Kid ds $10
Shad ds $10
yellowflag ds 1
timebomb ds 1 ;PORT: copy protection, dropped
justblocked ds 1
gdtimer ds 1
collX ds 1
lightcolor ds 1
blockid ds 1
blocky ds 1
tempid ds 1
tempnt ds 1
redrawflg ds 1
xdiff ds 2 ;PORT: 16-bit signed -> i
ydiff ds 2 ;PORT: 16-bit signed -> i
xdir ds 1
ydir ds 1
PlayCount ds 1
refract ds 1
lastcmd ds 1
distfallen ds 1
trigppabove ds 1
direcpp ds 1
blockaddr ds 2 ;PORT: pointer into blueprint -> index i
delay ds 1
XCOORD ds 2 ;PORT: 16-bit X -> i
savekidx ds 1
mirrx ds 1
dmirr ds 1
barrdist ds 1
barrcode ds 1
leadedge ds 1
endrange ds 1
bufindex ds 1
blockedge ds 1
collideL ds 1
collideR ds 1
AMtimer ds 1
begrange ds 1
scrn ds 1
keybufptr ds 1
clrF ds 1
clrB ds 1
clrU ds 1
clrD ds 1
clrbtn ds 1
purpleflag ds 1 ;$da PORT: copy protection, dropped
MaxOppStr ds 1
guardprog ds 1
ManCtrl ds 1
lastpotion ds 1
jmpaddr ds 2 ;PORT: indirect target -> symbol

*-------------------------------
*
*  Page 2-3
*
*-------------------------------
 dum $212

milestone ds 1
GlassState ds 1
redrawglass ds 1
shadowaction ds 1
skipmessage ds 1
savezp ds 32
MSset ds 1
rjumpflag ds 1
redherring ds 1 ;PORT: copy protection, dropped

 dum $300

MinLeft ds 1
NextTimeMsg ds 1
SecLeft ds 1
SongCount ds 1
PreRecPtr ds 1
message ds 1
SPEED ds 1
clrSEL ds 5
clrDESEL ds 5
vibes ds 1
SongCue ds 1
musicon ds 1
scrncolor ds 1
timerequest ds 1

 dum $320

CDthisframe ds $10
CDlastframe ds $10
CDbelow ds $10
CDabove ds $10
SNthisframe ds $10
SNlastframe ds $10
SNbelow ds $10
SNabove ds 10
BlockYthis ds 1
BlockYlast ds 1

Op ds $10

keybuflen = 10
keybuf ds keybuflen

*-------------------------------
*
*  Character data
*
*-------------------------------
 dum FCharVars

 dend

*-------------------------------
*
*  Misc. data
*
*-------------------------------




 lst off
*/
