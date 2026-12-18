const std = @import("std");
const unifio = @import("unifio");
const app = unifio.app;

const State = struct {
    grid: unifio.Grid,
    box: struct { h: u32, w: u32, y: u32, x: u32 },
    pressed_char: ?u8,
};

// The lifetime of `init.args` is only guaranteed within the init callback.
fn initCallback(init: app.Init) !struct { State, app.CallbackResult } {
    // Usage: example [font path] [font size in points]
    const args = init.args;
    if (args.len != 3) return error.InvalidArguments;
    const font_path = std.mem.span(args[1]);
    const font_size_pt = try std.fmt.parseFloat(f32, std.mem.span(args[2]));

    var grid: unifio.Grid = try .init(
        "UnifIO Example",
        600,
        800,
        font_path,
        font_size_pt,
    );
    errdefer grid.deinit();

    return .{
        .{
            .grid = grid,
            .box = .{ .h = 3, .w = 4, .y = 0, .x = 0 },
            .pressed_char = null,
        },
        .proceed,
    };
}

fn iterateCallback(state: *State) !app.CallbackResult {
    const grid = &state.grid;
    const box = state.box;
    try grid.clear(.white);

    if (grid.height >= box.h + 1 and grid.width >= box.w) {
        try grid.drawChar('u', .light_gray, .black, box.y, box.x);
        try grid.drawChar('n', .gray, .black, box.y, 3 + box.x);
        try grid.drawChar('i', .gray, .black, 2 + box.y, box.x);
        try grid.drawChar('f', .light_gray, .black, 2 + box.y, 3 + box.x);
        try grid.drawChar('I', .black, .transparent, 1 + box.y, 1 + box.x);
        try grid.drawChar('O', .black, .transparent, 1 + box.y, 2 + box.x);
    }

    if (grid.height >= 1 and grid.width >= 1) {
        if (state.pressed_char) |char| {
            try grid.drawChar(char, .white, .cyan, grid.height - 1, grid.width - 1);
        }
    }

    try grid.present();
    return .proceed;
}

fn eventCallback(state: *State, e: unifio.Event) !app.CallbackResult {
    const grid = &state.grid;
    const box = &state.box;
    switch (e) {
        .combo_released => |c| {
            if (c.key == .q) return .exit_success;

            if (grid.height >= box.h + 1 and grid.width >= box.w) {
                switch (c.key) {
                    .o => box.y -|= 1,
                    .a => if (box.y + (box.h + 1) < grid.height) {
                        box.y += 1;
                    },
                    .u => box.x -|= 1,
                    .e => if (box.x + box.w < grid.width) {
                        box.x += 1;
                    },
                    else => {},
                }
            }
            if (c.key != .unknown) state.pressed_char = c.key.toChar();

            return .proceed;
        },
        .resized => {
            try grid.resize();
            if (box.y + (box.h + 1) > grid.height) box.y = grid.height -| (box.h + 1);
            if (box.x + box.w > grid.width) box.x = grid.width -| box.w;
            return .proceed;
        },
        .rescaled => {
            try grid.rescale();
            return .proceed;
        },
        .quit => return .exit_success,
        else => return .proceed,
    }
}

fn quitCallback(state: ?*State, _: app.CallbackResult) void {
    if (state) |s| {
        s.grid.deinit();
    }
}

pub fn main(init: std.process.Init) !void {
    try app.with(State).run(
        try app.convertArgs(init.arena.allocator(), init.minimal.args),
        initCallback,
        iterateCallback,
        eventCallback,
        quitCallback,
    );
}
