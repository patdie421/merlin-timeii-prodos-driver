           LST     OFF
           REL
           DSK     OBJ/SETDATE.L

           USE     MAIN.E

           USE     INCLUDES.H
           USE     LIB/MONITOR.H   ; monitor resources
           USE     LIB/PRODOS.H

           USE     LIB/INOUTDATA.H
           USE     LIB/INOUTDATA.E
           USE     LIB/DATETIME.E
           USE     LIB/DATETIME.H
           USE     LIB/STR.H
           USE     LIB/STR.E
           USE     LIB/TIMEII.H
           USE     LIB/TIMEII.E
           USE     LIB/CNVANDCHCK.E
           USE     LIB/FORMS.H
           USE     LIB/FORMS.E
           USE     LIB/MEM.H


********************************
RESETSEC   ENT
* brief:    seconds adjustment menu
* in:       none
* out:      none
* modifies: A, X, Y
* notes:    calls IIZEROS, II30ADJ
********************************
           BOX     #7;#9;#26;#10;RSTSSTR
           STRPRNT SECMSTR
:LOOP      JSR     MYGETKEY1       ; read key with refresh
:UNI
           LDY     #1              ; 1 = reset units
           CMP     #"1"
           BEQ     :ZERO
:TEN
           INY                     ; 2 = reset tens
           CMP     #"2"
           BEQ     :ZERO
:UNITEN
           INY                     ; 3 = reset both
           CMP     #"3"
           BEQ     :ZERO
:ADJ
           CMP     #"4"
           BNE     :DONE
           JSR     II30ADJ         ; pulse +/-30s (Z=1)
           BEQ     :LOOP
:DONE
           CMP     #"5"
           BNE     :LOOP
:EXIT
           RTS
:ZERO
           JSR     IIZEROS         ; clear sec regs
           BEQ     :LOOP


********************************
SETDATE    ENT
* brief:    interactive date and time setup
* in:       IISLOT, DATIDATE
* out:      C = 1 if aborted
* modifies: A, X, Y
* notes:    seconds not editable
********************************
           BOX     #2;#8;#36;#13;DATISTR
           JSR     GETDATI
           BCS     :EXIT           ; aborted (e.g. Ctrl-C)
           JSR     CROUT
           STRPRNT YOURSTR
           JSR     DISPDATI
           STRPRNT CRRCTSTR
* No MYGETKEY1 refresh while confirming Y/N
:LOOP      JSR     MYGETKEY1
           AND     #%11011111      ; uppercase ASCII
           CMP     #"Y"
           BEQ     :SETDATE
           CMP     #"N"
           BEQ     :EXIT
           BNE     :LOOP
:SETDATE
           JSR     CROUT           ; newline before write
           JSR     SETIIDATE       ; commit DATE to card
:EXIT
           RTS


********************************
GETDATI
* brief:    read form fields into DATE
* in:       TABL, PTR
* out:      DATE buffer, C = 1 abort
* modifies: A, X, Y
* notes:    updates leap & DOW
********************************
           JSR     HOME
           LDX     #0
           STX     :IDX
:LOOP      LDY     #5              ; label offset in form
           LDA     TABL,X
           BNE     :CONT
           JMP     :EXIT           ; end of TABL
:CONT      STA     PTR
           LDA     TABL+1,X
           STA     PTR+1
           JSR     :PRNSTR         ; print label
           INY                     ; skip NUL terminator
           LDA     CH              ; save X before "["
           PHA
           JSR     :PRNSTR         ; print format
           PLA                     ; restore X
           STA     CH
           INC     CH              ; cursor inside "["
           LDY     #0              ; load bounds & flags
           LDA     (PTR),Y
           STA     :MINL
           INY
           LDA     (PTR),Y
           STA     :MINH
           INY
           LDA     (PTR),Y
           STA     :MAXL
           INY
           LDA     (PTR),Y
           STA     :MAXH
           INY
           LDA     (PTR),Y
           STA     :FLAG

           STX     :SAVX
           JMP     :GETNUM1        ; skip restore on 1st pass
:GETNUM    LDA     :SAVCV          ; restore VTAB
           STA     CV
           LDA     :SAVCH          ; restore HTAB
           STA     CH
:GETNUM1
           LDA     :FLAG
           AND     #%00000010      ; year = 4 digits
           BNE     :4DIGITS
:2DIGITS   LDA     #2
           BNE     :NEXT1
