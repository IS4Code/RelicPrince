# Prince of Persia (Apple II) — porting notes

This directory holds Jordan Mechner's original Apple II source code for Prince of Persia (6502 assembly, 1985–89, from [jmechner/Prince-of-Persia-Apple-II](https://github.com/jmechner/Prince-of-Persia-Apple-II)).

Rights: the author permits studying, modifying and attempting to run the code, but this grants no rights in Prince of Persia itself, which is a Ubisoft franchise. See the upstream README (git history of this directory) for his full statement.

The rest of this file summarizes the "Technical Information" package put together in October 1989 for the teams porting the game to other platforms, completed with a few facts checked against the source.

## Repository layout

- `01 POP Source/Source/*.S` — the game (Merlin assembler syntax; CR line endings). Main modules: `MASTER` (top-level/disk), `TOPCTRL` (main loop), `CTRL`/`CTRLSUBS` (character control), `AUTO` (enemy AI), `COLL` (collisions), `FRAMEADV` (building image lists from the level), `MOVER` (moving objects), `GRAFIX`/`HIRES`/`HRTABLES`/`HRPARAMS` (drawing), `SEQTABLE`/`SEQDATA`/`FRAMEDEF` (animation), `GAMEBG`, `SPECIALK` (keys, cheats), `SOUND`/`SOUNDNAMES`, `SUBS`, `MISC`, `UNPACK` (packed screens), `EQ`/`GAMEEQ` (equates and memory layout), `BGDATA`, `MOVEDATA`, `TABLES`, `BOOT`, `VERSION`.
- `01 POP Source/Images/IMG.*` — image tables (binary): `BGTAB1`/`BGTAB2` in `.DUN` (dungeon) and `.PAL` (palace) variants, `CHTAB1`–`7`, with `CHTAB4` per enemy (`.GD`, `.FAT`, `.SKEL`, `.VIZ`, `.SHAD`) and `CHTAB6` split into `.A`/`.B`.
- `01 POP Source/Levels/LEVEL0`–`LEVEL14` — level blueprints, 2304 bytes each.
- `02 POP Disk Routines`, `03 Disk Protection` — RWTS, boot loaders, copy protection (not needed for a port).
- `04 Support` — the editor/tool data (`DRAZ`), level sources and disk building.

## Levels and screens (p. 2, 5)

- A level is up to 24 *screens*; a screen is 10 × 3 *blocks* ("pieces": floor, pressure plate, spikes, solid block, ...), 30 per screen.
- The whole level is described by its *blueprint* ($900 bytes, see Blueprint).
- There are two background sets, dungeon and palace; each level uses one.

| # | Name | Background | Opponent |
|---|------|------------|----------|
| 0 | Demo | dungeon | guard |
| 1 | Cell | dungeon | guard |
| 2 | Guards | dungeon | guard |
| 3 | Newskel | dungeon | skeleton |
| 4 | Newmirror | palace | guard |
| 5 | Thief | palace | guard |
| 6 | Plunge | palace | fat guard |
| 7 | Wtless | dungeon | guard |
| 8 | "329" | dungeon | guard |
| 9 | Twisty | dungeon | guard |
| 10 | Quad | palace | guard |
| 11 | Wild | palace | guard |
| 12 | Tower | dungeon | shadowman |
| 13 | Final | dungeon | vizier |
| 14 | Victory | palace | princess |

Level 0 is the demo. The highest "official" level is 12: levels 12, 13 and 14 all present themselves as level 12 (p. 21). The real 12 starts at the bottom of the tower; after beating the shadowman and running off to the left, level 13 is loaded with the vizier's shape set, its first screen identical to 12's last, with no way back (dying on 13 restarts 13, still announced as level 12). Climbing the stairs after killing the vizier leads to the princess's level, technically 14. If time runs out on level 13, the game doesn't end until the player dies (the vizier is busy fighting).

## Coordinates (p. 2, 7)

