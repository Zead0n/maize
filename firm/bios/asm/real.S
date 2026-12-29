.code32
.global realInt
realInt:
    movl 4(%esp), %eax
    movl %eax, frame

    movb 8(%esp), %al
    movb %al, int_b

    pushf
    pusha

    movl %esp, %eax
    movl %eax, s_esp

    sgdt s_gdt
    sidt s_idt

    lidt rm_idt

    ljmp $0x18, $realInt.0
.code16
realInt.0:
    movw $0x20, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl %cr0, %eax
    movl %eax, s_cr0
    and $0xfe, %al
    movl %eax, %cr0

    ljmp $0, $realInt.1
realInt.1:
    xor %ax, %ax
    mov %ax, %ds
    mov %ax, %es
    mov %ax, %fs
    mov %ax, %gs
    mov %ax, %ss

    movl frame, %esp

    pop %eax
    pop %ebx
    pop %ecx
    pop %edx
    pop %ebp
    pop %esi
    pop %edi
    pop %es

    sti

    .byte 0xcd
int_b:
    .byte 0

    cli

    push %es
    push %edi
    push %esi
    push %ebp
    push %edx
    push %ecx
    push %ebx
    push %eax

    lgdt s_gdt
    lidt s_idt

    movl s_cr0, %eax
    movl %eax, %cr0

    ljmp $0x8, $realInt.2
.code32
realInt.2:
    movw $0x10, %ax
    movw %ax, %ds
    movw %ax, %es
    movw %ax, %fs
    movw %ax, %gs
    movw %ax, %ss

    movl s_esp, %esp

    popa
    popf

    ret

.align 16
frame:
  .long 0
s_esp:
  .long 0
s_cr0:
  .long 0
s_gdt:
  .quad 0
s_idt:
  .quad 0
rm_idt:
  .word 0x3ff
  .long 0

