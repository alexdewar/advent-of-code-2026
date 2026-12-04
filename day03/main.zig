const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;

const day03 = @import("day03.zig");

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const file_path = if (args.len > 1)
        args[1]
    else
        "input.txt";
    const input = try read_file(init.io, init.gpa, file_path);
    defer init.gpa.free(input);

    try day03.run_day03(init.gpa, input);
}

fn read_file(io: Io, allocator: Allocator, file_path: [:0]const u8) ![]u8 {
    // Open file
    var file = try Io.Dir.cwd().openFile(io, file_path, .{ .mode = .read_only });
    defer file.close(io);

    // Allocate buffer and read whole file into it
    const stat = try file.stat(io);
    const content = try allocator.alloc(u8, stat.size);
    _ = try file.readPositionalAll(io, content, 0);

    // Trim whitespace from end and return
    const trimmed = std.mem.trimEnd(u8, content, &std.ascii.whitespace);
    return allocator.realloc(content, trimmed.len);
}
