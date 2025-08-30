const std = @import("std");

const TerminationType = enum {
    implicit_null_terminated,
    explicit_null_terminated,
    non_null_terminated,
};

pub fn isNullTerminated(data: []const u8) bool {
    switch (termination(data)) {
        .implicit_null_terminated,
        .explicit_null_terminated => {
            return true;
        },

        .non_null_terminated => {
            return false;
        },
    }
}

fn termination(data: []const u8) TerminationType {

    // Check for null terminator within bounds
    if (std.mem.indexOfScalar(u8, data, 0) != null) {
        return .explicit_null_terminated;
    }

    // Check for string literals and other null terminated data
    const ptr = data.ptr;
    return if (ptr[data.len] == 0) .implicit_null_terminated else .non_null_terminated;
}

test "isNullTerminated" {
    const string_literal: []const u8 = "string literal";
    const explicit_terminated: []const u8 = "explicitly terminated\x00";
    const not_null_termianted: []const u8 = string_literal.ptr[0..6];

    try std.testing.expectEqual(.implicit_null_terminated, termination(string_literal));
    try std.testing.expectEqual(.explicit_null_terminated, termination(explicit_terminated));
    try std.testing.expectEqual(.non_null_terminated, termination(not_null_termianted));

    try std.testing.expect(isNullTerminated(string_literal));
    try std.testing.expect(isNullTerminated(explicit_terminated));
    try std.testing.expect(!isNullTerminated(not_null_termianted));
}
