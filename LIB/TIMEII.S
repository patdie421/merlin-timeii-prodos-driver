DATIPTR    EQU     $EB             ; zero page ptr (2 bytes)

]E_FWRREG  EQU     0
]E_REGS    EQU     0
* Auto-enable low-level helpers when required
           DO      ]E_SETIIDATE+]E_FORCE24II+]E_IISECADJ
]E_FWRREG  EQU     1
]E_REGS    EQU     1
           FIN
           DO      ]E_TGLIILEAP+]E_CLRIILEAP+]E_SETIILEAP
]E_FWRREG  EQU     1
]E_REGS    EQU     1
           FIN

]TIMEIIDBG EQU     1

*
* TIMEII CARD
*
* BASIC program used this lines to set one reg
* R=<num reg>: REM 0 (sec unit) to 12 (year tens)
* V=<val> [0-9]
* POKE BASE_A, R
* POKE BASE_B, V+16
* POKE BASE_A, R+16
* POKE BASE_A, R
*

********************************
HLDLINE    MAC
* brief:    hold command line high
* in:       X = SLOT * 16
* out:      none
* modifies: A
* notes:    macro
********************************
           LDA     #%00010000      ; 16 ($10)
           STA     BASE_B,X        ; Hold line high
           <<<

********************************
RLSLINE    MAC
* brief:    release command line
* in:       X = SLOT * 16
* out:      none
* modifies: A
* notes:    macro
********************************
           LDA     #%00000000
           STA     BASE_B,X
           <<<

********************************
RDREG      MAC
* brief:    read TIMEII register
* in:       X = SLOT * 16, Y = reg index
* out:      A = register value
* modifies: A
* notes:    macro
********************************
           TYA
           AND     #%00001111
           ORA     #%00100000
           STA     BASE_A,X
           LDA     BASE_A,X
           <<<

********************************
SHL4X
* brief:    shift slot index left by 4 into X
* in:       A = slot
* out:      X = slot * 16
* modifies: A, X
* notes:    internal global, no ENT
********************************
           ASL                     ; slot * 16 -> X
           ASL
           ASL
           ASL
           TAX
           RTS

********************************
RLSRTS
* brief:    release command line and return
* in:       X = SLOT * 16
* out:      none
* modifies: A
* notes:    internal global, no ENT
********************************
           RLSLINE                 ; release line & return
           RTS

********************************
ASL4
* brief:    shift accumulator left by 4 bits
* in:       A = value
* out:      A = value * 16
* modifies: A
* notes:    internal global, no ENT
********************************
           ASL                     ; shift A left by 4
           ASL
           ASL
           ASL
           RTS

********************************
LSR4
* brief:    shift accumulator right by 4 bits
* in:       A = value
* out:      A = value / 16
* modifies: A
* notes:    internal global, no ENT
********************************
           LSR                     ; shift A right by 4
           LSR
           LSR
           LSR
           RTS

           DO      ]E_FWRREG
********************************
FWRREG1    ENT
* brief:    write value to TIMEII register index
* in:       X = SLOT * 16, Y = reg num, A = val
* out:      none
* modifies: A
* notes:    none
********************************
           STA     :VAL            ; save value
           TYA                     ; reg num for bit mask
           AND     #%00001111      ; reg num < 16
           STA     BASE_A,X        ; select register (REG)
           LDA     :VAL            ; retrieve value
           AND     #%00001111      ; 4 bits only
           ORA     #%00010000      ; data write flag
           STA     BASE_B,X        ; store data (VAL)
           TYA
           AND     #%00001111
           ORA     #%00010000      ; REG+16 and flag
           STA     BASE_A,X
           AND     #%00001111
           STA     BASE_A,X        ; final strobe
           RTS
:VAL       HEX     00

