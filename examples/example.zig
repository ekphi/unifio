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
        600,
        800,
        .white,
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

    if (grid.height >= 3 and grid.width >= 4) {
        try grid.drawCharColorAt('u', .light_gray, .black, 0, 0);
        try grid.drawCharColorAt('n', .gray, .black, 0, 3);
        try grid.drawCharColorAt('i', .gray, .black, 2, 0);
        try grid.drawCharColorAt('f', .light_gray, .black, 2, 3);
        try grid.drawCharFgAt('I', .black, 1, 1);
        try grid.drawCharFgAt('O', .black, 1, 2);
    }

    try grid.present();
    return .proceed;
}

fn event_callback(state: *State, e: unifio.Event) !app.CallbackResult {
    switch (e) {
        .resized => {
            state.grid.resize() catch return .exit_failure;
            return .proceed;
        },
        .rescaled => {
            state.grid.rescale() catch return .exit_failure;
            return .proceed;
        },
        .quit => return .exit_success,
        else => return .proceed,
    }
}

fn quit_callback(state: ?*State, _: app.CallbackResult) void {
    if (state) |s| {
        s.grid.deinit();
    }
}

pub fn main(init: std.process.Init) !void {
    try app.with(State).run(
        try app.convertArgs(init.arena.allocator(), init.minimal.args),
        init_callback,
        iterate_callback,
        event_callback,
        quit_callback,
    );
}
