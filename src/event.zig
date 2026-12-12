const sdl = @import("sdl");

pub const Event = union(enum) {
    resized,
    rescaled,
    quit,

    unknown,

    pub fn fromSdl(e: sdl.events.Event) Event {
        return switch (e) {
            .window_resized => .resized,
            .window_display_scale_changed => .rescaled,
            .quit => .quit,
            else => .unknown,
        };
    }
};
