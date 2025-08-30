const std = @import("std");

pub const DeinitChecker = struct {
    allocator: std.mem.Allocator,
    dummy_data: *u8,

    pub fn init(allocator: std.mem.Allocator) !DeinitChecker {
        return .{
            .allocator = allocator,
            .dummy_data = try allocator.create(u8),
        };
    }

    pub fn deinit(self: @This()) void {
        self.allocator.destroy(self.dummy_data);
    }
};
