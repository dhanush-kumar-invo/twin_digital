# Miata GLB asset audit

## Input and method

Audited `incoming/car/miata.glb` in place with `tools/miata_glb_audit.py`, a standard-library GLB v2 parser. The GLB was not edited, renamed, imported, or added to Git. The file size was checked before parsing and remained 19,516,884 bytes. The parser reads the GLB JSON/BIN chunks and counts triangles from primitive index/position accessor counts; the complete captured parser output is included below.

- File size: **19,516,884 bytes**
- GLB version: **2**
- Scene nodes: **526**
- Meshes: **249**
- Total triangles: **115,107**
- Materials: **87**
- Textures: **10**
- Embedded images: **10** (all ten image resources are referenced)
- Model node names: **all named** in the parsed scene tree; some intermediate nodes have generic names such as `Object_5`. All ten image resources themselves are unnamed in the GLB metadata.

## Requested component structure

Findings below describe the names and separation present in the GLB. Names alone do not certify functional identity or mechanical accuracy.

| Requested part | File finding |
|---|---|
| Each wheel | Four separate tire nodes are present: `tire`, `tire001`, `tire002`, `tire003`; rim and spoke meshes are also separate (`rim` through `rim003`, `spokes` through `spokes003`). There are no explicit wheel assembly nodes or front/rear/left/right labels, so wheel-corner mapping is not established by this audit. |
| Each door | Two distinct nodes: `leftdoor` and `rigthdoor` (the right-side spelling is misspelled in the source name). Each has its own door mesh; door-interior geometry is also nested under the door nodes. |
| Bonnet | Present as `hood`, with its own mesh. |
| Boot lid | Present as `trunk`, with its own mesh. |
| Engine and main parts | Engine-area geometry is split among named nodes, including `eng block`, `eng`, `enginebed`, `skrplugs`, `skrplugmain`, `inrtercoolr`, `intrcooler cap`, `intrcolr fan`, `pipe1`, `gears`, `timing belt`, `gearmch`, `oilcap`, and `coolndbox`. Several labels are abbreviated or misspelled. This audit cannot verify the exact functional identity or completeness of those parts from names alone. |
| Seats | Present as one `seats` node and one 3,376-triangle seat mesh; the two seats are not separately named in this tree and appear grouped together. |
| Dashboard | No node named `dashboard` or `dash`. Dashboard-related geometry is represented by separate parts, including `gaugeout`, `gaugeplastic`, `gaugescreen`, `radio`, `accontrols`, `acbutton`, and `acmain`. A dashboard parent/assembly is absent. |
| Steering wheel | Present as a distinct `steeringwheel` node and mesh (2,955 triangles). |

There are **no unnamed nodes** in the parsed scene tree and no single fused vehicle mesh: the vehicle is represented by many named mesh nodes. Some parts are grouped or named generically, and several major assemblies (wheel groups, seats as individual left/right units, dashboard) lack explicit assembly-level nodes. A GLB file alone does not establish whether the application exposes these nodes for hide/isolate interaction.

## Texture inspection: logos, badges, and text

The ten embedded PNG images were extracted to a temporary audit directory outside the repository and visually inspected; no extracted texture was added to the project. Text is visible in at least two textures:

- `image[6]` contains a license plate graphic with the characters `IBH 3250`, plus a `GB`/European-style strip.
- `image[8]` contains instrument dial numerals and small printed labels/marks.

No clearly identifiable Mazda wordmark or vehicle badge was observed in the inspected texture images. Some tiny instrument marks are too small to identify confidently. This inspection covers baked text/logos in the ten embedded images; it does not establish whether separate 3D geometry carries a badge or logo.

## Requirement verdicts (asset evidence only)

| Requirement | Verdict | Evidence and limit |
|---|---|---|
| REQ-016 — internal views | **Partial** | The GLB contains distinct hood/door nodes and named cabin and engine-area geometry, which gives the viewer separate scene nodes it could hide or reveal. The static file does not implement or demonstrate the viewer's hide-exterior/cutaway control, so the full requirement cannot pass from asset evidence alone. |
| REQ-017 — assembly isolation | **Partial** | Many named part meshes are separate, including doors, hood, trunk, engine-area parts, tires/rims/spokes, and steering wheel. Explicit wheel, dashboard, and two-seat assembly groupings are missing, and the GLB cannot prove the application can select, isolate, and restore assemblies. |
| REQ-018 — package completeness | **Fail for the supplied asset handoff** | `incoming/car` contains the GLB and `SOURCE.txt`, but no `components.json`. Therefore there is no data-entry set to compare against the 526 model nodes, and the required node/data bijection is not established. A future component data file could change this verdict after comparison. |

REQ-016 and REQ-017 are asset-structure assessments, not application-feature tests. The static GLB cannot prove runtime behavior. REQ-018 fails the current handoff gate because the required comparison data is absent; completeness of a future package cannot be determined here.

## Complete parser output

The following is the complete output of `py -3 tools/miata_glb_audit.py incoming/car/miata.glb`. It includes all 249 per-mesh triangle counts, the full 526-node hierarchy, and the material/texture/image summary:

```textFile: C:\dev\vehicle-twin\incoming\car\miata.glb
File size: 19516884 bytes
GLB version: 2
Materials: 87
Textures: 10
Images: 10
Meshes: 249
Nodes: 526
Total triangles: 115107

Mesh triangle counts:
  mesh[0] rigthdoor_Material #71_0: 387 triangles
  mesh[1] leather002_Material #168_0: 160 triangles
  mesh[2] leather001_Material #168_0: 308 triangles
  mesh[3] mirrorbox_Material #70_0: 426 triangles
  mesh[4] mirror_Material #76_0: 88 triangles
  mesh[5] sidright_Material #77_0: 104 triangles
  mesh[6] sidewin2_glass_0: 3 triangles
  mesh[7] winright_glass_0: 11 triangles
  mesh[8] indoor2_Material #169_0: 554 triangles
  mesh[9] piece003_Material #80_0: 452 triangles
  mesh[10] piece005_Material #80_0: 400 triangles
  mesh[11] piece004_Material #81_0: 232 triangles
  mesh[12] piece006_Material #82_0: 52 triangles
  mesh[13] piece2_Material #83_0: 1020 triangles
  mesh[14] pouch2_Material #84_0: 504 triangles
  mesh[15] speaker2_Material #85_0: 262 triangles
  mesh[16] leather003_Material #86_0: 104 triangles
  mesh[17] leather004_Material #87_0: 104 triangles
  mesh[18] hood_Material #71_0: 836 triangles
  mesh[19] popuplight_Material #71_0: 98 triangles
  mesh[20] flightin_Material #232_0: 778 triangles
  mesh[21] flight_glass_0: 134 triangles
  mesh[22] lightin_Material #231_0: 248 triangles
  mesh[23] fcheeck_glass_0: 52 triangles
  mesh[24] sidelight_Material #62_0: 92 triangles
  mesh[25] fcheeckin_Material #90_0: 208 triangles
  mesh[26] rearlight_glass_0: 108 triangles
  mesh[27] rearbumper_Material #71_0: 1008 triangles
  mesh[28] trunk_Material #71_0: 486 triangles
  mesh[29] americanjapaneserearpanel_Material #71_0: 474 triangles
  mesh[30] bwhlightamericanjapanese__0: 32 triangles
  mesh[31] Apillar_Material #71_0: 364 triangles
  mesh[32] rsidelight_Material #47_0: 80 triangles
  mesh[33] sidelight001_Material #63_0: 210 triangles
  mesh[34] tophood__0: 56 triangles
  mesh[35] insidebed_Material #170_0: 1982 triangles
  mesh[36] eng block_Material #229_0: 4563 triangles
  mesh[37] enginebed_Material #94_0: 1354 triangles
  mesh[38] octp_Material #95_0: 284 triangles
  mesh[39] skrplugs__0: 3808 triangles
  mesh[40] skrplugmain__0: 778 triangles
  mesh[41] rearlightIN_Material #42_0: 212 triangles
  mesh[42] inrtercoolr_Material #96_0: 883 triangles
  mesh[43] intrcooler cap_Material #97_0: 200 triangles
  mesh[44] intrcolr fan__0: 1148 triangles
  mesh[45] flaps__0: 204 triangles
  mesh[46] Cylinder001_Material #98_0: 1256 triangles
  mesh[47] pipe1_Material #99_0: 2346 triangles
  mesh[48] eng_Material #100_0: 84 triangles
  mesh[49] gears__0: 1920 triangles
  mesh[50] timing belt__0: 896 triangles
  mesh[51] gearmch__0: 568 triangles
  mesh[52] Box002_Material #101_0: 586 triangles
  mesh[53] Box003_Material #102_0: 154 triangles
  mesh[54] screw__0: 116 triangles
  mesh[55] Box004__0: 82 triangles
  mesh[56] Cylinder002_Material #103_0: 480 triangles
  mesh[57] blkprt__0: 10 triangles
  mesh[58] Line001__0: 284 triangles
  mesh[59] headlightwist_Material #104_0: 308 triangles
  mesh[60] capheadlighttwist_Material #105_0: 584 triangles
  mesh[61] brace__0: 624 triangles
  mesh[62] brace001_Material #235_0: 624 triangles
  mesh[63] Box005_Material #106_0: 140 triangles
  mesh[64] gearmch001__0: 568 triangles
  mesh[65] gears001__0: 1920 triangles
  mesh[66] timing belt001__0: 896 triangles
  mesh[67] Box006__0: 124 triangles
  mesh[68] sprklpug cable00__0: 2048 triangles
  mesh[69] sprklpug cable01__0: 1364 triangles
  mesh[70] sprklpug cable02__0: 980 triangles
  mesh[71] sprklpug cable03__0: 596 triangles
  mesh[72] brace002_Material #235_0: 624 triangles
  mesh[73] brace003_Material #235_0: 624 triangles
  mesh[74] plate_Material #107_0: 324 triangles
  mesh[75] seats_Material #170_0: 3376 triangles
  mesh[76] rearfender_Material #71_0: 1188 triangles
  mesh[77] frontbumper_Material #71_0: 1545 triangles
  mesh[78] f fender_Material #71_0: 1222 triangles
  mesh[79] tire_Material #113_0: 768 triangles
  mesh[80] rim_Material #230_0: 1596 triangles
  mesh[81] spokes_Material #230_0: 896 triangles
  mesh[82] sideskirt_Material #118_0: 156 triangles
  mesh[83] rim001_Material #230_0: 1596 triangles
  mesh[84] spokes001_Material #230_0: 896 triangles
  mesh[85] tire001_Material #113_0: 768 triangles
  mesh[86] rim002_Material #230_0: 1596 triangles
  mesh[87] rim003_Material #230_0: 1596 triangles
  mesh[88] spokes002_Material #230_0: 896 triangles
  mesh[89] spokes003_Material #230_0: 896 triangles
  mesh[90] tire002_Material #113_0: 768 triangles
  mesh[91] tire003_Material #113_0: 768 triangles
  mesh[92] Object001_Material #121_0: 286 triangles
  mesh[93] Box007_Material #122_0: 1648 triangles
  mesh[94] Tube003_Material #123_0: 668 triangles
  mesh[95] Cylinder003_Material #168_0: 824 triangles
  mesh[96] leftdoor_Material #71_0: 387 triangles
  mesh[97] speakr_Material #85_0: 262 triangles
  mesh[98] indoor1_Material #169_0: 554 triangles
  mesh[99] piece1_Material #83_0: 1020 triangles
  mesh[100] plsthandlein_Material #81_0: 232 triangles
  mesh[101] hdninsid_Material #80_0: 400 triangles
  mesh[102] inhandle_Material #80_0: 452 triangles
  mesh[103] redint_Material #82_0: 52 triangles
  mesh[104] pouch_Material #84_0: 504 triangles
  mesh[105] hndl_Material #168_0: 160 triangles
  mesh[106] handle_Material #168_0: 308 triangles
  mesh[107] sidewin1_glass_0: 3 triangles
  mesh[108] sidleft_Material #77_0: 104 triangles
  mesh[109] winleft_glass_0: 11 triangles
  mesh[110] mirrorl_Material #76_0: 88 triangles
  mesh[111] mirrhousingl_Material #70_0: 426 triangles
  mesh[112] Object003_Material #86_0: 104 triangles
  mesh[113] bolt1_Material #87_0: 104 triangles
  mesh[114] europeanrearpanel_Material #70_0: 540 triangles
  mesh[115] bwhlighteuropean_Material #228_0: 32 triangles
  mesh[116] Line002_Material #233_0: 316 triangles
  mesh[117] Plane008_Material #170_0: 1319 triangles
  mesh[118] insid001_Material #130_0: 934 triangles
  mesh[119] insid002_Material #132_0: 934 triangles
  mesh[120] insid003_Material #134_0: 934 triangles
  mesh[121] outsd003_Material #199_0: 1152 triangles
  mesh[122] insblk004_Material #173_0: 280 triangles
  mesh[123] insid004_Material #136_0: 934 triangles
  mesh[124] Box008_Material #171_0: 1680 triangles
  mesh[125] radio_Material #139_0: 82 triangles
  mesh[126] button__0: 428 triangles
  mesh[127] button001__0: 428 triangles
  mesh[128] gaugeout_Material #170_0: 828 triangles
  mesh[129] ingaugeglass_glass_0: 226 triangles
  mesh[130] gaugeplastic_Material #142_0: 1296 triangles
  mesh[131] gaugescreen__0: 22 triangles
  mesh[132] texture_Material #66_0: 22 triangles
  mesh[133] Cylinder004_Material #143_0: 140 triangles
  mesh[134] gaugscrew_Material #144_0: 368 triangles
  mesh[135] Cylinder005_Material #145_0: 140 triangles
  mesh[136] gaugscrew001_Material #146_0: 368 triangles
  mesh[137] Cylinder006_Material #147_0: 140 triangles
  mesh[138] gaugscrew002_Material #148_0: 368 triangles
  mesh[139] Cylinder007_Material #149_0: 140 triangles
  mesh[140] gaugscrew003__0: 368 triangles
  mesh[141] Cylinder008_Material #150_0: 140 triangles
  mesh[142] gaugscrew004_Material #151_0: 368 triangles
  mesh[143] gsug__0: 12 triangles
  mesh[144] gsug001__0: 12 triangles
  mesh[145] gsug002__0: 12 triangles
  mesh[146] gsug003__0: 12 triangles
  mesh[147] gsug004__0: 12 triangles
  mesh[148] Object004_Material #66_0: 22 triangles
  mesh[149] Object005_Material #66_0: 22 triangles
  mesh[150] Object006_Material #66_0: 22 triangles
  mesh[151] Object007_Material #66_0: 22 triangles
  mesh[152] slvring_Material #152_0: 576 triangles
  mesh[153] midsectioninside_Material #153_0: 1124 triangles
  mesh[154] scrn__0: 24 triangles
  mesh[155] Box011_Material #154_0: 376 triangles
  mesh[156] steeringwheel_Material #155_0: 2955 triangles
  mesh[157] insidebottns_Material #156_0: 320 triangles
  mesh[158] Cylinder012_Material #157_0: 476 triangles
  mesh[159] accontrols_Material #138_0: 221 triangles
  mesh[160] acbutton_Material #138_0: 690 triangles
  mesh[161] acmain_Material #138_0: 269 triangles
  mesh[162] button002__0: 476 triangles
  mesh[163] button003__0: 476 triangles
  mesh[164] button004__0: 476 triangles
  mesh[165] Line003_Material #158_0: 238 triangles
  mesh[166] radio001_Material #159_0: 270 triangles
  mesh[167] button005__0: 428 triangles
  mesh[168] button006__0: 428 triangles
  mesh[169] radiobttn_Material #156_0: 172 triangles
  mesh[170] radiobttn001_Material #156_0: 172 triangles
  mesh[171] radiobttn002_Material #156_0: 172 triangles
  mesh[172] radiobttn003_Material #156_0: 172 triangles
  mesh[173] radiobttn004_Material #156_0: 130 triangles
  mesh[174] radiobttn005_Material #156_0: 130 triangles
  mesh[175] radiobttn006_Material #156_0: 130 triangles
  mesh[176] radiobttn007_Material #156_0: 130 triangles
  mesh[177] radiobttn008_Material #156_0: 130 triangles
  mesh[178] radiobttn009_Material #156_0: 130 triangles
  mesh[179] radiobttn010_Material #156_0: 130 triangles
  mesh[180] radioscreen_Material #68_0: 6 triangles
  mesh[181] Line004_Material #160_0: 192 triangles
  mesh[182] handbrake_Material #161_0: 348 triangles
  mesh[183] leather_Material #162_0: 186 triangles
  mesh[184] Cylinder016_Material #163_0: 716 triangles
  mesh[185] pedals_Material #69_0: 190 triangles
  mesh[186] podl_Material #164_0: 156 triangles
  mesh[187] metalbox_Material #165_0: 208 triangles
  mesh[188] screws_Material #227_0: 116 triangles
  mesh[189] screw001_Material #227_0: 116 triangles
  mesh[190] screw002_Material #227_0: 116 triangles
  mesh[191] screw003_Material #227_0: 116 triangles
  mesh[192] screw004_Material #227_0: 116 triangles
  mesh[193] screw005_Material #227_0: 116 triangles
  mesh[194] screw006_Material #227_0: 116 triangles
  mesh[195] screw007_Material #227_0: 116 triangles
  mesh[196] screw008_Material #227_0: 116 triangles
  mesh[197] screw009_Material #227_0: 116 triangles
  mesh[198] screw010_Material #227_0: 116 triangles
  mesh[199] screw011_Material #227_0: 116 triangles
  mesh[200] screw012_Material #227_0: 116 triangles
  mesh[201] screw013_Material #227_0: 116 triangles
  mesh[202] screw014_Material #227_0: 116 triangles
  mesh[203] screw015_Material #227_0: 116 triangles
  mesh[204] screw016_Material #227_0: 116 triangles
  mesh[205] screw017_Material #227_0: 116 triangles
  mesh[206] screw018_Material #227_0: 116 triangles
  mesh[207] screw019_Material #227_0: 116 triangles
  mesh[208] screw020_Material #227_0: 116 triangles
  mesh[209] screw021_Material #227_0: 116 triangles
  mesh[210] screw022_Material #227_0: 116 triangles
  mesh[211] screw023_Material #227_0: 116 triangles
  mesh[212] screw024_Material #227_0: 116 triangles
  mesh[213] screw025_Material #227_0: 1624 triangles
  mesh[214] screw026_Material #227_0: 116 triangles
  mesh[215] screw027_Material #227_0: 116 triangles
  mesh[216] screw028_Material #227_0: 232 triangles
  mesh[217] screw029_Material #227_0: 232 triangles
  mesh[218] screw030_Material #227_0: 232 triangles
  mesh[219] screw031_Material #227_0: 116 triangles
  mesh[220] screw032_Material #227_0: 116 triangles
  mesh[221] screw033_Material #227_0: 116 triangles
  mesh[222] screw034_Material #227_0: 116 triangles
  mesh[223] screw035_Material #227_0: 116 triangles
  mesh[224] screw036_Material #227_0: 116 triangles
  mesh[225] screw037_Material #227_0: 116 triangles
  mesh[226] screw038_Material #227_0: 116 triangles
  mesh[227] screw039_Material #227_0: 116 triangles
  mesh[228] screw040_Material #227_0: 116 triangles
  mesh[229] screw041_Material #227_0: 116 triangles
  mesh[230] screw042_Material #227_0: 116 triangles
  mesh[231] screw043_Material #227_0: 116 triangles
  mesh[232] screw044_Material #227_0: 116 triangles
  mesh[233] screw045_Material #227_0: 116 triangles
  mesh[234] screw046_Material #227_0: 116 triangles
  mesh[235] screw047_Material #227_0: 116 triangles
  mesh[236] screw048_Material #227_0: 116 triangles
  mesh[237] screw049_Material #227_0: 116 triangles
  mesh[238] screw050_Material #227_0: 116 triangles
  mesh[239] screw051_Material #227_0: 116 triangles
  mesh[240] screw052_Material #227_0: 116 triangles
  mesh[241] screw053_Material #227_0: 116 triangles
  mesh[242] screw054_Material #227_0: 116 triangles
  mesh[243] trunkinside_Material #234_0: 398 triangles
  mesh[244] Cylinder017_Material #167_0: 1148 triangles
  mesh[245] cblwire_Material #235_0: 144 triangles
  mesh[246] oilcap__0: 168 triangles
  mesh[247] coolndbox__0: 208 triangles
  mesh[248] intrcooler cap001_Material #97_0: 202 triangles

Full node tree:
- node[0] Sketchfab_model; mesh=none
  - node[1] 48058871dae24957a559d7c0b8a52de6.fbx; mesh=none
    - node[2] Object_2; mesh=none
      - node[3] RootNode; mesh=none
        - node[4] rigthdoor; mesh=none
          - node[5] Object_5; mesh=none
            - node[6] rigthdoor_Material #71_0; mesh=mesh[0] (387 triangles)
          - node[7] leather002; mesh=none
            - node[8] leather002_Material #168_0; mesh=mesh[1] (160 triangles)
          - node[9] leather001; mesh=none
            - node[10] leather001_Material #168_0; mesh=mesh[2] (308 triangles)
          - node[11] mirrorbox; mesh=none
            - node[12] mirrorbox_Material #70_0; mesh=mesh[3] (426 triangles)
          - node[13] mirror; mesh=none
            - node[14] mirror_Material #76_0; mesh=mesh[4] (88 triangles)
          - node[15] sidright; mesh=none
            - node[16] sidright_Material #77_0; mesh=mesh[5] (104 triangles)
          - node[17] sidewin2; mesh=none
            - node[18] sidewin2_glass_0; mesh=mesh[6] (3 triangles)
          - node[19] winright; mesh=none
            - node[20] winright_glass_0; mesh=mesh[7] (11 triangles)
          - node[21] indoor2; mesh=none
            - node[22] indoor2_Material #169_0; mesh=mesh[8] (554 triangles)
          - node[23] piece003; mesh=none
            - node[24] piece003_Material #80_0; mesh=mesh[9] (452 triangles)
          - node[25] piece005; mesh=none
            - node[26] piece005_Material #80_0; mesh=mesh[10] (400 triangles)
          - node[27] piece004; mesh=none
            - node[28] piece004_Material #81_0; mesh=mesh[11] (232 triangles)
          - node[29] piece006; mesh=none
            - node[30] piece006_Material #82_0; mesh=mesh[12] (52 triangles)
          - node[31] piece2; mesh=none
            - node[32] piece2_Material #83_0; mesh=mesh[13] (1020 triangles)
          - node[33] pouch2; mesh=none
            - node[34] pouch2_Material #84_0; mesh=mesh[14] (504 triangles)
          - node[35] speaker2; mesh=none
            - node[36] speaker2_Material #85_0; mesh=mesh[15] (262 triangles)
          - node[37] leather003; mesh=none
            - node[38] leather003_Material #86_0; mesh=mesh[16] (104 triangles)
          - node[39] leather004; mesh=none
            - node[40] leather004_Material #87_0; mesh=mesh[17] (104 triangles)
        - node[41] hood; mesh=none
          - node[42] hood_Material #71_0; mesh=mesh[18] (836 triangles)
        - node[43] popuplight; mesh=none
          - node[44] Object_44; mesh=none
            - node[45] popuplight_Material #71_0; mesh=mesh[19] (98 triangles)
          - node[46] flightin; mesh=none
            - node[47] flightin_Material #232_0; mesh=mesh[20] (778 triangles)
          - node[48] flight; mesh=none
            - node[49] flight_glass_0; mesh=mesh[21] (134 triangles)
          - node[50] lightin; mesh=none
            - node[51] lightin_Material #231_0; mesh=mesh[22] (248 triangles)
        - node[52] fcheeck; mesh=none
          - node[53] fcheeck_glass_0; mesh=mesh[23] (52 triangles)
        - node[54] sidelight; mesh=none
          - node[55] sidelight_Material #62_0; mesh=mesh[24] (92 triangles)
        - node[56] fcheeckin; mesh=none
          - node[57] fcheeckin_Material #90_0; mesh=mesh[25] (208 triangles)
        - node[58] rearlight; mesh=none
          - node[59] rearlight_glass_0; mesh=mesh[26] (108 triangles)
        - node[60] rearbumper; mesh=none
          - node[61] rearbumper_Material #71_0; mesh=mesh[27] (1008 triangles)
        - node[62] trunk; mesh=none
          - node[63] Object_63; mesh=none
            - node[64] trunk_Material #71_0; mesh=mesh[28] (486 triangles)
        - node[65] americanjapaneserearpanel; mesh=none
          - node[66] americanjapaneserearpanel_Material #71_0; mesh=mesh[29] (474 triangles)
          - node[67] bwhlightamericanjapanese; mesh=none
            - node[68] bwhlightamericanjapanese__0; mesh=mesh[30] (32 triangles)
        - node[69] Apillar; mesh=none
          - node[70] Apillar_Material #71_0; mesh=mesh[31] (364 triangles)
        - node[71] rsidelight; mesh=none
          - node[72] rsidelight_Material #47_0; mesh=mesh[32] (80 triangles)
        - node[73] sidelight001; mesh=none
          - node[74] sidelight001_Material #63_0; mesh=mesh[33] (210 triangles)
        - node[75] tophood; mesh=none
          - node[76] tophood__0; mesh=mesh[34] (56 triangles)
        - node[77] insidebed; mesh=none
          - node[78] insidebed_Material #170_0; mesh=mesh[35] (1982 triangles)
        - node[79] eng block; mesh=none
          - node[80] eng block_Material #229_0; mesh=mesh[36] (4563 triangles)
        - node[81] enginebed; mesh=none
          - node[82] Object_82; mesh=none
            - node[83] enginebed_Material #94_0; mesh=mesh[37] (1354 triangles)
        - node[84] octp; mesh=none
          - node[85] octp_Material #95_0; mesh=mesh[38] (284 triangles)
        - node[86] skrplugs; mesh=none
          - node[87] skrplugs__0; mesh=mesh[39] (3808 triangles)
        - node[88] skrplugmain; mesh=none
          - node[89] skrplugmain__0; mesh=mesh[40] (778 triangles)
        - node[90] rearlightIN; mesh=none
          - node[91] rearlightIN_Material #42_0; mesh=mesh[41] (212 triangles)
        - node[92] inrtercoolr; mesh=none
          - node[93] inrtercoolr_Material #96_0; mesh=mesh[42] (883 triangles)
        - node[94] intrcooler cap; mesh=none
          - node[95] intrcooler cap_Material #97_0; mesh=mesh[43] (200 triangles)
        - node[96] intrcolr fan; mesh=none
          - node[97] intrcolr fan__0; mesh=mesh[44] (1148 triangles)
        - node[98] flaps; mesh=none
          - node[99] flaps__0; mesh=mesh[45] (204 triangles)
        - node[100] Cylinder001; mesh=none
          - node[101] Cylinder001_Material #98_0; mesh=mesh[46] (1256 triangles)
        - node[102] pipe1; mesh=none
          - node[103] pipe1_Material #99_0; mesh=mesh[47] (2346 triangles)
        - node[104] eng; mesh=none
          - node[105] eng_Material #100_0; mesh=mesh[48] (84 triangles)
        - node[106] gears; mesh=none
          - node[107] gears__0; mesh=mesh[49] (1920 triangles)
        - node[108] timing belt; mesh=none
          - node[109] timing belt__0; mesh=mesh[50] (896 triangles)
        - node[110] gearmch; mesh=none
          - node[111] gearmch__0; mesh=mesh[51] (568 triangles)
        - node[112] Box002; mesh=none
          - node[113] Box002_Material #101_0; mesh=mesh[52] (586 triangles)
        - node[114] Box003; mesh=none
          - node[115] Box003_Material #102_0; mesh=mesh[53] (154 triangles)
        - node[116] screw; mesh=none
          - node[117] screw__0; mesh=mesh[54] (116 triangles)
        - node[118] Box004; mesh=none
          - node[119] Box004__0; mesh=mesh[55] (82 triangles)
        - node[120] Cylinder002; mesh=none
          - node[121] Cylinder002_Material #103_0; mesh=mesh[56] (480 triangles)
        - node[122] blkprt; mesh=none
          - node[123] blkprt__0; mesh=mesh[57] (10 triangles)
        - node[124] Line001; mesh=none
          - node[125] Line001__0; mesh=mesh[58] (284 triangles)
        - node[126] headlightwist; mesh=none
          - node[127] headlightwist_Material #104_0; mesh=mesh[59] (308 triangles)
        - node[128] capheadlighttwist; mesh=none
          - node[129] capheadlighttwist_Material #105_0; mesh=mesh[60] (584 triangles)
        - node[130] brace; mesh=none
          - node[131] brace__0; mesh=mesh[61] (624 triangles)
        - node[132] brace001; mesh=none
          - node[133] brace001_Material #235_0; mesh=mesh[62] (624 triangles)
        - node[134] Box005; mesh=none
          - node[135] Box005_Material #106_0; mesh=mesh[63] (140 triangles)
        - node[136] gearmch001; mesh=none
          - node[137] gearmch001__0; mesh=mesh[64] (568 triangles)
        - node[138] gears001; mesh=none
          - node[139] gears001__0; mesh=mesh[65] (1920 triangles)
        - node[140] timing belt001; mesh=none
          - node[141] timing belt001__0; mesh=mesh[66] (896 triangles)
        - node[142] Box006; mesh=none
          - node[143] Box006__0; mesh=mesh[67] (124 triangles)
        - node[144] sprklpug cable00; mesh=none
          - node[145] sprklpug cable00__0; mesh=mesh[68] (2048 triangles)
        - node[146] sprklpug cable01; mesh=none
          - node[147] sprklpug cable01__0; mesh=mesh[69] (1364 triangles)
        - node[148] sprklpug cable02; mesh=none
          - node[149] sprklpug cable02__0; mesh=mesh[70] (980 triangles)
        - node[150] sprklpug cable03; mesh=none
          - node[151] sprklpug cable03__0; mesh=mesh[71] (596 triangles)
        - node[152] brace002; mesh=none
          - node[153] brace002_Material #235_0; mesh=mesh[72] (624 triangles)
        - node[154] brace003; mesh=none
          - node[155] brace003_Material #235_0; mesh=mesh[73] (624 triangles)
        - node[156] plate; mesh=none
          - node[157] plate_Material #107_0; mesh=mesh[74] (324 triangles)
        - node[158] seats; mesh=none
          - node[159] Object_159; mesh=none
            - node[160] seats_Material #170_0; mesh=mesh[75] (3376 triangles)
        - node[161] rearfender; mesh=none
          - node[162] rearfender_Material #71_0; mesh=mesh[76] (1188 triangles)
        - node[163] frontbumper; mesh=none
          - node[164] frontbumper_Material #71_0; mesh=mesh[77] (1545 triangles)
        - node[165] f fender; mesh=none
          - node[166] f fender_Material #71_0; mesh=mesh[78] (1222 triangles)
        - node[167] tire; mesh=none
          - node[168] tire_Material #113_0; mesh=mesh[79] (768 triangles)
        - node[169] rim; mesh=none
          - node[170] rim_Material #230_0; mesh=mesh[80] (1596 triangles)
        - node[171] spokes; mesh=none
          - node[172] spokes_Material #230_0; mesh=mesh[81] (896 triangles)
        - node[173] sideskirt; mesh=none
          - node[174] sideskirt_Material #118_0; mesh=mesh[82] (156 triangles)
        - node[175] rim001; mesh=none
          - node[176] rim001_Material #230_0; mesh=mesh[83] (1596 triangles)
        - node[177] spokes001; mesh=none
          - node[178] spokes001_Material #230_0; mesh=mesh[84] (896 triangles)
        - node[179] tire001; mesh=none
          - node[180] tire001_Material #113_0; mesh=mesh[85] (768 triangles)
        - node[181] rim002; mesh=none
          - node[182] rim002_Material #230_0; mesh=mesh[86] (1596 triangles)
        - node[183] rim003; mesh=none
          - node[184] rim003_Material #230_0; mesh=mesh[87] (1596 triangles)
        - node[185] spokes002; mesh=none
          - node[186] spokes002_Material #230_0; mesh=mesh[88] (896 triangles)
        - node[187] spokes003; mesh=none
          - node[188] spokes003_Material #230_0; mesh=mesh[89] (896 triangles)
        - node[189] tire002; mesh=none
          - node[190] tire002_Material #113_0; mesh=mesh[90] (768 triangles)
        - node[191] tire003; mesh=none
          - node[192] tire003_Material #113_0; mesh=mesh[91] (768 triangles)
        - node[193] Object001; mesh=none
          - node[194] Object001_Material #121_0; mesh=mesh[92] (286 triangles)
        - node[195] Box007; mesh=none
          - node[196] Box007_Material #122_0; mesh=mesh[93] (1648 triangles)
        - node[197] Tube003; mesh=none
          - node[198] Tube003_Material #123_0; mesh=mesh[94] (668 triangles)
        - node[199] Cylinder003; mesh=none
          - node[200] Cylinder003_Material #168_0; mesh=mesh[95] (824 triangles)
        - node[201] leftdoor; mesh=none
          - node[202] Object_202; mesh=none
            - node[203] leftdoor_Material #71_0; mesh=mesh[96] (387 triangles)
          - node[204] speakr; mesh=none
            - node[205] speakr_Material #85_0; mesh=mesh[97] (262 triangles)
          - node[206] indoor1; mesh=none
            - node[207] indoor1_Material #169_0; mesh=mesh[98] (554 triangles)
          - node[208] piece1; mesh=none
            - node[209] piece1_Material #83_0; mesh=mesh[99] (1020 triangles)
          - node[210] plsthandlein; mesh=none
            - node[211] plsthandlein_Material #81_0; mesh=mesh[100] (232 triangles)
          - node[212] hdninsid; mesh=none
            - node[213] hdninsid_Material #80_0; mesh=mesh[101] (400 triangles)
          - node[214] inhandle; mesh=none
            - node[215] inhandle_Material #80_0; mesh=mesh[102] (452 triangles)
          - node[216] redint; mesh=none
            - node[217] redint_Material #82_0; mesh=mesh[103] (52 triangles)
          - node[218] pouch; mesh=none
            - node[219] pouch_Material #84_0; mesh=mesh[104] (504 triangles)
          - node[220] hndl; mesh=none
            - node[221] hndl_Material #168_0; mesh=mesh[105] (160 triangles)
          - node[222] handle; mesh=none
            - node[223] handle_Material #168_0; mesh=mesh[106] (308 triangles)
          - node[224] sidewin1; mesh=none
            - node[225] sidewin1_glass_0; mesh=mesh[107] (3 triangles)
          - node[226] sidleft; mesh=none
            - node[227] sidleft_Material #77_0; mesh=mesh[108] (104 triangles)
          - node[228] winleft; mesh=none
            - node[229] winleft_glass_0; mesh=mesh[109] (11 triangles)
          - node[230] mirrorl; mesh=none
            - node[231] mirrorl_Material #76_0; mesh=mesh[110] (88 triangles)
          - node[232] mirrhousingl; mesh=none
            - node[233] mirrhousingl_Material #70_0; mesh=mesh[111] (426 triangles)
          - node[234] Object003; mesh=none
            - node[235] Object003_Material #86_0; mesh=mesh[112] (104 triangles)
          - node[236] bolt1; mesh=none
            - node[237] bolt1_Material #87_0; mesh=mesh[113] (104 triangles)
        - node[238] europeanrearpanel; mesh=none
          - node[239] europeanrearpanel_Material #70_0; mesh=mesh[114] (540 triangles)
          - node[240] bwhlighteuropean; mesh=none
            - node[241] bwhlighteuropean_Material #228_0; mesh=mesh[115] (32 triangles)
        - node[242] Line002; mesh=none
          - node[243] Line002_Material #233_0; mesh=mesh[116] (316 triangles)
        - node[244] Plane008; mesh=none
          - node[245] Plane008_Material #170_0; mesh=mesh[117] (1319 triangles)
        - node[246] insid001; mesh=none
          - node[247] insid001_Material #130_0; mesh=mesh[118] (934 triangles)
        - node[248] insid002; mesh=none
          - node[249] insid002_Material #132_0; mesh=mesh[119] (934 triangles)
        - node[250] insid003; mesh=none
          - node[251] insid003_Material #134_0; mesh=mesh[120] (934 triangles)
        - node[252] outsd003; mesh=none
          - node[253] outsd003_Material #199_0; mesh=mesh[121] (1152 triangles)
        - node[254] insblk004; mesh=none
          - node[255] insblk004_Material #173_0; mesh=mesh[122] (280 triangles)
        - node[256] insid004; mesh=none
          - node[257] insid004_Material #136_0; mesh=mesh[123] (934 triangles)
        - node[258] Box008; mesh=none
          - node[259] Box008_Material #171_0; mesh=mesh[124] (1680 triangles)
        - node[260] radio; mesh=none
          - node[261] radio_Material #139_0; mesh=mesh[125] (82 triangles)
        - node[262] button; mesh=none
          - node[263] button__0; mesh=mesh[126] (428 triangles)
        - node[264] button001; mesh=none
          - node[265] button001__0; mesh=mesh[127] (428 triangles)
        - node[266] gaugeout; mesh=none
          - node[267] gaugeout_Material #170_0; mesh=mesh[128] (828 triangles)
        - node[268] ingaugeglass; mesh=none
          - node[269] ingaugeglass_glass_0; mesh=mesh[129] (226 triangles)
        - node[270] gaugeplastic; mesh=none
          - node[271] gaugeplastic_Material #142_0; mesh=mesh[130] (1296 triangles)
        - node[272] gaugescreen; mesh=none
          - node[273] gaugescreen__0; mesh=mesh[131] (22 triangles)
        - node[274] texture; mesh=none
          - node[275] texture_Material #66_0; mesh=mesh[132] (22 triangles)
        - node[276] Cylinder004; mesh=none
          - node[277] Cylinder004_Material #143_0; mesh=mesh[133] (140 triangles)
        - node[278] gaugscrew; mesh=none
          - node[279] gaugscrew_Material #144_0; mesh=mesh[134] (368 triangles)
        - node[280] Cylinder005; mesh=none
          - node[281] Cylinder005_Material #145_0; mesh=mesh[135] (140 triangles)
        - node[282] gaugscrew001; mesh=none
          - node[283] gaugscrew001_Material #146_0; mesh=mesh[136] (368 triangles)
        - node[284] Cylinder006; mesh=none
          - node[285] Cylinder006_Material #147_0; mesh=mesh[137] (140 triangles)
        - node[286] gaugscrew002; mesh=none
          - node[287] gaugscrew002_Material #148_0; mesh=mesh[138] (368 triangles)
        - node[288] Cylinder007; mesh=none
          - node[289] Cylinder007_Material #149_0; mesh=mesh[139] (140 triangles)
        - node[290] gaugscrew003; mesh=none
          - node[291] gaugscrew003__0; mesh=mesh[140] (368 triangles)
        - node[292] Cylinder008; mesh=none
          - node[293] Cylinder008_Material #150_0; mesh=mesh[141] (140 triangles)
        - node[294] gaugscrew004; mesh=none
          - node[295] gaugscrew004_Material #151_0; mesh=mesh[142] (368 triangles)
        - node[296] gsug; mesh=none
          - node[297] Object_297; mesh=none
            - node[298] gsug__0; mesh=mesh[143] (12 triangles)
        - node[299] gsug001; mesh=none
          - node[300] Object_300; mesh=none
            - node[301] gsug001__0; mesh=mesh[144] (12 triangles)
        - node[302] gsug002; mesh=none
          - node[303] Object_303; mesh=none
            - node[304] gsug002__0; mesh=mesh[145] (12 triangles)
        - node[305] gsug003; mesh=none
          - node[306] Object_306; mesh=none
            - node[307] gsug003__0; mesh=mesh[146] (12 triangles)
        - node[308] gsug004; mesh=none
          - node[309] Object_309; mesh=none
            - node[310] gsug004__0; mesh=mesh[147] (12 triangles)
        - node[311] Object004; mesh=none
          - node[312] Object004_Material #66_0; mesh=mesh[148] (22 triangles)
        - node[313] Object005; mesh=none
          - node[314] Object005_Material #66_0; mesh=mesh[149] (22 triangles)
        - node[315] Object006; mesh=none
          - node[316] Object006_Material #66_0; mesh=mesh[150] (22 triangles)
        - node[317] Object007; mesh=none
          - node[318] Object007_Material #66_0; mesh=mesh[151] (22 triangles)
        - node[319] slvring; mesh=none
          - node[320] slvring_Material #152_0; mesh=mesh[152] (576 triangles)
        - node[321] midsectioninside; mesh=none
          - node[322] midsectioninside_Material #153_0; mesh=mesh[153] (1124 triangles)
        - node[323] scrn; mesh=none
          - node[324] scrn__0; mesh=mesh[154] (24 triangles)
        - node[325] Box011; mesh=none
          - node[326] Box011_Material #154_0; mesh=mesh[155] (376 triangles)
        - node[327] steeringwheel; mesh=none
          - node[328] steeringwheel_Material #155_0; mesh=mesh[156] (2955 triangles)
        - node[329] insidebottns; mesh=none
          - node[330] insidebottns_Material #156_0; mesh=mesh[157] (320 triangles)
        - node[331] Cylinder012; mesh=none
          - node[332] Cylinder012_Material #157_0; mesh=mesh[158] (476 triangles)
        - node[333] accontrols; mesh=none
          - node[334] accontrols_Material #138_0; mesh=mesh[159] (221 triangles)
        - node[335] acbutton; mesh=none
          - node[336] acbutton_Material #138_0; mesh=mesh[160] (690 triangles)
        - node[337] acmain; mesh=none
          - node[338] acmain_Material #138_0; mesh=mesh[161] (269 triangles)
        - node[339] button002; mesh=none
          - node[340] button002__0; mesh=mesh[162] (476 triangles)
        - node[341] button003; mesh=none
          - node[342] button003__0; mesh=mesh[163] (476 triangles)
        - node[343] button004; mesh=none
          - node[344] button004__0; mesh=mesh[164] (476 triangles)
        - node[345] Line003; mesh=none
          - node[346] Line003_Material #158_0; mesh=mesh[165] (238 triangles)
        - node[347] radio001; mesh=none
          - node[348] radio001_Material #159_0; mesh=mesh[166] (270 triangles)
        - node[349] button005; mesh=none
          - node[350] button005__0; mesh=mesh[167] (428 triangles)
        - node[351] button006; mesh=none
          - node[352] button006__0; mesh=mesh[168] (428 triangles)
        - node[353] radiobttn; mesh=none
          - node[354] Object_354; mesh=none
            - node[355] radiobttn_Material #156_0; mesh=mesh[169] (172 triangles)
        - node[356] radiobttn001; mesh=none
          - node[357] Object_357; mesh=none
            - node[358] radiobttn001_Material #156_0; mesh=mesh[170] (172 triangles)
        - node[359] radiobttn002; mesh=none
          - node[360] Object_360; mesh=none
            - node[361] radiobttn002_Material #156_0; mesh=mesh[171] (172 triangles)
        - node[362] radiobttn003; mesh=none
          - node[363] Object_363; mesh=none
            - node[364] radiobttn003_Material #156_0; mesh=mesh[172] (172 triangles)
        - node[365] radiobttn004; mesh=none
          - node[366] Object_366; mesh=none
            - node[367] radiobttn004_Material #156_0; mesh=mesh[173] (130 triangles)
        - node[368] radiobttn005; mesh=none
          - node[369] Object_369; mesh=none
            - node[370] radiobttn005_Material #156_0; mesh=mesh[174] (130 triangles)
        - node[371] radiobttn006; mesh=none
          - node[372] Object_372; mesh=none
            - node[373] radiobttn006_Material #156_0; mesh=mesh[175] (130 triangles)
        - node[374] radiobttn007; mesh=none
          - node[375] Object_375; mesh=none
            - node[376] radiobttn007_Material #156_0; mesh=mesh[176] (130 triangles)
        - node[377] radiobttn008; mesh=none
          - node[378] Object_378; mesh=none
            - node[379] radiobttn008_Material #156_0; mesh=mesh[177] (130 triangles)
        - node[380] radiobttn009; mesh=none
          - node[381] Object_381; mesh=none
            - node[382] radiobttn009_Material #156_0; mesh=mesh[178] (130 triangles)
        - node[383] radiobttn010; mesh=none
          - node[384] Object_384; mesh=none
            - node[385] radiobttn010_Material #156_0; mesh=mesh[179] (130 triangles)
        - node[386] radioscreen; mesh=none
          - node[387] radioscreen_Material #68_0; mesh=mesh[180] (6 triangles)
        - node[388] Line004; mesh=none
          - node[389] Object_389; mesh=none
            - node[390] Line004_Material #160_0; mesh=mesh[181] (192 triangles)
        - node[391] handbrake; mesh=none
          - node[392] Object_392; mesh=none
            - node[393] handbrake_Material #161_0; mesh=mesh[182] (348 triangles)
        - node[394] leather; mesh=none
          - node[395] leather_Material #162_0; mesh=mesh[183] (186 triangles)
        - node[396] Cylinder016; mesh=none
          - node[397] Cylinder016_Material #163_0; mesh=mesh[184] (716 triangles)
        - node[398] pedals; mesh=none
          - node[399] pedals_Material #69_0; mesh=mesh[185] (190 triangles)
        - node[400] podl; mesh=none
          - node[401] podl_Material #164_0; mesh=mesh[186] (156 triangles)
        - node[402] metalbox; mesh=none
          - node[403] metalbox_Material #165_0; mesh=mesh[187] (208 triangles)
        - node[404] screws; mesh=none
          - node[405] screws_Material #227_0; mesh=mesh[188] (116 triangles)
          - node[406] screw001; mesh=none
            - node[407] screw001_Material #227_0; mesh=mesh[189] (116 triangles)
          - node[408] screw002; mesh=none
            - node[409] screw002_Material #227_0; mesh=mesh[190] (116 triangles)
          - node[410] screw003; mesh=none
            - node[411] screw003_Material #227_0; mesh=mesh[191] (116 triangles)
          - node[412] screw004; mesh=none
            - node[413] screw004_Material #227_0; mesh=mesh[192] (116 triangles)
          - node[414] screw005; mesh=none
            - node[415] screw005_Material #227_0; mesh=mesh[193] (116 triangles)
          - node[416] screw006; mesh=none
            - node[417] screw006_Material #227_0; mesh=mesh[194] (116 triangles)
          - node[418] screw007; mesh=none
            - node[419] screw007_Material #227_0; mesh=mesh[195] (116 triangles)
          - node[420] screw008; mesh=none
            - node[421] screw008_Material #227_0; mesh=mesh[196] (116 triangles)
          - node[422] screw009; mesh=none
            - node[423] screw009_Material #227_0; mesh=mesh[197] (116 triangles)
          - node[424] screw010; mesh=none
            - node[425] screw010_Material #227_0; mesh=mesh[198] (116 triangles)
          - node[426] screw011; mesh=none
            - node[427] screw011_Material #227_0; mesh=mesh[199] (116 triangles)
          - node[428] screw012; mesh=none
            - node[429] screw012_Material #227_0; mesh=mesh[200] (116 triangles)
          - node[430] screw013; mesh=none
            - node[431] screw013_Material #227_0; mesh=mesh[201] (116 triangles)
          - node[432] screw014; mesh=none
            - node[433] screw014_Material #227_0; mesh=mesh[202] (116 triangles)
          - node[434] screw015; mesh=none
            - node[435] screw015_Material #227_0; mesh=mesh[203] (116 triangles)
          - node[436] screw016; mesh=none
            - node[437] screw016_Material #227_0; mesh=mesh[204] (116 triangles)
          - node[438] screw017; mesh=none
            - node[439] screw017_Material #227_0; mesh=mesh[205] (116 triangles)
          - node[440] screw018; mesh=none
            - node[441] screw018_Material #227_0; mesh=mesh[206] (116 triangles)
          - node[442] screw019; mesh=none
            - node[443] screw019_Material #227_0; mesh=mesh[207] (116 triangles)
          - node[444] screw020; mesh=none
            - node[445] screw020_Material #227_0; mesh=mesh[208] (116 triangles)
          - node[446] screw021; mesh=none
            - node[447] screw021_Material #227_0; mesh=mesh[209] (116 triangles)
          - node[448] screw022; mesh=none
            - node[449] screw022_Material #227_0; mesh=mesh[210] (116 triangles)
          - node[450] screw023; mesh=none
            - node[451] screw023_Material #227_0; mesh=mesh[211] (116 triangles)
          - node[452] screw024; mesh=none
            - node[453] screw024_Material #227_0; mesh=mesh[212] (116 triangles)
          - node[454] screw025; mesh=none
            - node[455] screw025_Material #227_0; mesh=mesh[213] (1624 triangles)
          - node[456] screw026; mesh=none
            - node[457] screw026_Material #227_0; mesh=mesh[214] (116 triangles)
          - node[458] screw027; mesh=none
            - node[459] screw027_Material #227_0; mesh=mesh[215] (116 triangles)
          - node[460] screw028; mesh=none
            - node[461] screw028_Material #227_0; mesh=mesh[216] (232 triangles)
          - node[462] screw029; mesh=none
            - node[463] screw029_Material #227_0; mesh=mesh[217] (232 triangles)
          - node[464] screw030; mesh=none
            - node[465] screw030_Material #227_0; mesh=mesh[218] (232 triangles)
          - node[466] screw031; mesh=none
            - node[467] screw031_Material #227_0; mesh=mesh[219] (116 triangles)
          - node[468] screw032; mesh=none
            - node[469] screw032_Material #227_0; mesh=mesh[220] (116 triangles)
          - node[470] screw033; mesh=none
            - node[471] screw033_Material #227_0; mesh=mesh[221] (116 triangles)
          - node[472] screw034; mesh=none
            - node[473] screw034_Material #227_0; mesh=mesh[222] (116 triangles)
          - node[474] screw035; mesh=none
            - node[475] screw035_Material #227_0; mesh=mesh[223] (116 triangles)
          - node[476] screw036; mesh=none
            - node[477] screw036_Material #227_0; mesh=mesh[224] (116 triangles)
          - node[478] screw037; mesh=none
            - node[479] screw037_Material #227_0; mesh=mesh[225] (116 triangles)
          - node[480] screw038; mesh=none
            - node[481] screw038_Material #227_0; mesh=mesh[226] (116 triangles)
          - node[482] screw039; mesh=none
            - node[483] screw039_Material #227_0; mesh=mesh[227] (116 triangles)
          - node[484] screw040; mesh=none
            - node[485] screw040_Material #227_0; mesh=mesh[228] (116 triangles)
          - node[486] screw041; mesh=none
            - node[487] screw041_Material #227_0; mesh=mesh[229] (116 triangles)
          - node[488] screw042; mesh=none
            - node[489] screw042_Material #227_0; mesh=mesh[230] (116 triangles)
          - node[490] screw043; mesh=none
            - node[491] screw043_Material #227_0; mesh=mesh[231] (116 triangles)
          - node[492] screw044; mesh=none
            - node[493] screw044_Material #227_0; mesh=mesh[232] (116 triangles)
          - node[494] screw045; mesh=none
            - node[495] screw045_Material #227_0; mesh=mesh[233] (116 triangles)
          - node[496] screw046; mesh=none
            - node[497] screw046_Material #227_0; mesh=mesh[234] (116 triangles)
          - node[498] screw047; mesh=none
            - node[499] screw047_Material #227_0; mesh=mesh[235] (116 triangles)
          - node[500] screw048; mesh=none
            - node[501] screw048_Material #227_0; mesh=mesh[236] (116 triangles)
          - node[502] screw049; mesh=none
            - node[503] screw049_Material #227_0; mesh=mesh[237] (116 triangles)
          - node[504] screw050; mesh=none
            - node[505] screw050_Material #227_0; mesh=mesh[238] (116 triangles)
          - node[506] screw051; mesh=none
            - node[507] screw051_Material #227_0; mesh=mesh[239] (116 triangles)
          - node[508] screw052; mesh=none
            - node[509] screw052_Material #227_0; mesh=mesh[240] (116 triangles)
          - node[510] screw053; mesh=none
            - node[511] screw053_Material #227_0; mesh=mesh[241] (116 triangles)
          - node[512] screw054; mesh=none
            - node[513] screw054_Material #227_0; mesh=mesh[242] (116 triangles)
        - node[514] trunkinside; mesh=none
          - node[515] trunkinside_Material #234_0; mesh=mesh[243] (398 triangles)
        - node[516] Cylinder017; mesh=none
          - node[517] Cylinder017_Material #167_0; mesh=mesh[244] (1148 triangles)
        - node[518] cblwire; mesh=none
          - node[519] cblwire_Material #235_0; mesh=mesh[245] (144 triangles)
        - node[520] oilcap; mesh=none
          - node[521] oilcap__0; mesh=mesh[246] (168 triangles)
        - node[522] coolndbox; mesh=none
          - node[523] coolndbox__0; mesh=mesh[247] (208 triangles)
        - node[524] intrcooler cap001; mesh=none
          - node[525] intrcooler cap001_Material #97_0; mesh=mesh[248] (202 triangles)

Texture/image resources:
  image[0] <unnamed>: embedded bufferView; referenced=True
  image[1] <unnamed>: embedded bufferView; referenced=True
  image[2] <unnamed>: embedded bufferView; referenced=True
  image[3] <unnamed>: embedded bufferView; referenced=True
  image[4] <unnamed>: embedded bufferView; referenced=True
  image[5] <unnamed>: embedded bufferView; referenced=True
  image[6] <unnamed>: embedded bufferView; referenced=True
  image[7] <unnamed>: embedded bufferView; referenced=True
  image[8] <unnamed>: embedded bufferView; referenced=True
  image[9] <unnamed>: embedded bufferView; referenced=True
```
