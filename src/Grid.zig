const Grid = @This();

const sdl = @import("sdl");
const Window = sdl.video.Window;
const Renderer = sdl.render.Renderer;
const Color = sdl.pixels.Color;
const ColorF = sdl.pixels.FColor;

window: Window,
renderer: Renderer,
background_color: Color,

pub fn init(title: [:0]const u8, width: usize, height: usize, bg_color: Color) !Grid {
    const window_flags: Window.Flags = .{
        .resizable = true,
        .high_pixel_density = true,
    };
    const window, const renderer = try Renderer.initWithWindow(title, width, height, window_flags);
    errdefer {
        window.deinit();
        renderer.deinit();
    }

    return .{
        .window = window,
        .renderer = renderer,
        .background_color = bg_color,
    };
}

pub fn deinit(self: *Grid) void {
    self.renderer.deinit();
    self.window.deinit();
    self.* = undefined;
}

fn setDrawColor(self: Grid, color: Color) !void {
    try self.renderer.setDrawColor(color);
}

fn setDrawColorF(self: Grid, color: ColorF) !void {
    try self.renderer.setDrawColorFloat(color);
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
