// bgdata
// PORT: objid enumeration (i) and image numbers per section, in the background set's numbering (bgtable2's n as 128 + n)
//-------------------------------
// Indexed by PIECE ID#:

space := 0
floor := 1
spikes := 2
posts := 3
gate := 4
dpressplate := 5    // down
pressplate := 6    // up
panelwif := 7    // w/floor
pillarbottom := 8
pillartop := 9
flask := 10
loose := 11
panelwof := 12    // w/o floor
mirror := 13
rubble := 14
upressplate := 15
exit := 16
exit2 := 17
slicer := 18
torch := 19
solidblock := 20
bones := 21
sword := 22
window := 23
window2 := 24
archbot := 25
archtop1 := 26
archtop2 := 27
archtop3 := 28
archtop4 := 29

//-------------------------------
// A & B sections have l.l. of (X = BlockLeft, Y = BlockBot-3)
// C & D sections have l.l. of (X = BlockLeft, Y = BlockBot)
// All x & y offsets are relative to these values
// (Front pieces are relative to A)

//-------------------------------
//               0  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15
//              16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31

maska[]
    0 3 3 3 3 3 3 3 3 0 3 3 0 3 3 3
    3 0 0 3 0 3 0 3 0 3 0 0 0 0
end

piecea[]
    0 1 5 7 10 1 1 10 16 0 1 0 0 20 32 75
    1 0 0 1 0 151 0 1 0 167 169 170 172 173
end

pieceay[]
    0 0 0 0 0 1 0 0 0 0 0 0 0 0 0 0
    0 0 0 0 0 0 0 0 0 0 0 -4 -4 -4
end

maskb[]
    0 4 4 4 4 4 4 0 4 0 4 0 0 4 4 4
    0 4 4 4 4 4 4 0 4 4 0 0 0 0
end

pieceb[]
    0 2 6 8 11 27 2 158 26 28 2 0 158 74 33 27
    77 78 2 81 132 152 2 145 146 2 0 0 0 0
end

pieceby[]
    0 0 0 0 0 1 0 3 0 3 0 0 3 0 0 -1
    0 0 0 -1 2 0 0 0 0 0 0 0 0 0
end

bstripe[]
    0 71 71 0 0 71 71 0 0 0 71 71 0 0 71 71
    0 0 71 0 0 0 71 0 0 71 0 0 0 0
end

//               0  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15
//              16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31

piecec[]
    0 0 0 9 12 0 0 159 0 29 0 0 159 0 0 0
    79 80 0 0 133 0 0 147 148 0 0 0 0 0
end

pieced[]
    0 21 21 21 21 24 25 22 21 0 21 0 23 21 46 76
    21 21 21 21 134 21 21 21 21 21 171 0 0 0
end

fronti[]
    0 0 0 69 70 0 0 70 72 73 135 0 70 15 19 0
    0 0 0 0 131 0 0 0 0 168 0 174 174 174
end

fronty[]
    0 0 0 -1 0 0 0 0 -1 3 -3 0 0 -1 0 0
    0 0 0 0 0 0 0 0 0 -1 0 -36 -36 -36
end

frontx[]
    0 0 0 1 3 0 0 3 1 1 2 0 3 1 0 0
    0 0 0 0 0 0 0 0 0 1 0 0 0 0
end

//-------------------------------
// special pieces

gatebotSTA := 67
gatebotORA := 68
gateB1 := 55
gatecmask := 13

gate8c[]
    47 48 49 50 51 52 53 54
end
gate8b[]
    62 61 60 59 58 57 56 55
end

//-------------------------------
// Climbup masking

CUmask := 17
CUpiece := 18
CUpost := 14

//-------------------------------
// Exit

stairs := 107
door := 108
doormask := 109
toprepair := 110

archtop3sp := 161

//-------------------------------
// Spike animation frames
//               0  1  2  3  4  5  6  7  8  9 10 11

spikea[]
    0 34 36 38 40 42 40 36 34 0
end
spikeb[]
    0 35 37 39 41 43 41 37 35 0
end

spikeExt := 5
spikeRet := 9    // must match MOVEDATA

//-------------------------------
// Slicer animation frames
//               0  1  2  3  4  5  6  7  8  9 10 11

slicerseq[]
    4 3 1 2 5 4 4
end

slicerExt := 2
slicerRet := 6    // must match MOVEDATA

slicertop[]
    0 88 90 92 94
end
slicerbot[]
    87 89 91 93 95
end
slicerbot2[]    // smeared
    142 143 144 93 95
end
slicergap[]
    0 38 46 53 55
end
slicerfrnt[]
    101 102 103 104 105
end

//-------------------------------
// Loose floor
//               0  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15

looseb := 27

loosea[]
    1 30 1 31 31 1 1 1 31 31 31
end
looseby[]
    0 1 0 -1 -1 0 0 0 -1 -1 -1
end
loosed[]
    21 44 21 45 45 21 21 21 45 45 45
end

Ffalling := 10    // 1st "falling" frame
    // must match MOVEDATA

//-------------------------------
specialflask := 149

swordgleam1 := 179
swordgleam0 := 153

//-------------------------------
// panels

panelb0 := 158
panelc0 := 159
numpans := 3

panelb[]
    158 154 129
end
panelc[]
    159 155 130
end

archpanel := 161

//-------------------------------
// back wall panels for space & floor

numbpans := 3

spaceb[]
    0 163 165 166
end
spaceby[]
    0 -20 -20 0
end

floorb[]
    2 162 164 164
end
floorby[]
    0 0 0 0
end

//-------------------------------
// solid blocks

numblox := 2

blockb[]
    132 111
end
blockc[]
    133 133
end
blockd[]
    134 134
end
blockfr[]
    131 131
end

//-------------------------------
// moveparams

gmaxval := 188    // 47*4
gminval := 0

//-------------------------------
