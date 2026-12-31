           DO      ]E_STRPRINT
********************************
STRPRINT   ENT
* print Pascal string (+3/+4)
********************************
           JMP     :GO
           HEX     00,00
:GO        PHAXY
           PHZP4B  $EB
           LDY     #0
           LDA     STRPRINT+3
           STA     $EB
           LDA     STRPRINT+4
           STA     $EC
           LDA     ($EB),Y
           BEQ     :EXIT
           TAX
:LP        INY
           LDA     ($EB),Y
           ORA     #$80
           JSR     COUT
           DEX
           BNE     :LP
:EXIT      PLZP4B  $EB
           PLYXA
           RTS
           FIN

           DO      ]E_STRCMP1
********************************
STRCMP1    ENT
* cmp 2 Pascal str; C=0 eq
********************************
           JMP     :GO
:S1        HEX     00,00
:S2        HEX     00,00
:GO        PHAXY
           PHZP4B  $EB
           LDX     #3
:CP        LDA     :S1,X
           STA     $EB,X
           DEX
           BPL     :CP
           LDY     #0
           LDA     ($EB),Y
           CMP     ($ED),Y
           BNE     :NO
           TAY
           BEQ     :OK
:LP        LDA     ($EB),Y
           CMP     ($ED),Y
           BNE     :NO
           DEY
           BNE     :LP
:OK        CLC
           BCC     :EXIT
:NO        SEC
:EXIT      PLZP4B  $EB
           PLYXA
           RTS
           FIN

           DO      ]E_STRSWITH1
********************************
STRSWITH1  ENT
* prefix check; C=0 match
********************************
           JMP     :GO
:STR       HEX     00,00
:PRE       HEX     00,00
:GO        PHZP4B  $EB
           LDX     #3
:CP        LDA     :STR,X
           STA     $EB,X
           DEX
           BPL     :CP
           LDY     #0
           LDA     ($ED),Y
           BEQ     :OK
           TAX
           CMP     ($EB),Y
           BEQ     :EQN
           BCS     :NO
:EQN       INY
:LP        LDA     ($ED),Y
           CMP     ($EB),Y
           BNE     :NO
           INY
           DEX
           BNE     :LP
:OK        CLC
           BCC     :EXIT
:NO        SEC
:EXIT      PLZP4B  $EB
           RTS
           FIN

           DO      ]E_STREWITH1
********************************
STREWITH1  ENT
* suffix check; C=0 match
********************************
           JMP     :GO
:STR       HEX     00,00
:SUF       HEX     00,00
:GO        PHZP4B  $EB
           LDX     #3
:CP        LDA     :STR,X
           STA     $EB,X
           DEX
           BPL     :CP
           LDY     #0
           LDA     ($ED),Y
           BEQ     :OK
           STA     :LSUF
           TAX
           LDA     ($EB),Y
           CMP     :LSUF
           BCC     :NO
           STA     :LSTR
:LP        LDY     :LSTR
           LDA     ($EB),Y
           LDY     :LSUF
           CMP     ($ED),Y
           BNE     :NO
           DEX
           BEQ     :OK
           DEC     :LSTR
           DEC     :LSUF
           BNE     :LP
:OK        CLC
           BCC     :EXIT
:NO        SEC
:EXIT      PLZP4B  $EB
           RTS
:LSTR      HEX     00
:LSUF      HEX     00
           FIN

           DO      ]E_STRCPY1
********************************
STRCPY1    ENT
* copy Pascal str; OPT 0/1/2
********************************
           JMP     :GO
:SRC       HEX     00,00
:DST       HEX     00,00
:OPT       HEX     00
:GO        PHZP4B  $EB
           LDX     #3
:CP        LDA     :SRC,X
           STA     $EB,X
           DEX
           BPL     :CP
           LDY     #0
           LDA     ($EB),Y
           STA     ($ED),Y
           TAY
           BEQ     :EXIT
           LDX     :OPT
:LP        LDA     ($EB),Y
           CPX     #1
           BNE     :O2
           ORA     #$80
           BNE     :ST
:O2        CPX     #2
           BNE     :ST
           AND     #$7F
:ST        STA     ($ED),Y
           DEY
           BNE     :LP
:EXIT      PLZP4B  $EB
           RTS
           FIN

           DO      ]E_STRCAT1
********************************
STRCAT1    ENT
* cat SRC to DST; C=0 ok
********************************
           JMP     :GO
:DST       HEX     00,00
:SRC       HEX     00,00
:GO        PHZP4B  $EB
           LDX     #3
:CP        LDA     :DST,X
           STA     $EB,X
           DEX
           BPL     :CP
           LDY     #0
           LDA     ($ED),Y
           BEQ     :OK
           TAX
           LDA     ($EB),Y
           PHA
           CLC
           ADC     ($ED),Y
           BCS     :OVF
           STA     ($EB),Y
           PLA
           CLC
           ADC     $EB
           STA     $EB
           BCC     :NOINC
           INC     $EC
:NOINC     LDY     #1
:LP        LDA     ($ED),Y
           STA     ($EB),Y
           INY
           DEX
           BNE     :LP
:OK        CLC
           BCC     :EXIT
:OVF       PLA
           SEC
:EXIT      PLZP4B  $EB
           RTS
           FIN

