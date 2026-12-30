comptime {
    asm (
        \\gdtr:
        \\.word (gdt_end - gdt) - 1
        \\.long gdt
        \\
        \\gdt:
        \\
        \\.quad 0
        \\
        \\.word 0xffff
        \\.word 0
        \\.byte 0
        \\.byte 0x9a
        \\.byte 0xcf
        \\.byte 0
        \\
        \\.word 0xffff
        \\.word 0
        \\.byte 0
        \\.byte 0x92
        \\.byte 0xcf
        \\.byte 0
        \\
        \\.word 0xffff
        \\.word 0
        \\.byte 0
        \\.byte 0x9a
        \\.byte 0x0f
        \\.byte 0
        \\
        \\.word 0xffff
        \\.word 0
        \\.byte 0
        \\.byte 0x92
        \\.byte 0x0f
        \\.byte 0
        \\
        \\gdt_end:
    );
}

pub const CODE_32_SEG: u32 = 0x8;
pub const DATA_32_SEG: u32 = 0x10;
pub const CODE_16_SEG: u32 = 0x18;
pub const DATA_16_SEG: u32 = 0x20;
