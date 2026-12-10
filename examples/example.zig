const std = @import("std");
const unifio = @import("unifio");
const app = unifio.app;

const State = struct {
    grid: unifio.Grid,
};

fn init_callback(init: app.Init) !struct { State, app.CallbackResult } {
    // The lifetime of `init.args` is only guaranteed within the init callback.
    std.debug.print("arguments:\n", .{});
    for (init.args) |arg| std.debug.print("  {s}\n", .{arg});

    var grid: unifio.Grid = try .init(
        "UnifIO Example",
        800,
        600,
        .{ .r = 128, .g = 128, .b = 255, .a = 255 },
    );
    errdefer grid.deinit();

    return .{
        .{ .grid = grid },
        .proceed,
    };
}

fn iterate_callback(state: *State) !app.CallbackResult {
    const grid = state.grid;
    try grid.clear();
    try grid.present();
    return .proceed;
}

fn event_callback(_: *State, e: unifio.Event) !app.CallbackResult {
    return switch (e) {
        .quit => .exit_success,
        else => .proceed,
    };
}

fn quit_callback(state: ?*State, _: app.CallbackResult) void {
    if (state) |s| {
        s.grid.deinit();
    }
}

pub fn main(init: std.process.Init) !void {
    try app.run(
        init.arena.allocator(),
        init.minimal.args,
        State,
        init_callback,
        iterate_callback,
        event_callback,
        quit_callback,
    );
}
