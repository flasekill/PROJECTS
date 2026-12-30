# File saved with Nlview 7.8.0 2024-04-26 e1825d835c VDI=44 GEI=38 GUI=JA:21.0 threadsafe
# 
# non-default properties - (restore without -noprops)
property -colorscheme classic
property attrcolor #000000
property attrfontsize 8
property autobundle 1
property backgroundcolor #ffffff
property boxcolor0 #000000
property boxcolor1 #000000
property boxcolor2 #000000
property boxinstcolor #000000
property boxpincolor #000000
property buscolor #008000
property closeenough 5
property createnetattrdsp 2048
property decorate 1
property elidetext 40
property fillcolor1 #ffffcc
property fillcolor2 #dfebf8
property fillcolor3 #f0f0f0
property gatecellname 2
property instattrmax 30
property instdrag 15
property instorder 1
property marksize 12
property maxfontsize 15
property maxzoom 6.25
property netcolor #19b400
property objecthighlight0 #ff00ff
property objecthighlight1 #ffff00
property objecthighlight2 #00ff00
property objecthighlight3 #0095ff
property objecthighlight4 #8000ff
property objecthighlight5 #ffc800
property objecthighlight7 #00ffff
property objecthighlight8 #ff00ff
property objecthighlight9 #ccccff
property objecthighlight10 #0ead00
property objecthighlight11 #cefc00
property objecthighlight12 #9e2dbe
property objecthighlight13 #ba6a29
property objecthighlight14 #fc0188
property objecthighlight15 #02f990
property objecthighlight16 #f1b0fb
property objecthighlight17 #fec004
property objecthighlight18 #149bff
property objecthighlight19 #0000ff
property overlaycolor #19b400
property pbuscolor #000000
property pbusnamecolor #000000
property pinattrmax 20
property pinorder 2
property pinpermute 0
property portcolor #000000
property portnamecolor #000000
property ripindexfontsize 4
property rippercolor #000000
property rubberbandcolor #000000
property rubberbandfontsize 15
property selectattr 0
property selectionappearance 2
property selectioncolor #0000ff
property sheetheight 44
property sheetwidth 68
property showmarks 1
property shownetname 0
property showpagenumbers 1
property showripindex 1
property timelimit 1
#
module new rv32i_alu work:rv32i_alu:NOFILE -nosplit
load symbol RTL_INV work INV pinBus I0 input [31:0] pinBus O output [31:0] fillcolor 1
load symbol RTL_MUX0 work MUX pin S input.bot pinBus I0 input.left [31:0] pinBus I1 input.left [31:0] pinBus O output.right [31:0] fillcolor 1
load symbol RTL_ADD0 work RTL(+) pinBus I0 input.left [32:0] pinBus I1 input.left [32:0] pinBus O output.right [32:0] fillcolor 1
load symbol RTL_OR1 work OR pin I0 input pin I1 input pin O output fillcolor 1
load symbol RTL_EQ work RTL(=) pin O output.right pinBus I0 input.left [3:0] pinBus I1 input.left [3:0] fillcolor 1
load symbol RTL_XOR2 work XOR pinBus I0 input [31:0] pinBus I1 input [31:0] pinBus O output [31:0] fillcolor 1
load symbol RTL_OR work OR pinBus I0 input [31:0] pinBus I1 input [31:0] pinBus O output [31:0] fillcolor 1
load symbol RTL_AND work AND pinBus I0 input [31:0] pinBus I1 input [31:0] pinBus O output [31:0] fillcolor 1
load symbol RTL_LSHIFT work RTL(<<) pin I2 input.left pinBus I0 input.left [31:0] pinBus I1 input.left [4:0] pinBus O output.right [31:0] fillcolor 1
load symbol RTL_RSHIFT work RTL(>>) pin I2 input.left pinBus I0 input.left [31:0] pinBus I1 input.left [4:0] pinBus O output.right [31:0] fillcolor 1
load symbol RTL_ARSHIFT work RTL(>>>) pin I2 input.left pinBus I0 input.left [31:0] pinBus I1 input.left [4:0] pinBus O output.right [31:0] fillcolor 1
load symbol RTL_MUX work MUX pinBus I0 input.left [31:0] pinBus I1 input.left [31:0] pinBus I2 input.left [31:0] pinBus I3 input.left [31:0] pinBus I4 input.left [31:0] pinBus I5 input.left [31:0] pinBus I6 input.left [31:0] pinBus I7 input.left [31:0] pinBus I8 input.left [31:0] pinBus I9 input.left [31:0] pinBus O output.right [31:0] pinBus S input.bot [3:0] fillcolor 1
load symbol RTL_XOR0 work XOR pin I0 input pin I1 input pin O output fillcolor 1
load symbol RTL_INV0 work INV pin I0 input pin O output fillcolor 1
load symbol RTL_AND0 work AND pin I0 input pin I1 input pin O output fillcolor 1
load portBus a input [31:0] -attr @name a[31:0] -pg 1 -lvl 0 -x 0 -y 360
load portBus alu_op input [3:0] -attr @name alu_op[3:0] -pg 1 -lvl 0 -x 0 -y 390
load portBus b input [31:0] -attr @name b[31:0] -pg 1 -lvl 0 -x 0 -y 220
load portBus result output [31:0] -attr @name result[31:0] -pg 1 -lvl 11 -x 2600 -y 320
load inst add_b0_i RTL_INV work -attr @cell(#000000) RTL_INV -pinBusAttr I0 @name I0[31:0] -pinBusAttr O @name O[31:0] -pg 1 -lvl 3 -x 700 -y 190
load inst add_b_i RTL_MUX0 work -attr @cell(#000000) RTL_MUX -pinBusAttr I0 @name I0[31:0] -pinBusAttr I0 @attr S=1'b1 -pinBusAttr I1 @name I1[31:0] -pinBusAttr I1 @attr S=default -pinBusAttr O @name O[31:0] -pg 1 -lvl 4 -x 940 -y 200
load inst add_full0_i RTL_ADD0 work -attr @cell(#000000) RTL_ADD -pinBusAttr I0 @name I0[32:0] -pinBusAttr I1 @name I1[32:0] -pinBusAttr O @name O[32:0] -pg 1 -lvl 5 -x 1180 -y 310
load inst add_full_i RTL_ADD0 work -attr @cell(#000000) RTL_ADD -pinBusAttr I0 @name I0[32:0] -pinBusAttr I1 @name I1[32:0] -pinBusAttr O @name O[32:0] -pg 1 -lvl 6 -x 1420 -y 250
load inst is_sub0_i RTL_OR1 work -attr @cell(#000000) RTL_OR -pg 1 -lvl 2 -x 470 -y 140
load inst is_sub0_i__0 RTL_EQ work -attr @cell(#000000) RTL_EQ -pinBusAttr I0 @name I0[3:0] -pinBusAttr I1 @name I1[3:0] -pinBusAttr I1 @attr V=B\"0011\" -pg 1 -lvl 2 -x 470 -y 290
load inst is_sub1_i RTL_EQ work -attr @cell(#000000) RTL_EQ -pinBusAttr I0 @name I0[3:0] -pinBusAttr I1 @name I1[3:0] -pinBusAttr I1 @attr V=B\"1000\" -pg 1 -lvl 1 -x 190 -y 60
load inst is_sub1_i__0 RTL_EQ work -attr @cell(#000000) RTL_EQ -pinBusAttr I0 @name I0[3:0] -pinBusAttr I1 @name I1[3:0] -pinBusAttr I1 @attr V=B\"0010\" -pg 1 -lvl 1 -x 190 -y 150
load inst is_sub_i RTL_OR1 work -attr @cell(#000000) RTL_OR -pg 1 -lvl 3 -x 700 -y 280
load inst result0_i RTL_XOR2 work -attr @cell(#000000) RTL_XOR -pinBusAttr I0 @name I0[31:0] -pinBusAttr I1 @name I1[31:0] -pinBusAttr O @name O[31:0] -pg 1 -lvl 9 -x 2030 -y 280
load inst result0_i__0 RTL_OR work -attr @cell(#000000) RTL_OR -pinBusAttr I0 @name I0[31:0] -pinBusAttr I1 @name I1[31:0] -pinBusAttr O @name O[31:0] -pg 1 -lvl 9 -x 2030 -y 350
load inst result0_i__1 RTL_AND work -attr @cell(#000000) RTL_AND -pinBusAttr I0 @name I0[31:0] -pinBusAttr I1 @name I1[31:0] -pinBusAttr O @name O[31:0] -pg 1 -lvl 9 -x 2030 -y 450
load inst result0_i__2 RTL_LSHIFT work -attr @cell(#000000) RTL_LSHIFT -pinBusAttr I0 @name I0[31:0] -pinBusAttr I1 @name I1[4:0] -pinBusAttr O @name O[31:0] -pg 1 -lvl 9 -x 2030 -y 550
load inst result0_i__3 RTL_RSHIFT work -attr @cell(#000000) RTL_RSHIFT -pinBusAttr I0 @name I0[31:0] -pinBusAttr I1 @name I1[4:0] -pinBusAttr O @name O[31:0] -pg 1 -lvl 9 -x 2030 -y 640
load inst result0_i__4 RTL_ARSHIFT work -attr @cell(#000000) RTL_ARSHIFT -pinBusAttr I0 @name I0[31:0] -pinBusAttr I1 @name I1[4:0] -pinBusAttr O @name O[31:0] -pg 1 -lvl 9 -x 2030 -y 760
load inst result_i RTL_MUX work -attr @cell(#000000) RTL_MUX -pinBusAttr I0 @name I0[31:0] -pinBusAttr I0 @attr S=4'b0000;4'b1000 -pinBusAttr I1 @name I1[31:0] -pinBusAttr I1 @attr S=4'b0010 -pinBusAttr I2 @name I2[31:0] -pinBusAttr I2 @attr S=4'b0011 -pinBusAttr I3 @name I3[31:0] -pinBusAttr I3 @attr S=4'b0100 -pinBusAttr I4 @name I4[31:0] -pinBusAttr I4 @attr S=4'b0110 -pinBusAttr I5 @name I5[31:0] -pinBusAttr I5 @attr S=4'b0111 -pinBusAttr I6 @name I6[31:0] -pinBusAttr I6 @attr S=4'b0001 -pinBusAttr I7 @name I7[31:0] -pinBusAttr I7 @attr S=4'b0101 -pinBusAttr I8 @name I8[31:0] -pinBusAttr I8 @attr S=4'b1101 -pinBusAttr I9 @name I9[31:0] -pinBusAttr I9 @attr S=4'b1111 -pinBusAttr O @name O[31:0] -pinBusAttr S @name S[3:0] -pg 1 -lvl 10 -x 2480 -y 320
load inst slt_res_i RTL_XOR0 work -attr @cell(#000000) RTL_XOR -pg 1 -lvl 9 -x 2030 -y 180
load inst sltu_res_i RTL_INV0 work -attr @cell(#000000) RTL_INV -pg 1 -lvl 9 -x 2030 -y 110
load inst sub_ovf0_i RTL_XOR0 work -attr @cell(#000000) RTL_XOR -pg 1 -lvl 7 -x 1630 -y 130
load inst sub_ovf0_i__0 RTL_XOR0 work -attr @cell(#000000) RTL_XOR -pg 1 -lvl 7 -x 1630 -y 200
load inst sub_ovf_i RTL_AND0 work -attr @cell(#000000) RTL_AND -pg 1 -lvl 8 -x 1810 -y 190
load net <const0> -ground -pin add_full0_i I0[32] -pin add_full0_i I1[32] -pin add_full_i I1[32] -pin add_full_i I1[31] -pin add_full_i I1[30] -pin add_full_i I1[29] -pin add_full_i I1[28] -pin add_full_i I1[27] -pin add_full_i I1[26] -pin add_full_i I1[25] -pin add_full_i I1[24] -pin add_full_i I1[23] -pin add_full_i I1[22] -pin add_full_i I1[21] -pin add_full_i I1[20] -pin add_full_i I1[19] -pin add_full_i I1[18] -pin add_full_i I1[17] -pin add_full_i I1[16] -pin add_full_i I1[15] -pin add_full_i I1[14] -pin add_full_i I1[13] -pin add_full_i I1[12] -pin add_full_i I1[11] -pin add_full_i I1[10] -pin add_full_i I1[9] -pin add_full_i I1[8] -pin add_full_i I1[7] -pin add_full_i I1[6] -pin add_full_i I1[5] -pin add_full_i I1[4] -pin add_full_i I1[3] -pin add_full_i I1[2] -pin add_full_i I1[1] -pin is_sub0_i__0 I1[3] -pin is_sub0_i__0 I1[2] -pin is_sub1_i I1[2] -pin is_sub1_i I1[1] -pin is_sub1_i I1[0] -pin is_sub1_i__0 I1[3] -pin is_sub1_i__0 I1[2] -pin is_sub1_i__0 I1[0] -pin result_i I1[31] -pin result_i I1[30] -pin result_i I1[29] -pin result_i I1[28] -pin result_i I1[27] -pin result_i I1[26] -pin result_i I1[25] -pin result_i I1[24] -pin result_i I1[23] -pin result_i I1[22] -pin result_i I1[21] -pin result_i I1[20] -pin result_i I1[19] -pin result_i I1[18] -pin result_i I1[17] -pin result_i I1[16] -pin result_i I1[15] -pin result_i I1[14] -pin result_i I1[13] -pin result_i I1[12] -pin result_i I1[11] -pin result_i I1[10] -pin result_i I1[9] -pin result_i I1[8] -pin result_i I1[7] -pin result_i I1[6] -pin result_i I1[5] -pin result_i I1[4] -pin result_i I1[3] -pin result_i I1[2] -pin result_i I1[1] -pin result_i I2[31] -pin result_i I2[30] -pin result_i I2[29] -pin result_i I2[28] -pin result_i I2[27] -pin result_i I2[26] -pin result_i I2[25] -pin result_i I2[24] -pin result_i I2[23] -pin result_i I2[22] -pin result_i I2[21] -pin result_i I2[20] -pin result_i I2[19] -pin result_i I2[18] -pin result_i I2[17] -pin result_i I2[16] -pin result_i I2[15] -pin result_i I2[14] -pin result_i I2[13] -pin result_i I2[12] -pin result_i I2[11] -pin result_i I2[10] -pin result_i I2[9] -pin result_i I2[8] -pin result_i I2[7] -pin result_i I2[6] -pin result_i I2[5] -pin result_i I2[4] -pin result_i I2[3] -pin result_i I2[2] -pin result_i I2[1]
load net <const1> -power -pin is_sub0_i__0 I1[1] -pin is_sub0_i__0 I1[0] -pin is_sub1_i I1[3] -pin is_sub1_i__0 I1[1] -pin result0_i__2 I2 -pin result0_i__3 I2 -pin result0_i__4 I2
load net a[0] -attr @rip(#000000) a[0] -port a[0] -pin add_full0_i I0[0] -pin result0_i I0[0] -pin result0_i__0 I0[0] -pin result0_i__1 I0[0] -pin result0_i__2 I0[0] -pin result0_i__3 I0[0] -pin result0_i__4 I0[0]
load net a[10] -attr @rip(#000000) a[10] -port a[10] -pin add_full0_i I0[10] -pin result0_i I0[10] -pin result0_i__0 I0[10] -pin result0_i__1 I0[10] -pin result0_i__2 I0[10] -pin result0_i__3 I0[10] -pin result0_i__4 I0[10]
load net a[11] -attr @rip(#000000) a[11] -port a[11] -pin add_full0_i I0[11] -pin result0_i I0[11] -pin result0_i__0 I0[11] -pin result0_i__1 I0[11] -pin result0_i__2 I0[11] -pin result0_i__3 I0[11] -pin result0_i__4 I0[11]
load net a[12] -attr @rip(#000000) a[12] -port a[12] -pin add_full0_i I0[12] -pin result0_i I0[12] -pin result0_i__0 I0[12] -pin result0_i__1 I0[12] -pin result0_i__2 I0[12] -pin result0_i__3 I0[12] -pin result0_i__4 I0[12]
load net a[13] -attr @rip(#000000) a[13] -port a[13] -pin add_full0_i I0[13] -pin result0_i I0[13] -pin result0_i__0 I0[13] -pin result0_i__1 I0[13] -pin result0_i__2 I0[13] -pin result0_i__3 I0[13] -pin result0_i__4 I0[13]
load net a[14] -attr @rip(#000000) a[14] -port a[14] -pin add_full0_i I0[14] -pin result0_i I0[14] -pin result0_i__0 I0[14] -pin result0_i__1 I0[14] -pin result0_i__2 I0[14] -pin result0_i__3 I0[14] -pin result0_i__4 I0[14]
load net a[15] -attr @rip(#000000) a[15] -port a[15] -pin add_full0_i I0[15] -pin result0_i I0[15] -pin result0_i__0 I0[15] -pin result0_i__1 I0[15] -pin result0_i__2 I0[15] -pin result0_i__3 I0[15] -pin result0_i__4 I0[15]
load net a[16] -attr @rip(#000000) a[16] -port a[16] -pin add_full0_i I0[16] -pin result0_i I0[16] -pin result0_i__0 I0[16] -pin result0_i__1 I0[16] -pin result0_i__2 I0[16] -pin result0_i__3 I0[16] -pin result0_i__4 I0[16]
load net a[17] -attr @rip(#000000) a[17] -port a[17] -pin add_full0_i I0[17] -pin result0_i I0[17] -pin result0_i__0 I0[17] -pin result0_i__1 I0[17] -pin result0_i__2 I0[17] -pin result0_i__3 I0[17] -pin result0_i__4 I0[17]
load net a[18] -attr @rip(#000000) a[18] -port a[18] -pin add_full0_i I0[18] -pin result0_i I0[18] -pin result0_i__0 I0[18] -pin result0_i__1 I0[18] -pin result0_i__2 I0[18] -pin result0_i__3 I0[18] -pin result0_i__4 I0[18]
load net a[19] -attr @rip(#000000) a[19] -port a[19] -pin add_full0_i I0[19] -pin result0_i I0[19] -pin result0_i__0 I0[19] -pin result0_i__1 I0[19] -pin result0_i__2 I0[19] -pin result0_i__3 I0[19] -pin result0_i__4 I0[19]
load net a[1] -attr @rip(#000000) a[1] -port a[1] -pin add_full0_i I0[1] -pin result0_i I0[1] -pin result0_i__0 I0[1] -pin result0_i__1 I0[1] -pin result0_i__2 I0[1] -pin result0_i__3 I0[1] -pin result0_i__4 I0[1]
load net a[20] -attr @rip(#000000) a[20] -port a[20] -pin add_full0_i I0[20] -pin result0_i I0[20] -pin result0_i__0 I0[20] -pin result0_i__1 I0[20] -pin result0_i__2 I0[20] -pin result0_i__3 I0[20] -pin result0_i__4 I0[20]
load net a[21] -attr @rip(#000000) a[21] -port a[21] -pin add_full0_i I0[21] -pin result0_i I0[21] -pin result0_i__0 I0[21] -pin result0_i__1 I0[21] -pin result0_i__2 I0[21] -pin result0_i__3 I0[21] -pin result0_i__4 I0[21]
load net a[22] -attr @rip(#000000) a[22] -port a[22] -pin add_full0_i I0[22] -pin result0_i I0[22] -pin result0_i__0 I0[22] -pin result0_i__1 I0[22] -pin result0_i__2 I0[22] -pin result0_i__3 I0[22] -pin result0_i__4 I0[22]
load net a[23] -attr @rip(#000000) a[23] -port a[23] -pin add_full0_i I0[23] -pin result0_i I0[23] -pin result0_i__0 I0[23] -pin result0_i__1 I0[23] -pin result0_i__2 I0[23] -pin result0_i__3 I0[23] -pin result0_i__4 I0[23]
load net a[24] -attr @rip(#000000) a[24] -port a[24] -pin add_full0_i I0[24] -pin result0_i I0[24] -pin result0_i__0 I0[24] -pin result0_i__1 I0[24] -pin result0_i__2 I0[24] -pin result0_i__3 I0[24] -pin result0_i__4 I0[24]
load net a[25] -attr @rip(#000000) a[25] -port a[25] -pin add_full0_i I0[25] -pin result0_i I0[25] -pin result0_i__0 I0[25] -pin result0_i__1 I0[25] -pin result0_i__2 I0[25] -pin result0_i__3 I0[25] -pin result0_i__4 I0[25]
load net a[26] -attr @rip(#000000) a[26] -port a[26] -pin add_full0_i I0[26] -pin result0_i I0[26] -pin result0_i__0 I0[26] -pin result0_i__1 I0[26] -pin result0_i__2 I0[26] -pin result0_i__3 I0[26] -pin result0_i__4 I0[26]
load net a[27] -attr @rip(#000000) a[27] -port a[27] -pin add_full0_i I0[27] -pin result0_i I0[27] -pin result0_i__0 I0[27] -pin result0_i__1 I0[27] -pin result0_i__2 I0[27] -pin result0_i__3 I0[27] -pin result0_i__4 I0[27]
load net a[28] -attr @rip(#000000) a[28] -port a[28] -pin add_full0_i I0[28] -pin result0_i I0[28] -pin result0_i__0 I0[28] -pin result0_i__1 I0[28] -pin result0_i__2 I0[28] -pin result0_i__3 I0[28] -pin result0_i__4 I0[28]
load net a[29] -attr @rip(#000000) a[29] -port a[29] -pin add_full0_i I0[29] -pin result0_i I0[29] -pin result0_i__0 I0[29] -pin result0_i__1 I0[29] -pin result0_i__2 I0[29] -pin result0_i__3 I0[29] -pin result0_i__4 I0[29]
load net a[2] -attr @rip(#000000) a[2] -port a[2] -pin add_full0_i I0[2] -pin result0_i I0[2] -pin result0_i__0 I0[2] -pin result0_i__1 I0[2] -pin result0_i__2 I0[2] -pin result0_i__3 I0[2] -pin result0_i__4 I0[2]
load net a[30] -attr @rip(#000000) a[30] -port a[30] -pin add_full0_i I0[30] -pin result0_i I0[30] -pin result0_i__0 I0[30] -pin result0_i__1 I0[30] -pin result0_i__2 I0[30] -pin result0_i__3 I0[30] -pin result0_i__4 I0[30]
load net a[31] -attr @rip(#000000) a[31] -port a[31] -pin add_full0_i I0[31] -pin result0_i I0[31] -pin result0_i__0 I0[31] -pin result0_i__1 I0[31] -pin result0_i__2 I0[31] -pin result0_i__3 I0[31] -pin result0_i__4 I0[31] -pin sub_ovf0_i I0 -pin sub_ovf0_i__0 I0
load net a[3] -attr @rip(#000000) a[3] -port a[3] -pin add_full0_i I0[3] -pin result0_i I0[3] -pin result0_i__0 I0[3] -pin result0_i__1 I0[3] -pin result0_i__2 I0[3] -pin result0_i__3 I0[3] -pin result0_i__4 I0[3]
load net a[4] -attr @rip(#000000) a[4] -port a[4] -pin add_full0_i I0[4] -pin result0_i I0[4] -pin result0_i__0 I0[4] -pin result0_i__1 I0[4] -pin result0_i__2 I0[4] -pin result0_i__3 I0[4] -pin result0_i__4 I0[4]
load net a[5] -attr @rip(#000000) a[5] -port a[5] -pin add_full0_i I0[5] -pin result0_i I0[5] -pin result0_i__0 I0[5] -pin result0_i__1 I0[5] -pin result0_i__2 I0[5] -pin result0_i__3 I0[5] -pin result0_i__4 I0[5]
load net a[6] -attr @rip(#000000) a[6] -port a[6] -pin add_full0_i I0[6] -pin result0_i I0[6] -pin result0_i__0 I0[6] -pin result0_i__1 I0[6] -pin result0_i__2 I0[6] -pin result0_i__3 I0[6] -pin result0_i__4 I0[6]
load net a[7] -attr @rip(#000000) a[7] -port a[7] -pin add_full0_i I0[7] -pin result0_i I0[7] -pin result0_i__0 I0[7] -pin result0_i__1 I0[7] -pin result0_i__2 I0[7] -pin result0_i__3 I0[7] -pin result0_i__4 I0[7]
load net a[8] -attr @rip(#000000) a[8] -port a[8] -pin add_full0_i I0[8] -pin result0_i I0[8] -pin result0_i__0 I0[8] -pin result0_i__1 I0[8] -pin result0_i__2 I0[8] -pin result0_i__3 I0[8] -pin result0_i__4 I0[8]
load net a[9] -attr @rip(#000000) a[9] -port a[9] -pin add_full0_i I0[9] -pin result0_i I0[9] -pin result0_i__0 I0[9] -pin result0_i__1 I0[9] -pin result0_i__2 I0[9] -pin result0_i__3 I0[9] -pin result0_i__4 I0[9]
load net add_b0_i_n_0 -attr @rip(#000000) O[31] -pin add_b0_i O[31] -pin add_b_i I0[31]
load net add_b0_i_n_1 -attr @rip(#000000) O[30] -pin add_b0_i O[30] -pin add_b_i I0[30]
load net add_b0_i_n_10 -attr @rip(#000000) O[21] -pin add_b0_i O[21] -pin add_b_i I0[21]
load net add_b0_i_n_11 -attr @rip(#000000) O[20] -pin add_b0_i O[20] -pin add_b_i I0[20]
load net add_b0_i_n_12 -attr @rip(#000000) O[19] -pin add_b0_i O[19] -pin add_b_i I0[19]
load net add_b0_i_n_13 -attr @rip(#000000) O[18] -pin add_b0_i O[18] -pin add_b_i I0[18]
load net add_b0_i_n_14 -attr @rip(#000000) O[17] -pin add_b0_i O[17] -pin add_b_i I0[17]
load net add_b0_i_n_15 -attr @rip(#000000) O[16] -pin add_b0_i O[16] -pin add_b_i I0[16]
load net add_b0_i_n_16 -attr @rip(#000000) O[15] -pin add_b0_i O[15] -pin add_b_i I0[15]
load net add_b0_i_n_17 -attr @rip(#000000) O[14] -pin add_b0_i O[14] -pin add_b_i I0[14]
load net add_b0_i_n_18 -attr @rip(#000000) O[13] -pin add_b0_i O[13] -pin add_b_i I0[13]
load net add_b0_i_n_19 -attr @rip(#000000) O[12] -pin add_b0_i O[12] -pin add_b_i I0[12]
load net add_b0_i_n_2 -attr @rip(#000000) O[29] -pin add_b0_i O[29] -pin add_b_i I0[29]
load net add_b0_i_n_20 -attr @rip(#000000) O[11] -pin add_b0_i O[11] -pin add_b_i I0[11]
load net add_b0_i_n_21 -attr @rip(#000000) O[10] -pin add_b0_i O[10] -pin add_b_i I0[10]
load net add_b0_i_n_22 -attr @rip(#000000) O[9] -pin add_b0_i O[9] -pin add_b_i I0[9]
load net add_b0_i_n_23 -attr @rip(#000000) O[8] -pin add_b0_i O[8] -pin add_b_i I0[8]
load net add_b0_i_n_24 -attr @rip(#000000) O[7] -pin add_b0_i O[7] -pin add_b_i I0[7]
load net add_b0_i_n_25 -attr @rip(#000000) O[6] -pin add_b0_i O[6] -pin add_b_i I0[6]
load net add_b0_i_n_26 -attr @rip(#000000) O[5] -pin add_b0_i O[5] -pin add_b_i I0[5]
load net add_b0_i_n_27 -attr @rip(#000000) O[4] -pin add_b0_i O[4] -pin add_b_i I0[4]
load net add_b0_i_n_28 -attr @rip(#000000) O[3] -pin add_b0_i O[3] -pin add_b_i I0[3]
load net add_b0_i_n_29 -attr @rip(#000000) O[2] -pin add_b0_i O[2] -pin add_b_i I0[2]
load net add_b0_i_n_3 -attr @rip(#000000) O[28] -pin add_b0_i O[28] -pin add_b_i I0[28]
load net add_b0_i_n_30 -attr @rip(#000000) O[1] -pin add_b0_i O[1] -pin add_b_i I0[1]
load net add_b0_i_n_31 -attr @rip(#000000) O[0] -pin add_b0_i O[0] -pin add_b_i I0[0]
load net add_b0_i_n_4 -attr @rip(#000000) O[27] -pin add_b0_i O[27] -pin add_b_i I0[27]
load net add_b0_i_n_5 -attr @rip(#000000) O[26] -pin add_b0_i O[26] -pin add_b_i I0[26]
load net add_b0_i_n_6 -attr @rip(#000000) O[25] -pin add_b0_i O[25] -pin add_b_i I0[25]
load net add_b0_i_n_7 -attr @rip(#000000) O[24] -pin add_b0_i O[24] -pin add_b_i I0[24]
load net add_b0_i_n_8 -attr @rip(#000000) O[23] -pin add_b0_i O[23] -pin add_b_i I0[23]
load net add_b0_i_n_9 -attr @rip(#000000) O[22] -pin add_b0_i O[22] -pin add_b_i I0[22]
load net add_full0[0] -attr @rip(#000000) O[0] -pin add_full0_i O[0] -pin add_full_i I0[0]
load net add_full0[10] -attr @rip(#000000) O[10] -pin add_full0_i O[10] -pin add_full_i I0[10]
load net add_full0[11] -attr @rip(#000000) O[11] -pin add_full0_i O[11] -pin add_full_i I0[11]
load net add_full0[12] -attr @rip(#000000) O[12] -pin add_full0_i O[12] -pin add_full_i I0[12]
load net add_full0[13] -attr @rip(#000000) O[13] -pin add_full0_i O[13] -pin add_full_i I0[13]
load net add_full0[14] -attr @rip(#000000) O[14] -pin add_full0_i O[14] -pin add_full_i I0[14]
load net add_full0[15] -attr @rip(#000000) O[15] -pin add_full0_i O[15] -pin add_full_i I0[15]
load net add_full0[16] -attr @rip(#000000) O[16] -pin add_full0_i O[16] -pin add_full_i I0[16]
load net add_full0[17] -attr @rip(#000000) O[17] -pin add_full0_i O[17] -pin add_full_i I0[17]
load net add_full0[18] -attr @rip(#000000) O[18] -pin add_full0_i O[18] -pin add_full_i I0[18]
load net add_full0[19] -attr @rip(#000000) O[19] -pin add_full0_i O[19] -pin add_full_i I0[19]
load net add_full0[1] -attr @rip(#000000) O[1] -pin add_full0_i O[1] -pin add_full_i I0[1]
load net add_full0[20] -attr @rip(#000000) O[20] -pin add_full0_i O[20] -pin add_full_i I0[20]
load net add_full0[21] -attr @rip(#000000) O[21] -pin add_full0_i O[21] -pin add_full_i I0[21]
load net add_full0[22] -attr @rip(#000000) O[22] -pin add_full0_i O[22] -pin add_full_i I0[22]
load net add_full0[23] -attr @rip(#000000) O[23] -pin add_full0_i O[23] -pin add_full_i I0[23]
load net add_full0[24] -attr @rip(#000000) O[24] -pin add_full0_i O[24] -pin add_full_i I0[24]
load net add_full0[25] -attr @rip(#000000) O[25] -pin add_full0_i O[25] -pin add_full_i I0[25]
load net add_full0[26] -attr @rip(#000000) O[26] -pin add_full0_i O[26] -pin add_full_i I0[26]
load net add_full0[27] -attr @rip(#000000) O[27] -pin add_full0_i O[27] -pin add_full_i I0[27]
load net add_full0[28] -attr @rip(#000000) O[28] -pin add_full0_i O[28] -pin add_full_i I0[28]
load net add_full0[29] -attr @rip(#000000) O[29] -pin add_full0_i O[29] -pin add_full_i I0[29]
load net add_full0[2] -attr @rip(#000000) O[2] -pin add_full0_i O[2] -pin add_full_i I0[2]
load net add_full0[30] -attr @rip(#000000) O[30] -pin add_full0_i O[30] -pin add_full_i I0[30]
load net add_full0[31] -attr @rip(#000000) O[31] -pin add_full0_i O[31] -pin add_full_i I0[31]
load net add_full0[32] -attr @rip(#000000) O[32] -pin add_full0_i O[32] -pin add_full_i I0[32]
load net add_full0[3] -attr @rip(#000000) O[3] -pin add_full0_i O[3] -pin add_full_i I0[3]
load net add_full0[4] -attr @rip(#000000) O[4] -pin add_full0_i O[4] -pin add_full_i I0[4]
load net add_full0[5] -attr @rip(#000000) O[5] -pin add_full0_i O[5] -pin add_full_i I0[5]
load net add_full0[6] -attr @rip(#000000) O[6] -pin add_full0_i O[6] -pin add_full_i I0[6]
load net add_full0[7] -attr @rip(#000000) O[7] -pin add_full0_i O[7] -pin add_full_i I0[7]
load net add_full0[8] -attr @rip(#000000) O[8] -pin add_full0_i O[8] -pin add_full_i I0[8]
load net add_full0[9] -attr @rip(#000000) O[9] -pin add_full0_i O[9] -pin add_full_i I0[9]
load net add_res[0] -attr @rip(#000000) O[0] -pin add_full_i O[0] -pin result_i I0[0]
load net add_res[10] -attr @rip(#000000) O[10] -pin add_full_i O[10] -pin result_i I0[10]
load net add_res[11] -attr @rip(#000000) O[11] -pin add_full_i O[11] -pin result_i I0[11]
load net add_res[12] -attr @rip(#000000) O[12] -pin add_full_i O[12] -pin result_i I0[12]
load net add_res[13] -attr @rip(#000000) O[13] -pin add_full_i O[13] -pin result_i I0[13]
load net add_res[14] -attr @rip(#000000) O[14] -pin add_full_i O[14] -pin result_i I0[14]
load net add_res[15] -attr @rip(#000000) O[15] -pin add_full_i O[15] -pin result_i I0[15]
load net add_res[16] -attr @rip(#000000) O[16] -pin add_full_i O[16] -pin result_i I0[16]
load net add_res[17] -attr @rip(#000000) O[17] -pin add_full_i O[17] -pin result_i I0[17]
load net add_res[18] -attr @rip(#000000) O[18] -pin add_full_i O[18] -pin result_i I0[18]
load net add_res[19] -attr @rip(#000000) O[19] -pin add_full_i O[19] -pin result_i I0[19]
load net add_res[1] -attr @rip(#000000) O[1] -pin add_full_i O[1] -pin result_i I0[1]
load net add_res[20] -attr @rip(#000000) O[20] -pin add_full_i O[20] -pin result_i I0[20]
load net add_res[21] -attr @rip(#000000) O[21] -pin add_full_i O[21] -pin result_i I0[21]
load net add_res[22] -attr @rip(#000000) O[22] -pin add_full_i O[22] -pin result_i I0[22]
load net add_res[23] -attr @rip(#000000) O[23] -pin add_full_i O[23] -pin result_i I0[23]
load net add_res[24] -attr @rip(#000000) O[24] -pin add_full_i O[24] -pin result_i I0[24]
load net add_res[25] -attr @rip(#000000) O[25] -pin add_full_i O[25] -pin result_i I0[25]
load net add_res[26] -attr @rip(#000000) O[26] -pin add_full_i O[26] -pin result_i I0[26]
load net add_res[27] -attr @rip(#000000) O[27] -pin add_full_i O[27] -pin result_i I0[27]
load net add_res[28] -attr @rip(#000000) O[28] -pin add_full_i O[28] -pin result_i I0[28]
load net add_res[29] -attr @rip(#000000) O[29] -pin add_full_i O[29] -pin result_i I0[29]
load net add_res[2] -attr @rip(#000000) O[2] -pin add_full_i O[2] -pin result_i I0[2]
load net add_res[30] -attr @rip(#000000) O[30] -pin add_full_i O[30] -pin result_i I0[30]
load net add_res[31] -attr @rip(#000000) O[31] -pin add_full_i O[31] -pin result_i I0[31] -pin slt_res_i I0 -pin sub_ovf0_i__0 I1
load net add_res[3] -attr @rip(#000000) O[3] -pin add_full_i O[3] -pin result_i I0[3]
load net add_res[4] -attr @rip(#000000) O[4] -pin add_full_i O[4] -pin result_i I0[4]
load net add_res[5] -attr @rip(#000000) O[5] -pin add_full_i O[5] -pin result_i I0[5]
load net add_res[6] -attr @rip(#000000) O[6] -pin add_full_i O[6] -pin result_i I0[6]
load net add_res[7] -attr @rip(#000000) O[7] -pin add_full_i O[7] -pin result_i I0[7]
load net add_res[8] -attr @rip(#000000) O[8] -pin add_full_i O[8] -pin result_i I0[8]
load net add_res[9] -attr @rip(#000000) O[9] -pin add_full_i O[9] -pin result_i I0[9]
load net alu_op[0] -attr @rip(#000000) alu_op[0] -port alu_op[0] -pin is_sub0_i__0 I0[0] -pin is_sub1_i I0[0] -pin is_sub1_i__0 I0[0] -pin result_i S[0]
load net alu_op[1] -attr @rip(#000000) alu_op[1] -port alu_op[1] -pin is_sub0_i__0 I0[1] -pin is_sub1_i I0[1] -pin is_sub1_i__0 I0[1] -pin result_i S[1]
load net alu_op[2] -attr @rip(#000000) alu_op[2] -port alu_op[2] -pin is_sub0_i__0 I0[2] -pin is_sub1_i I0[2] -pin is_sub1_i__0 I0[2] -pin result_i S[2]
load net alu_op[3] -attr @rip(#000000) alu_op[3] -port alu_op[3] -pin is_sub0_i__0 I0[3] -pin is_sub1_i I0[3] -pin is_sub1_i__0 I0[3] -pin result_i S[3]
load net b[0] -attr @rip(#000000) b[0] -pin add_b0_i I0[0] -pin add_b_i I1[0] -port b[0] -pin result0_i I1[0] -pin result0_i__0 I1[0] -pin result0_i__1 I1[0] -pin result0_i__2 I1[0] -pin result0_i__3 I1[0] -pin result0_i__4 I1[0] -pin result_i I9[0]
load net b[10] -attr @rip(#000000) b[10] -pin add_b0_i I0[10] -pin add_b_i I1[10] -port b[10] -pin result0_i I1[10] -pin result0_i__0 I1[10] -pin result0_i__1 I1[10] -pin result_i I9[10]
load net b[11] -attr @rip(#000000) b[11] -pin add_b0_i I0[11] -pin add_b_i I1[11] -port b[11] -pin result0_i I1[11] -pin result0_i__0 I1[11] -pin result0_i__1 I1[11] -pin result_i I9[11]
load net b[12] -attr @rip(#000000) b[12] -pin add_b0_i I0[12] -pin add_b_i I1[12] -port b[12] -pin result0_i I1[12] -pin result0_i__0 I1[12] -pin result0_i__1 I1[12] -pin result_i I9[12]
load net b[13] -attr @rip(#000000) b[13] -pin add_b0_i I0[13] -pin add_b_i I1[13] -port b[13] -pin result0_i I1[13] -pin result0_i__0 I1[13] -pin result0_i__1 I1[13] -pin result_i I9[13]
load net b[14] -attr @rip(#000000) b[14] -pin add_b0_i I0[14] -pin add_b_i I1[14] -port b[14] -pin result0_i I1[14] -pin result0_i__0 I1[14] -pin result0_i__1 I1[14] -pin result_i I9[14]
load net b[15] -attr @rip(#000000) b[15] -pin add_b0_i I0[15] -pin add_b_i I1[15] -port b[15] -pin result0_i I1[15] -pin result0_i__0 I1[15] -pin result0_i__1 I1[15] -pin result_i I9[15]
load net b[16] -attr @rip(#000000) b[16] -pin add_b0_i I0[16] -pin add_b_i I1[16] -port b[16] -pin result0_i I1[16] -pin result0_i__0 I1[16] -pin result0_i__1 I1[16] -pin result_i I9[16]
load net b[17] -attr @rip(#000000) b[17] -pin add_b0_i I0[17] -pin add_b_i I1[17] -port b[17] -pin result0_i I1[17] -pin result0_i__0 I1[17] -pin result0_i__1 I1[17] -pin result_i I9[17]
load net b[18] -attr @rip(#000000) b[18] -pin add_b0_i I0[18] -pin add_b_i I1[18] -port b[18] -pin result0_i I1[18] -pin result0_i__0 I1[18] -pin result0_i__1 I1[18] -pin result_i I9[18]
load net b[19] -attr @rip(#000000) b[19] -pin add_b0_i I0[19] -pin add_b_i I1[19] -port b[19] -pin result0_i I1[19] -pin result0_i__0 I1[19] -pin result0_i__1 I1[19] -pin result_i I9[19]
load net b[1] -attr @rip(#000000) b[1] -pin add_b0_i I0[1] -pin add_b_i I1[1] -port b[1] -pin result0_i I1[1] -pin result0_i__0 I1[1] -pin result0_i__1 I1[1] -pin result0_i__2 I1[1] -pin result0_i__3 I1[1] -pin result0_i__4 I1[1] -pin result_i I9[1]
load net b[20] -attr @rip(#000000) b[20] -pin add_b0_i I0[20] -pin add_b_i I1[20] -port b[20] -pin result0_i I1[20] -pin result0_i__0 I1[20] -pin result0_i__1 I1[20] -pin result_i I9[20]
load net b[21] -attr @rip(#000000) b[21] -pin add_b0_i I0[21] -pin add_b_i I1[21] -port b[21] -pin result0_i I1[21] -pin result0_i__0 I1[21] -pin result0_i__1 I1[21] -pin result_i I9[21]
load net b[22] -attr @rip(#000000) b[22] -pin add_b0_i I0[22] -pin add_b_i I1[22] -port b[22] -pin result0_i I1[22] -pin result0_i__0 I1[22] -pin result0_i__1 I1[22] -pin result_i I9[22]
load net b[23] -attr @rip(#000000) b[23] -pin add_b0_i I0[23] -pin add_b_i I1[23] -port b[23] -pin result0_i I1[23] -pin result0_i__0 I1[23] -pin result0_i__1 I1[23] -pin result_i I9[23]
load net b[24] -attr @rip(#000000) b[24] -pin add_b0_i I0[24] -pin add_b_i I1[24] -port b[24] -pin result0_i I1[24] -pin result0_i__0 I1[24] -pin result0_i__1 I1[24] -pin result_i I9[24]
load net b[25] -attr @rip(#000000) b[25] -pin add_b0_i I0[25] -pin add_b_i I1[25] -port b[25] -pin result0_i I1[25] -pin result0_i__0 I1[25] -pin result0_i__1 I1[25] -pin result_i I9[25]
load net b[26] -attr @rip(#000000) b[26] -pin add_b0_i I0[26] -pin add_b_i I1[26] -port b[26] -pin result0_i I1[26] -pin result0_i__0 I1[26] -pin result0_i__1 I1[26] -pin result_i I9[26]
load net b[27] -attr @rip(#000000) b[27] -pin add_b0_i I0[27] -pin add_b_i I1[27] -port b[27] -pin result0_i I1[27] -pin result0_i__0 I1[27] -pin result0_i__1 I1[27] -pin result_i I9[27]
load net b[28] -attr @rip(#000000) b[28] -pin add_b0_i I0[28] -pin add_b_i I1[28] -port b[28] -pin result0_i I1[28] -pin result0_i__0 I1[28] -pin result0_i__1 I1[28] -pin result_i I9[28]
load net b[29] -attr @rip(#000000) b[29] -pin add_b0_i I0[29] -pin add_b_i I1[29] -port b[29] -pin result0_i I1[29] -pin result0_i__0 I1[29] -pin result0_i__1 I1[29] -pin result_i I9[29]
load net b[2] -attr @rip(#000000) b[2] -pin add_b0_i I0[2] -pin add_b_i I1[2] -port b[2] -pin result0_i I1[2] -pin result0_i__0 I1[2] -pin result0_i__1 I1[2] -pin result0_i__2 I1[2] -pin result0_i__3 I1[2] -pin result0_i__4 I1[2] -pin result_i I9[2]
load net b[30] -attr @rip(#000000) b[30] -pin add_b0_i I0[30] -pin add_b_i I1[30] -port b[30] -pin result0_i I1[30] -pin result0_i__0 I1[30] -pin result0_i__1 I1[30] -pin result_i I9[30]
load net b[31] -attr @rip(#000000) b[31] -pin add_b0_i I0[31] -pin add_b_i I1[31] -port b[31] -pin result0_i I1[31] -pin result0_i__0 I1[31] -pin result0_i__1 I1[31] -pin result_i I9[31] -pin sub_ovf0_i I1
load net b[3] -attr @rip(#000000) b[3] -pin add_b0_i I0[3] -pin add_b_i I1[3] -port b[3] -pin result0_i I1[3] -pin result0_i__0 I1[3] -pin result0_i__1 I1[3] -pin result0_i__2 I1[3] -pin result0_i__3 I1[3] -pin result0_i__4 I1[3] -pin result_i I9[3]
load net b[4] -attr @rip(#000000) b[4] -pin add_b0_i I0[4] -pin add_b_i I1[4] -port b[4] -pin result0_i I1[4] -pin result0_i__0 I1[4] -pin result0_i__1 I1[4] -pin result0_i__2 I1[4] -pin result0_i__3 I1[4] -pin result0_i__4 I1[4] -pin result_i I9[4]
load net b[5] -attr @rip(#000000) b[5] -pin add_b0_i I0[5] -pin add_b_i I1[5] -port b[5] -pin result0_i I1[5] -pin result0_i__0 I1[5] -pin result0_i__1 I1[5] -pin result_i I9[5]
load net b[6] -attr @rip(#000000) b[6] -pin add_b0_i I0[6] -pin add_b_i I1[6] -port b[6] -pin result0_i I1[6] -pin result0_i__0 I1[6] -pin result0_i__1 I1[6] -pin result_i I9[6]
load net b[7] -attr @rip(#000000) b[7] -pin add_b0_i I0[7] -pin add_b_i I1[7] -port b[7] -pin result0_i I1[7] -pin result0_i__0 I1[7] -pin result0_i__1 I1[7] -pin result_i I9[7]
load net b[8] -attr @rip(#000000) b[8] -pin add_b0_i I0[8] -pin add_b_i I1[8] -port b[8] -pin result0_i I1[8] -pin result0_i__0 I1[8] -pin result0_i__1 I1[8] -pin result_i I9[8]
load net b[9] -attr @rip(#000000) b[9] -pin add_b0_i I0[9] -pin add_b_i I1[9] -port b[9] -pin result0_i I1[9] -pin result0_i__0 I1[9] -pin result0_i__1 I1[9] -pin result_i I9[9]
load net is_sub -attr @rip(#000000) 0 -pin add_b_i S -pin add_full_i I1[0] -pin is_sub_i O
netloc is_sub 1 3 3 810 260N NJ 260 1300
load net is_sub0 -pin is_sub0_i O -pin is_sub_i I0
netloc is_sub0 1 2 1 600 140n
load net is_sub0_i__0_n_0 -pin is_sub0_i__0 O -pin is_sub_i I1
netloc is_sub0_i__0_n_0 1 2 1 NJ 290
load net is_sub1 -pin is_sub0_i I0 -pin is_sub1_i O
netloc is_sub1 1 1 1 340J 60n
load net is_sub1_i__0_n_0 -pin is_sub0_i I1 -pin is_sub1_i__0 O
netloc is_sub1_i__0_n_0 1 1 1 NJ 150
load net p_0_in[0] -attr @rip(#000000) O[0] -pin add_b_i O[0] -pin add_full0_i I1[0]
load net p_0_in[10] -attr @rip(#000000) O[10] -pin add_b_i O[10] -pin add_full0_i I1[10]
load net p_0_in[11] -attr @rip(#000000) O[11] -pin add_b_i O[11] -pin add_full0_i I1[11]
load net p_0_in[12] -attr @rip(#000000) O[12] -pin add_b_i O[12] -pin add_full0_i I1[12]
load net p_0_in[13] -attr @rip(#000000) O[13] -pin add_b_i O[13] -pin add_full0_i I1[13]
load net p_0_in[14] -attr @rip(#000000) O[14] -pin add_b_i O[14] -pin add_full0_i I1[14]
load net p_0_in[15] -attr @rip(#000000) O[15] -pin add_b_i O[15] -pin add_full0_i I1[15]
load net p_0_in[16] -attr @rip(#000000) O[16] -pin add_b_i O[16] -pin add_full0_i I1[16]
load net p_0_in[17] -attr @rip(#000000) O[17] -pin add_b_i O[17] -pin add_full0_i I1[17]
load net p_0_in[18] -attr @rip(#000000) O[18] -pin add_b_i O[18] -pin add_full0_i I1[18]
load net p_0_in[19] -attr @rip(#000000) O[19] -pin add_b_i O[19] -pin add_full0_i I1[19]
load net p_0_in[1] -attr @rip(#000000) O[1] -pin add_b_i O[1] -pin add_full0_i I1[1]
load net p_0_in[20] -attr @rip(#000000) O[20] -pin add_b_i O[20] -pin add_full0_i I1[20]
load net p_0_in[21] -attr @rip(#000000) O[21] -pin add_b_i O[21] -pin add_full0_i I1[21]
load net p_0_in[22] -attr @rip(#000000) O[22] -pin add_b_i O[22] -pin add_full0_i I1[22]
load net p_0_in[23] -attr @rip(#000000) O[23] -pin add_b_i O[23] -pin add_full0_i I1[23]
load net p_0_in[24] -attr @rip(#000000) O[24] -pin add_b_i O[24] -pin add_full0_i I1[24]
load net p_0_in[25] -attr @rip(#000000) O[25] -pin add_b_i O[25] -pin add_full0_i I1[25]
load net p_0_in[26] -attr @rip(#000000) O[26] -pin add_b_i O[26] -pin add_full0_i I1[26]
load net p_0_in[27] -attr @rip(#000000) O[27] -pin add_b_i O[27] -pin add_full0_i I1[27]
load net p_0_in[28] -attr @rip(#000000) O[28] -pin add_b_i O[28] -pin add_full0_i I1[28]
load net p_0_in[29] -attr @rip(#000000) O[29] -pin add_b_i O[29] -pin add_full0_i I1[29]
load net p_0_in[2] -attr @rip(#000000) O[2] -pin add_b_i O[2] -pin add_full0_i I1[2]
load net p_0_in[30] -attr @rip(#000000) O[30] -pin add_b_i O[30] -pin add_full0_i I1[30]
load net p_0_in[31] -attr @rip(#000000) O[31] -pin add_b_i O[31] -pin add_full0_i I1[31]
load net p_0_in[3] -attr @rip(#000000) O[3] -pin add_b_i O[3] -pin add_full0_i I1[3]
load net p_0_in[4] -attr @rip(#000000) O[4] -pin add_b_i O[4] -pin add_full0_i I1[4]
load net p_0_in[5] -attr @rip(#000000) O[5] -pin add_b_i O[5] -pin add_full0_i I1[5]
load net p_0_in[6] -attr @rip(#000000) O[6] -pin add_b_i O[6] -pin add_full0_i I1[6]
load net p_0_in[7] -attr @rip(#000000) O[7] -pin add_b_i O[7] -pin add_full0_i I1[7]
load net p_0_in[8] -attr @rip(#000000) O[8] -pin add_b_i O[8] -pin add_full0_i I1[8]
load net p_0_in[9] -attr @rip(#000000) O[9] -pin add_b_i O[9] -pin add_full0_i I1[9]
load net p_3_in[0] -attr @rip(#000000) 0 -pin result_i I2[0] -pin sltu_res_i O
netloc p_3_in[0] 1 9 1 2190 110n
load net p_4_in[0] -attr @rip(#000000) 0 -pin result_i I1[0] -pin slt_res_i O
netloc p_4_in[0] 1 9 1 2170 180n
load net result0[0] -attr @rip(#000000) O[0] -pin result0_i O[0] -pin result_i I3[0]
load net result0[10] -attr @rip(#000000) O[10] -pin result0_i O[10] -pin result_i I3[10]
load net result0[11] -attr @rip(#000000) O[11] -pin result0_i O[11] -pin result_i I3[11]
load net result0[12] -attr @rip(#000000) O[12] -pin result0_i O[12] -pin result_i I3[12]
load net result0[13] -attr @rip(#000000) O[13] -pin result0_i O[13] -pin result_i I3[13]
load net result0[14] -attr @rip(#000000) O[14] -pin result0_i O[14] -pin result_i I3[14]
load net result0[15] -attr @rip(#000000) O[15] -pin result0_i O[15] -pin result_i I3[15]
load net result0[16] -attr @rip(#000000) O[16] -pin result0_i O[16] -pin result_i I3[16]
load net result0[17] -attr @rip(#000000) O[17] -pin result0_i O[17] -pin result_i I3[17]
load net result0[18] -attr @rip(#000000) O[18] -pin result0_i O[18] -pin result_i I3[18]
load net result0[19] -attr @rip(#000000) O[19] -pin result0_i O[19] -pin result_i I3[19]
load net result0[1] -attr @rip(#000000) O[1] -pin result0_i O[1] -pin result_i I3[1]
load net result0[20] -attr @rip(#000000) O[20] -pin result0_i O[20] -pin result_i I3[20]
load net result0[21] -attr @rip(#000000) O[21] -pin result0_i O[21] -pin result_i I3[21]
load net result0[22] -attr @rip(#000000) O[22] -pin result0_i O[22] -pin result_i I3[22]
load net result0[23] -attr @rip(#000000) O[23] -pin result0_i O[23] -pin result_i I3[23]
load net result0[24] -attr @rip(#000000) O[24] -pin result0_i O[24] -pin result_i I3[24]
load net result0[25] -attr @rip(#000000) O[25] -pin result0_i O[25] -pin result_i I3[25]
load net result0[26] -attr @rip(#000000) O[26] -pin result0_i O[26] -pin result_i I3[26]
load net result0[27] -attr @rip(#000000) O[27] -pin result0_i O[27] -pin result_i I3[27]
load net result0[28] -attr @rip(#000000) O[28] -pin result0_i O[28] -pin result_i I3[28]
load net result0[29] -attr @rip(#000000) O[29] -pin result0_i O[29] -pin result_i I3[29]
load net result0[2] -attr @rip(#000000) O[2] -pin result0_i O[2] -pin result_i I3[2]
load net result0[30] -attr @rip(#000000) O[30] -pin result0_i O[30] -pin result_i I3[30]
load net result0[31] -attr @rip(#000000) O[31] -pin result0_i O[31] -pin result_i I3[31]
load net result0[3] -attr @rip(#000000) O[3] -pin result0_i O[3] -pin result_i I3[3]
load net result0[4] -attr @rip(#000000) O[4] -pin result0_i O[4] -pin result_i I3[4]
load net result0[5] -attr @rip(#000000) O[5] -pin result0_i O[5] -pin result_i I3[5]
load net result0[6] -attr @rip(#000000) O[6] -pin result0_i O[6] -pin result_i I3[6]
load net result0[7] -attr @rip(#000000) O[7] -pin result0_i O[7] -pin result_i I3[7]
load net result0[8] -attr @rip(#000000) O[8] -pin result0_i O[8] -pin result_i I3[8]
load net result0[9] -attr @rip(#000000) O[9] -pin result0_i O[9] -pin result_i I3[9]
load net result0_i__0_n_0 -attr @rip(#000000) O[31] -pin result0_i__0 O[31] -pin result_i I4[31]
load net result0_i__0_n_1 -attr @rip(#000000) O[30] -pin result0_i__0 O[30] -pin result_i I4[30]
load net result0_i__0_n_10 -attr @rip(#000000) O[21] -pin result0_i__0 O[21] -pin result_i I4[21]
load net result0_i__0_n_11 -attr @rip(#000000) O[20] -pin result0_i__0 O[20] -pin result_i I4[20]
load net result0_i__0_n_12 -attr @rip(#000000) O[19] -pin result0_i__0 O[19] -pin result_i I4[19]
load net result0_i__0_n_13 -attr @rip(#000000) O[18] -pin result0_i__0 O[18] -pin result_i I4[18]
load net result0_i__0_n_14 -attr @rip(#000000) O[17] -pin result0_i__0 O[17] -pin result_i I4[17]
load net result0_i__0_n_15 -attr @rip(#000000) O[16] -pin result0_i__0 O[16] -pin result_i I4[16]
load net result0_i__0_n_16 -attr @rip(#000000) O[15] -pin result0_i__0 O[15] -pin result_i I4[15]
load net result0_i__0_n_17 -attr @rip(#000000) O[14] -pin result0_i__0 O[14] -pin result_i I4[14]
load net result0_i__0_n_18 -attr @rip(#000000) O[13] -pin result0_i__0 O[13] -pin result_i I4[13]
load net result0_i__0_n_19 -attr @rip(#000000) O[12] -pin result0_i__0 O[12] -pin result_i I4[12]
load net result0_i__0_n_2 -attr @rip(#000000) O[29] -pin result0_i__0 O[29] -pin result_i I4[29]
load net result0_i__0_n_20 -attr @rip(#000000) O[11] -pin result0_i__0 O[11] -pin result_i I4[11]
load net result0_i__0_n_21 -attr @rip(#000000) O[10] -pin result0_i__0 O[10] -pin result_i I4[10]
load net result0_i__0_n_22 -attr @rip(#000000) O[9] -pin result0_i__0 O[9] -pin result_i I4[9]
load net result0_i__0_n_23 -attr @rip(#000000) O[8] -pin result0_i__0 O[8] -pin result_i I4[8]
load net result0_i__0_n_24 -attr @rip(#000000) O[7] -pin result0_i__0 O[7] -pin result_i I4[7]
load net result0_i__0_n_25 -attr @rip(#000000) O[6] -pin result0_i__0 O[6] -pin result_i I4[6]
load net result0_i__0_n_26 -attr @rip(#000000) O[5] -pin result0_i__0 O[5] -pin result_i I4[5]
load net result0_i__0_n_27 -attr @rip(#000000) O[4] -pin result0_i__0 O[4] -pin result_i I4[4]
load net result0_i__0_n_28 -attr @rip(#000000) O[3] -pin result0_i__0 O[3] -pin result_i I4[3]
load net result0_i__0_n_29 -attr @rip(#000000) O[2] -pin result0_i__0 O[2] -pin result_i I4[2]
load net result0_i__0_n_3 -attr @rip(#000000) O[28] -pin result0_i__0 O[28] -pin result_i I4[28]
load net result0_i__0_n_30 -attr @rip(#000000) O[1] -pin result0_i__0 O[1] -pin result_i I4[1]
load net result0_i__0_n_31 -attr @rip(#000000) O[0] -pin result0_i__0 O[0] -pin result_i I4[0]
load net result0_i__0_n_4 -attr @rip(#000000) O[27] -pin result0_i__0 O[27] -pin result_i I4[27]
load net result0_i__0_n_5 -attr @rip(#000000) O[26] -pin result0_i__0 O[26] -pin result_i I4[26]
load net result0_i__0_n_6 -attr @rip(#000000) O[25] -pin result0_i__0 O[25] -pin result_i I4[25]
load net result0_i__0_n_7 -attr @rip(#000000) O[24] -pin result0_i__0 O[24] -pin result_i I4[24]
load net result0_i__0_n_8 -attr @rip(#000000) O[23] -pin result0_i__0 O[23] -pin result_i I4[23]
load net result0_i__0_n_9 -attr @rip(#000000) O[22] -pin result0_i__0 O[22] -pin result_i I4[22]
load net result0_i__1_n_0 -attr @rip(#000000) O[31] -pin result0_i__1 O[31] -pin result_i I5[31]
load net result0_i__1_n_1 -attr @rip(#000000) O[30] -pin result0_i__1 O[30] -pin result_i I5[30]
load net result0_i__1_n_10 -attr @rip(#000000) O[21] -pin result0_i__1 O[21] -pin result_i I5[21]
load net result0_i__1_n_11 -attr @rip(#000000) O[20] -pin result0_i__1 O[20] -pin result_i I5[20]
load net result0_i__1_n_12 -attr @rip(#000000) O[19] -pin result0_i__1 O[19] -pin result_i I5[19]
load net result0_i__1_n_13 -attr @rip(#000000) O[18] -pin result0_i__1 O[18] -pin result_i I5[18]
load net result0_i__1_n_14 -attr @rip(#000000) O[17] -pin result0_i__1 O[17] -pin result_i I5[17]
load net result0_i__1_n_15 -attr @rip(#000000) O[16] -pin result0_i__1 O[16] -pin result_i I5[16]
load net result0_i__1_n_16 -attr @rip(#000000) O[15] -pin result0_i__1 O[15] -pin result_i I5[15]
load net result0_i__1_n_17 -attr @rip(#000000) O[14] -pin result0_i__1 O[14] -pin result_i I5[14]
load net result0_i__1_n_18 -attr @rip(#000000) O[13] -pin result0_i__1 O[13] -pin result_i I5[13]
load net result0_i__1_n_19 -attr @rip(#000000) O[12] -pin result0_i__1 O[12] -pin result_i I5[12]
load net result0_i__1_n_2 -attr @rip(#000000) O[29] -pin result0_i__1 O[29] -pin result_i I5[29]
load net result0_i__1_n_20 -attr @rip(#000000) O[11] -pin result0_i__1 O[11] -pin result_i I5[11]
load net result0_i__1_n_21 -attr @rip(#000000) O[10] -pin result0_i__1 O[10] -pin result_i I5[10]
load net result0_i__1_n_22 -attr @rip(#000000) O[9] -pin result0_i__1 O[9] -pin result_i I5[9]
load net result0_i__1_n_23 -attr @rip(#000000) O[8] -pin result0_i__1 O[8] -pin result_i I5[8]
load net result0_i__1_n_24 -attr @rip(#000000) O[7] -pin result0_i__1 O[7] -pin result_i I5[7]
load net result0_i__1_n_25 -attr @rip(#000000) O[6] -pin result0_i__1 O[6] -pin result_i I5[6]
load net result0_i__1_n_26 -attr @rip(#000000) O[5] -pin result0_i__1 O[5] -pin result_i I5[5]
load net result0_i__1_n_27 -attr @rip(#000000) O[4] -pin result0_i__1 O[4] -pin result_i I5[4]
load net result0_i__1_n_28 -attr @rip(#000000) O[3] -pin result0_i__1 O[3] -pin result_i I5[3]
load net result0_i__1_n_29 -attr @rip(#000000) O[2] -pin result0_i__1 O[2] -pin result_i I5[2]
load net result0_i__1_n_3 -attr @rip(#000000) O[28] -pin result0_i__1 O[28] -pin result_i I5[28]
load net result0_i__1_n_30 -attr @rip(#000000) O[1] -pin result0_i__1 O[1] -pin result_i I5[1]
load net result0_i__1_n_31 -attr @rip(#000000) O[0] -pin result0_i__1 O[0] -pin result_i I5[0]
load net result0_i__1_n_4 -attr @rip(#000000) O[27] -pin result0_i__1 O[27] -pin result_i I5[27]
load net result0_i__1_n_5 -attr @rip(#000000) O[26] -pin result0_i__1 O[26] -pin result_i I5[26]
load net result0_i__1_n_6 -attr @rip(#000000) O[25] -pin result0_i__1 O[25] -pin result_i I5[25]
load net result0_i__1_n_7 -attr @rip(#000000) O[24] -pin result0_i__1 O[24] -pin result_i I5[24]
load net result0_i__1_n_8 -attr @rip(#000000) O[23] -pin result0_i__1 O[23] -pin result_i I5[23]
load net result0_i__1_n_9 -attr @rip(#000000) O[22] -pin result0_i__1 O[22] -pin result_i I5[22]
load net result0_i__2_n_0 -attr @rip(#000000) O[31] -pin result0_i__2 O[31] -pin result_i I6[31]
load net result0_i__2_n_1 -attr @rip(#000000) O[30] -pin result0_i__2 O[30] -pin result_i I6[30]
load net result0_i__2_n_10 -attr @rip(#000000) O[21] -pin result0_i__2 O[21] -pin result_i I6[21]
load net result0_i__2_n_11 -attr @rip(#000000) O[20] -pin result0_i__2 O[20] -pin result_i I6[20]
load net result0_i__2_n_12 -attr @rip(#000000) O[19] -pin result0_i__2 O[19] -pin result_i I6[19]
load net result0_i__2_n_13 -attr @rip(#000000) O[18] -pin result0_i__2 O[18] -pin result_i I6[18]
load net result0_i__2_n_14 -attr @rip(#000000) O[17] -pin result0_i__2 O[17] -pin result_i I6[17]
load net result0_i__2_n_15 -attr @rip(#000000) O[16] -pin result0_i__2 O[16] -pin result_i I6[16]
load net result0_i__2_n_16 -attr @rip(#000000) O[15] -pin result0_i__2 O[15] -pin result_i I6[15]
load net result0_i__2_n_17 -attr @rip(#000000) O[14] -pin result0_i__2 O[14] -pin result_i I6[14]
load net result0_i__2_n_18 -attr @rip(#000000) O[13] -pin result0_i__2 O[13] -pin result_i I6[13]
load net result0_i__2_n_19 -attr @rip(#000000) O[12] -pin result0_i__2 O[12] -pin result_i I6[12]
load net result0_i__2_n_2 -attr @rip(#000000) O[29] -pin result0_i__2 O[29] -pin result_i I6[29]
load net result0_i__2_n_20 -attr @rip(#000000) O[11] -pin result0_i__2 O[11] -pin result_i I6[11]
load net result0_i__2_n_21 -attr @rip(#000000) O[10] -pin result0_i__2 O[10] -pin result_i I6[10]
load net result0_i__2_n_22 -attr @rip(#000000) O[9] -pin result0_i__2 O[9] -pin result_i I6[9]
load net result0_i__2_n_23 -attr @rip(#000000) O[8] -pin result0_i__2 O[8] -pin result_i I6[8]
load net result0_i__2_n_24 -attr @rip(#000000) O[7] -pin result0_i__2 O[7] -pin result_i I6[7]
load net result0_i__2_n_25 -attr @rip(#000000) O[6] -pin result0_i__2 O[6] -pin result_i I6[6]
load net result0_i__2_n_26 -attr @rip(#000000) O[5] -pin result0_i__2 O[5] -pin result_i I6[5]
load net result0_i__2_n_27 -attr @rip(#000000) O[4] -pin result0_i__2 O[4] -pin result_i I6[4]
load net result0_i__2_n_28 -attr @rip(#000000) O[3] -pin result0_i__2 O[3] -pin result_i I6[3]
load net result0_i__2_n_29 -attr @rip(#000000) O[2] -pin result0_i__2 O[2] -pin result_i I6[2]
load net result0_i__2_n_3 -attr @rip(#000000) O[28] -pin result0_i__2 O[28] -pin result_i I6[28]
load net result0_i__2_n_30 -attr @rip(#000000) O[1] -pin result0_i__2 O[1] -pin result_i I6[1]
load net result0_i__2_n_31 -attr @rip(#000000) O[0] -pin result0_i__2 O[0] -pin result_i I6[0]
load net result0_i__2_n_4 -attr @rip(#000000) O[27] -pin result0_i__2 O[27] -pin result_i I6[27]
load net result0_i__2_n_5 -attr @rip(#000000) O[26] -pin result0_i__2 O[26] -pin result_i I6[26]
load net result0_i__2_n_6 -attr @rip(#000000) O[25] -pin result0_i__2 O[25] -pin result_i I6[25]
load net result0_i__2_n_7 -attr @rip(#000000) O[24] -pin result0_i__2 O[24] -pin result_i I6[24]
load net result0_i__2_n_8 -attr @rip(#000000) O[23] -pin result0_i__2 O[23] -pin result_i I6[23]
load net result0_i__2_n_9 -attr @rip(#000000) O[22] -pin result0_i__2 O[22] -pin result_i I6[22]
load net result0_i__3_n_0 -attr @rip(#000000) O[31] -pin result0_i__3 O[31] -pin result_i I7[31]
load net result0_i__3_n_1 -attr @rip(#000000) O[30] -pin result0_i__3 O[30] -pin result_i I7[30]
load net result0_i__3_n_10 -attr @rip(#000000) O[21] -pin result0_i__3 O[21] -pin result_i I7[21]
load net result0_i__3_n_11 -attr @rip(#000000) O[20] -pin result0_i__3 O[20] -pin result_i I7[20]
load net result0_i__3_n_12 -attr @rip(#000000) O[19] -pin result0_i__3 O[19] -pin result_i I7[19]
load net result0_i__3_n_13 -attr @rip(#000000) O[18] -pin result0_i__3 O[18] -pin result_i I7[18]
load net result0_i__3_n_14 -attr @rip(#000000) O[17] -pin result0_i__3 O[17] -pin result_i I7[17]
load net result0_i__3_n_15 -attr @rip(#000000) O[16] -pin result0_i__3 O[16] -pin result_i I7[16]
load net result0_i__3_n_16 -attr @rip(#000000) O[15] -pin result0_i__3 O[15] -pin result_i I7[15]
load net result0_i__3_n_17 -attr @rip(#000000) O[14] -pin result0_i__3 O[14] -pin result_i I7[14]
load net result0_i__3_n_18 -attr @rip(#000000) O[13] -pin result0_i__3 O[13] -pin result_i I7[13]
load net result0_i__3_n_19 -attr @rip(#000000) O[12] -pin result0_i__3 O[12] -pin result_i I7[12]
load net result0_i__3_n_2 -attr @rip(#000000) O[29] -pin result0_i__3 O[29] -pin result_i I7[29]
load net result0_i__3_n_20 -attr @rip(#000000) O[11] -pin result0_i__3 O[11] -pin result_i I7[11]
load net result0_i__3_n_21 -attr @rip(#000000) O[10] -pin result0_i__3 O[10] -pin result_i I7[10]
load net result0_i__3_n_22 -attr @rip(#000000) O[9] -pin result0_i__3 O[9] -pin result_i I7[9]
load net result0_i__3_n_23 -attr @rip(#000000) O[8] -pin result0_i__3 O[8] -pin result_i I7[8]
load net result0_i__3_n_24 -attr @rip(#000000) O[7] -pin result0_i__3 O[7] -pin result_i I7[7]
load net result0_i__3_n_25 -attr @rip(#000000) O[6] -pin result0_i__3 O[6] -pin result_i I7[6]
load net result0_i__3_n_26 -attr @rip(#000000) O[5] -pin result0_i__3 O[5] -pin result_i I7[5]
load net result0_i__3_n_27 -attr @rip(#000000) O[4] -pin result0_i__3 O[4] -pin result_i I7[4]
load net result0_i__3_n_28 -attr @rip(#000000) O[3] -pin result0_i__3 O[3] -pin result_i I7[3]
load net result0_i__3_n_29 -attr @rip(#000000) O[2] -pin result0_i__3 O[2] -pin result_i I7[2]
load net result0_i__3_n_3 -attr @rip(#000000) O[28] -pin result0_i__3 O[28] -pin result_i I7[28]
load net result0_i__3_n_30 -attr @rip(#000000) O[1] -pin result0_i__3 O[1] -pin result_i I7[1]
load net result0_i__3_n_31 -attr @rip(#000000) O[0] -pin result0_i__3 O[0] -pin result_i I7[0]
load net result0_i__3_n_4 -attr @rip(#000000) O[27] -pin result0_i__3 O[27] -pin result_i I7[27]
load net result0_i__3_n_5 -attr @rip(#000000) O[26] -pin result0_i__3 O[26] -pin result_i I7[26]
load net result0_i__3_n_6 -attr @rip(#000000) O[25] -pin result0_i__3 O[25] -pin result_i I7[25]
load net result0_i__3_n_7 -attr @rip(#000000) O[24] -pin result0_i__3 O[24] -pin result_i I7[24]
load net result0_i__3_n_8 -attr @rip(#000000) O[23] -pin result0_i__3 O[23] -pin result_i I7[23]
load net result0_i__3_n_9 -attr @rip(#000000) O[22] -pin result0_i__3 O[22] -pin result_i I7[22]
load net result0_i__4_n_0 -attr @rip(#000000) O[31] -pin result0_i__4 O[31] -pin result_i I8[31]
load net result0_i__4_n_1 -attr @rip(#000000) O[30] -pin result0_i__4 O[30] -pin result_i I8[30]
load net result0_i__4_n_10 -attr @rip(#000000) O[21] -pin result0_i__4 O[21] -pin result_i I8[21]
load net result0_i__4_n_11 -attr @rip(#000000) O[20] -pin result0_i__4 O[20] -pin result_i I8[20]
load net result0_i__4_n_12 -attr @rip(#000000) O[19] -pin result0_i__4 O[19] -pin result_i I8[19]
load net result0_i__4_n_13 -attr @rip(#000000) O[18] -pin result0_i__4 O[18] -pin result_i I8[18]
load net result0_i__4_n_14 -attr @rip(#000000) O[17] -pin result0_i__4 O[17] -pin result_i I8[17]
load net result0_i__4_n_15 -attr @rip(#000000) O[16] -pin result0_i__4 O[16] -pin result_i I8[16]
load net result0_i__4_n_16 -attr @rip(#000000) O[15] -pin result0_i__4 O[15] -pin result_i I8[15]
load net result0_i__4_n_17 -attr @rip(#000000) O[14] -pin result0_i__4 O[14] -pin result_i I8[14]
load net result0_i__4_n_18 -attr @rip(#000000) O[13] -pin result0_i__4 O[13] -pin result_i I8[13]
load net result0_i__4_n_19 -attr @rip(#000000) O[12] -pin result0_i__4 O[12] -pin result_i I8[12]
load net result0_i__4_n_2 -attr @rip(#000000) O[29] -pin result0_i__4 O[29] -pin result_i I8[29]
load net result0_i__4_n_20 -attr @rip(#000000) O[11] -pin result0_i__4 O[11] -pin result_i I8[11]
load net result0_i__4_n_21 -attr @rip(#000000) O[10] -pin result0_i__4 O[10] -pin result_i I8[10]
load net result0_i__4_n_22 -attr @rip(#000000) O[9] -pin result0_i__4 O[9] -pin result_i I8[9]
load net result0_i__4_n_23 -attr @rip(#000000) O[8] -pin result0_i__4 O[8] -pin result_i I8[8]
load net result0_i__4_n_24 -attr @rip(#000000) O[7] -pin result0_i__4 O[7] -pin result_i I8[7]
load net result0_i__4_n_25 -attr @rip(#000000) O[6] -pin result0_i__4 O[6] -pin result_i I8[6]
load net result0_i__4_n_26 -attr @rip(#000000) O[5] -pin result0_i__4 O[5] -pin result_i I8[5]
load net result0_i__4_n_27 -attr @rip(#000000) O[4] -pin result0_i__4 O[4] -pin result_i I8[4]
load net result0_i__4_n_28 -attr @rip(#000000) O[3] -pin result0_i__4 O[3] -pin result_i I8[3]
load net result0_i__4_n_29 -attr @rip(#000000) O[2] -pin result0_i__4 O[2] -pin result_i I8[2]
load net result0_i__4_n_3 -attr @rip(#000000) O[28] -pin result0_i__4 O[28] -pin result_i I8[28]
load net result0_i__4_n_30 -attr @rip(#000000) O[1] -pin result0_i__4 O[1] -pin result_i I8[1]
load net result0_i__4_n_31 -attr @rip(#000000) O[0] -pin result0_i__4 O[0] -pin result_i I8[0]
load net result0_i__4_n_4 -attr @rip(#000000) O[27] -pin result0_i__4 O[27] -pin result_i I8[27]
load net result0_i__4_n_5 -attr @rip(#000000) O[26] -pin result0_i__4 O[26] -pin result_i I8[26]
load net result0_i__4_n_6 -attr @rip(#000000) O[25] -pin result0_i__4 O[25] -pin result_i I8[25]
load net result0_i__4_n_7 -attr @rip(#000000) O[24] -pin result0_i__4 O[24] -pin result_i I8[24]
load net result0_i__4_n_8 -attr @rip(#000000) O[23] -pin result0_i__4 O[23] -pin result_i I8[23]
load net result0_i__4_n_9 -attr @rip(#000000) O[22] -pin result0_i__4 O[22] -pin result_i I8[22]
load net result[0] -attr @rip(#000000) O[0] -port result[0] -pin result_i O[0]
load net result[10] -attr @rip(#000000) O[10] -port result[10] -pin result_i O[10]
load net result[11] -attr @rip(#000000) O[11] -port result[11] -pin result_i O[11]
load net result[12] -attr @rip(#000000) O[12] -port result[12] -pin result_i O[12]
load net result[13] -attr @rip(#000000) O[13] -port result[13] -pin result_i O[13]
load net result[14] -attr @rip(#000000) O[14] -port result[14] -pin result_i O[14]
load net result[15] -attr @rip(#000000) O[15] -port result[15] -pin result_i O[15]
load net result[16] -attr @rip(#000000) O[16] -port result[16] -pin result_i O[16]
load net result[17] -attr @rip(#000000) O[17] -port result[17] -pin result_i O[17]
load net result[18] -attr @rip(#000000) O[18] -port result[18] -pin result_i O[18]
load net result[19] -attr @rip(#000000) O[19] -port result[19] -pin result_i O[19]
load net result[1] -attr @rip(#000000) O[1] -port result[1] -pin result_i O[1]
load net result[20] -attr @rip(#000000) O[20] -port result[20] -pin result_i O[20]
load net result[21] -attr @rip(#000000) O[21] -port result[21] -pin result_i O[21]
load net result[22] -attr @rip(#000000) O[22] -port result[22] -pin result_i O[22]
load net result[23] -attr @rip(#000000) O[23] -port result[23] -pin result_i O[23]
load net result[24] -attr @rip(#000000) O[24] -port result[24] -pin result_i O[24]
load net result[25] -attr @rip(#000000) O[25] -port result[25] -pin result_i O[25]
load net result[26] -attr @rip(#000000) O[26] -port result[26] -pin result_i O[26]
load net result[27] -attr @rip(#000000) O[27] -port result[27] -pin result_i O[27]
load net result[28] -attr @rip(#000000) O[28] -port result[28] -pin result_i O[28]
load net result[29] -attr @rip(#000000) O[29] -port result[29] -pin result_i O[29]
load net result[2] -attr @rip(#000000) O[2] -port result[2] -pin result_i O[2]
load net result[30] -attr @rip(#000000) O[30] -port result[30] -pin result_i O[30]
load net result[31] -attr @rip(#000000) O[31] -port result[31] -pin result_i O[31]
load net result[3] -attr @rip(#000000) O[3] -port result[3] -pin result_i O[3]
load net result[4] -attr @rip(#000000) O[4] -port result[4] -pin result_i O[4]
load net result[5] -attr @rip(#000000) O[5] -port result[5] -pin result_i O[5]
load net result[6] -attr @rip(#000000) O[6] -port result[6] -pin result_i O[6]
load net result[7] -attr @rip(#000000) O[7] -port result[7] -pin result_i O[7]
load net result[8] -attr @rip(#000000) O[8] -port result[8] -pin result_i O[8]
load net result[9] -attr @rip(#000000) O[9] -port result[9] -pin result_i O[9]
load net sub_carry_out -attr @rip(#000000) O[32] -pin add_full_i O[32] -pin sltu_res_i I0
load net sub_ovf -pin slt_res_i I1 -pin sub_ovf_i O
netloc sub_ovf 1 8 1 N 190
load net sub_ovf0 -pin sub_ovf0_i O -pin sub_ovf_i I0
netloc sub_ovf0 1 7 1 1760 130n
load net sub_ovf0_i__0_n_0 -pin sub_ovf0_i__0 O -pin sub_ovf_i I1
netloc sub_ovf0_i__0_n_0 1 7 1 N 200
load netBundle @a 32 a[31] a[30] a[29] a[28] a[27] a[26] a[25] a[24] a[23] a[22] a[21] a[20] a[19] a[18] a[17] a[16] a[15] a[14] a[13] a[12] a[11] a[10] a[9] a[8] a[7] a[6] a[5] a[4] a[3] a[2] a[1] a[0] -autobundled
netbloc @a 1 0 9 NJ 360 NJ 360 NJ 360 NJ 360 1080 380 NJ 380 1540 270 NJ 270 1930
load netBundle @alu_op 4 alu_op[3] alu_op[2] alu_op[1] alu_op[0] -autobundled
netbloc @alu_op 1 0 10 20 380 320 400 NJ 400 NJ 400 NJ 400 NJ 400 NJ 400 NJ 400 NJ 400 2210J
load netBundle @b 32 b[31] b[30] b[29] b[28] b[27] b[26] b[25] b[24] b[23] b[22] b[21] b[20] b[19] b[18] b[17] b[16] b[15] b[14] b[13] b[12] b[11] b[10] b[9] b[8] b[7] b[6] b[5] b[4] b[3] b[2] b[1] b[0] -autobundled
netbloc @b 1 0 10 NJ 220 NJ 220 620 230 810 140 NJ 140 NJ 140 1560 290 NJ 290 1910 700 2290
load netBundle @result 32 result[31] result[30] result[29] result[28] result[27] result[26] result[25] result[24] result[23] result[22] result[21] result[20] result[19] result[18] result[17] result[16] result[15] result[14] result[13] result[12] result[11] result[10] result[9] result[8] result[7] result[6] result[5] result[4] result[3] result[2] result[1] result[0] -autobundled
netbloc @result 1 10 1 N 320
load netBundle @add_b0_i_n_ 32 add_b0_i_n_0 add_b0_i_n_1 add_b0_i_n_2 add_b0_i_n_3 add_b0_i_n_4 add_b0_i_n_5 add_b0_i_n_6 add_b0_i_n_7 add_b0_i_n_8 add_b0_i_n_9 add_b0_i_n_10 add_b0_i_n_11 add_b0_i_n_12 add_b0_i_n_13 add_b0_i_n_14 add_b0_i_n_15 add_b0_i_n_16 add_b0_i_n_17 add_b0_i_n_18 add_b0_i_n_19 add_b0_i_n_20 add_b0_i_n_21 add_b0_i_n_22 add_b0_i_n_23 add_b0_i_n_24 add_b0_i_n_25 add_b0_i_n_26 add_b0_i_n_27 add_b0_i_n_28 add_b0_i_n_29 add_b0_i_n_30 add_b0_i_n_31 -autobundled
netbloc @add_b0_i_n_ 1 3 1 NJ 190
load netBundle @p_0_in 32 p_0_in[31] p_0_in[30] p_0_in[29] p_0_in[28] p_0_in[27] p_0_in[26] p_0_in[25] p_0_in[24] p_0_in[23] p_0_in[22] p_0_in[21] p_0_in[20] p_0_in[19] p_0_in[18] p_0_in[17] p_0_in[16] p_0_in[15] p_0_in[14] p_0_in[13] p_0_in[12] p_0_in[11] p_0_in[10] p_0_in[9] p_0_in[8] p_0_in[7] p_0_in[6] p_0_in[5] p_0_in[4] p_0_in[3] p_0_in[2] p_0_in[1] p_0_in[0] -autobundled
netbloc @p_0_in 1 4 1 1060 200n
load netBundle @add_full0 33 add_full0[32] add_full0[31] add_full0[30] add_full0[29] add_full0[28] add_full0[27] add_full0[26] add_full0[25] add_full0[24] add_full0[23] add_full0[22] add_full0[21] add_full0[20] add_full0[19] add_full0[18] add_full0[17] add_full0[16] add_full0[15] add_full0[14] add_full0[13] add_full0[12] add_full0[11] add_full0[10] add_full0[9] add_full0[8] add_full0[7] add_full0[6] add_full0[5] add_full0[4] add_full0[3] add_full0[2] add_full0[1] add_full0[0] -autobundled
netbloc @add_full0 1 5 1 1320 240n
load netBundle @add_res,sub_carry_out 33 sub_carry_out add_res[31] add_res[30] add_res[29] add_res[28] add_res[27] add_res[26] add_res[25] add_res[24] add_res[23] add_res[22] add_res[21] add_res[20] add_res[19] add_res[18] add_res[17] add_res[16] add_res[15] add_res[14] add_res[13] add_res[12] add_res[11] add_res[10] add_res[9] add_res[8] add_res[7] add_res[6] add_res[5] add_res[4] add_res[3] add_res[2] add_res[1] add_res[0] -autobundled
netbloc @add_res,sub_carry_out 1 6 4 1580 250 NJ 250 1910 230 2310
load netBundle @result0 32 result0[31] result0[30] result0[29] result0[28] result0[27] result0[26] result0[25] result0[24] result0[23] result0[22] result0[21] result0[20] result0[19] result0[18] result0[17] result0[16] result0[15] result0[14] result0[13] result0[12] result0[11] result0[10] result0[9] result0[8] result0[7] result0[6] result0[5] result0[4] result0[3] result0[2] result0[1] result0[0] -autobundled
netbloc @result0 1 9 1 2170 280n
load netBundle @result0_i__0_n_ 32 result0_i__0_n_0 result0_i__0_n_1 result0_i__0_n_2 result0_i__0_n_3 result0_i__0_n_4 result0_i__0_n_5 result0_i__0_n_6 result0_i__0_n_7 result0_i__0_n_8 result0_i__0_n_9 result0_i__0_n_10 result0_i__0_n_11 result0_i__0_n_12 result0_i__0_n_13 result0_i__0_n_14 result0_i__0_n_15 result0_i__0_n_16 result0_i__0_n_17 result0_i__0_n_18 result0_i__0_n_19 result0_i__0_n_20 result0_i__0_n_21 result0_i__0_n_22 result0_i__0_n_23 result0_i__0_n_24 result0_i__0_n_25 result0_i__0_n_26 result0_i__0_n_27 result0_i__0_n_28 result0_i__0_n_29 result0_i__0_n_30 result0_i__0_n_31 -autobundled
netbloc @result0_i__0_n_ 1 9 1 2170 310n
load netBundle @result0_i__1_n_ 32 result0_i__1_n_0 result0_i__1_n_1 result0_i__1_n_2 result0_i__1_n_3 result0_i__1_n_4 result0_i__1_n_5 result0_i__1_n_6 result0_i__1_n_7 result0_i__1_n_8 result0_i__1_n_9 result0_i__1_n_10 result0_i__1_n_11 result0_i__1_n_12 result0_i__1_n_13 result0_i__1_n_14 result0_i__1_n_15 result0_i__1_n_16 result0_i__1_n_17 result0_i__1_n_18 result0_i__1_n_19 result0_i__1_n_20 result0_i__1_n_21 result0_i__1_n_22 result0_i__1_n_23 result0_i__1_n_24 result0_i__1_n_25 result0_i__1_n_26 result0_i__1_n_27 result0_i__1_n_28 result0_i__1_n_29 result0_i__1_n_30 result0_i__1_n_31 -autobundled
netbloc @result0_i__1_n_ 1 9 1 2190 330n
load netBundle @result0_i__2_n_ 32 result0_i__2_n_0 result0_i__2_n_1 result0_i__2_n_2 result0_i__2_n_3 result0_i__2_n_4 result0_i__2_n_5 result0_i__2_n_6 result0_i__2_n_7 result0_i__2_n_8 result0_i__2_n_9 result0_i__2_n_10 result0_i__2_n_11 result0_i__2_n_12 result0_i__2_n_13 result0_i__2_n_14 result0_i__2_n_15 result0_i__2_n_16 result0_i__2_n_17 result0_i__2_n_18 result0_i__2_n_19 result0_i__2_n_20 result0_i__2_n_21 result0_i__2_n_22 result0_i__2_n_23 result0_i__2_n_24 result0_i__2_n_25 result0_i__2_n_26 result0_i__2_n_27 result0_i__2_n_28 result0_i__2_n_29 result0_i__2_n_30 result0_i__2_n_31 -autobundled
netbloc @result0_i__2_n_ 1 9 1 2230 350n
load netBundle @result0_i__3_n_ 32 result0_i__3_n_0 result0_i__3_n_1 result0_i__3_n_2 result0_i__3_n_3 result0_i__3_n_4 result0_i__3_n_5 result0_i__3_n_6 result0_i__3_n_7 result0_i__3_n_8 result0_i__3_n_9 result0_i__3_n_10 result0_i__3_n_11 result0_i__3_n_12 result0_i__3_n_13 result0_i__3_n_14 result0_i__3_n_15 result0_i__3_n_16 result0_i__3_n_17 result0_i__3_n_18 result0_i__3_n_19 result0_i__3_n_20 result0_i__3_n_21 result0_i__3_n_22 result0_i__3_n_23 result0_i__3_n_24 result0_i__3_n_25 result0_i__3_n_26 result0_i__3_n_27 result0_i__3_n_28 result0_i__3_n_29 result0_i__3_n_30 result0_i__3_n_31 -autobundled
netbloc @result0_i__3_n_ 1 9 1 2250 370n
load netBundle @result0_i__4_n_ 32 result0_i__4_n_0 result0_i__4_n_1 result0_i__4_n_2 result0_i__4_n_3 result0_i__4_n_4 result0_i__4_n_5 result0_i__4_n_6 result0_i__4_n_7 result0_i__4_n_8 result0_i__4_n_9 result0_i__4_n_10 result0_i__4_n_11 result0_i__4_n_12 result0_i__4_n_13 result0_i__4_n_14 result0_i__4_n_15 result0_i__4_n_16 result0_i__4_n_17 result0_i__4_n_18 result0_i__4_n_19 result0_i__4_n_20 result0_i__4_n_21 result0_i__4_n_22 result0_i__4_n_23 result0_i__4_n_24 result0_i__4_n_25 result0_i__4_n_26 result0_i__4_n_27 result0_i__4_n_28 result0_i__4_n_29 result0_i__4_n_30 result0_i__4_n_31 -autobundled
netbloc @result0_i__4_n_ 1 9 1 2270 390n
levelinfo -pg 1 0 190 470 700 940 1180 1420 1630 1810 2030 2480 2600
pagesize -pg 1 -db -bbox -sgen -120 0 2720 820
show
fullfit
#
# initialize ictrl to current module rv32i_alu work:rv32i_alu:NOFILE
ictrl init topinfo |
