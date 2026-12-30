const builtin = @import("builtin");
const std = @import("std");
const core = @import("core");
const a20 = @import("common/a20.zig");
const cpu = @import("common/cpu.zig");
const gdt = @import("common/gdt.zig");
const console = @import("console.zig");
const color = @import("common/color.zig");
const mem = @import("common/mem.zig");
const memory = @import("memory.zig");

const VgaColor = color.VgaColor;

const term = &console.term;

pub const panic = std.debug.FullPanic(panicFn);
fn panicFn(msg: []const u8, _: ?usize) noreturn {
    term.print("[");
    term.setColor(
        VgaColor.red.toArgb(),
        VgaColor.black.toArgb(),
    );
    term.print("PANIC");
    term.setColor(
        VgaColor.light_gray.toArgb(),
        VgaColor.black.toArgb(),
    );
    term.print("]: ");
    term.print(msg);

    while (true)
        asm volatile ("hlt");

    unreachable;
}

export fn _start() linksection(".text.entry") callconv(.naked) noreturn {
    asm volatile (
        \\.code16
        \\    cli
        \\    lgdtw gdtr
        \\    mov %%cr0, %%eax
        \\    or $1, %%al
        \\    mov %%eax, %%cr0
        \\    ljmp %[code_32], $pmode
        \\.code32
        \\pmode:
        \\    mov %[data_32], %%ax
        \\    mov %%ax, %%ds
        \\    mov %%ax, %%es
        \\    mov %%ax, %%fs
        \\    mov %%ax, %%gs
        \\    mov %%ax, %%ss
        \\    jmp %[stage2:a]
        :
        : [code_32] "i" (gdt.CODE_32_SEG),
          [data_32] "i" (gdt.DATA_32_SEG),
          [stage2] "X" (&secondStage),
    );
}

const REQUIRED_FEATURES: cpu.Features = .{
    .fpu = true,
    .pse = true,
    .pge = true,
    .fxsr = true,
};

fn secondStage(drive: u8) noreturn {
    _ = drive;
    a20.enable() catch @panic("Enabling A20 failed.");
    if (!REQUIRED_FEATURES.check()) @panic("Missing necessary CPU features.");

    term.clear();

    var fba_allocator = memory.initializeAllocator();
    core.start(.{
        .allocator = fba_allocator.allocator(),
        .term = term,
    });

    @panic("Entry 2");
}
