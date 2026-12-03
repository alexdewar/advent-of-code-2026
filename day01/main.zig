const std = @import("std");
const Io = std.Io;

const day01 = @import("day01.zig");

pub fn main(init: std.process.Init) !void {
    try day01.run_day01(init);
}
