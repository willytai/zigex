const std = @import("std");

const zigex = @import("zigex");

pub fn main() !void {
    var da = std.heap.DebugAllocator(.{}){};
    defer _ = da.deinit();
    const allocator = da.allocator();

    const target = "LinAlgError       :         Singular Matrix.";
    const pattern = "(\\w+)\\s*:\\s*(.*)";

    const match_result = try zigex.match(allocator, pattern, target);
    defer match_result.deinit();

    for (0.., match_result.match) |i, match| {
        const str: []const u8 = match.ptr[0..match.len];
        std.debug.print("match {}: {s}\n", .{ i, str });
    }
}
