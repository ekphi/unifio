const std = @import("std");
const allocator = std.heap.c_allocator;
const unifio = @import("unifio");
const app = unifio.app;
const app_void = app.with(void);
const Grid = unifio.Grid;

var callbacks: Callbacks = undefined;

const UserInit = *const fn () callconv(.c) c_int;
const UserIterate = *const fn () callconv(.c) c_int;
const UserEvent = *const fn (c_int) callconv(.c) c_int;
const UserQuit = *const fn (c_int) callconv(.c) void;

const Callbacks = struct {
    userInit: UserInit,
    userIterate: UserIterate,
    userEvent: UserEvent,
    userQuit: UserQuit,
};

fn toCallbackResult(code: c_int) unifio.app.CallbackResult {
    return switch (code) {
        0 => .proceed,
        1 => .exit_success,
        2 => .exit_failure,
        else => unreachable,
    };
}

fn adaptedUserInit(_: app.Init) !struct { void, app.CallbackResult } {
    return .{ void{}, toCallbackResult(callbacks.userInit()) };
}

fn adaptedUserIterate(_: *void) !app.CallbackResult {
    return toCallbackResult(callbacks.userIterate());
}

fn adaptedUserEvent(_: *void, event: unifio.Event) !app.CallbackResult {
    return toCallbackResult(callbacks.userEvent(@intFromEnum(event)));
}
fn adaptedUserQuit(_: ?*void, result: app.CallbackResult) void {
    callbacks.userQuit(@intFromEnum(result));
}

export fn unifio_app_run(
    userInit: UserInit,
    userIterate: UserIterate,
    userEvent: UserEvent,
    userQuit: UserQuit,
) bool {
    callbacks = .{
        .userInit = userInit,
        .userIterate = userIterate,
        .userEvent = userEvent,
        .userQuit = userQuit,
    };
    app_void.run(
        @constCast(([_]?[*:0]u8{null})[0..0 :null]),
        adaptedUserInit,
        adaptedUserIterate,
        adaptedUserEvent,
        adaptedUserQuit,
    ) catch return false;
    return true;
}

/// `bg_color` holds an RGBA color, 8 bits per channel.
export fn unifio_grid_init(
    title: [*:0]const u8,
    height: u32,
    width: u32,
    bg_color: u32,
    font_path: [*:0]const u8,
    font_size_pt: f32,
) ?*Grid {
    const grid = allocator.create(Grid) catch return null;
    errdefer allocator.destroy(grid);
    grid.* = Grid.init(
        std.mem.span(title),
        height,
        width,
        .fromU32(bg_color),
        std.mem.span(font_path),
        font_size_pt,
    ) catch return null;
    return grid;
}

export fn unifio_grid_height(grid: *Grid) u32 {
    return grid.height;
}

export fn unifio_grid_width(grid: *Grid) u32 {
    return grid.width;
}

export fn unifio_grid_deinit(grid: *Grid) void {
    grid.deinit();
}

export fn unifio_grid_resize(grid: *Grid) bool {
    grid.resize() catch return false;
    return true;
}

export fn unifio_grid_rescale(grid: *Grid) bool {
    grid.rescale() catch return false;
    return true;
}

export fn unifio_grid_draw_char_color_at(
    grid: *Grid,
    char: u8,
    fg: u32,
    bg: u32,
    y: u32,
    x: u32,
) bool {
    const bg_opt: ?unifio.Color = if (bg == 0) null else .fromU32(bg);
    grid.drawCharColorAt(char, .fromU32(fg), bg_opt, y, x) catch return false;
    return true;
}

export fn unifio_grid_draw_char_fg_at(
    grid: *Grid,
    char: u8,
    fg: u32,
    y: u32,
    x: u32,
) bool {
    grid.drawCharFgAt(char, .fromU32(fg), y, x) catch return false;
    return true;
}

export fn unifio_grid_set_background_color(grid: *Grid, color: u32) void {
    grid.setBackgroundColor(.fromU32(color));
}

export fn unifio_grid_clear(grid: *Grid) bool {
    grid.clear() catch return false;
    return true;
}

export fn unifio_grid_present(grid: *Grid) bool {
    grid.present() catch return false;
    return true;
}
