const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const test_step = b.step("test", "Run all tests");

    const latset_day = 7;
    inline for (1..latset_day + 1) |d| {
        const name = std.fmt.comptimePrint("day{:0>2}", .{d});

        const mod = b.createModule(.{
            .root_source_file = b.path("src/" ++ name ++ ".zig"),
            .target = target,
            .optimize = optimize,
        });

        // executable for running the day
        const exe = b.addExecutable(.{ .name = name, .root_module = mod });
        b.installArtifact(exe);
        const run = b.addRunArtifact(exe);
        b.step("run-" ++ name, "Run " ++ name).dependOn(&run.step);

        // tests for the day
        const tests = b.addTest(.{ .root_module = mod });
        const run_tests = b.addRunArtifact(tests);
        test_step.dependOn(&run_tests.step);

        // per-day test step too, useful while iterating
        b.step("test-" ++ name, "Test " ++ name).dependOn(&run_tests.step);
    }
}
