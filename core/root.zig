const std = @import("std");
const gui = @import("gui.zig");
const term = @import("term.zig");

pub const Term = term.Term;

pub const Firm = struct {
    allocator: std.mem.Allocator,
    term: *Term,
};

pub fn start(firm: Firm) void {
    // const allocator = firm.allocator;
    const console = firm.term;

    console.print("Hello from maize!\n");
}
