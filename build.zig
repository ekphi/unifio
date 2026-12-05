const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("unifio", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    const example = b.addExecutable(.{
        .name = "example",
        .root_module = b.createModule(.{
            .root_source_file = b.path("examples/example.zig"),
            .target = target,
            .optimize = optimize,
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
