const std = @import("std");
const Io = std.Io;
const Allocator = std.mem.Allocator;

const num = @import("num");
const Array = num.Array;

const TREE_CHAR = '#';
const GROUND_CHAR = '.';

pub fn run_day03(allocator: Allocator, input: []const u8) !void {
    var rowfirst = try parse_input(allocator, input);
    defer rowfirst.deinit();
    // var colfirst = try num.manip.transpose(rowfirst, .{});
    // defer colfirst.deinit();
    _ = count_squares(rowfirst);

    // var out: Io.Writer.Allocating = .init(allocator);
    // defer out.deinit();
    // try num.io.formatArray(rowfirst, &out.writer, .{});
    // std.debug.print("{s}\n", .{out.written()});
}

fn parse_input(allocator: Allocator, input: []const u8) !Array {
    const size = get_input_mat_size(input);
    const mat = try num.empty(allocator, .{ .shape = &.{ size, size }, .dtype = .bool });

    var it = std.mem.splitScalar(u8, input, '\n');
    var row: usize = 0;
    while (it.next()) |line| {
        var col: usize = 0;
        for (line) |c| {
            try mat.set(bool, &.{ row, col }, c == TREE_CHAR);
            col += 1;
        }
        row += 1;
    }

    return mat;
}

fn get_input_mat_size(input: []const u8) usize {
    var it = std.mem.splitScalar(u8, input, '\n');

    const first = it.next() orelse @panic("Empty file");
    assert_line_chars_valid(first);
    const ncols = first.len;
    var nrows: usize = 1;
    while (it.next()) |line| {
        if (line.len != ncols) {
            @panic("Lines in file must all be same length");
        }
        assert_line_chars_valid(line);
        nrows += 1;
    }

    if (nrows != ncols) {
        std.debug.panic("num rows != num columns ({d}!={d})", .{ nrows, ncols });
    }
    return ncols;
}

fn assert_line_chars_valid(line: []const u8) void {
    for (line) |c| {
        if (c != TREE_CHAR and c != GROUND_CHAR) {
            std.debug.panic("Invalid char in input: {c}\n", .{c});
        }
    }
}

fn count_squares(rowfirst: Array) usize {
    const pos = find_tree(rowfirst, 0, 0);
    std.debug.print("tree: {d}\n", .{pos});
    return 0;
}

fn find_tree(arr: Array, i: usize, j: usize) usize {
    // why can't i get a slice of this data?????
    const slice = try num.slice(arr, &.{ num.Slice.index(i), num.Slice.all() });
    std.mem.findScalar(bool, slice.asSlice()[j..], true);
}
