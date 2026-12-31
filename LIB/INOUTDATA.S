           LST     OFF
]TEST      EQU     0
           DO      ]TEST
           USE     INCLUDES.H
           USE     MONITOR.H
           USE     MEM.H
           FIN

_XSAV_     DFB     $00
_YSAV_     DFB     $00

           DO      ]E_GET1NUM
********************************
GET1NUM    ENT
* read 1 digit; C=1 ctrl-c
********************************
           STX     _XSAV_
           STY     _YSAV_
:GCHAR     JSR     :RDKEY
           CMP     #$83
           BNE     :NEXT1
           LDA     #0
           SEC
           BCS     :DONE
:NEXT1     CMP     #"0"
           BCC     :GCHAR
           CMP     #"9"+1
           BCS     :GCHAR
           JSR     COUT
           CLC
:DONE      LDX     _XSAV_
           LDY     _YSAV_
           RTS
:RDKEY     DO      ]E_MYGETKEY
           JMP     MYGETKEY1
           ELSE
           JMP     GETKEY
           FIN
           FIN

           DO      ]E_GETNUMS
********************************
GETNUMS    ENT
* read up to 8 digits
********************************
           STX     _XSAV_
           STY     _YSAV_
           CMP     #0
           BNE     :INIT1
           SEC
           RTS
:INIT1     CMP     #9
           BCC     :INIT2
           LDA     #8
:INIT2     STA     :AVAL
           LDX     $24
           LDY     :AVAL
           LDA     #"_"
:LOOP0     JSR     COUT
           DEY
           BNE     :LOOP0
           STX     $24
           LDY     #0
:GCHAR     JSR     BELL
:GCHAR1    STY     :BVAL
           JSR     :RDKEY
           LDY     :BVAL
           CMP     #$83
           BNE     :NEXT1
           LDA     #0
           SEC
           RTS
:NEXT1     CMP     #$8D
           BEQ     :EXIT
           CMP     #$88
           BEQ     :BSPACE
           CMP     #$FF
           BNE     :NEXT
           LDA     #$88
:BSPACE    CPY     #0
           BEQ     :GCHAR
           DEY
           LDA     #"_"
           JSR     :ERASE
           BCC     :GCHAR1
:NEXT      CPY     :AVAL
           BEQ     :GCHAR
           CMP     #"0"
           BCC     :GCHAR
           CMP     #"9"+1
           BCS     :GCHAR
           JSR     COUT
           AND     #%00001111
           STA     SGETNUMB,Y
           INY
           BCC     :GCHAR1
:EXIT      TYA
           TAX
           STA     :NBCARS
           LSR     A
           BCC     :EXIT1
:LOOP      DEY
           LDA     SGETNUMB,Y
           STA     SGETNUMB,X
           DEX
           BNE     :LOOP
           LDA     #0
           STA     SGETNUMB
           INC     :NBCARS
:EXIT1     CLC
           LDX     _XSAV_
           LDY     _YSAV_
           LDA     :NBCARS
           RTS
:ERASE     PHA
           LDA     #$88
           JSR     COUT
           PLA
           JSR     COUT
           LDA     #$88
           JSR     COUT
           CLC
           RTS
:RDKEY     DO      ]E_MYGETKEY
           JMP     MYGETKEY1
           ELSE
           JMP     GETKEY
           FIN
:NBCARS    DFB     $00
:AVAL      HEX     00
:BVAL      HEX     00
SGETNUMB   ENT
           DS      8
           FIN

           DO      ]E_GETPATH2
PATHMXC    EQU     64
********************************
GETPATH2   ENT
* line edit up to 64 chars
********************************
           STX     _XSAV_
           STY     _YSAV_
           CMP     #PATHMXC
           BCC     :NEXT
           LDA     #PATHMXC
:NEXT      STA     :AVAL
:GCHAR     JSR     BELL
:GCHAR1    STY     :BVAL
           JSR     :RDKEY
           LDY     :BVAL
           CMP     #$83
           BNE     :NEXT1
           LDA     #0
           SEC
           RTS
:NEXT1     CMP     #$8D
           BEQ     :EXIT
           CMP     #$95
           BEQ     :RARROW
           CMP     #$88
           BEQ     :LARROW
           CMP     #$FF
           BNE     :NEXT2
:BSPACE    LDA     PATHSTR
           BEQ     :GCHAR
           CPY     #0
           BEQ     :GCHAR
           DEY
           LDA     #$88
           JSR     COUT
           JSR     :DELCHAR
           JSR     :PRNTFROM
           JMP     :GCHAR1
