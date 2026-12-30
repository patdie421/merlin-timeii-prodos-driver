           DO      ]E_STRPRINT
********************************
STRPRINT   ENT
*
* print a Pascal string
* 
* in: STRPRINT+3, STRPRINT+4 - string address
* out: -
* A,X,Y backuped on stack and restored
* zero page $ED/$EE backuped on stack and restored
*
********************************
           JMP     :STRPRINT
           HEX     00
           HEX     00
:STRPRINT
           PHAXY                   ; save A,X and Y to stack
           PHZPP   $ED

           LDY     #0              ; string offset

           LDA     STRPRINT+3      ; point to string
           STA     $ED
           LDA     STRPRINT+4
           STA     $ED+1

           LDA     ($ED),Y         ; get string size
           BEQ     :EXIT           ; if 0 exit
           TAX                     ; string counter
           INY                     ; to first char
:LOOP
           LDA     ($ED),Y
           ORA     #%10000000      ; to Apple "normal" char
           JSR     COUT
           INY
           DEX
           BNE     :LOOP
:EXIT
           PLZPP   $ED
           PLYXA
           RTS
           FIN


           DO      ]E_STRCMP1
********************************
STRCMP1    ENT
*
* compare 2 Pascal strings
*
* in: STRCMP1+3, STRCMP1+4 - first string address
* in: STRCMP1+5, STRCMP1+6 - second string address
* out: Carry flag - clear => equal, set => not equal
* A,X,Y backuped on stack and restored
* zero page $ED/$EE backuped on stack and restored
*
* self modified code
*
********************************
           JMP     :STRCMP1
:STR1      HEX     00,00
:STR2      HEX     00,00
:STRCMP1
           PHAXY
           PHZPP   $ED
           LDA     :STR1
           STA     :_STR11+1
           STA     :_STR12+1
           LDA     :STR1+1
           STA     :_STR11+2
           STA     :_STR12+2
           LDA     :STR2
           STA     :_STR21+1
           LDA     :STR2+1
           STA     :_STR21+2
           STA     $ED
           LDA     :STR2+1
           STA     $EE

           LDY     #$00
:_STR11    LDA     $FFFF,Y         ; len of str1
           CMP     ($ED),Y         ; compare with len of str2
           BNE     :NOTEQU

           TAX                     ; char count (0 => both empty => equal)
           BEQ     :EQU
           LDY     #$01            ; start at first character
:LOOP
:_STR12    LDA     $FFFF,Y
:_STR21    CMP     $FFFF,Y
           BNE     :NOTEQU
           INY
           DEX
           BNE     :LOOP
:EQU
           CLC
           JMP     :EXIT
:NOTEQU
           SEC
:EXIT
           PLZPP   $ED
           PLYXA

           RTS
           FIN


           DO      ]E_STRSWITH1
********************************
STRSWITH1  ENT
*
* check if string start with sub-string
* 
* in: STRSWITH1+3, STRSWITH1+4 - string address
* in: STRSWITH1+5, STRSWITH1+6 - prefix address
* out: Carry flag - clear => match, set => no match
* A,X,Y modified
* zero page $ED/$EE backuped on stack and restored
*
********************************
           JMP     :STRSWITH1
:STRING    HEX     00,00
:START     HEX     00,00
:STRSWITH1
           PHZPP   $EB
           PHZPP   $ED

           LDA     :STRING
           STA     $EB
           LDA     :STRING+1
           STA     $EC
           LDA     :START
           STA     $ED
           LDA     :START+1
           STA     $EE

           LDY     #$00
           LDA     ($ED),Y         ; len of prefix (:START)
           BEQ     :EQU            ; empty prefix always matches
           TAX
           CMP     ($EB),Y         ; compare prefix len with string len
           BCC     :OKLEN          ; prefix len < string len
           BNE     :NOTEQU         ; prefix len > string len
:OKLEN
           INY                     ; Y = 1 (first char)
:LOOP
           LDA     ($ED),Y
           CMP     ($EB),Y
           BNE     :NOTEQU
           INY
           DEX
           BNE     :LOOP
:EQU
           CLC
           JMP     :EXIT
:NOTEQU
           SEC
:EXIT
           PLZPP   $ED
           PLZPP   $EB
           RTS
           FIN


           DO      ]E_STREWITH1
********************************
STREWITH1  ENT
*
* check if string end with sub-string
* 
* in: STREWITH1+3, STREWITH1+4 - string address
* in: STREWITH1+5, STREWITH1+6 - suffix address
* out: Carry flag - clear => match, set => no match
* A,X,Y modified
* zero page $ED/$EE backuped on stack and restored
*
********************************
           JMP     :STREWITH1