********************************
FWRREG2    ENT
* brief:    write value to TIMEII register via REGS
* in:       X = SLOT * 16, Y = REGS idx, A = val
* out:      none
* modifies: A
* notes:    preserves Y
********************************
           STY     :SAVY           ; save Y
           PHA                     ; save A
           LDA     REGS,Y          ; TIMEII reg from REGS
           TAY                     ; index for FWRREG1
           PLA                     ; restore value
           JSR     FWRREG1
           LDY     :SAVY           ; restore Y
           RTS
:SAVY      HEX     00
           FIN

           DO      ]E_TGLIILEAP
********************************
TGLIILEAP  ENT
* brief:    toggle leap bit in DATTEN register
* in:       X = SLOT * 16
* out:      none
* modifies: A, Y
* notes:    releases line
********************************
           LDY     #DATTEN
           RDREG
           EOR     #%00000100      ; toggle leap bit
           JSR     FWRREG1
           JMP     RLSRTS
           FIN

           DO      ]E_PUTIILEAP
********************************
PUTIILEAP  ENT
* brief:    set or clear leap bit in DATTEN
* in:       X = SLOT * 16, A = 0 clr / >0 set
* out:      none
* modifies: A, Y
* notes:    releases line
********************************
           LDY     #DATTEN
           CMP     #0
           BEQ     :RESET
           RDREG
           ORA     #%00000100      ; set leap bit
           BNE     :DOIT
:RESET     RDREG
           AND     #%11111011      ; clear leap bit
:DOIT      JSR     FWRREG1
           JMP     RLSRTS
           FIN

           DO      ]E_SETIILEAP
********************************
SETIILEAP  ENT
* brief:    set leap bit in DATTEN register
* in:       X = SLOT * 16
* out:      none
* modifies: A, Y
* notes:    releases line
********************************
           LDY     #DATTEN
           RDREG
           ORA     #%00000100      ; tc bit
           JSR     FWRREG1
           JMP     RLSRTS
           FIN

           DO      ]E_CLRIILEAP
********************************
CLRIILEAP  ENT
* brief:    clear leap bit in DATTEN register
* in:       X = SLOT * 16
* out:      none
* modifies: A, Y
* notes:    releases line
********************************
           LDY     #DATTEN
           RDREG
           AND     #%11111011      ; tc bit
           JSR     FWRREG1
           JMP     RLSRTS
           FIN

           DO      ]E_GETIILEAP
********************************
GETIILEAP  ENT
* brief:    read leap bit from DATTEN register
* in:       X = SLOT * 16
* out:      C = 1 leap, 0 not leap
* modifies: A, Y
* notes:    releases line
********************************
           LDY     #DATTEN
           RDREG
           AND     #%00000100      ; tc bit
           BEQ     :NO
           SEC
           BCS     :EXIT
:NO        CLC
:EXIT      JMP     RLSRTS
           FIN

           DO      ]E_SETIIDATE
********************************
SETIIDATE  ENT
* brief:    write date and time to TIMEII card
* in:       IISLOT, DATIDATE (or A / X*16)
* out:      none
* modifies: A, X, Y
* notes:    no self-mod, ZP safe
********************************
           LDA     IISLOT          ; slot -> A
SETIIDATE1 ENT
           JSR     SHL4X           ; X = slot * 16
SETIIDATE2 ENT
           LDA     DATIPTR         ; save old DATIPTR
           PHA
           LDA     DATIPTR+1
           PHA
           LDA     DATIDATE        ; load DATI pointer
           STA     DATIPTR
           LDA     DATIDATE+1
           STA     DATIPTR+1

           LDY     #0              ; leap flag
           LDA     (DATIPTR),Y
           STA     :LEA

           HLDLINE
           LDY     #5              ; MINUTE FIRST
:LOOP      TYA                     ; save loop index
           PHA
           LDA     (DATIPTR),Y
           JSR     :SETII2REG
           PLA                     ; restore loop index
           TAY
           DEY
           BNE     :LOOP

