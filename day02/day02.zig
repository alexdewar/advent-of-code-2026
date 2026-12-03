const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;

const PATTERN = "roygbv";

pub fn run_day02(io: Io, allocator: Allocator, file_path: [:0]const u8) !void {
    const raw = try read_file(io, allocator, file_path);
    defer allocator.free(raw);
    const input = std.mem.trim(u8, raw, &std.ascii.whitespace);

    const dist = total_distance(input);
    std.debug.print("Total distance: {d}\n", .{dist});
}

fn read_file(io: Io, allocator: Allocator, file_path: [:0]const u8) ![]const u8 {
    var file = try Io.Dir.cwd().openFile(io, file_path, .{ .mode = .read_only });
    defer file.close(io);
    const stat = try file.stat(io);
    const content = try allocator.alloc(u8, stat.size);
    _ = try file.readPositionalAll(io, content, 0);
    return content;
}

fn total_distance(input: []const u8) usize {
    // std.debug.print("Starting at: {c}\n", .{PATTERN[0]});
    var pos: usize = 0;
    for (input) |colour| {
        // skip unknown colour (e.g. newline char)
        const dist = distance_to_next(pos, colour) orelse continue;

        // std.debug.print("Moving to: {c} (distance: {d})\n", .{ colour, dist });
        pos += dist;
    }
    return pos;
}

fn distance_to_next(pos: usize, colour: u8) ?usize {
    // start looking after current pos, wrapping around
    const start = (pos + 1) % PATTERN.len;
    const PATTERN_REP = PATTERN ++ PATTERN;

    return if (std.mem.indexOfScalar(u8, PATTERN_REP[start..], colour)) |idx| idx + 1 else null;
}