- The Apple hi-res screen is 40 bytes × 192 lines, 7 pixels per byte. Background graphics are aligned to bytes (X = 39 is the right edge); a block is 4 bytes wide, so 10 blocks fill the width.
- Characters use a 1-byte X on a 140-pixel-wide screen: the visible screen is X = 58 ($3A) to 197 ($C5), with 58-pixel offscreen margins on both sides (0–57, 198–255), so characters can be compared even when one is offscreen. Y = 0 is the top. Screen resolution for character movement is 140 × 192.
- The document asks ports to keep character X in the 140-wide system (or a multiple of it) and to map it to the real screen width only when drawing.
- Block rows (Y): a block is 63 lines high (`BlockHeight`), its floor (D-section) 3 lines (`DHeight`). The tables in `TABLES.S` have 5 entries, for row −1 (the screen above), rows 0–2 and row 3 (the screen below): `BlockTop` −60, 3, 66, 129, 192 and `BlockBot` 2, 65, 128, 191, 254 (p. 7 draws the same), `FloorY` = `BlockBot` − 10 (`VertDist`, the bottom of the block to the centre plane characters stand on), `BlockAy` = `BlockBot` − 3. Y values are bytes, so −60 is $C4.

## Drawing a block (p. 6)

A block is drawn in pseudo-3D from sections: **A** (the front face, the main part), **B** (the right side, seen in depth), **C** (the top of the B side, sticking up above the block), **D** (the 3-line floor strip under A), plus an optional **frontpiece** drawn over characters. To draw a block:

1. the C-section of the block below and to the left,
2. the B-section of the block to the left,
3. its D-section,
4. its A-section,
5. its frontpiece.

## Image tables (p. 3, 22–26)

- Two background tables (`bgtab1`, `bgtab2`) and seven character tables (`chtab1`–`7`):
  - 1, 2, 3, 5: the player ("kid") and miscellaneous shapes;
  - 4: the enemy (guard, fat guard, skeleton, vizier, shadowman), loaded per level, so all enemies of a level share one shape set (uniform colours can still vary by screen; this is why levels 3 and 6 have only skeletons or fat guards);
  - 6, 7: princess scenes (princess, vizier, hourglass). `chtab6` doesn't fit in memory whole: `.a` for the title sequence and levels 1–2, `.b` for level 3 on and the victory sequence.
- **Table format** (p. 22): a count byte, then one 2-byte address (low byte first) per image plus one more for the first free byte; each image starts with its width (bytes) and height (lines), followed by the data, read left to right, bottom to top.
- Image numbers are 1-based. Pages 23–24 list `bgtable1` ($01–$7F: floors, masks, spikes A/B (1–6), posts, gates and their 8 phases, loose floors, rubble, pillars, mirror, pressure plates, exits, torch and 9 flame frames, slicer jaws, stairs, door, block B, the digits "0"–"9", "LEVEL", message boxes "CONTINUE", "MINUTES LEFT", "TURN DISK OVER", "SECONDS") and `bgtable2` ($01–$33: panels and blocks of types 0–2, flask, special flask, bullets (strength meter), smeared jaws, balconies, skeleton, sword, arches, windows, bubbles, sword gleam). A–D in the names are the block sections. Pages 25–26 list `chtable6` (flames, hourglass glass/sand, princess turn/back/lie/embrace/rise frames, vizier walk/stop/turn/cast frames, marked side A or B only) and `chtable7` (the remaining vizier cast frames).

## Memory (p. 4)

The Apple version needs about 128 KB of RAM during play: image tables 49.5 KB (player 30, one enemy 6, one background set 13.5), code 48 KB, buffers 8, music 4, the level blueprint 2.25, screen memory 16. On disk, 252.5 KB in total, including all 5 enemy sets, both background sets, 16 blueprints, packed double-hi-res screens (42 KB) and the packed princess's room (6.5 KB). Fixed load addresses are in `GAMEEQ.S` (e.g. `chtable1` = $6000, `bgtable1` = $6000, `topctrl` = $2000, `seqtable` = $2800).

## Moving objects: MOVER (p. 8–9)

