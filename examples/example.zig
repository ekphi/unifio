const std = @import("std");
const Io = std.Io;

const unifio = @import("unifio");

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = Io.File.stdout().writerStreaming(io, &stdout_buffer);
    const stdout = &stdout_writer.interface;

    try unifio.printMessage(stdout);

    try stdout.flush();
}
