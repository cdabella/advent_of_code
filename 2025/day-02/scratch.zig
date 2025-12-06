const std = @import("std");

pub fn main() !void {
    std.debug.print("{s}\n", .{"asdf" * 2});
    // 4174379265
    // 21854882517
    // 33986149340
    // 4174379265
}
