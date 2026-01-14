const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const root_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = "simulador_de_fumar_2026",
        .root_module = root_module,
    });

    const raylib_dep = b.dependency("raylib_zig", .{
        .target = target,
        .optimize = optimize,
    });

    const raylib = raylib_dep.module("raylib"); // main raylib module
    const raygui = raylib_dep.module("raygui"); // raygui module
    const raylib_artifact = raylib_dep.artifact("raylib"); // raylib C library

    exe.linkLibrary(raylib_artifact);
    root_module.addImport("raylib", raylib);
    root_module.addImport("raygui", raygui);

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    const resources = b.addInstallDirectory(.{
        .install_dir = .{ .custom = "" },
        .install_subdir = "bin/res",
        .source_dir = b.path("res"),
    });
    run_cmd.step.dependOn(&resources.step);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const test_step = b.step("test", "Run tests");
    {
        const exe_tests = b.addTest(.{
            .root_module = exe.root_module,
        });
        const run_exe_tests = b.addRunArtifact(exe_tests);
        test_step.dependOn(&run_exe_tests.step);
    }

    const check_step = b.step("check", "Check if compiles");
    {
        const check_exe = b.addExecutable(.{
            .name = "simulador_de_fumar_2026",
            .root_module = root_module,
        });
        check_step.dependOn(&check_exe.step);
    }
}
