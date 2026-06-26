SECTIONS
{
    . = 0x8200 + SIZEOF_HEADERS;
    .text : { *(.text) }
}