- **TROBs** (transitional objects: gate, spikes, pressure plate, torch, loose floor before it falls) change appearance in place. The *trans list*: `numtrans`, and per entry `trloc` (block 0–29), `trscrn` (screen 1–24), `trdirec` (direction of motion, meaning depends on the object). A stopped object gets `trdirec` = −1 and is removed on the next cycle.
- **MOBs** (mobile objects; only the falling floor, type 0) move freely, also between screens. The *MOB list*: `nummob`, per entry `mobx` (byte 0–39), `moby`, `mobscrn`, `mobvel`, `mobtype`, `moblevel` (row 0–2).
- `ANIMTRANS` (once per cycle) advances every TROB, deletes finished ones and marks the redraw buffers; `TRIGSPIKES`, `PUSHPP`, `BREAKLOOSE` etc. add TROBs. `ANIMMOBS` advances the MOBs.
- Example: stepping on a loose floor calls `BREAKLOOSE`; the floor wiggles for about 10 frames under `ANIMTRANS`, then is removed from the trans list, its block becomes empty space and a MOB replaces it; the MOB falls until it hits the ground, where `ANIMMOBS` deletes it and turns the block it landed on into rubble.

## Rendering: FRAMEADV (p. 9–11)

FRAMEADV never draws directly; it fills *image lists*, drawn later in order:

| List | Contents | Parameters |
|------|----------|------------|
| bg | background plane, drawn first | X, Y, IMG, OP |
| wipe | solid-colour rectangles, with the bg plane | X, Y, H, W, COL |
| mid | between background and foreground | X, OFF, Y, IMG, OP, TYP, CU, CD, CL, CR |
| fg | foreground plane, drawn last | X, Y, IMG, OP |
| msg | message plane, after everything | X, OFF, Y, IMG, OP |
| gen | general instructions (e.g. clear screen) | |

X is in bytes, OFF the pixel offset within the byte (0–6; bg, fg and wipe assume 0), IMG the image number, OP the opacity (drawing mode), TYP the image type, CU/CD/CL/CR the cutoffs (clipping), H/W height and width (bytes), COL the wipe colour. Capacities are in `EQ.S` (`maxback` 200, `maxfore` 100, `maxwipe` 20, `maxmid` 46, `maxobj` 20, `maxmsg` 32, ...).

The *object list* (X, OFF, Y, IMG, FACE, TYP, CU, CD, CL, CR) has one entry per object to draw (the kid, a falling floor, ...), from which FRAMEADV builds mid-list images (a falling floor becomes its A-, B- and D-sections). Objects are assigned to the block of their lower left corner and are the last mid elements drawn in it.

**Redraw buffers**: 30 counters each, one per block (0 = skip, otherwise redraw and decrement), except `TOPBUF` (10, the row of D-sections at the top, from the screen above). The routine called by `SURE` for each:

| Buffer | Meaning | Routines |
|--------|---------|----------|
| REDBUF | redraw every section (general) | redblock: drawc, drawb, drawmb, drawd, drawmd, drawa, drawma, drawfrnt |
| WIPEBUF | wipe the square (usually black); height in WHITEBUF | wipesq |
| MOVEBUF | only the moving part (a lowering gate) | drawc, drawmc, drawmb, drawma |
| FREDBUF | only the foreground (character behind a post etc.) | drawfrnt |
| FLOORBUF | floorpiece in the mid plane, right of a falling or hanging character, covering it | drawfloor |
| HALFBUF | triangular part of the floorpiece (climbing up on its left side) | drawhalf |
| OBJBUF | objects in the block | drawobjs |
| TOPBUF | top row from the screen above | drawc, drawb, redrawd, drawmd, drawfrnt |

REDBUF supersedes MOVEBUF and FREDBUF, FLOORBUF supersedes HALFBUF; REDBUF plus WIPEBUF erases and redraws the whole block, the safest way.

## Blueprint (p. 12–13, 19)