:CMPES1    HEX     00,00
:CMPES2    HEX     00,00
:STREWITH1
           PHZPP   $EB
           PHZPP   $ED

           LDA     :CMPES1
           STA     $EB
           LDA     :CMPES1+1
           STA     $EC
           LDA     :CMPES2
           STA     $ED
           LDA     :CMPES2+1
           STA     $EE

           LDY     #$00
           LDA     ($ED),Y         ; len of suffix (:CMPES2)
           BEQ     :EQU            ; empty suffix always matches
           STA     :LSTR2
           TAX                     ; loop counter = suffix len

           LDA     ($EB),Y         ; len of string (:CMPES1)
           CMP     :LSTR2
           BCC     :NOTEQU         ; suffix longer than string
           STA     :LSTR1
:LOOP
           LDY     :LSTR1
           LDA     ($EB),Y
           LDY     :LSTR2
           CMP     ($ED),Y
           BNE     :NOTEQU
           DEX
           BEQ     :EQU
           DEC     :LSTR1
           DEC     :LSTR2
           JMP     :LOOP
:EQU
           CLC
           JMP     :EXIT
:NOTEQU
           SEC
:EXIT
           PLZPP   $ED
           PLZPP   $EB
           RTS
:LSTR1     HEX     00
:LSTR2     HEX     00
           FIN


           DO      ]E_STRCPY1
********************************
STRCPY1    ENT
*
* copy a string to an other
* 
* in: STRCPY1+3, STRCPY1+4 - source string address
* in: STRCPY1+5, STRCPY1+6 - dest string address
* in: STRCPY1+7 - option (1: set high bit, 2: clear high bit)
* out: -
* A,X,Y modified
*
* self modified code
*
********************************
           JMP     :STRCPY1
:S1        HEX     00,00
:S2        HEX     00,00
:OPT       HEX     00
:STRCPY1
           LDA     :S1
           STA     :C11+1
           STA     :C11_LP+1
           LDA     :S1+1
           STA     :C11+2
           STA     :C11_LP+2
           LDA     :S2
           STA     :C21+1
           STA     :C21_LP+1
           LDA     :S2+1
           STA     :C21+2
           STA     :C21_LP+2

           LDY     #$00
:C11       LDA     $FFFF,Y         ; read string length
:C21       STA     $FFFF,Y         ; write length byte to dest
           TAX                     ; X = number of chars to copy
           BEQ     :DONE           ; empty string -> nothing else to copy
:LOOP
           INY
:C11_LP    LDA     $FFFF,Y
           PHA
           LDA     :OPT
           CMP     #$01
           BNE     :O2
           PLA
           ORA     #%10000000
           JMP     :WRITE
:O2
           CMP     #$02
           BNE     :O3
           PLA
           AND     #%01111111
           JMP     :WRITE
:O3
           PLA
:WRITE
:C21_LP    STA     $FFFF,Y
           DEX
           BNE     :LOOP
:DONE
           RTS
           FIN


           DO      ]E_STRCAT1
********************************
STRCAT1    ENT
*
* append a string to another Pascal string
* 
* in: STRCAT1+3, STRCAT1+4 - dest string address
* in: STRCAT1+5, STRCAT1+6 - source string address
* out: -
* A,X,Y modified
* zero page $ED/$EE backuped on stack and restored
*
********************************
           JMP     :STRCAT1
:DST       HEX     00,00
:SRC       HEX     00,00
:STRCAT1
           PHZPP   $EB
           PHZPP   $ED

           LDA     :DST
           STA     $EB
           LDA     :DST+1
           STA     $EB+1

           LDA     :SRC
           STA     $ED
           LDA     :SRC+1
           STA     $ED+1

           LDY     #$00
           LDA     ($ED),Y         ; nb char counter (src)
           BEQ     :EXIT           ; nothing to append if src is empty
           TAX

           LDA     ($EB),Y         ; current len of dst
           CLC
           ADC     ($ED),Y         ; total len
           BCS     :EXIT           ; avoid >255 overflow
           STA     :NEWLEN

           LDA     ($EB),Y
           CLC
           ADC     #$01
           STA     :PTRDST         ; pointer to first free byte in dst
           LDA     #$01
           STA     :PTRSRC         ; pointer to first char in src
:LOOP
           LDY     :PTRSRC         ; read src char
           LDA     ($ED),Y
           LDY     :PTRDST         ; write to dest
           STA     ($EB),Y
           INC     :PTRSRC         ; src pointer + 1
           INC     :PTRDST         ; dst pointer + 1
           DEX
           BNE     :LOOP

           LDA     :NEWLEN
           LDY     #$00
           STA     ($EB),Y
:EXIT
           PLZPP   $ED
           PLZPP   $EB
           RTS
:PTRSRC    HEX     00
:PTRDST    HEX     00
:NEWLEN    HEX     00
           FIN
