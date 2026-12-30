pub const Features = packed struct(u32) {
    fpu: bool = false,
    vme: bool = false,
    de: bool = false,
    pse: bool = false,
    tsc: bool = false,
    msr: bool = false,
    pae: bool = false,
    mce: bool = false,
    cx8: bool = false,
    apic: bool = false,
    mtrr_reserved: bool = false,
    sep: bool = false,
    mtrr: bool = false,
    pge: bool = false,
    mca: bool = false,
    cmov: bool = false,
    pat: bool = false,
    pse36: bool = false,
    psn: bool = false,
    clflush: bool = false,
    nx: bool = false,
    ds: bool = false,
    acpi: bool = false,
    mmx: bool = false,
    fxsr: bool = false,
    sse: bool = false,
    sse2: bool = false,
    ss: bool = false,
    htt: bool = false,
    tm: bool = false,
    ia64: bool = false,
    pbe: bool = false,

    pub fn check(self: @This()) bool {
        const check_id: u32 = @bitCast(self);
        return (cpuid() & check_id) == check_id;
    }
};

pub fn cpuid() u32 {
    return asm ("cpuid"
        : [ret] "={edx}" (-> u32),
        : [a] "{eax}" (1),
    );
}
