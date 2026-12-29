const std = @import("std");
const core = @import("core");
const a20 = @import("common/a20.zig");
const cpu = @import("common/cpu.zig");
const gdt = @import("common/gdt.zig");
const vbe = @import("common/vbe.zig");
const console = @import("console.zig");
const color = @import("common/color.zig");
const mem = @import("common/mem.zig");
const real = @import("common/real.zig");

const VgaColor = color.VgaColor;

const term = &console.term;

pub const std_options: std.Options = .{
    .logFn = biosLogFn,
};

fn biosLogFn(
    comptime level: std.log.Level,
    comptime _: @EnumLiteral(),
    comptime fmt: []const u8,
    args: anytype,
) void {
    term.print(" [");

    switch (level) {
        .debug => {
            term.setColor(
                VgaColor.light_cyan.toArgb(),
                VgaColor.black.toArgb(),
            );
            term.print(" DBUG");
        },
        .info => {
            term.setColor(
                VgaColor.light_blue.toArgb(),
                VgaColor.black.toArgb(),
            );
            term.print(" INFO");
        },
        .warn => {
            term.setColor(
                VgaColor.light_magenta.toArgb(),
                VgaColor.black.toArgb(),
            );
            term.print(" WARN");
        },
        .err => {
            term.setColor(
                VgaColor.light_red.toArgb(),
                VgaColor.black.toArgb(),
            );
            term.print("ERROR");
        },
    }

    term.setColor(
        VgaColor.light_gray.toArgb(),
        VgaColor.black.toArgb(),
    );
    term.print("]: ");
    term.print(fmt, args);
    term.printChar('\n');
}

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

fn init() !void {}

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
        : [code_32] "i" (comptime gdt.descriptorSegment(.Code32)),
          [data_32] "i" (comptime gdt.descriptorSegment(.Data32)),
          [stage2] "X" (&secondStage),
    );
}

const REQUIRED_FEATURES: u32 =
    @backingInt(cpu.Feature.fpu) |
    @backingInt(cpu.Feature.pse) |
    @backingInt(cpu.Feature.pge) |
    @backingInt(cpu.Feature.fxsr);

fn secondStage(drive: u8) noreturn {
    _ = drive;
    a20.enable() catch @panic("Enabling A20 failed.");

    if (cpu.cpuid() & REQUIRED_FEATURES != REQUIRED_FEATURES)
        @panic("Missing necessary CPU features.");

    term.clear();

    const mm = mem.detectMemory() catch |err| @panic(@errorName(err));
    for (mm) |area| {
        term.printf("0x{X} | 0x{X}\n", .{ area.base, area.length });
    }

    @panic("Entry 2");
}
