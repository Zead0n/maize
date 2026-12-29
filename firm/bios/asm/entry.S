.section .text.boot
.code16

.global _start
_start:
    jmp after_bpb
    nop

.org 0x03, 0x00
bpb_start:
bpb_end:
.org 0x5a, 0x00

.extern firstStage
.type firstStage, @function
after_bpb:
    cli

    /* Initialize stack */
    xorw %ax, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %ss
    movw $0x7c00, %sp

    sti

    cld

    jmp firstStage