| Part | Address | Length | Contents |
|------|---------|--------|----------|
| BlueType | $B700 | 720 | per screen 30 bytes, blocks left to right, top to bottom; `and #$1F` gives the *objid* (0–31) |
| BlueSpec | $B9D0 | 720 | per block: state of movable objects (gate open/closed/between), pattern of static ones (wall design), for a pressure plate the index of its first link |
| LinkLoc | $BCA0 | 256 | plate→gate links: bits 0–4 gate block (0–29), 5–6 low 2 bits of the gate's screen, bit 7 last link of this plate |
| LinkMap | $BDA0 | 256 | bits 0–4 the plate's timer (0–31), 5–7 high 3 bits of the gate's screen |
| Map | $BEA0 | 96 | per screen 4 bytes: screen to the left, right, above, below |
| Info | $BF00 | 256 | bytes 0–63 reserved for the editor, then the starting positions |

Total 2304 bytes. A plate controlling nothing has LinkLoc = $FF (LinkMap still its timer). Screens are numbered 1–24 (0 = none).

**Info** (`EQ.S`): `KidStartScrn` (1–24), `KidStartBlock` (0–29), `KidStartFace` (−1 left, 0 right), a spare byte, `SwStartScrn`/`SwStartBlock` (the sword; not in the document), a spare byte, then six arrays of 24, one entry per screen: `GdStartBlock` (> 29 = no guard), `GdStartFace`, `GdStartX` (140-wide), `GdStartSeqL`, `GdStartProg` (fighting program 0–11), `GdStartSeqH` (`GdStartSeqL`/`H` = start in the sequence table; H = 0 means the default, usually "alertstand"). `GdStartBlock` only gives the row (`CharY`), `CharBlockX` comes from `GdStartX`.

## Animation: SEQTABLE and frames (p. 13–16)

- **Frame definitions**: 1200 bytes, 240 frames × 5 bytes (241–255 are commands):
  1. `Fimage`: bits 0–6 image (0–127), bit 7 bit 2 of the table number ($00+x: chtable 1–4, $80+x: 5–8);
  2. `Fsword`: bits 0–5 frame in `SWORDTAB` (0–63), bits 6–7 bits 0–1 of the table number;
  3. `Fdx`: X shift in pixels (+ forward, − backward; 140-wide);
  4. `Fdy`: Y shift (+ down); frame 15 is unshifted (standing still);
  5. `Fcheck`: bit 7 odd/even pixel, bit 6 floor check needed (weight on the floor), bit 5 "thin" for collision detection, bits 0–4 pixels from the image's left edge to the base X (usually the foot bearing the weight).
- **Sequence table**: `SEQPOINT` (2 bytes) points into it and advances by 1 per frame; CTRL may jump it anywhere (e.g. on a joystick command). Positive values are frame numbers, negative ones instructions: `goto NN` (low byte first), `aboutface` (flip `KIDFACE`), `up`/`down` (one floor), `chx N`/`chy N` (add to `KIDX`/`KIDY` before the next frame is drawn), `act N` (action code), `setfall X,Y` (initial freefall velocity).
- **Action codes**: −1 dead, 0 standing still, 1 running, jumping and anything needing a floor underfoot, 2 hanging, climbing and anything holding a ledge, 3 briefly in midair, 4 freefall, 5 bumped, 6 hanging straight, 7 turning.
- Frame offsets are temporary, sequence offsets permanent: CTRL draws each frame at (`KIDX` + `Fdx`, `KIDY` + `Fdy`) and leaves `KIDX`/`KIDY` alone; `chx`/`chy` change them. So during JUMPHANG, CLIMBUP etc. `KIDX`, `KIDY` and `KIDLEVEL` stay where the kid started (the end of the block behind and below the one he hangs from), and only frame offsets move him until he is on the ground again, so HANG can branch into HANGDROP or CLIMBUP at any point. The first 4 frames of STARTRUN likewise, so it can switch to FULLSTEP or STANDJUMP.

## Characters (p. 16–18)

Each character is a 16-byte *character data* block:

| Variable | Meaning |
|----------|---------|
| CharPosn | current frame number (15 = standing still) |
| CharX, CharY | position on the 140 × 192 screen (upper left X = 58, Y = 0) |
| CharFace | 0 right, −1 left (86 = nonexistent character) |
| CharBlockX, CharBlockY | current block (X 0–9, Y 0–2; 0,0 upper left) |
| CharAction | action code (4 = falling); used in various ways |
| CharXVel, CharYVel | freefall velocity, added to CharX/CharY every frame |
| CharSeq (2) | current address in the sequence table |
| CharScrn | current screen (0 = none) |
| CharRepeat | cautious step at a chasm's edge: the first try only tests with the foot and sets it to 0, the next steps off |
| CharID | 0 kid, 1 shadowman, 2 guard (and vizier in game), 4 skeleton, 5 princess, 6 vizier (princess scenes), 24 mouse |
| CharSword | 2 drawn, 0 sheathed |
| CharLife | −1 alive, 0–127 dead |

`KidData` (the kid) and `ShadData` (the opponent, whatever it is: guard, skeleton, vizier, ...) are permanent; `CharData` and `OppData` are scratch copies: `LoadKid` copies `KidData` into `CharData` and `ShadData` into `OppData`, the control routines work on `CharData`, `SaveKid` copies it back, so the same routines serve both characters.

Other IDs (p. 16): potions 0 empty, 1 healing, 2 boost strength, 3 weightless, 4 upside down, 5 poison.

## Enemies: AUTO (p. 19–21)

- `ADDGUARD` (on a cut to a new screen) first checks the hard-wired shadowman appearances, then `AddNormalGd` reads the screen's Info entries; the guard's `CharSeq` comes from `GdStartSeqL/H`, then `ANIMCHAR` gives the initial `CharPosn`, which tells whether the guard is dead.
- `CUTCHECK` (leaving a screen) either `UPDATEGUARD` (store the guard's state back into the old screen's Info entries and deactivate him: `ShadFace` = 86, `OppStrength` = 0) or `TRANSFERGUARD` (the guard follows: `GdStartBlock` > 29 on the old screen, `CharScrn`, `CharX`, `CharBlockX` moved to the new one; repeatable, so a guard can end up many screens away). A character also disappears when `CharScrn` ≠ `VisScrn`; `OppStrength` (the strength meter) is separate from the character data.
- The **shadowman** isn't a guard: special code throughout the program makes him appear, disappear or move; `CSPS` sets his position from 8 bytes (CharPosn, X, Y, Face, BlockX, BlockY, Action, sequence entry). The vizier and the skeleton are treated as guards.
- **Fighting programs**: 12, each 8 values: `strikeprob`, `restrikeprob`, `blockprob`, `impblockprob`, `advprob` (probabilities × 255: 0 never, 255 always), `refractimer` (frames of the refractory period after being hit), `specialcolor` (uniform: the level's basic colour 0 or the special colour 1), `extrastrength` (0–1 points above the level's basic strength). Basic strength and colour are indexed by level.

## Cheat keys (p. 27)

From the August 1989 cheat version: SKIP goes to the next level (up to level 4, time reduced to 15 minutes); a hidden key sequence enables cheats, then: Return disables them, SKIP up to level 12, TINA to the end of level 12, R restores full strength, BOOST raises the maximum strength by 1, Z reduces the guard to 1 strength, ZAP kills the guard. (See `SPECIALK.S`.)

## Sound effects (p. 28)

The list of effects for ports (not all are in the Apple version): footsteps; soft, medium ("Oof!") and hard (splat) landings; sword clash; stabbing an opponent or skeleton; being stabbed; bones leaping to life; impaled by spikes; slicer blades clashing; sliced in half; gate rising, stopping at the top, coming down slowly, reaching the bottom (clang), crashing down; entrance door closing; exit door opening; bumping into a wall (soft, hard) or the mirror; falling floor landing on your head; loose floor shaking; falling floor landing; potions (strength restored, boosted, poison); unsheathing the sword; jumping through the mirror; grabbing a ledge; drinking (glug glug). The Apple version's are in `SOUND.S`/`SOUNDNAMES.S`.
