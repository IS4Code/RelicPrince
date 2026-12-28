// seqtable
// PORT: the sequence table as integers: frame numbers, instruction codes (negative) and their operands, one element per byte
// of the original, but a jump target (dw) is one element holding the target's position; sequences are positions (CharSeq)

//-------------------------------
// Seq table instructions:
goto := -1
aboutface := -2
up := -3
down := -4
chx := -5
chy := -6
act := -7
setfall := -8
ifwtless := -9
die := -10
jaru := -11
jard := -12
effect := -13
tap := -14
nextlevel := -15

//-------------------------------
//
//  S E Q U E N C E   T A B L E
//
//-------------------------------
seqtab[]

    118    // :1 = 0; -> startrun
    162    // :2 = 1; -> stand
    383    // :3 = 2; -> standjump
    440    // :4 = 3; -> runjump
    543    // :5 = 4; -> turn
    574    // :6 = 5; -> runturn
    699    // :7 = 6; -> stepfall
    813    // :8 = 7; -> jumphangMed
    887    // :9 = 8; -> hang
    982    // :10 = 9; -> climbup
    1014    // :11 = 10; -> hangdrop
    1050    // :12 = 11; -> freefall
    1055    // :13 = 12; -> runstop
    1079    // :14 = 13; -> jumpup
    1218    // :15 = 14; -> fallhang
    859    // :16 = 15; -> jumpbackhang
    1755    // :17 = 16; -> softland
    759    // :18 = 17; -> jumpfall
    734    // :19 = 18; -> stepfall2
    1804    // :20 = 19; -> medland
    786    // :21 = 20; -> rjumpfall
    1869    // :22 = 21; -> hardland
    1032    // :23 = 22; -> hangfall
    833    // :24 = 23; -> jumphangLong
    934    // :25 = 24; -> hangstraight
    494    // :26 = 25; -> rdiveroll
    515    // :27 = 26; -> sdiveroll
    1099    // :28 = 27; -> highjump
    1623    // :29 = 28; -> step1
    1612    // :30 = 29; -> step2
    1597    // :31 = 30; -> step3
    1582    // :32 = 31; -> step4
    1562    // :33 = 32; -> step5
    1542    // :34 = 33; -> step6
    1522    // :35 = 34; -> step7
    1497    // :36 = 35; -> step8
    1492    // :37 = 36; -> step9
    1465    // :38 = 37; -> step10
    1437    // :39 = 38; -> step11
    1407    // :40 = 39; -> step12
    1377    // :41 = 40; -> step13
    1347    // :42 = 41; -> fullstep
    568    // :43 = 42; -> turnrun
    1313    // :44 = 43; -> testfoot
    1234    // :45 = 44; -> bumpfall
    1284    // :46 = 45; -> hardbump
    1225    // :47 = 46; -> bump
    1128    // :48 = 47; -> superhijump
    1642    // :49 = 48; -> standup
    1631    // :50 = 49; -> stoop
    1900    // :51 = 50; -> impale
    1917    // :52 = 51; -> crush
    1919    // :53 = 52; -> deadfall
    1910    // :54 = 53; -> halve
    194    // :55 = 54; -> engarde
    269    // :56 = 55; -> advance
    294    // :57 = 56; -> retreat
    307    // :58 = 57; -> strike
    363    // :59 = 58; -> flee
    369    // :60 = 59; -> turnengarde
    342    // :61 = 60; -> strikeblock
    338    // :62 = 61; -> readyblock
    346    // :63 = 62; -> landengarde
    351    // :64 = 63; -> bumpengfwd
    357    // :65 = 64; -> bumpengback
    335    // :66 = 65; -> blocktostrike
    245    // :67 = 66; -> strikeadv
    961    // :68 = 67; -> climbdown
    330    // :69 = 68; -> blockedstrike
    1927    // :70 = 69; -> climbstairs
    1885    // :71 = 70; -> dropdead
    1343    // :72 = 71; -> stepback
    946    // :73 = 72; -> climbfail
    217    // :74 = 73; -> stabbed
    313    // :75 = 74; -> faststrike
    258    // :76 = 75; -> strikeret
    169    // :77 = 76; -> alertstand
    1724    // :78 = 77; -> drinkpotion
    515    // :79 = 78; -> crawl
    376    // :80 = 79; -> alertturn
    616    // :81 = 80; -> fightfall
    643    // :82 = 81; -> efightfall
    672    // :83 = 82; -> efightfallfwd
    114    // :84 = 83; -> running
    1881    // :85 = 84; -> stabkill
    283    // :86 = 85; -> fastadvance
    167    // :87 = 86; -> goalertstand
    172    // :88 = 87; -> arise
    532    // :89 = 88; -> turndraw
    192    // :90 = 89; -> guardengarde
    1664    // :91 = 90; -> pickupsword
    1679    // :92 = 91; -> resheathe
    1711    // :93 = 92; -> fastsheathe
    2115    // :94 = 93; -> Pstand
    2025    // :95 = 94; -> Vstand
    2048    // :96 = 95; -> Vwalk
    2070    // :97 = 96; -> Vstop
    2118    // :98 = 97; -> Palert
    2132    // :99 = 98; -> Pback
    2076    // :100 = 99; -> Vexit
    2318    // :101 = 100; -> Mclimb
    2028    // :102 = 101; -> Vraise
    2151    // :103 = 102; -> Plie
    728    // :104 = 103; -> patchfall
    2281    // :105 = 104; -> Mscurry
    2294    // :106 = 105; -> Mstop
    2300    // :107 = 106; -> Mleave
    2157    // :108 = 107; -> Pembrace
    2154    // :109 = 108; -> Pwaiting
    2190    // :110 = 109; -> Pstroke
    2193    // :111 = 110; -> Prise
    2210    // :112 = 111; -> Pcrouch
    2277    // :113 = 112; -> Pslump
    2297    // :114 = 113; -> Mraise

    //-------------------------------
    // r u n n i n g
    //-------------------------------
    // running
    act 1
    goto
    132    // -> runcyc1

    //-------------------------------
    // s t a r t r u n
    //-------------------------------
    // startrun
    act 1
    1    // runstt1 = 120
    2    // runstt2 = 121
    3    // runstt3 = 122
    4 chx 8    // runstt4 = 123
    5 chx 3    // runstt5 = 126
    6 chx 3    // runstt6 = 129

    7 chx 5    // runcyc1 = 132
    8 chx 1    // runcyc2 = 135
    tap 1 9 chx 2    // runcyc3 = 138
    10 chx 4    // runcyc4 = 143
    11 chx 5    // runcyc5 = 146
    12 chx 2    // runcyc6 = 149
    tap 1 13 chx 3    // runcyc7 = 152
    14 chx 4    // runcyc8 = 157
    goto
    132    // -> runcyc1

    //-------------------------------
    //  s t a n d
    //-------------------------------
    // stand
    act 0
    15
    goto
    162    // -> stand

    //-------------------------------
    // a l e r t   s t a n d
    //-------------------------------
    // goalertstand
    act 1
    // alertstand
    166    // :loop = 169
    goto
    169    // -> :loop

    //-------------------------------
    // a r i s e (skeleton)
    //-------------------------------
    // arise
    act 5
    chx 10 177
    177
    chx -7 chy -2 178
    chx 5 chy 2 166
    chx -1
    goto
    208    // -> ready

    //-------------------------------
    // g u a r d e n g a r d e
    //-------------------------------
    // guardengarde
    goto
    208    // -> ready

    //-------------------------------
    // e n  g a r d e
    //-------------------------------
    // engarde
    act 1
    chx 2
    207
    208 chx 2
    209 chx 2
    210 chx 3
    // ready
    act 1
    tap 0
    158
    170
    171    // :loop = 214

    goto
    214    // -> :loop

    //-------------------------------
    // s t a b b e d
    //-------------------------------
    // stabbed
    act 5
    setfall -1 0
    172 chx -1 chy 1
    173 chx -1
    174 chx -1 chy 2
    chx -2 chy 1
    chx -5 chy -4
    goto
    324    // -> guy8

    //-------------------------------
    // s t r i k e - a d v a n c e
    //-------------------------------
    // strikeadv
    act 1
    setfall 1 0
    155
    chx 2 165
    chx -2
    goto
    208    // -> ready

    //-------------------------------
    // s t r i k e - r e t r e a t
    //-------------------------------
    // strikeret
    act 1
    setfall -1 0
    155 156 157
    158
    goto
    294    // -> retreat

    //-------------------------------
    // a d v a n c e
    //-------------------------------
    // advance
    act 1
    setfall 1 0
    chx 2 163
    chx 4 164
    165

    goto
    208    // -> ready

    //-------------------------------
    // f a s t   a d v a n c e
    //-------------------------------
    // fastadvance
    act 1
    setfall 1 0
    chx 6 164
    165

    goto
    208    // -> ready

    //-------------------------------
    // r e t r e a t
    //-------------------------------
    // retreat
    act 1
    setfall -1 0
    chx -3 160
    chx -2 157

    goto
    208    // -> ready

    //-------------------------------
    // s t r i k e
    //-------------------------------
    // strike
    act 1
    setfall -1 0
    168

    // faststrike
    act 1
    151    // guy3 = 315
    act 1    // guy4 = 316
    152
    153    // guy5 = 319
    154    // guy6 = 320
    act 5    // guy7 = 321; clr flags to avoid repeat strike
    155
    act 1    // guy8 = 324
    156
    157    // guy9 = 327

    goto
    208    // -> ready

    //-------------------------------
    // b l o c k e d   s t r i k e
    //-------------------------------
    // blockedstrike
    act 1
    167
    goto
    321    // -> guy7

    //-------------------------------
    // b l o c k   t o   s t r i k e
    //-------------------------------
    // blocktostrike
    162
    goto
    316    // -> guy4

    //-------------------------------
    // r e a d y   b l o c k
    //-------------------------------
    // readyblock
    169
    // blocking
    150
    goto
    208    // -> ready

    //-------------------------------
    // s t r i k e   t o   b l o c k
    //-------------------------------
    // strikeblock
    159
    160
    goto
    339    // -> blocking

    //-------------------------------
    // l a n d   e n   g a r d e
    //-------------------------------
    // landengarde
    act 1
    jard

    goto
    208    // -> ready

    //-------------------------------
    // b u m p   e n   g a r d e   ( f o r w a r d )
    //-------------------------------
    // bumpengfwd
    act 5
    chx -8

    goto
    208    // -> ready

    //-------------------------------
    // b u m p   e n   g a r d e   ( b a c k )
    //-------------------------------
    // bumpengback
    act 5
    160
    157
    goto
    208    // -> ready

    //-------------------------------
    // f l e e
    //-------------------------------
    // flee
    act 7
    chx -8

    goto
    543    // -> turn

    //-------------------------------
    // t u r n   e n   g a r d e
    //-------------------------------
    // turnengarde
    act 5
    aboutface chx 5

    goto
    294    // -> retreat

    //-------------------------------
    //  a l e r t  t u r n (for enemies)
    //-------------------------------
    // alertturn
    act 5

    aboutface chx 18

    goto
    167    // -> goalertstand

    //-------------------------------
    //  s t a n d j u m p
    //-------------------------------
    // standjump
    act 1
    16
    17 chx 2
    18 chx 2
    19 chx 2
    20 chx 2
    21 chx 2
    22 chx 7
    23 chx 9
    24 chx 5 chy -6    // chx 6?
    25 chx 1 chy 6    // sjland = 412
    26 chx 4
    jard
    tap 1 27 chx -3
    28 chx 5
    29
    tap 1 30
    31
    32
    33 chx 1
    goto
    162    // -> stand

    //-------------------------------
    //  r u n j u m p
    //-------------------------------
    // runjump
    act 1
    tap 1 34 chx 5
    35 chx 6
    36 chx 3
    37 chx 5
    tap 1 38 chx 7
    39 chx 12 chy -3
    40 chx 8 chy -9
    41 chx 8 chy -2
    42 chx 4 chy 11
    43 chx 4 chy 3
    // rjlandrun
    44 chx 5
    jard tap 1
    goto
    132    // -> runcyc1

    //-------------------------------
    //  r u n  d i v e  r o l l
    //-------------------------------
    // rdiveroll
    act 1

    chx 1
    107 chx 2
    chx 2
    108
    chx 2
    109
    chx 2
    109
    chx 2
    109    // :crouch = 512
    goto
    512    // -> :crouch

    //-------------------------------
    //  s t a n d  d i v e  r o l l
    //-------------------------------
    // sdiveroll

    //-------------------------------
    //  c r a w l
    //-------------------------------
    // crawl
    act 1
    chx 1 110
    111 chx 2
    112

    chx 2
    108
    chx 2
    109    // :crouch = 529
    goto
    529    // -> :crouch

    //-------------------------------
    //  t u r n  d r a w
    //-------------------------------
    // turndraw
    act 7
    aboutface chx 6
    45 chx 1
    46
    goto
    194    // -> engarde

    //-------------------------------
    //  t u r n
    //-------------------------------
    // turn
    act 7
    aboutface chx 6
    45 chx 1
    46 chx 2
    47 chx -1
    // finishturn
    48 chx 1
    49 chx -2
    50 51 52
    goto
    162    // -> stand

    //-------------------------------
    //  t u r n r u n
    //  (from frame 48)
    //-------------------------------
    // turnrun
    act 1
    chx -1
    goto
    120    // -> runstt1

    //-------------------------------
    //  r u n t u r n
    //-------------------------------
    // runturn
    act 1
    chx 1
    53 chx 1
    tap 1 54 chx 8
    55
    tap 1 56 chx 7
    57 chx 3
    58 chx 1
    59
    60 chx 2
    61 chx -1
    62
    63
    64 chx -1
    65 chx -14
    aboutface goto
    152    // -> runcyc7

    //-------------------------------
    //  f i g h t f a l l  (backward)
    //-------------------------------
    // fightfall
    act 3
    chy -1

    102 chx -2 chy 6
    103 chx -2 chy 9
    104 chx -1 chy 12
    105 chx -3

    setfall 0 15
    goto
    1050    // -> freefall

    //-------------------------------
    //  e n e m y  f i g h t  f a l l
    //-------------------------------
    // efightfall
    act 3
    chy -1 chx -2

    102 chx -3 chy 6
    103 chx -3 chy 9
    104 chx -2 chy 12
    105 chx -3
    setfall 0 15
    goto
    1050    // -> freefall

    //-------------------------------
    //  e n e m y  f i g h t  f a l l  f w d
    //-------------------------------
    // efightfallfwd
    act 3
    chx 1 chy -1

    102 chx 2 chy 6
    103 chx -1 chy 9
    104 chy 12
    105 chx -2
    setfall 1 15
    goto
    1050    // -> freefall


    //-------------------------------
    //  s t e p f a l l
    //-------------------------------
    // stepfall
    act 3
    chx 1 chy 3

    ifwtless
    738    // -> stepfloat
    // fall1
    102 chx 2 chy 6
    103 chx -1 chy 9
    104 chy 12
    105 chx -2

    setfall 1 15
    goto
    1050    // -> freefall

    //-------------------------------
    // p a t c h f a l l
    //-------------------------------
    // patchfall
    chx -1 chy -3
    goto
    707    // -> fall1

    //-------------------------------
    // s t e p f a l l 2
    //-------------------------------
    // stepfall2
    chx 1
    goto
    699    // -> stepfall

    //-------------------------------
    //  s t e p f l o a t
    //-------------------------------
    // stepfloat
    102 chx 2 chy 3
    103 chx -1 chy 4
    104 chy 5
    105 chx -2

    setfall 1 6
    goto
    1050    // -> freefall

    //-------------------------------
    //  j u m p  f a l l
    //-------------------------------
    // jumpfall
    act 3
    chx 1 chy 3
    102 chx 2 chy 6
    103 chx 1 chy 9
    104 chx 2 chy 12
    105

    setfall 2 15
    goto
    1050    // -> freefall

    //-------------------------------
    //  r u n n i n g   j u m p   f a l l
    //-------------------------------
    // rjumpfall
    act 3
    chx 1 chy 3
    102 chx 3 chy 6
    103 chx 2 chy 9
    104 chx 3 chy 12
    105

    setfall 3 15
    goto
    1050    // -> freefall

    //-------------------------------
    //  j u m p h a n g
    //-------------------------------
    // jumphangMed
    act 1
    67 68 69 70 71 72 73 74 75 76 77
    act 2
    78 79 80
    goto
    887    // -> hang

    // jumphangLong
    act 1
    67 68 69 70 71 72 73 74 75 76 77
    act 2
    chx 1 78
    chx 2 79
    chx 1 80

    goto
    887    // -> hang

    //-------------------------------
    // j u m p b a c k h a n g
    //-------------------------------
    // jumpbackhang
    act 1
    67 68 69 70 71 72 73 74 75 76
    chx -1 77
    act 2
    chx -2 78
    chx -1 79
    chx -1 80

    goto
    887    // -> hang

    //-------------------------------
    //  h a n g
    //-------------------------------
    // hang
    act 2
    91
    // hang1
    90 89 88 87 87 87 88 89 90 91 92 93 94 95
    96 97 98 99 97 96 95 94 93 92
    91 90 89 88 87 88 89 90 91 92 93 94 95 96
    95 94 93 92
    goto
    1014    // -> hangdrop

    //-------------------------------
    //  h a n g s t r a i g h t
    //-------------------------------
    // hangstraight
    act 6
    tap 2
    92 93 93 92 92
    91    // :loop = 943
    goto
    943    // -> :loop

    //-------------------------------
    //  c l i m b f a i l
    //-------------------------------
    // climbfail
    135
    136
    137 137
    138 138 138 138
    137 136 135
    chx -7

    goto
    1014    // -> hangdrop

    //-------------------------------
    //  c l i m b d o w n
    //-------------------------------
    // climbdown
    act 1

    148
    145 144 143 142 141

    chx -5
    chy 63
    down
    act 3    // to prevent a cut to scrn above

    140 138 136
    91
    goto
    890    // -> hang1

    //-------------------------------
    //  c l i m b u p
    //-------------------------------
    // climbup
    act 1

    135
    136
    137
    138
    139
    140

    chx 5
    chy -63
    up

    141
    142
    143
    144
    145
    146
    147
    148
    act 5    // to clr flags
    149
    act 1

    118 119
    chx 1
    goto
    162    // -> stand

    //-------------------------------
    //  h a n g d r o p
    //-------------------------------
    // hangdrop

    act 0    // NOTE -- hangdrop is an action relating
    81 82
    act 5    // to zero clrflags
    83
    act 1
    jard tap 0
    84 85
    chx 3
    goto
    162    // -> stand

    //-------------------------------
    //  h a n g f a l l
    //-------------------------------
    // hangfall

    act 3
    81 chy 6
    81 chy 9
    81 chy 12
    chx 2

    setfall 0 12
    goto
    1050    // -> freefall

    //-------------------------------
    //  f r e e f a l l
    //-------------------------------
    // freefall
    act 4
    106    // :loop = 1052
    goto
    1052    // -> :loop

    //-------------------------------
    //  r u n s t o p
    //-------------------------------
    // runstop
    act 1
    53 chx 2
    tap 1 54 chx 7
    55
    tap 1 56 chx 2
    49 chx -2
    50 51 52
    goto
    162    // -> stand

    //-------------------------------
    //  j u m p  u p  (& touch ceiling)
    //-------------------------------
    // jumpup
    act 1
    67 68 69 70 71 72 73 74 75 76 77 78
    act 0    // for cropchar
    jaru 79

    goto
    1014    // -> hangdrop

    //-------------------------------
    //  h i g h j u m p  (no ceiling above)
    //-------------------------------
    // highjump
    act 1
    67 68 69 70 71 72 73 74 75 76 77 78
    79 chy -4
    79 chy -2
    79
    79 chy 2
    79 chy 4
    goto
    1014    // -> hangdrop

    //-------------------------------
    //  s u p e r h i j u m p  (when weightless)
    //-------------------------------
    // superhijump
    67 68 69 70 71 72 73 74 75 76
    chy -1 77
    chy -3 78
    chy -4 79
    chy -10 79
    chy -9 79
    chy -8 79
    chy -7 79
    chy -6 79
    chy -5 79
    chy -4 79
    chy -3 79
    chy -2 79
    chy -2 79
    chy -1 79
    chy -1 79
    chy -1 79
    79 79 79
    chy 1 79
    chy 1 79
    chy 2 79
    chy 2 79
    chy 3 79
    chy 4 79
    chy 5 79
    chy 6 79

    setfall 0 6
    goto
    1050    // -> freefall

    //-------------------------------
    //  f a l l  h a n g
    //-------------------------------
    // fallhang
    act 3
    80
    tap 1
    goto
    887    // -> hang

    //-------------------------------
    //  b u m p
    //-------------------------------
    // bump
    act 5
    chx -4

    50 51 52
    goto
    162    // -> stand

    //-------------------------------
    //  b u m p f a l l
    //-------------------------------
    // bumpfall
    act 5
    chx 1 chy 3

    ifwtless
    1263    // -> bumpfloat

    102 chx 2 chy 6
    103 chx -1 chy 9
    104 chy 12
    105 chx -2

    setfall 0 15
    goto
    1050    // -> freefall

    //-------------------------------
    //  b u m p f l o a t
    //-------------------------------
    // bumpfloat
    102 chx 2 chy 3
    103 chx -1 chy 4
    104 chy 5
    105 chx -2

    setfall 0 6
    goto
    1050    // -> freefall

    //-------------------------------
    // h a r d   b u m p
    //-------------------------------
    // hardbump
    act 5

    chx -1 chy -4 102
    chx -1 chy 3    // ,104
    chx -3 chy 1

    jard
    chx 1
    tap 1
    107 chx 2
    108
    tap 1

    109
    goto
    1642    // -> standup

    //-------------------------------
    //  t e s t   f o o t
    //-------------------------------
    // testfoot
    121 chx 1
    122
    123 chx 2
    124 chx 4
    125 chx 3
    126

    chx -4 86
    tap 1 jard
    chx -4 116
    chx -2
    117 118 119
    goto
    162    // -> stand

    //-------------------------------
    //  s t e p   b a c k
    //-------------------------------
    // stepback
    chx -5
    goto
    162    // -> stand

    //-------------------------------
    //  s t e p   f o r w a r d
    //
    //  (1 - 14 pixels)
    //-------------------------------
    // fullstep
    // step14
    act 1
    121 chx 1
    122 chx 1
    123 chx 3
    124 chx 4
    125 chx 3
    126 chx -1

    chx 3

    127 128 129 130 131 132
    goto
    162    // -> stand

    // step13
    act 1
    121 chx 1
    122 chx 1
    123 chx 3
    124 chx 4
    125 chx 3
    126 chx -1

    chx 2

    127 128 129 130 131 132
    goto
    162    // -> stand

    // step12
    act 1
    121 chx 1
    122 chx 1
    123 chx 3
    124 chx 4
    125 chx 3
    126 chx -1

    chx 1

    127 128 129 130 131 132
    goto
    162    // -> stand

    // step11
    act 1
    121 chx 1
    122 chx 1
    123 chx 3
    124 chx 4
    125 chx 3
    126 chx -1
    127 128 129 130 131 132
    goto
    162    // -> stand

    // step10
    act 1
    121 chx 1
    122 chx 1    // step10a = 1470
    123 chx 3
    124 chx 4
    125 chx 3
    126 chx -2
    128 129 130 131 132
    goto
    162    // -> stand

    // step9
    act 1
    121
    goto
    1470    // -> step10a

    // step8
    act 1
    121 chx 1
    122 chx 1
    123 chx 3
    124 chx 4
    125 chx -1
    127 128 129 130 131 132
    goto
    162    // -> stand

    // step7
    act 1
    121 chx 1
    122 chx 1
    123 chx 3
    124 chx 2

    129 130 131 132
    goto
    162    // -> stand

    // step6
    act 1
    121 chx 1
    122 chx 1
    123 chx 2
    124 chx 2

    129 130 131 132
    goto
    162    // -> stand

    // step5
    act 1
    121 chx 1
    122 chx 1
    123 chx 2
    124 chx 1

    129 130 131 132
    goto
    162    // -> stand

    // step4
    act 1
    121 chx 1
    122 chx 1
    123 chx 2

    131 132
    goto
    162    // -> stand

    // step3
    act 1
    121 chx 1
    122 chx 1
    123 chx 1

    131 132
    goto
    162    // -> stand

    // step2
    act 1
    121 chx 1
    122 chx 1
    132
    goto
    162    // -> stand

    // step1
    act 1
    121 chx 1
    132
    goto
    162    // -> stand

    //-------------------------------
    //  s t o o p
    //-------------------------------
    // stoop
    act 1

    chx 1
    107 chx 2
    108

    109    // :crouch = 1639
    goto
    1639    // -> :crouch

    //-------------------------------
    //  s t a n d u p
    //-------------------------------
    // standup
    act 5
    chx 1 110
    111 chx 2
    112
    113 chx 1
    114
    115
    116 chx -4
    117 118 119

    goto
    162    // -> stand

    //-------------------------------
    //  p i c k  u p  s w o r d
    //-------------------------------
    // pickupsword
    act 1
    effect 1
    229 229 229 229 229 229
    230 231 232

    goto
    1679    // -> resheathe

    //-------------------------------
    //  r e s h e a t h e
    //-------------------------------
    // resheathe
    act 1
    chx -5
    233 234 235
    236 237 238 239 240 133 133
    134 134 134
    48 chx 1
    49 chx -2
    act 5 50 act 1
    51 52
    goto
    162    // -> stand

    //-------------------------------
    //  f a s t   s h e a t h e
    //-------------------------------
    // fastsheathe
    act 1
    chx -5
    234 236 238 240 134
    chx -1
    goto
    162    // -> stand

    //-------------------------------
    //  d r i n k   p o t i o n
    //-------------------------------
    // drinkpotion
    act 1
    chx 4
    191 192 193 194 195 196 197 198 199 200
    201 202 203 204
    205 205 205
    effect 1
    205 205
    201 198

    chx -4
    goto
    162    // -> stand

    //-------------------------------
    //  s o f t   l a n d
    //-------------------------------
    // softland
    act 5

    jard
    chx 1
    tap 1 107 chx 2
    108
    tap 1

    act 1
    109    // :crouch = 1770
    goto
    1770    // -> :crouch

    //-------------------------------
    //  l a n d   r u n
    //-------------------------------
    // landrun
    act 1
    chy -2 chx 1
    107 chx 2
    108
    109 chx 1
    110
    111 chx 2
    112
    113 chx 1 chy 1
    114 chy 1
    115 chx -2

    goto
    123    // -> runstt4

    //-------------------------------
    //  m e d i u m   l a n d
    //-------------------------------
    // medland
    act 5
    jard
    chy -2 chx 1
    chx 2
    108
    109 109 109 109 109 109 109 109 109
    109 109 109 109 109 109 109 109 109
    109 109 109 109 109 109 109 109 109
    109 109 chx 1
    110 110 110
    111 chx 2
    112
    113 chx 1 chy 1
    114 chy 1
    115
    116 chx -4
    117
    118
    119
    goto
    162    // -> stand

    //-------------------------------
    //  h a r d   l a n d   (Splat!)
    //-------------------------------
    // hardland
    act 5
    jard
    chy -2 chx 3
    185
    die

    185    // :dead = 1878
    goto
    1878    // -> :dead

    //-------------------------------
    //  s t a b k i l l
    //-------------------------------
    // stabkill
    act 5
    goto
    1885    // -> dropdead

    //-------------------------------
    //  d r o p d e a d
    //-------------------------------
    // dropdead
    act 1
    die

    179
    180
    181
    182 chx 1
    183 chx -4
    185    // :dead = 1897
    goto
    1897    // -> :dead

    //-------------------------------
    //  i m p a l e
    //-------------------------------
    // impale
    act 1
    jard

    chx 4
    177
    die

    177    // :dead = 1907
    goto
    1907    // -> :dead

    //-------------------------------
    //  h a l v e
    //-------------------------------
    // halve
    act 1

    178
    die

    178    // :dead = 1914
    goto
    1914    // -> :dead

    //-------------------------------
    //  c r u s h
    //-------------------------------
    // crush
    goto
    1804    // -> medland

    //-------------------------------
    //  d e a d f a l l
    //-------------------------------
    // deadfall
    setfall 0 0
    act 4
    185    // :loop = 1924
    goto
    1924    // -> :loop

    //-------------------------------
    //  c l i m b   s t a i r s
    //-------------------------------
    // climbstairs
    act 5
    chx -5 chy -1
    tap 1 217
    218
    219 chx 1
    220 chx -4 chy -3
    tap 1 221 chx -4 chy -2
    222 222 chx -2 chy -3
    223 223 chx -3 chy -8
    tap 1 224 224 chx -1 chy -1
    225 225 chx -3 chy -4
    226 226 chx -1 chy -5
    tap 1 227 227 chx -2 chy -1
    228 228
    0 tap 1
    0 0 0 0 tap 1
    0 0 0 0 tap 1
    0 0 0 0 tap 1

    chx 10 chy 28
    goto
    162    // -> stand

    nextlevel
    0 goto    // :loop = 2022
    2022    // -> :loop

    //-------------------------------
    // Vizier: stand
    //-------------------------------
    // Vstand
    54 goto
    2025    // -> Vstand

    //-------------------------------
    // Vizier: raise arms
    //-------------------------------
    // Vraise
    85 67 67 67 67 67 67
    68 69 70 71 72 73 74 75 83 84
    76    // :loop = 2045
    goto
    2045    // -> :loop

    //-------------------------------
    // Vizier: walk
    //-------------------------------
    // Vwalk
    chx 1
    48 chx 2    // Vwalk1 = 2050
    49 chx 6    // Vwalk2 = 2053
    50 chx 1
    51 chx -1
    52 chx 1
    53 chx 1
    goto
    2050    // -> Vwalk1

    //-------------------------------
    // Vizier: stop
    //-------------------------------
    // Vstop
    chx 1
    55 56
    goto
    2025    // -> Vstand

    //-------------------------------
    // Vizier: lower arms, turn & exit
    //-------------------------------
    // Vexit
    77 78 79 80 81 82
    chx 1
    54 54 54 54 54 54    // standing
    57
    58
    59
    60
    61 chx 2
    62 chx -1
    63 chx -3
    64
    65 chx -1
    66
    aboutface chx 16
    chx 3
    goto
    2053    // -> Vwalk2

    //-------------------------------
    // Princess: stand
    //-------------------------------
    // Pstand
    11 goto
    2115    // -> Pstand

    //-------------------------------
    // Princess: alert
    //-------------------------------
    // Palert
    2 3 4 5 6 7 8 9
    aboutface chx 9
    11 goto
    2115    // -> Pstand

    //-------------------------------
    // Princess: step back
    //-------------------------------
    // Pback
    aboutface chx 11
    12
    chx 1 13
    chx 1 14
    chx 3 15
    chx 1 16
    17    // :loop = 2148
    goto
    2148    // -> :loop

    //-------------------------------
    // Princess lying on cushions
    //-------------------------------
    // Plie
    19
    goto
    2151    // -> Plie

    //-------------------------------
    // Princess: waiting
    //-------------------------------
    // Pwaiting
    20    // :loop = 2154
    goto
    2154    // -> :loop

    //-------------------------------
    // Princess: embrace
    //-------------------------------
    // Pembrace
    21
    chx 1 22
    23
    24
    chx 1 25
    chx -3 26
    chx -2 27
    chx -4 28
    chx -3 29
    chx -2 30
    chx -3 31
    chx -1 32
    33    // :loop = 2187
    goto
    2187    // -> :loop

    //-------------------------------
    // Princess: stroke mouse
    //-------------------------------
    // Pstroke
    37    // :loop = 2190
    goto
    2190    // -> :loop

    //-------------------------------
    // Princess: rise
    //-------------------------------
    // Prise
    37 38 39 40 41 42 43 44 45 46 47
    aboutface chx 13
    11 goto    // :loop = 2207
    2207    // -> :loop

    //-------------------------------
    // Princess: crouch & stroke mouse
    //-------------------------------
    // Pcrouch
    11 11
    aboutface chx 13
    47 46 45 44 43 42 41 40 39 38 37
    36 36 36 35 35 35
    34 34 34 34 34 34 34
    35 35 36 36 36 35 35 35
    34 34 34 34 34 34 34
    35 35 36 36 36 35 35 35
    34 34 34 34 34 34 34 34 34
    35 35 35
    36    // :loop = 2274
    goto
    2274    // -> :loop

    //-------------------------------
    // Princess: slump shoulders
    //-------------------------------
    // Pslump
    1
    18    // :loop = 2278
    goto
    2278    // -> :loop

    //-------------------------------
    // Mouse: scurry
    //-------------------------------
    // Mscurry
    act 1
    // Mscurry1
    186 chx 5    // :loop = 2283
    186 chx 3
    187 chx 4
    goto
    2283    // -> :loop

    //-------------------------------
    // Mouse: stop
    //-------------------------------
    // Mstop
    186    // :loop = 2294
    goto
    2294    // -> :loop

    //-------------------------------
    // Mouse: raise head
    //-------------------------------
    // Mraise
    188    // :loop = 2297
    goto
    2297    // -> :loop

    //-------------------------------
    // Mouse: leave
    //-------------------------------
    // Mleave
    act 0
    186 186 186
    188 188 188 188 188 188 188 188
    aboutface chx 8
    goto
    2283    // -> Mscurry1

    //-------------------------------
    // Mouse: climb
    //-------------------------------
    // Mclimb
    186
    goto
    2318    // -> Mclimb

    //-------------------------------

end
