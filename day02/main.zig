const std = @import("std");
const Io = std.Io;

const day02 = @import("day02.zig");

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const file_path = if (args.len > 1)
        args[1]
    else
        "input.txt";

    try day02.run_day02(init.io, init.gpa, file_path);
}