:4DIGITS   LDA     #4
:NEXT1
           LDX     CV              ; save VTAB for retry
           STX     :SAVCV
           LDX     CH              ; save HTAB for retry
           STX     :SAVCH
           JSR     GETNUMS         ; read into SGETNUMB
           BNE     :CONVERT
           BCC     :GETNUM         ; retry input
           RTS                     ; abort form

* Convert ASCII digits to hex in :VALH/:VALL
:CONVERT   CMP     #2              ; 2 = 2 digits, else 4
           BEQ     :CONV2D
           LDX     SGETNUMB+1
           LDY     SGETNUMB
           JSR     DIGITOHEX
           STA     :VALH
           LDX     SGETNUMB+3
           LDY     SGETNUMB+2
           JSR     DIGITOHEX
           STA     :VALL
           JMP     :VALDATA
:CONV2D
           LDX     SGETNUMB+1
           LDY     SGETNUMB
           JSR     DIGITOHEX
           STA     :VALL
           LDA     #0
           STA     :VALH

* Validate MIN <= VAL <= MAX
:VALDATA
           LDA     :VALH
           CMP     :MINH
           BCC     :FALSE1         ; VAL < MIN
           BNE     :TRUE1          ; VAL > MIN
           LDA     :VALL
           CMP     :MINL
           BCS     :TRUE1          ; VAL >= MIN
:FALSE1
           JMP     :GETNUM

:TRUE1
           LDA     :MAXH
           CMP     :VALH
           BCC     :FALSE2         ; VAL > MAX
           BNE     :TRUE2          ; VAL < MAX
           LDA     :MAXL
           CMP     :VALL
           BCS     :TRUE2          ; VAL <= MAX
:FALSE2
           JMP     :GETNUM

:TRUE2
* Post-process field by flag
:ISYEAR
           LDA     :FLAG
           AND     #%00000010      ; year field
           BNE     :YEAR
:ISDAY
           LDA     :FLAG
           AND     #%00000001      ; day field
           BNE     :DAY
:ISMONTH
           LDA     :FLAG
           AND     #%00000100      ; month field
           BEQ     :OTHERS
           BNE     :MONTH

:YEAR
           LDX     :VALH
           LDY     :VALL
           JSR     ISLEAP          ; C=1 if leap year
           BCC     :NOTLEAP
           LDA     #28             ; print " <L>" tag
           STA     CH
           STRPRNT LEAPSTR
           LDA     #%00000100      ; TIMEII leap bit
           STA     DATE+_LEA
           LDA     #29             ; Feb days (leap)
           BNE     :YEAR1
:NOTLEAP   LDA     #%00000000      ; clear leap bit
           STA     DATE+_LEA
           LDA     #28             ; Feb days (common)
:YEAR1     STA     :DMONTH+1       ; patch Feb in table

           LDA     :VALH           ; store century & year
           STA     DATE+_CEN
           LDA     :VALL
           STA     DATE+_YEA
           INC     :IDX            ; 2 bytes stored
           JMP     :DONE

:OTHERS
           LDY     :IDX
           LDA     :VALL
           STA     DATE,Y
           JMP     :DONE

:MONTH
           LDY     :VALL
           DEY                     ; 0-based index
           LDA     :DMONTH,Y
           STA     DAY+2           ; patch DAY max
* Patch "(1-XX)" prompt with month length
           JSR     HEXTODIGI
           TYA
           CLC
           ADC     #"0"
           STA     SNUMDAY
           TXA
           ADC     #"0"
           STA     SNUMDAY+1
           BNE     :OTHERS

:DAY
           LDA     :VALL
           STA     GETDAYOFW+_DD
           LDA     DATE+_MON
           STA     GETDAYOFW+_MM
           LDA     DATE+_CEN
           STA     GETDAYOFW+_CC
           LDA     DATE+_YEA
           STA     GETDAYOFW+_YY
           JSR     GETDAYOFW       ; compute DOW
           STA     DATE+_DOW
           STA     AVAL
           LDA     #24
           STA     CH
           LDA     #"<"
           JSR     COUT

           LDA     AVAL            ; 4 bytes per entry
           ASL
           ASL
           TAY
:DAYLOOP   LDA     DAYSSTR,Y       ; print DOW abbrev
           BEQ     :DYLEXIT
           JSR     COUT
           INY
           BNE     :DAYLOOP
:DYLEXIT
           LDA     #">"
           JSR     COUT
           JMP     :OTHERS

:DONE
           JSR     CROUT
           LDX     :SAVX

:NEXT      INX                     ; advance TABL DW
           INX
           INC     :IDX
           JMP     :LOOP
:EXIT      CLC
           RTS

