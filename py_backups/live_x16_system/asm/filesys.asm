[BITS 16]

; Create file of size CX sectors
; Search for free file index, set Dl to index if found, set carry flag if error
FILE_CREATE:
; TODO