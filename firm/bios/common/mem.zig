const real = @import("real.zig");
const sys = @import("sys.zig");

const MAX_E820_ENTRIES = 256;
const MAGIC_SMAP = 0x534D4150;

const SmapError = error{
    Unsupported,
    FailedMemoryMap,
    TooManyEntries,
};

const MemoryType = enum(u32) {
    Null = 0,
    Free = 1,
    Reserved = 2,
    Reclaimable = 3,
    NonVolatile = 4,
    Bad = 5,
};

pub const MemoryMapEntry = packed struct {
    base: u64,
    length: u64,
    type: MemoryType,
    acpi: u32,
};

pub fn detectMemory() SmapError![]MemoryMapEntry {
    var entries: [MAX_E820_ENTRIES]MemoryMapEntry = undefined;
    var entries_count: usize = 0;

    var count_id: u32 = 0;

    for (0..MAX_E820_ENTRIES) |i| {
        var entry: MemoryMapEntry = undefined;

        var thunk = real.Frame{
            .eax = 0xe820,
            .ebx = count_id,
            .ecx = 24,
            .edx = MAGIC_SMAP,
            .edi = sys.memOffset(&entry),
            .es = sys.memSegment(&entry),
        };
        thunk.int(0x15);

        const signature = thunk.eax;
        const entry_size = thunk.ecx;
        count_id = thunk.ebx;

        if (@as(u8, @truncate(signature >> 8)) == 0x86)
            return error.Unsupported;

        if (signature != MAGIC_SMAP)
            return error.FailedMemoryMap;

        if (entry_size < 20 and (entry.acpi & 1) == 0)
            continue;

        entries[i] = entry;
        entries_count += 1;

        if (count_id == 0)
            return entries[0..entries_count];
    }

    return error.TooManyEntries;
}