:PRNSTR
           LDA     (PTR),Y         ; NUL-terminated print
           BEQ     :PRNDONE
           JSR     COUT
           INY
           BNE     :PRNSTR
:PRNDONE   RTS

:DMONTH    DFB     31,28,31,30,31,30,31,31,30,31,30,31
:SAVCH     HEX     00
:SAVCV     HEX     00
:VALL      HEX     00
:VALH      HEX     00
:IDX       HEX     00              ; index in DATE
:MAXL      HEX     00
:MAXH      HEX     00
:MINL      HEX     00
:MINH      HEX     00
:FLAG      HEX     00
:SAVX      HEX     00
:SAVA      HEX     00


********************************
DISPDATI
* brief:    print formatted DATE buffer
* in:       DATE buffer
* out:      none
* modifies: A, X, Y
* notes:    uses :FDATE tokens
********************************
           LDY     #0
:LOOP      LDX     :FDATE,Y        ; read format token
           CPX     #$FF            ; end sentinel
           BEQ     :EXIT
           CPX     #$1F            ; <=$1F: DATE index
           BCS     :CHAR           ; >=$20: literal
           PHXY
           LDA     DATE,X
           JSR     HEXTODIGI       ; Y=tens, X=units
           TYA
           JSR     :PRNDIG         ; print tens
           TXA
           JSR     :PRNDIG         ; print units
           PLYX
           JMP     :NEXT
:CHAR
           TXA
           JSR     COUT
:NEXT
           INY
           BNE     :LOOP
:EXIT
           RTS

:PRNDIG
           CLC                     ; ASCII digit output
           ADC     #"0"
           JMP     COUT

* Format template (DATE indices + ASCII separators)
:FDATE     DFB     _CEN,_YEA,"-",_MON,"-",_DAY," ",_HOU,":",_MIN,":",_SEC
           DFB     $8D,$8D,$FF


*
* Pascal / display strings
*
LEAPSTR    STR     " <L>"
YOURSTR    STR     "  YOUR DATE: "
CRRCTSTR   STR     " CONFIRM DATE ADJUSTMENT (Y/N)? "
DATESTR    STR     "CURRENT DATE: "
RSTSSTR    STR     "SECONDS ADJUSTMENT"
SECMSTR    DB      SECMSTRE-SECMSTRS
SECMSTRS   ASC     "(1) UNITS TO 0",8D
           ASC     "(2) TENS TO 0",8D
           ASC     "(3) UNITS AND TENS TO 0",8D
           ASC     "(4) ADJUST  -/+30",8D
           ASC     "(5) DONE",8D,8D
           ASC     "CHOICE:"
SECMSTRE   EQU     *

*
* Form definitions for GETDATI
*
           HEX     00              ; BOX/REL guard byte
DATISTR    STR     " DATE/TIME SETTING "
HOUR
:MIN       DFB     0,0
:MAX       DFB     23,0
:FLAG      DFB     0
:LABEL     ASC     "   HOURS: ",00
:FORMAT    ASC     "[  ]   (0-23)",00
MINU
:MIN       DFB     0,0
:MAX       DFB     59,0
:FLAG      DFB     0
:LABEL     ASC     " MINUTES: ",00
:FORMAT    ASC     "[  ]   (0-59)",00
DAY
:MIN       DFB     1,0
:MAX       DFB     31,0
:FLAG      DFB     %00000001       ; max from month
:LABEL     ASC     "     DAY: ",00
:FORMAT    ASC     "[  ]   (1-"
SNUMDAY    ASC     "XX"            ; patched per month
           ASC     ")",00
MONTH
:MIN       DFB     1,0
:MAX       DFB     12,0
:FLAG      DFB     %00000100       ; Feb leap adjust
:LABEL     ASC     "   MONTH: ",00
:FORMAT    ASC     "[  ]   (1-12)",00
YEAR
:MIN       DFB     00,19           ; 1900 minimum
:MAX       DFB     99,23           ; 2399 maximum
:FLAG      DFB     %00000010       ; 4-digit field
:LABEL     ASC     "    YEAR: ",00
:FORMAT    ASC     "[    ] (1900-2399)",00
TABL       DW      YEAR,MONTH,DAY,HOUR,MINU,0
DAYSSTR
:SUNSTR    ASC     "SUN",00
:MONSTR    ASC     "MON",00
:TUESTR    ASC     "TUE",00
:WEDSTR    ASC     "WED",00
:THUSTR    ASC     "THU",00
:FRISTR    ASC     "FRI",00
:SATSTR    ASC     "SAT",00

