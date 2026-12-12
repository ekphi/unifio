const Grid = @This();

const sdl = @import("sdl");
const Window = sdl.video.Window;
const Renderer = sdl.render.Renderer;
const TextEngine = @import("TextEngine.zig");
const Color = @import("Color.zig");

window: Window,
renderer: Renderer,
text_engine: TextEngine,

height: usize,
width: usize,

cell_height: usize,
cell_width: usize,

background_color: Color,

/// Each process must have at most one `Grid` at a time.
pub fn init(
    title: [:0]const u8,
    width: usize,
    height: usize,
    bg_color: Color,
    font_path: [:0]const u8,
    font_size_pt: f32,
) !Grid {
    const window_flags: Window.Flags = .{
        .resizable = true,
        .high_pixel_density = true,
    };
    const window, const renderer = try Renderer.initWithWindow(title, width, height, window_flags);
    errdefer {
        window.deinit();
        renderer.deinit();
    }

    var text_engine: TextEngine = try .init(renderer, font_path, font_size_pt);
    errdefer text_engine.deinit();

    return .{
        .window = window,
        .renderer = renderer,
        .text_engine = text_engine,

        .height = height / text_engine.height,
        .width = width / text_engine.width,

        .cell_height = text_engine.height,
        .cell_width = text_engine.width,

        .background_color = bg_color,
    };
}

pub fn deinit(self: *Grid) void {
    self.text_engine.deinit();
    self.renderer.deinit();
    self.window.deinit();
    self.* = undefined;
}

pub fn resize(self: *Grid, height: usize, width: usize) void {
    self.height = height / self.cell_height;
    self.width = width / self.cell_width;
}

/// Draw the character with given foreground color, (optional) background
/// color, and position. The alpha channel of `fg` is overridden with 255. The
/// given position must be within bounds.
pub fn drawCharColorAt(self: *Grid, char: u8, fg: Color, bg: ?Color, y: usize, x: usize) !void {
    if (y >= self.height or x >= self.width) return error.OutOfBounds;

    const texture = try self.text_engine.getGlyphTexture(char);
    const dst: sdl.rect.FRect = .{
        .y = @floatFromInt(y * self.cell_height),
        .x = @floatFromInt(x * self.cell_width),
        .h = @floatFromInt(self.cell_height),
        .w = @floatFromInt(self.cell_width),
    };

    if (bg) |color| {
        try self.setDrawColor(color);
        try self.renderer.renderFillRect(dst);
    }

    texture.setColorMod(fg.r, fg.g, fg.b) catch return error.ColorModUnsupported;
    try self.renderer.renderTexture(texture, null, dst);
}

pub fn drawCharFgAt(self: *Grid, char: u8, fg: Color, y: usize, x: usize) !void {
    try self.drawCharColorAt(char, fg, null, y, x);
}

pub fn setBackgroundColor(self: *Grid, color: Color) !void {
    self.background_color = color;
}

pub fn clear(self: Grid) !void {
    try self.setDrawColor(self.background_color);
    try self.renderer.clear();
}

pub fn present(self: Grid) !void {
    try self.renderer.present();
}

fn setDrawColor(self: Grid, color: Color) !void {
    try self.renderer.setDrawColor(color.toSdl());
}
