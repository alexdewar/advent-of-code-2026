const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const day02_mod = b.createModule(.{
        .root_source_file = b.path("day02.zig"),
        .target = target,
        .optimize = optimize,
    });
    const day02 = b.addExecutable(.{
        .name = "day02",
        .root_module = b.createModule(.{
            .root_source_file = b.path("main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{},
        }),
    });

    b.installArtifact(day02);

    const unit_tests = b.addTest(.{
        .root_module = day02_mod,
    });

    const run_unit_tests = b.addRunArtifact(unit_tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(day02);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());
    run_cmd.addPassthruArgs();
}