* finally write Day of Week
           LDY     #7
           LDA     (DATIPTR),Y
           LDY     #0
           JSR     FWRREG2

           PLA                     ; restore DATIPTR
           STA     DATIPTR+1
           PLA
           STA     DATIPTR
           JMP     RLSRTS

********************************
:SETII2REG
* brief:    write 2 registers from 1 DATI byte
* in:       A = byte, Y = idx, X = slot*16
* out:      none
* modifies: A
* notes:    preserves X, Y
********************************
           STY     :SAVY
           STX     :SAVX
           JSR     HEXTODIGI       ; A -> X (uni), Y (tens)
           STY     :TEN
           STX     :UNI
           LDX     :SAVX
           LDA     :SAVY
           ASL                     ; REGS index = Y*2
           TAY

* write Units
           LDA     :UNI
           JSR     FWRREG2
           INY

* write Tens + flags
           LDA     :TEN
           CPY     #9              ; hour tens -> 24H
           BNE     :IINEXT
           ORA     #%00001000
           BNE     :WRTEN
:IINEXT    CPY     #7              ; date tens -> leap
           BNE     :WRTEN
           ORA     :LEA
:WRTEN     JSR     FWRREG2
           LDX     :SAVX
           LDY     :SAVY
           RTS
:UNI       HEX     00
:TEN       HEX     00
:LEA       HEX     00
:SAVX      HEX     00
:SAVY      HEX     00
           FIN

           DO      ]E_IISECADJ
********************************
IIZEROS    ENT
* brief:    reset TIMEII seconds registers
* in:       IISLOT, Y = 1/2/3 (or A / X*16)
* out:      none
* modifies: A, X, Y
* notes:    1=UNI, 2=TEN, 3=BOTH
********************************
           LDA     IISLOT
IIZEROS1   ENT
           JSR     SHL4X
IIZEROS2   ENT
           TYA                     ; 1=UNI, 2=TEN, 3=BOTH
           LSR                     ; C = bit 0 (units)
           PHA
           BCC     :TENS
           LDY     #SECUNI
           LDA     #0
           JSR     FWRREG1
:TENS      PLA
           LSR                     ; C = bit 1 (tens)
           BCC     :EXIT
           LDY     #SECTEN
           LDA     #0
           JSR     FWRREG1
:EXIT      JMP     RLSRTS

********************************
II30ADJ    ENT
* brief:    pulse TIMEII +/-30s adjustment
* in:       IISLOT (or A / X*16)
* out:      none
* modifies: A, X, Y
* notes:    uses WAIT ~42ms
********************************
           LDA     IISLOT
II30ADJ1   ENT
           JSR     SHL4X
II30ADJ2   ENT
           LDA     #32             ; +/-30s pulse
           STA     BASE_B,X
           LDA     #$80            ; delay ~42ms (>31.25ms)
           JSR     WAIT
           LDA     #0              ; end pulse
           STA     BASE_B,X
           RTS
           FIN

           DO      ]E_REGS
REGS
* TIMEII regs to update (matches DATI order)
           DFB     DAYWEE,0        ; 0: 0,1
           DFB     YEAUNI,YEATEN   ; 1: 2,3
           DFB     MONUNI,MONTEN   ; 2: 4,5
           DFB     DATUNI,DATTEN   ; 3: 6,7
           DFB     HOUUNI,HOUTEN   ; 4: 8,9
           DFB     MINUNI,MINTEN   ; 5: 10,11
           DFB     SECUNI,SECTEN   ; 6: 12,13
           FIN

           DO      ]E_GETIIDATE
********************************
GETIIDATE  ENT
* brief:    read date and time in 24H format
* in:       IISLOT (or A / X*16)
* out:      TIMEII buffer
* modifies: A, X, Y
* notes:    updates HEXLEA
********************************
           LDA     IISLOT
GETIIDATE1 ENT
           JSR     SHL4X
GETIIDATE2 ENT
           LDA     #0              ; write counter
           STA     :COUNTER
           HLDLINE
           LDY     #SECUNI         ; first register
