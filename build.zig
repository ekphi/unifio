const std = @import("std");
const manifest = @import("build.zig.zon");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const strip = b.option(bool, "strip", "Strip debug information") orelse false;

    const sdl_dep = b.dependency("sdl3", .{
        .target = target,
        .optimize = optimize,

        .c_sdl_preferred_linkage = .static,
        .c_sdl_strip = strip,
        .c_sdl_lto = .none,

        .main = false,
        .ext_ttf = true,
        .ttf_enable_harfbuzz = false,
    });
    const sdl = sdl_dep.module("sdl3");

    const mod = b.addModule("unifio", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "sdl", .module = sdl },
        },
    });

    const lib = b.addLibrary(.{
        .name = "unifio",
        .version = std.SemanticVersion.parse(manifest.version) catch unreachable,
        .linkage = .dynamic,
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/c_api.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = true,
            .imports = &.{
                .{ .name = "unifio", .module = mod },
            },
        }),
    });

    b.installArtifact(lib);

    const example = b.addExecutable(.{
        .name = "example",
        .root_module = b.createModule(.{
            .root_source_file = b.path("examples/example.zig"),
            .target = target,
            .optimize = optimize,
            .strip = strip,
            .imports = &.{
                .{ .name = "unifio", .module = mod },
            },
        }),
    });

    b.installArtifact(example);

    const run_example_cmd = b.addRunArtifact(example);
    run_example_cmd.step.dependOn(b.getInstallStep());

    const run_example_step = b.step("run-example", "Run the example");
    run_example_step.dependOn(&run_example_cmd.step);

    // This allows the user to pass arguments to the application in the build
    // command itself, like this: `zig build run -- arg1 arg2 etc`
    if (b.args) |args| run_example_cmd.addArgs(args);
}
