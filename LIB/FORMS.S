           LST     OFF
BOXZP      EQU     $EB

           DO      ]E_STATUSBAR
********************************
STATUSBAR  ENT
********************************
           LDA     #0
           STA     CH
           LDA     #23
           JSR     VTABZ
           ASCPRNT :BTTMLINE
           RTS
:BTTMLINE  ASC     " [ESC]CANCEL [ENTER]VALID",00
           FIN

           DO      ]E_BOX2
********************************
BOX2I      ENT
* inline X,Y,L,H,T(2)
********************************
           PLA
           STA     BOXZP
           PLA
           STA     BOXZP+1
           LDY     #6
:CP
           LDA     (BOXZP),Y
           STA     BOX2+2,Y
           DEY
           BNE     :CP
           LDA     BOXZP
           CLC
           ADC     #6
           TAX
           LDA     BOXZP+1
           ADC     #0
           PHA
           TXA
           PHA
           JMP     BOX2

********************************
BOX2       ENT
* centered title + window
********************************
           JMP     :BOX2
:X         HEX     00
:Y         HEX     00
:L         HEX     00
:H         HEX     00
:T         HEX     00,00
:BOX2
           LDA     BOXZP
           PHA
           LDA     BOXZP+1
           PHA
           LDA     :T
           STA     BOXZP
           LDA     :T+1
           STA     BOXZP+1

           LDX     #3
:CP
           LDA     :X,X
           STA     BOX1+3,X
           DEX
           BPL     :CP
           JSR     BOX1

           LDA     :Y
           JSR     VTABZ
           JSR     SETINV
           LDY     #0
           LDA     :L
           SEC
           SBC     (BOXZP),Y
           LSR
           CLC
           ADC     :X
           STA     CH
           LDA     (BOXZP),Y
           TAX
           INY
:LOOPTTL
           LDA     (BOXZP),Y
           JSR     COUT
           INY
           DEX
           BNE     :LOOPTTL
           JSR     SETNORM

           LDX     :X
           INX
           STX     WNDLFT
           LDX     :Y
           INX
           INX
           STX     WNDTOP
           LDX     :L
           DEX
           DEX
           STX     WNDWDTH
           LDX     :H
           DEX
           DEX
           DEX
           TXA
           CLC
           ADC     WNDTOP
           STA     WNDBTM

           PLA
           STA     BOXZP+1
           PLA
           STA     BOXZP
           JMP     HOME
           FIN

           DO      ]E_BOX1
********************************
BOX1       ENT
* frame only (H>=3, L>=3)
********************************
           JMP     :BOX
:X         HEX     00
:Y         HEX     00
:L         HEX     00
:H         HEX     00
:BOX
           LDA     :H
           SEC
           SBC     #2
           BEQ     :BOTONLY
           BCC     :BOTONLY
           STA     :MIDCNT
           LDX     #0
           JSR     :LINE
:MIDLOOP
           INC     :Y
           LDX     #3
           JSR     :LINE
           DEC     :MIDCNT
           BNE     :MIDLOOP
:BOTONLY
           INC     :Y
           LDX     #6
           JMP     :LINE
:LINE
           STX     :TBOFF
           LDA     :X
           STA     CH
           LDA     :Y
           JSR     VTABZ
           LDX     :TBOFF
           LDA     :TBL,X
           JSR     COUT
           LDA     :L
           SEC
           SBC     #2
           BEQ     :RIGHT
           BCC     :RIGHT
           TAY
:LOOP
           LDX     :TBOFF
           LDA     :TBL+1,X
           JSR     COUT
           DEY
           BNE     :LOOP
:RIGHT
           LDX     :TBOFF
           LDA     :TBL+2,X
           JMP     COUT
:TBOFF     HEX     00
:MIDCNT    HEX     00
:TBL       ASC     "._."
           ASC     "| |"
           ASC     "!_!"
           FIN
