* default export flags (override before USE)
]E_STRPRINT EQU    0
]E_STRCMP1 EQU     0
]E_STREWITH1 EQU   0
]E_STRSWITH1 EQU   0
]E_STRCPY1 EQU     0
]E_STRCAT1 EQU     0

* center text: ]1 len, ]2 width (40/80), sets $24
STRCENTER  MAC
           LDA     #]2
           SEC
           SBC     ]1
           LSR
           STA     $24
           <<<

* print Pascal string at ]1
STRPRNT    MAC
           LDA     #<]1
           STA     STRPRINT+3
           LDA     #>]1
           STA     STRPRINT+4
           JSR     STRPRINT
           <<<

* print Pascal string + CR
STRPRNTL   MAC
           STRPRNT ]1
           JSR     CROUT
           <<<

* print Pascal string + 2 CR
STRPRNTLL  MAC
           STRPRNT ]1
           JSR     CROUT
           JSR     CROUT
           <<<

* check if ]1 starts with ]2 (C=0 match)
STRSWITH   MAC
           LDA     #<]1
           STA     STRSWITH1+3
           LDA     #>]1
           STA     STRSWITH1+4
           LDA     #<]2
           STA     STRSWITH1+5
           LDA     #>]2
           STA     STRSWITH1+6
           JSR     STRSWITH1
           <<<

* check if ]1 ends with ]2 (C=0 match)
STREWITH   MAC
           LDA     #<]1
           STA     STREWITH1+3
           LDA     #>]1
           STA     STREWITH1+4
           LDA     #<]2
           STA     STREWITH1+5
           LDA     #>]2
           STA     STREWITH1+6
           JSR     STREWITH1
           <<<

* append ]2 to ]1 (C=0 ok, C=1 overflow)
STRCAT     MAC
           LDA     #<]1
           STA     STRCAT1+3
           LDA     #>]1
           STA     STRCAT1+4
           LDA     #<]2
           STA     STRCAT1+5
           LDA     #>]2
           STA     STRCAT1+6
           JSR     STRCAT1
           <<<

* append ]1 to current DST (keeps +3/+4)
STRADD     MAC
           LDA     #<]1
           STA     STRCAT1+5
           LDA     #>]1
           STA     STRCAT1+6
           JSR     STRCAT1
           <<<

* copy ]1 to ]2 with opt ]3 (0:raw, 1:bit7=1, 2:bit7=0)
STRCPY     MAC
           LDA     #<]1
           STA     STRCPY1+3
           LDA     #>]1
           STA     STRCPY1+4
           LDA     #<]2
           STA     STRCPY1+5
           LDA     #>]2
           STA     STRCPY1+6
           LDA     ]3
           STA     STRCPY1+7
           JSR     STRCPY1
           <<<

* compare addresses ]1 and ]2 (C=0 equal)
STRCMP     MAC
           LDA     #<]1
           STA     STRCMP1+3
           LDA     #>]1
           STA     STRCMP1+4
           LDA     #<]2
           STA     STRCMP1+5
           LDA     #>]2
           STA     STRCMP1+6
           JSR     STRCMP1
           <<<

* compare ZP pointers ]1 and ]2 (C=0 equal)
STRCMP_PP  MAC
           LDA     ]1
           STA     STRCMP1+3
           LDA     ]1+1
           STA     STRCMP1+4
           LDA     ]2
           STA     STRCMP1+5
           LDA     ]2+1
           STA     STRCMP1+6
           JSR     STRCMP1
           <<<

* compare ZP pointer ]1 and address ]2
STRCMP_PA  MAC
           LDA     ]1
           STA     STRCMP1+3
           LDA     ]1+1
           STA     STRCMP1+4
           LDA     #<]2
           STA     STRCMP1+5
           LDA     #>]2
           STA     STRCMP1+6
           JSR     STRCMP1
           <<<

* compare address ]1 and ZP pointer ]2
STRCMP_AP  MAC
           LDA     #<]1
           STA     STRCMP1+3
           LDA     #>]1
           STA     STRCMP1+4
           LDA     ]2
           STA     STRCMP1+5
           LDA     ]2+1
           STA     STRCMP1+6
           JSR     STRCMP1
           <<<
