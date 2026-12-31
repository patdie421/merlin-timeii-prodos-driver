*
* HEXTODIGI
* Inputs:
*   A : number
* Outputs
*   Y : tens
*   X : units
           DO      ]E_HEXTODIGI
HEXTODIGI  ENT
           DO      1
           LDY     #0
:LOOP
           CMP     #10
           BCC     :DONE
           SBC     #10
           INY
           BNE     :LOOP           ; JMP :LOOP
:DONE      TAX
           RTS
           FIN


* DIGITOHEX
* Inputs:
*   Y : tens
*   X : units
           DO      ]E_DIGITOHEX
           DO      0
DIGITOHEX  ENT
           STX     :UNIT
           STY     :TENS
           TYA
           ASL
           ASL
           ASL
           CLC
           ADC     :TENS
           ADC     :TENS
           ADC     :UNIT
           RTS
:TENS      HEX     00
:UNIT      HEX     00
           FIN
           DO      1
DIGITOHEX  ENT
           TYA                     ; tens
           ASL                     ; * 2
           STA     :TMP            ; save tens*2 (1b)
           ASL                     ; * 4
           ASL                     ; * 8
           ADC     :TMP            ; * 10 (C=0 after ASL)
           STX     :TMP            ; units
           ADC     :TMP            ; tens*10 + units
           RTS
:TMP       HEX     00
           FIN
           FIN
