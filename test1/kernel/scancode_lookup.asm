; PRESSED OFFSET = 0x01
; RELEASED OFFSET = 0x81
; PRESSED ENDS AT 0x58
; RELEASED END AT 0xD8

ASCII_SCANCODES:
db 0x0
db 0x0 ; UNUSED: ESCAPE
db '1234567890'
db '-'
db '='
db BACKSPACE_BYTE
db TAB_BYTE
db 'qwertyuiop'
db '['
db ']'
db NEWLINE_BYTE
db 0x0 ; UNUSED: L-CONTROL
db 'asdfghjkl'
db ';'
db "'"
db '`'
db 0x0 ; UNUSED: L-SHIFT
db '\'
db 'zxcvbnm'
db ','
db '.'
db '/'
db 0x0 ; UNUSED: R-SHIFT
db '*' ; Keypad *
db 0x0 ; UNUSED: L-ALT
db ' ' ; Space
db 0x0 ; UNUSED: CAPS-LOCK
db 0x0 ; UNUSED: F1
db 0x0 ; UNUSED: F2
db 0x0 ; UNUSED: F3
db 0x0 ; UNUSED: F4
db 0x0 ; UNUSED: F5
db 0x0 ; UNUSED: F6
db 0x0 ; UNUSED: F7
db 0x0 ; UNUSED: F8
db 0x0 ; UNUSED: F9
db 0x0 ; UNUSED: F10
db 0x0 ; UNUSED: NUM-LOCK
db 0x0 ; UNUSED: SCROLL-LOCK
db '7' ; Keypad
db '8' ; Keypad
db '9' ; Keypad
db '-' ; Keypad
db '4' ; Keypad
db '5' ; Keypad
db '6' ; Keypad
db '+' ; Keypad
db '1' ; Keypad
db '2' ; Keypad
db '3' ; Keypad
db '0' ; Keypad
db '.' ; Keypad
; Not sure what the padding is for in the PS/2 keyboard's spec????
times 3 db 0
db 0x0 ; UNUSED: F11
db 0x0 ; UNUSED: F12