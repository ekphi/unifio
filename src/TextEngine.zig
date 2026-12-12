const TextEngine = @This();

const sdl = @import("sdl");
const ttf = sdl.ttf;
const Color = @import("Color.zig");

font: ttf.Font,
width: usize,
height: usize,
cache: [95]?sdl.render.Texture,
renderer: sdl.render.Renderer,

pub fn init(
    renderer: sdl.render.Renderer,
    path: [:0]const u8,
    size_pt: f32,
) !TextEngine {
    try ttf.init();
    errdefer ttf.quit();

    const font: ttf.Font = try .init(path, size_pt);
    errdefer font.deinit();
    if (!font.isFixedWidth()) return error.FontNotMonospace;
    font.setKerning(false);

    const height: u32 = @intCast(font.getHeight());
    const metrics = try font.getGlyphMetrics('M');
    const advance: u32 = @intCast(metrics.advance);

    return .{
        .font = font,
        .width = @max(height / 2, advance),
        .height = @max(advance * 2, height),
        .cache = @splat(null),
        .renderer = renderer,
    };
}
pub fn deinit(self: *TextEngine) void {
    self.font.deinit();
    ttf.quit();
    self.* = undefined;
}

/// Printable ASCII only.
pub fn getGlyphTexture(self: *TextEngine, char: u8) !sdl.render.Texture {
    if (!(32 <= char and char <= 126)) return error.CharNotPrintable;
    if (self.cache[char - 32]) |texture| return texture;

    const white: Color = .white;
    const surface = try self.font.renderGlyphBlended(char, white.toTtf());
    defer surface.deinit();

    const texture = try self.renderer.createTextureFromSurface(surface);
    self.cache[char - 32] = texture;
    return texture;
}
