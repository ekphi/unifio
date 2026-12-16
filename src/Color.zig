const Color = @This();

const sdl = @import("sdl");

r: u8,
g: u8,
b: u8,
a: u8,

pub fn rgba(r: u8, g: u8, b: u8, a: u8) Color {
    return .{ .r = r, .g = g, .b = b, .a = a };
}

pub fn rgb(r: u8, g: u8, b: u8) Color {
    return rgba(r, g, b, 255);
}

pub fn withAlpha(self: Color, a: u8) Color {
    return rgba(self.r, self.g, self.b, a);
}

/// `n` holds an RGBA color, 8 bits per channel.
pub fn fromU32(n: u32) Color {
    return .{
        .r = @truncate(n >> 24),
        .g = @truncate(n >> 16),
        .b = @truncate(n >> 8),
        .a = @truncate(n),
    };
}

pub fn toSdl(self: Color) sdl.pixels.Color {
    return .{
        .r = self.r,
        .g = self.g,
        .b = self.b,
        .a = self.a,
    };
}

pub fn toTtf(self: Color) sdl.ttf.Color {
    return .{
        .r = self.r,
        .g = self.g,
        .b = self.b,
        .a = self.a,
    };
}

pub fn isTransparent(self: Color) bool {
    return self.r == 0 and self.g == 0 and self.b == 0 and self.a == 0;
}

pub const transparent = rgba(0, 0, 0, 0);

pub const black = rgb(0, 0, 0);
pub const dark_gray = rgb(64, 64, 64);
pub const gray = rgb(128, 128, 128);
pub const light_gray = rgb(192, 192, 192);
pub const white = rgb(255, 255, 255);

pub const red = rgb(255, 0, 0);
pub const green = rgb(0, 255, 0);
pub const blue = rgb(0, 0, 255);

pub const cyan = rgb(0, 255, 255);
pub const magenta = rgb(255, 0, 255);
pub const yellow = rgb(255, 255, 0);