:LARROW    CPY     #0
           BEQ     :GCHAR
           DEY
           LDA     #$88
           BNE     :OUT
:RARROW    CPY     PATHSTR
           BEQ     :GCHAR
           INY
:OUT       JSR     COUT
           JMP     :GCHAR1
:NEXT2     LDX     :AVAL
           CPX     PATHSTR
           BEQ     :GCHAR
           CMP     #"."
           BCC     :GCHAR
           CMP     #"9"+1
           BCC     :OK
           CMP     #"A"
           BCC     :GCHAR
           CMP     #"Z"+1
           BCC     :OK
           CMP     #"a"
           BCC     :GCHAR
           CMP     #"z"+1
           BCS     :GCHAR
:OK        JSR     :INSCHAR
           JSR     :PRNTFROM
           INY
           LDA     #$95
           BNE     :OUT
:EXIT      CLC
           LDX     _XSAV_
           LDY     _YSAV_
           RTS
:DELCHAR   DEC     PATHSTR
           STY     :YPOS
:DELLOOP   CPY     PATHSTR
           BEQ     :DELEXIT
           LDA     PATHSTR+1,Y
           STA     PATHSTR,Y
           INY
           BNE     :DELLOOP
:DELEXIT   LDY     :YPOS
           RTS
:INSCHAR   PHA
           INC     PATHSTR
           LDX     PATHSTR
           STY     :YPOS
:INSLOOP   CPX     :YPOS
           BEQ     :INSTEXIT
           LDA     PATHSTR-1,X
           STA     PATHSTR,X
           DEX
           BNE     :INSLOOP
:INSTEXIT  PLA
           STA     PATHSTR,Y
           INY
           RTS
:PRNTFROM  TYA
           TAX
:PRNTLOOP  CPX     PATHSTR
           BEQ     :PRNTEXIT
           LDA     PATHSTR,X
           JSR     COUT
           INX
           BNE     :PRNTLOOP
:PRNTEXIT  RTS
:RDKEY     DO      ]E_MYGETKEY
           JMP     MYGETKEY1
           ELSE
           JMP     GETKEY
           FIN
:YPOS      HEX     00
:BVAL      HEX     00
:AVAL      HEX     00
PATHNBC
PATHSTR    DS      PATHMXC+1
           FIN

           DO      ]E_PRINTDEC
********************************
PRINTDEC   ENT
* print byte as BCD hex
********************************
           STX     _XSAV_
           STY     _YSAV_
           STA     :ASAV
           STA     :BIN
           SED
           LDA     #0
           STA     :BCD
           LDX     #8
:CNVBIT    ASL     :BIN
           LDA     :BCD
           ADC     :BCD
           STA     :BCD
           DEX
           BNE     :CNVBIT
           CLD
           LDA     :BCD
           JSR     PRBYTE
           LDA     :ASAV
           LDX     _XSAV_
           LDY     _YSAV_
           RTS
:ASAV      DFB     $00
:BIN       DFB     $00
:BCD       DFB     $00
           FIN

           DO      ]E_PRINT0
]PTR       EQU     $EB
]STRPTR    EQU     $ED
********************************
PRINT0     ENT
* print 0-term inline str
********************************
           STX     _XSAV_
           STY     _YSAV_
           STA     :ASAV
           PLA
           STA     ]PTR
           PLA
           STA     ]PTR+1
           INC     ]PTR
           BNE     :NEXT
           INC     ]PTR+1
:NEXT      LDY     #1
           LDA     (]PTR),Y
           STA     ]STRPTR+1
           DEY
           LDA     (]PTR),Y
           STA     ]STRPTR
:LOOP      LDA     (]STRPTR),Y
           BEQ     :EXIT
           ORA     #%10000000
           JSR     COUT
           INY
           BNE     :LOOP
:EXIT      LDA     ]PTR
           CLC
           ADC     #1
           TAX
           LDA     ]PTR+1
           ADC     #0
           PHA
           TXA
           PHA
           LDA     :ASAV
           LDY     _YSAV_
           LDX     _XSAV_
           RTS
:ASAV      DFB     $00
           FIN

           DO      ]E_GETSTRW1
********************************
GETSTRW1   ENT
* x;y;h;l;strbuff;max
********************************
_ADDRP     EQU     $ED
_LCHARS    EQU     $EB
           JMP     :START