:LOOP      TYA
           STA     BASE_A,X
           LDA     BASE_A,X
           AND     #%00001111      ; low 4 bits
           STA     :AVAL
           CPY     #DAYWEE         ; day of week has no tens
           BNE     :NEXT1
           LDA     #0
           STA     :BVAL
           BEQ     :NEXT4
:NEXT1     INY                     ; read tens
           TYA
           STA     BASE_A,X
           LDA     BASE_A,X
           AND     #%00001111
           STA     :BVAL
           CPY     #HOUTEN         ; 12/24H & AM/PM flags
           BNE     :NEXT2
           AND     #%00001000
           BNE     :NEXT3
           LDA     :BVAL
           AND     #%00000100      ; 1 = PM
           BEQ     :NEXT3
           LDA     :BVAL
           AND     #%00000011
           JSR     ASL4
           ORA     :AVAL
           SED                     ; BCD + 12h
           CLC
           ADC     #12
           PHA
           CLD
           AND     #%00001111
           STA     :AVAL
           PLA
           JSR     LSR4
           AND     #%00000011
           STA     :BVAL
           JMP     :NEXT4
:NEXT2     CPY     #DATTEN         ; leap bit
           BNE     :NEXT4
           LDA     :BVAL
           AND     #%00000100      ; tc bit: 1 = leap
           BEQ     :NLEAP
           LDA     #$FF
           BNE     :STOLEAP
:NLEAP     LDA     #$00
:STOLEAP   STA     HEXLEA
:NEXT3     LDA     :BVAL           ; mask tens flags
           AND     #%0011
           STA     :BVAL
:NEXT4     LDA     :BVAL           ; BVAL*10 + AVAL
           ASL
           ASL
           ASL
           CLC
           ADC     :BVAL
           ADC     :BVAL
           ADC     :AVAL
           STY     :BVAL
           LDY     :COUNTER
           STA     TIMEII,Y
           INC     :COUNTER
           LDY     :BVAL
           INY
           CPY     #YEATEN
           BPL     :DONE           ; JMP trampoline (range)
           JMP     :LOOP
:DONE      JMP     RLSRTS
:COUNTER   HEX     00
:AVAL      HEX     00
:BVAL      HEX     00
           FIN

           DO      ]E_ISIIDATE
********************************
ISIIDATE   ENT
* brief:    validate TIMEII buffer ranges
* in:       TIMEII buffer
* out:      C = 0 valid, 1 error
* modifies: A, X, Y
* notes:    A=$FF if valid
********************************
           LDY     #0
           LDX     #0
:LOOP      LDA     TIMEII,Y
           CMP     :VALDVAL,X
           BCC     :ERROR          ; < min
           INX
           CMP     :VALDVAL,X
           BCS     :ERROR          ; >= max
           INX
           INY
           CPY     #7
           BNE     :LOOP
           CLC
           LDA     #$FF
           RTS
:ERROR     TYA
           SEC
           RTS
* Bounds [min, max): sec, min, h, dow, day, month, year
:VALDVAL   DFB     0,60,0,60,0,24,0,7,1,32,1,13,0,100
           FIN

           DO      ]E_PRNIIDATE
********************************
PRNIIDATE  ENT
* brief:    print TIMEII date and time
* in:       TIMEII buffer
* out:      none
* modifies: A, X, Y
* notes:    uses PRINTDEC
********************************
           LDY     #6
           LDA     TIMEII,Y
           JSR     PRINTDEC
           LDA     #"-"
           JSR     COUT
           DEY
           LDA     TIMEII,Y
           JSR     PRINTDEC
           LDA     #"-"
           JSR     COUT
           DEY
           LDA     TIMEII,Y
           JSR     PRINTDEC
           LDA     #" "
           JSR     COUT
