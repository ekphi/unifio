const TextEngine = @This();

const sdl = @import("sdl");
const ttf = sdl.ttf;
const Color = @import("Color.zig");

font: ttf.Font,
size_pt: f32,
/// Logical DPI.
dpi: u32,
/// In physical pixels.
width: u32,
/// In physical pixels.
height: u32,
cache: [95]?sdl.render.Texture,
renderer: sdl.render.Renderer,

const base_dpi = 96;

pub fn init(
    renderer: sdl.render.Renderer,
    path: [:0]const u8,
    size_pt: f32,
    scale: f32,
) !TextEngine {
    try ttf.init();
    errdefer ttf.quit();

    const dpi: u32 = @intFromFloat(scale * base_dpi);
    const font: ttf.Font = try .initWithProperties(.{
        .filename = path,
        .size = size_pt,
        .horizontal_dpi = dpi,
        .vertical_dpi = dpi,
    });
    errdefer font.deinit();
    if (!font.isFixedWidth()) return error.FontNotMonospace;
    font.setKerning(false);

    var text_engine: TextEngine = .{
        .font = font,
        .size_pt = size_pt,
        .dpi = dpi,
        .width = undefined,
        .height = undefined,
        .cache = @splat(null),
        .renderer = renderer,
    };
    try text_engine.calcSize();
    return text_engine;
}

pub fn deinit(self: *TextEngine) void {
    for (self.cache) |cache| if (cache) |texture| texture.deinit();
    self.font.deinit();
    ttf.quit();
    self.* = undefined;
}

pub fn calcSize(self: *TextEngine) !void {
    const height: u32 = @intCast(self.font.getHeight());
    const metrics = try self.font.getGlyphMetrics('M');
    const advance: u32 = @intCast(metrics.advance);

    self.width = @max(height / 2, advance);
    self.height = @max(advance * 2, height);
}

pub fn rescale(self: *TextEngine, scale: f32) !void {
    const dpi: u32 = @intFromFloat(scale * base_dpi);
    try self.font.setSizeDpi(self.size_pt, @intCast(dpi), @intCast(dpi));
    try self.calcSize();
    self.dpi = dpi;
    for (self.cache) |cache| if (cache) |texture| texture.deinit();
    self.cache = @splat(null);
}

/// ASCII printable characters only.
pub fn getGlyphTexture(self: *TextEngine, char: u8) !sdl.render.Texture {
    if (!(32 <= char and char <= 126)) return error.CharUnsupported;
    if (self.cache[char - 32]) |texture| return texture;

    const white: Color = .white;
    const surface = try self.font.renderGlyphBlended(char, white.toTtf());
    defer surface.deinit();

    const texture = try self.renderer.createTextureFromSurface(surface);
    self.cache[char - 32] = texture;
    return texture;
}
