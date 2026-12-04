const std = @import("std");

pub fn build(b: *std.Build) !void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    for (1..4) |day| {
        const name = try std.fmt.allocPrint(b.allocator, "day{d:02}", .{day});
        defer b.allocator.free(name);
        const exe = b.dependency(name, .{ .target = target, .optimize = optimize });
        b.installArtifact(exe.artifact(name));
    }
}