PRNIITIME  ENT
           LDY     #2
           LDA     TIMEII,Y
           JSR     PRINTDEC
           LDA     #":"
           JSR     COUT
           DEY
           LDA     TIMEII,Y
           JSR     PRINTDEC
           LDA     #":"
           JSR     COUT
           DEY
           LDA     TIMEII,Y
           JSR     PRINTDEC
           RTS
           FIN

           DO      ]E_PRNIIDATE1
********************************
PRNIIDATEA ENT
* brief:    print TIMEII via ASCII buffer
* in:       TIMEII buffer
* out:      none
* modifies: A, X, Y
* notes:    calls TOIIDATEASC
********************************
           JSR     TOIIDATEASC
           LDY     #0
:PRNLOOP   LDA     DATEIIASC,Y
           BEQ     :END
           JSR     COUT
           INY
           BNE     :PRNLOOP
:END       RTS

********************************
TOIIDATEASC ENT
* brief:    format TIMEII into ASCII buffer
* in:       TIMEII buffer
* out:      DATEIIASC string
* modifies: A, X, Y
* notes:    null-terminated
********************************
           LDX     #0
           STX     :PTR
:LOOP      LDA     :TDATE,X
           CMP     #$FF
           BEQ     :END
           CMP     #10
           BCC     :INDEX
           LDY     :PTR
           STA     DATEIIASC,Y
           INC     :PTR
           BNE     :NEXT
:INDEX     STX     :SAV
           TAY
           LDA     TIMEII,Y
           JSR     HEXTODIGI
           STX     :NUM
           STY     :NUM+1
           LDX     #2
           LDY     :PTR
:LOOP1     LDA     #"0"
           CLC
           ADC     :NUM-1,X
           STA     DATEIIASC,Y
           INY
           DEX
           BNE     :LOOP1
           STY     :PTR
           LDX     :SAV
:NEXT      INX
           BNE     :LOOP
:END       RTS
:SAV       HEX     00
:NUM       HEX     00,00
:PTR       HEX     00
:TDATE     DFB     6,"/",5,"/",4," "
           DFB     2,":",1,":",0,$FF
DATEIIASC  ENT
           ASC     "XX/XX/XX XX:XX:XX",00
           FIN

           DO      ]E_FORCE24II
********************************
FORCE24II  ENT
* brief:    convert TIMEII card to 24H mode
* in:       A = slot
* out:      none
* modifies: A, X, Y
* notes:    releases line
********************************
           JSR     SHL4X
           HLDLINE
           LDA     #HOUTEN         ; read hour ten
           STA     BASE_A,X
           LDA     BASE_A,X
           TAY
           AND     #%00001000      ; already 24H?
           BNE     :DONE
           TYA
           AND     #%00000100      ; AM or PM
           BNE     :NEXT
           TYA
           AND     #%00000011
           CLC
           BCC     :SET24
:NEXT      TYA                     ; PM: add 12 in BCD
           AND     #%00000011
           JSR     ASL4
           STA     :TMP
           LDA     #HOUUNI
           STA     BASE_A,X
           LDA     BASE_A,X
           AND     #%00001111
           ORA     :TMP
           SED                     ; BCD + 12h
           CLC
           ADC     #12
           CLD
           PHA
           AND     #%00001111      ; write UNI
           LDY     #HOUUNI
           JSR     FWRREG1
           PLA                     ; write TEN
           JSR     LSR4
:SET24     ORA     #%00001000      ; tb bit to 1
           LDY     #HOUTEN
           JSR     FWRREG1
:DONE      JMP     RLSRTS
:TMP       HEX     00
           FIN

DATIDATE   ENT
           HEX     FF,FF           ; DATI struct pointer
IISLOT     ENT
           HEX     FF              ; slot of TIMEII card
TIMEII                             ; copy of date/time
DECSEC     HEX     00              ; seconds
DECMIN     HEX     00              ; minutes
DECHOU     HEX     00              ; hour
DECDOW     HEX     00              ; day of week
DECDAY     HEX     00              ; day
DECMON     HEX     00              ; month
DECYEA     HEX     00              ; year
HEXLEA     HEX     00              ; leap flag

