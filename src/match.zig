const std = @import("std");
const builtin = @import("builtin");

const c = @cImport({
    @cInclude("zigex.h");
});

const DeinitChecker = @import("deinitChecker.zig").DeinitChecker;

pub const MatchResult = struct {
    match: []c.Match,

    deinit_checker: if (builtin.mode == std.builtin.OptimizeMode.Debug) DeinitChecker else void,

    pub fn init(allocator: std.mem.Allocator, match: [*c]c.Match, match_count: usize) !MatchResult {
        if (comptime builtin.mode == std.builtin.OptimizeMode.Debug) {
            return .{
                .match = match[0..match_count],
                .deinit_checker = try DeinitChecker.init(allocator),
            };
        } else {
            return .{
                .match = match[0..match_count],
                .deinit_checker = {},
            };
        }
    }

    pub fn deinit(self: @This()) void {
        if (comptime builtin.mode == std.builtin.OptimizeMode.Debug) {
            self.deinit_checker.deinit();
        }

        c.zigex_free(self.match.ptr);
    }
};
