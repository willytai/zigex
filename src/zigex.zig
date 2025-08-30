const std = @import("std");
const builtin = @import("builtin");

const util = @import("util.zig");

const MatchResult = @import("match.zig").MatchResult;

const c = @cImport({
    @cInclude("zigex.h");
});

const ZigexError = error{
    InvalidPattern,
    OutOfMemory,
};

// the most simplest way of matching
pub fn match(allocator: std.mem.Allocator, pattern: []const u8, haystack: []const u8) ZigexError!MatchResult {

    // only allocates intermediate data
    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    const aa = arena.allocator();

    // ensure 0-terminated haystack
    var owned_haystack: ?[:0]const u8 = null;
    if (!util.isNullTerminated(haystack)) {
        std.debug.print("haystack allocated\n", .{});
        owned_haystack = try std.fmt.allocPrintZ(aa, "{s}", .{haystack});
    }

    // ensure 0-terminated pattern
    var owned_pattern: ?[:0]const u8 = null;
    if (!util.isNullTerminated(pattern)) {
        std.debug.print("pattern allocated\n", .{});
        owned_pattern = try std.fmt.allocPrintZ(aa, "{s}", .{pattern});
    }

    // match
    var match_result: [*c]c.Match = undefined;
    var match_count: usize = undefined;
    c.zigex_match(owned_haystack orelse haystack.ptr, owned_pattern orelse pattern.ptr, &match_result, &match_count);

    // some evil hack to map the matched result back to the provided haystack when we operated on owned_haystack
    if (owned_haystack) |owned| {
        // need to prevent overflow
        const ref_addr: usize = @intFromPtr(haystack.ptr);
        const owned_addr: usize = @intFromPtr(owned.ptr);
        std.debug.print("ref: {x}, owned: {x}\n", .{ ref_addr, owned_addr });
        if (ref_addr > owned_addr) {
            const diff = ref_addr - owned_addr;
            for (0..match_count) |i| {
                match_result[i].ptr = @ptrFromInt(@intFromPtr(match_result[i].ptr) + diff);
            }
        } else {
            const diff = owned_addr - ref_addr;
            for (0..match_count) |i| {
                match_result[i].ptr = @ptrFromInt(@intFromPtr(match_result[i].ptr) - diff);
            }
        }
    }

    return try MatchResult.init(allocator, match_result, match_count);
}
