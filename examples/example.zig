const std = @import("std");
const unifio = @import("unifio");
const app = unifio.app;

const State = struct {
    grid: unifio.Grid,
};

// The lifetime of `init.args` is only guaranteed within the init callback.
fn init_callback(init: app.Init) !struct { State, app.CallbackResult } {
    // Usage: example [font path] [font size in points]
    const args = init.args;
    if (args.len != 3) return error.InvalidArguments;
    const font_path = std.mem.span(args[1]);
    const font_size_pt = try std.fmt.parseFloat(f32, std.mem.span(args[2]));

    var grid: unifio.Grid = try .init(
        "UnifIO Example",
        800,
        600,
        .{ .r = 128, .g = 128, .b = 255, .a = 255 },
        font_path,
        font_size_pt,
    );
    errdefer grid.deinit();

    return .{
        .{ .grid = grid },
        .proceed,
    };
}

fn iterate_callback(state: *State) !app.CallbackResult {
    const grid = &state.grid;
    try grid.clear();

    try grid.drawCharAt('u', 0, 0);
    try grid.drawCharAt('n', 0, 3);
    try grid.drawCharAt('i', 2, 0);
    try grid.drawCharAt('f', 2, 3);
    try grid.drawCharAt('I', 1, 1);
    try grid.drawCharAt('O', 1, 2);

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