:ADDRP     HEX     00,00
:MAXCHRS   HEX     00
:LCHARS    HEX     00,00
:START
           JSR     HOME
           LDX     #3
:SAVZP     LDA     $EB,X
           STA     :SAV_ZP,X
           DEX
           BPL     :SAVZP

           LDA     :ADDRP
           STA     _ADDRP
           LDA     :ADDRP+1
           STA     _ADDRP+1
           LDA     :LCHARS
           STA     _LCHARS
           LDA     :LCHARS+1
           STA     _LCHARS+1

           LDY     #0
           LDA     (_ADDRP),Y
           STA     :CURSOR
           BEQ     :LOOP
           INY
:PRNT      LDA     (_ADDRP),Y
           JSR     COUT
           CPY     :CURSOR
           BEQ     :LOOP
           INY
           BNE     :PRNT
:LOOP      JSR     MYGETKEY1
           LDY     #0
           A_EQU   #$8D;:OKEXIT
           A_EQU   #$1B;:OKEXIT
           A_EQU   #$88;:BSKEY
           A_EQU   #$FF;:BS_FF
           A_EQU   #$9B;:KOEXIT1
           A_EQU   #$83;:KOEXIT2
           A_ISINP _LCHARS;:CHAROK
           A_UBTW  #"a";#"z";:CHARMOK
           A_UBTW  #"A";#"Z";:CHAROK
           A_UBTW  #"0";#"9";:CHAROK
           JMP     :LOOP
:BS_FF     LDA     #$88
:BSKEY     LDY     :CURSOR
           BEQ     :LOOP
           TAY
           JSR     COUT
           LDA     #" "
           JSR     COUT
           TYA
           JSR     COUT
           DEC     :CURSOR
           JMP     :LOOP
:CHARMOK   AND     #$DF
:CHAROK    LDY     :CURSOR
           CPY     :MAXCHRS
           BEQ     :LOOP
           INY
           STA     (_ADDRP),Y
           JSR     COUT
           INC     :CURSOR
           JMP     :LOOP
:OKEXIT    LDA     :CURSOR
           LDY     #0
           STA     (_ADDRP),Y
           CLC
           BCC     :EXIT
:KOEXIT1   LDA     #$00
           BEQ     :KOEXIT
:KOEXIT2   LDA     #$FF
:KOEXIT    SEC
:EXIT      PHP
           PHA
           LDX     #3
:RESZP     LDA     :SAV_ZP,X
           STA     $EB,X
           DEX
           BPL     :RESZP
           PLA
           PLP
           RTS
:CURSOR    HEX     00
:SAV_ZP    HEX     00,00,00,00
           FIN

           DO      ]E_CROUT2
********************************
CROUT2     ENT
* print two CRs
********************************
           JSR     CROUT
           JMP     CROUT
           FIN

DEFTIMING  EQU     $1E
           DO      ]E_MYGETKEY
********************************
MYGETKEY1  ENT
* poll key with blink cursor
********************************
           PHXY
           LDY     CH
           LDA     (BASL),Y
           STA     CURCH
:MYGETKEY  JSR     MYGETKEY
           BEQ     :MYGETKEY
           STA     :SAVA
           PLYX
           LDA     :SAVA
           RTS
:SAVA      HEX     00

MYGETKEY   ENT
           BIT     $C000
           BPL     :NEXT
           LDA     $C000
           BIT     $C010
           TAX
           LDA     #1
           STA     TOGGLE
           JSR     DISPCUR
           TXA
           RTS
:NEXT      DEC     COUNTER1
           BEQ     :NEXT1
:RET0      LDA     #0
           RTS
:NEXT1     DEC     COUNTER2
           BNE     :RET0
GKTIMING   ENT
           LDA     #DEFTIMING
           STA     COUNTER2
           INC     TOGGLE
GKCALLBACK ENT
           JSR     GKNOPCB
           LDX     #0
DISPCUR    LDA     #%00000001
           AND     TOGGLE
           BNE     :CUROFF
           LDA     #$FF
           BNE     :DRAW
:CUROFF    LDA     CURCH
:DRAW      LDY     CH
           STA     (BASL),Y
           TXA
           RTS
GKNOPCB    ENT
           RTS

COUNTER1   HEX     FF
COUNTER2   DFB     DEFTIMING
TOGGLE     HEX     01
CURCH      HEX     20
           FIN

