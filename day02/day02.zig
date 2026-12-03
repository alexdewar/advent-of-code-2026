const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;
const testing = std.testing;

const PATTERN = "roygbv";

pub fn run_day02(io: Io, allocator: Allocator, file_path: [:0]const u8) !void {
    const raw = try read_file(io, allocator, file_path);
    defer allocator.free(raw);
    const input = std.mem.trim(u8, raw, &std.ascii.whitespace);

    run_part1(input);
    std.debug.print("\n", .{});
    const input_cpy = try allocator.dupe(u8, input);
    defer allocator.free(input_cpy);
    run_part2(input_cpy);
}

fn run_part1(input: []const u8) void {
    std.debug.print("PART1\n", .{});
    const dist = total_distance(input);
    std.debug.print("Total distance: {d}\n", .{dist});
}

// NB: modifies input
fn run_part2(input: []u8) void {
    std.debug.print("PART 2\n", .{});
    rearrange_program(input);
    const dist = total_distance(input);
    std.debug.print("Total distance: {d}\n", .{dist});
}

fn read_file(io: Io, allocator: Allocator, file_path: [:0]const u8) ![]u8 {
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

fn colour_index(c: u8, start: usize) ?usize {
    const PATTERN_REP = PATTERN ++ PATTERN;
    return std.mem.indexOfScalar(u8, PATTERN_REP[start..], c);
}

fn distance_to_next(pos: usize, colour: u8) ?usize {
    // start looking after current pos, wrapping around
    const start = (pos + 1) % PATTERN.len;

    return if (colour_index(colour, start)) |idx| idx + 1 else null;
}

fn rearrange_program(input: []u8) void {
    std.mem.sort(u8, input, {}, struct {
        fn lessThan(_: void, a: u8, b: u8) bool {
            const a_dist = distance_to_next(0, a) orelse std.math.maxInt(usize);
            const b_dist = distance_to_next(0, b) orelse @panic("Invalid colour");
            return a_dist > b_dist;
        }
    }.lessThan);
}

test "rearrange_program" {
    const allocator = testing.allocator;

    const input1 = try allocator.dupe(u8, "vrvbvg");
    defer allocator.free(input1);
    rearrange_program(input1);
    try testing.expectEqualStrings(input1, "rvvvbg");

    const input2 = try allocator.dupe(u8, "groovyyoyo");
    defer allocator.free(input2);
    rearrange_program(input2);
    try testing.expectEqual(total_distance(input2), 55);

    const input3 = try allocator.dupe(u8, "roygbvroygbvroygbv");
    defer allocator.free(input3);
    rearrange_program(input3);
    try testing.expectEqual(total_distance(input3), 103);
}
