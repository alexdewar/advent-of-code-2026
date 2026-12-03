const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const day01 = b.dependency("day01", .{ .target = target, .optimize = optimize });
    const day02 = b.dependency("day02", .{ .target = target, .optimize = optimize });
    b.installArtifact(day01.artifact("day01"));
    b.installArtifact(day02.artifact("day02"));
}
