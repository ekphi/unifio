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

inline fn adaptInit(
    comptime UserData: type,
    comptime userInit: UserInit(UserData),
) AppInit(UserData) {
    return struct {
        fn adaptedInit(init: sdl.Init) !struct { UserData, sdl.AppResult } {
            const userdata, const result = try userInit(.{
                .arena = init.arena,
                .gpa = init.gpa,
                .io = init.io,
                .args = init.args,
            });
            return .{ userdata, result.toSdl() };
        }
    }.adaptedInit;
}

inline fn adaptIterate(
    comptime UserData: type,
    comptime userIterate: UserIterate(UserData),
) AppIterate(UserData) {
    return struct {
        fn adaptedIterate(userdata: *UserData) !sdl.AppResult {
            return (try userIterate(userdata)).toSdl();
        }
    }.adaptedIterate;
}

inline fn adaptEvent(
    comptime UserData: type,
    comptime userEvent: UserEvent(UserData),
) AppEvent(UserData) {
    return struct {
        fn adaptedEvent(userdata: *UserData, event: sdl.events.Event) !sdl.AppResult {
            return (try userEvent(userdata, .fromSdl(event))).toSdl();
        }
    }.adaptedEvent;
}

inline fn adaptQuit(
    comptime UserData: type,
    comptime userQuit: UserQuit(UserData),
) AppQuit(UserData) {
    return struct {
        fn adaptedQuit(userdata: ?*UserData, result: sdl.AppResult) void {
            return userQuit(userdata, .fromSdl(result));
        }
    }.adaptedQuit;
}

pub fn run(
    arena: std.mem.Allocator,
    args: std.process.Args,
    comptime UserData: type,
    comptime userInit: UserInit(UserData),
    comptime userIterate: UserIterate(UserData),
    comptime userEvent: UserEvent(UserData),
    comptime userQuit: UserQuit(UserData),
) !void {
    const funcs = struct {
        fn appInit(init: sdl.Init) !struct { UserData, sdl.AppResult } {
            try sdl.init(init_flags);
            errdefer sdl.quit(init_flags);
            return adaptInit(UserData, userInit)(init);
        }

        fn appIterate(userdata: *UserData) !sdl.AppResult {
            return adaptIterate(UserData, userIterate)(userdata);
        }

        fn appEvent(userdata: *UserData, event: sdl.events.Event) !sdl.AppResult {
            return adaptEvent(UserData, userEvent)(userdata, event);
        }

        fn appQuit(userdata: ?*UserData, result: sdl.AppResult) void {
            adaptQuit(UserData, userQuit)(userdata, result);
            sdl.quit(init_flags);
            // SDL will call `sdl.shutdown()` for us.
        }

        fn enterMainCallbacks(init: sdl.Init) !void {
            if (0 != sdl.main_funcs.enterAppMainCallbacks(
                @as([*]?[*:0]u8, @ptrCast(init.args.ptr))[0..init.args.len :null],
                UserData,
                appInit,
                appIterate,
                appEvent,
                appQuit,
            )) return error.AppRunError;
        }
    };

    const args_slice = try args.toSlice(arena);
    const args_sentinel: [:null]?[*:0]u8 = try arena.allocSentinel(?[*:0]u8, args_slice.len, null);
    for (args_slice, 0..) |arg, i| {
        const arg_sentinel = try arena.dupeSentinel(u8, arg, 0);
        args_sentinel[i] = arg_sentinel.ptr;
    }
    if (0 != sdl.main_funcs.runApp(args_sentinel, funcs.enterMainCallbacks)) return error.AppRunError;
}

fn UserInit(UserData: type) type {
    return fn (Init) anyerror!struct { UserData, CallbackResult };
}

fn UserIterate(UserData: type) type {
    return fn (*UserData) anyerror!CallbackResult;
}

fn UserEvent(UserData: type) type {
    return fn (*UserData, Event) anyerror!CallbackResult;
}

fn UserQuit(UserData: type) type {
    return fn (?*UserData, CallbackResult) void;
}

fn AppInit(UserData: type) type {
    return fn (sdl.Init) anyerror!struct { UserData, sdl.AppResult };
}

fn AppIterate(UserData: type) type {
    return fn (*UserData) anyerror!sdl.AppResult;
}

fn AppEvent(UserData: type) type {
    return fn (*UserData, sdl.events.Event) anyerror!sdl.AppResult;
}

fn AppQuit(UserData: type) type {
    return fn (?*UserData, sdl.AppResult) void;
}
