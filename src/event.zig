const sdl = @import("sdl");

pub const Event = enum {
    quit,

    unknown,

    pub fn fromSdl(e: sdl.events.Event) Event {
        return switch (e) {
            .quit => .quit,
            else => .unknown,
        };
    }
};
