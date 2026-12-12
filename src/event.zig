const sdl = @import("sdl");

pub const Event = union(enum) {
    resize: struct { width: u32, height: u32 },
    quit,

    unknown,

    pub fn fromSdl(e: sdl.events.Event) Event {
        return switch (e) {
            .window_resized => |data| .{
                .resize = .{
                    .width = @intCast(data.width),
                    .height = @intCast(data.height),
                },
            },
            .quit => .quit,
            else => .unknown,
        };
    }
};
