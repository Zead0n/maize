const mem = @import("common/mem.zig");
const std = @import("std");

pub fn initializeAllocator() std.heap.FixedBufferAllocator {
    const selected_area: mem.MemoryMapEntry = search: {
        var max_area: ?mem.MemoryMapEntry = undefined;

        const mm = mem.detectMemory() catch |err| @panic(@errorName(err));
        for (mm) |area| {
            if (area.type != .Free) {
                continue;
            }

            if (max_area) |current| {
                if (area.length > current.length)
                    max_area = area;
            } else {
                max_area = area;
            }
        }

        if (max_area) |found| {
            break :search found;
        } else @panic("Cannot initialize allocator");
    };

    const area_buf: [*]u8 = @ptrFromInt(@as(usize, @intCast(selected_area.base)));
    return std.heap.FixedBufferAllocator.init(area_buf[0..@as(usize, @intCast(selected_area.length))]);
}
