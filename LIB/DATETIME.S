           LST     OFF
* DATE / TIME utils
FRSTCENT   EQU     19

           DO      ]E_GETDAYOFW
********************************
GETDAYOFW  ENT
* in: :DD,:MM,:CC,:YY
* out: A=0..6 (0=Sun), X=CC
********************************
           CLC
           BCC     :START
:DD        HEX     00
:MM        HEX     00
:CC        HEX     00
:YY        HEX     00
:START
           LDA     :CC
           AND     #3
           TAX
           LDA     :YY
           LSR
           LSR
           CLC
           ADC     :YY
           ADC     :DD
           ADC     :CENT,X
           STA     :S
           LDX     :CC
           LDY     :YY
           JSR     ISLEAP
           LDY     :MM
           LDA     :S
           BCC     :N
           CPY     #3
           BCS     :N
           ADC     #6
:N         CLC
           ADC     :MONTH-1,Y
           SEC
:L         SBC     #7
           BCS     :L
           ADC     #7
           RTS
:MONTH     DFB     4,0,0,3,5,1,3,6,2,4,0,2
:CENT      DFB     2,0,5,3
:S         HEX     00
           FIN

           DO      ]E_ISLEAP
********************************
ISLEAP     ENT
* in: X=CC, Y=YY
* out: C=1 leap; A mod, X/Y ok
********************************
           TYA
           BNE     :Y4
           TXA
:Y4        AND     #%00000011
           BNE     :NO
           SEC
           RTS
:NO        CLC
           RTS
           FIN

           DO      ]E_GETCENT
********************************
GETCENT    ENT
* in: :DD,:MM,:DOW,:YY, Y=$FF
* out: A=cent/$FF, Y=0/$FF
********************************
           CLC
           BCC     :START
:DD        HEX     00
:MM        HEX     00
:DOW       HEX     00
:YY        HEX     00
:START
           STY     :OPT
           LDX     #3
:CP        LDA     :DD,X
           STA     GETDAYOFW+3,X
           DEX
           BPL     :CP
           LDX     #FRSTCENT
:LOOP
           STX     GETDAYOFW+5
           JSR     GETDAYOFW
           CMP     :DOW
           BEQ     :DONE
           INX
           CPX     #FRSTCENT+5
           BNE     :LOOP
           LDA     #$FF
           RTS
:DONE
           LDA     :OPT
           CMP     #$FF
           BNE     :RET
           LDY     :YY
           JSR     ISLEAP
           BCS     :LEAP
           LDY     #0
           BCC     :RET
:LEAP      LDY     #$FF
:RET       TXA
           RTS
:OPT       HEX     00
           FIN

