const std = @import("std");
const sdl = @import("sdl");
const Event = @import("event.zig").Event;

const init_flags: sdl.InitFlags = .{
    .video = true,
};

pub const Init = struct {
    arena: *std.heap.ArenaAllocator,
    gpa: std.mem.Allocator,
    io: std.Io,
    /// The lifetime is only guaranteed within the init callback.
    args: [][*:0]u8,
};

pub const CallbackResult = enum {
    proceed,
    exit_success,
    exit_failure,

    inline fn fromSdl(result: sdl.AppResult) CallbackResult {
        return switch (result) {
            .run => .proceed,
            .success => .exit_success,
            .failure => .exit_failure,
        };
    }

    inline fn toSdl(self: CallbackResult) sdl.AppResult {
        return switch (self) {
            .proceed => .run,
            .exit_success => .success,
            .exit_failure => .failure,
        };
    }
};

pub fn convertArgs(arena: std.mem.Allocator, args: std.process.Args) ![:null]?[*:0]u8 {
    const args_slice = try args.toSlice(arena);
    const args_sentinel: [:null]?[*:0]u8 = try arena.allocSentinel(?[*:0]u8, args_slice.len, null);
    for (args_slice, 0..) |arg, i| {
        const arg_sentinel = try arena.dupeSentinel(u8, arg, 0);
        args_sentinel[i] = arg_sentinel.ptr;
    }
    return args_sentinel;
}

pub fn with(UserData: type) type {
    return struct {
        pub const UserInit = fn (Init) anyerror!struct { UserData, CallbackResult };
        pub const UserIterate = fn (*UserData) anyerror!CallbackResult;
        pub const UserEvent = fn (*UserData, Event) anyerror!CallbackResult;
        pub const UserQuit = fn (?*UserData, CallbackResult) void;

        const AppInit = fn (sdl.Init) anyerror!struct { UserData, sdl.AppResult };
        const AppIterate = fn (*UserData) anyerror!sdl.AppResult;
        const AppEvent = fn (*UserData, sdl.events.Event) anyerror!sdl.AppResult;
        const AppQuit = fn (?*UserData, sdl.AppResult) void;

        inline fn appInit(comptime userInit: UserInit) AppInit {
            return struct {
                fn appInit(init: sdl.Init) !struct { UserData, sdl.AppResult } {
                    try sdl.init(init_flags);
                    errdefer sdl.quit(init_flags);

                    // Adapter.
                    const userdata, const result = try userInit(.{
                        .arena = init.arena,
                        .gpa = init.gpa,
                        .io = init.io,
                        .args = init.args,
                    });
                    return .{ userdata, result.toSdl() };
                }
            }.appInit;
        }

        inline fn appIterate(comptime userIterate: UserIterate) AppIterate {
            return struct {
                fn appIterate(userdata: *UserData) !sdl.AppResult {
                    // Adapter.
                    return (try userIterate(userdata)).toSdl();
                }
            }.appIterate;
        }

        inline fn appEvent(comptime userEvent: UserEvent) AppEvent {
            return struct {
                fn appEvent(userdata: *UserData, event: sdl.events.Event) !sdl.AppResult {
                    // Adapter.
                    return (try userEvent(userdata, .fromSdl(event))).toSdl();
                }
            }.appEvent;
        }

        inline fn appQuit(comptime userQuit: UserQuit) AppQuit {
            return struct {
                fn appQuit(userdata: ?*UserData, result: sdl.AppResult) void {
                    // Adapter.
                    userQuit(userdata, .fromSdl(result));

                    sdl.quit(init_flags);
                }
            }.appQuit;
        }

        pub fn run(
            args: [:null]?[*:0]u8,
            userInit: UserInit,
            userIterate: UserIterate,
            userEvent: UserEvent,
            userQuit: UserQuit,
        ) !void {
            const enterMainCallbacks = struct {
                fn enterMainCallbacks(init: sdl.Init) !void {
                    if (0 != sdl.main_funcs.enterAppMainCallbacks(
                        @as([*]?[*:0]u8, @ptrCast(init.args.ptr))[0..init.args.len :null],
                        UserData,
                        appInit(userInit),
                        appIterate(userIterate),
                        appEvent(userEvent),
                        appQuit(userQuit),
                    )) return error.AppRunError;
                }
            }.enterMainCallbacks;

            if (0 != sdl.main_funcs.runApp(args, enterMainCallbacks)) return error.AppRunError;
        }
    };
}
