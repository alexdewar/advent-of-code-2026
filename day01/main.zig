const std = @import("std");
const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    // Read file contents into content
    var file = try std.Io.Dir.cwd().openFile(io, "day01/input.txt", .{ .mode = .read_only });
    defer file.close(io);
    const stat = try file.stat(io);
    const content = try gpa.alloc(u8, stat.size);
    defer gpa.free(content);
    _ = try file.readPositionalAll(io, content, 0);

    // Split into lines and count occurrence of each number
    var lines = std.mem.splitScalar(u8, content, '\n');
    var counts = std.AutoArrayHashMapUnmanaged(u32, u32){};
    defer counts.deinit(gpa);
    while (lines.next()) |line| {
        const num = std.fmt.parseInt(u32, line, 10) catch {
            continue;
        };
        const entry = try counts.getOrPut(gpa, num);
        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }
        entry.value_ptr.* += 1;
    }

    // Sort entries so that highest counts are first
    const SortContext = struct {
        values: []const u32,

        pub fn lessThan(ctx: @This(), i: usize, j: usize) bool {
            return ctx.values[i] >= ctx.values[j];
        }
    };
    counts.sort(SortContext{ .values = counts.values() });

    const ENTRIES_TO_USE = 3;
    if (counts.entries.len < ENTRIES_TO_USE) {
        std.debug.panic("Input file must have at least {d} entries", .{ENTRIES_TO_USE});
    }

    std.debug.print("PART 1\nHighest counts:\n", .{});
    var it = counts.iterator();
    var n: usize = 0;
    var max_ids_mult: u32 = 1;
    var min_ids_mult: u32 = 1;
    while (it.next()) |entry| {
        var print = true;
        if (n < ENTRIES_TO_USE) {
            max_ids_mult *= entry.key_ptr.*;
        } else if (n == ENTRIES_TO_USE) {
            std.debug.print("Highest IDs multiplied: {d}\n", .{max_ids_mult});
            std.debug.print("\n\nPART 2\nLowest counts:\n", .{});
            print = false;
        } else if (n >= counts.entries.len - ENTRIES_TO_USE) {
            min_ids_mult *= entry.key_ptr.*;
        } else {
            print = false;
        }

        n += 1;

        if (print) std.debug.print(" - ID {d}: {d}\n", .{ entry.key_ptr.*, entry.value_ptr.* });
    }
    std.debug.print("Lowest IDs multiplied: {d}\n", .{min_ids_mult});
}
