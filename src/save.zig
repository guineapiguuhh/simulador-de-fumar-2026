const std = @import("std");
const fs = std.fs;

pub const AppData = struct {
    highscore: u32,
};

var data: AppData = .{
    .highscore = 0,
};

const save_path = "save.json";

// SAFETY: yes
var dir: fs.Dir = undefined;

pub fn init(allocator: std.mem.Allocator) !void {
    const path = try fs.selfExeDirPathAlloc(allocator);
    defer allocator.free(path);

    dir = try fs.cwd().openDir(path, .{});
    if (!exists()) {
        try flush(allocator);
        return;
    }
    try read(allocator);
}

pub fn deinit() void {
    dir.close();
}

pub fn exists() bool {
    dir.access(save_path, .{ .mode = .read_write }) catch |e| switch (e) {
        error.FileNotFound => return false,
        error.PermissionDenied => return false,
        else => {},
    };
    return true;
}

pub fn read(allocator: std.mem.Allocator) !void {
    const content = try dir.readFileAlloc(allocator, save_path, 1000);
    defer allocator.free(content);

    const new_data = try std.json.parseFromSlice(
        AppData,
        allocator,
        content,
        .{},
    );
    defer new_data.deinit();

    data = new_data.value;
}

pub fn flush(allocator: std.mem.Allocator) !void {
    var file = try dir.createFile(save_path, .{});
    defer file.close();

    var string: std.io.Writer.Allocating = .init(allocator);
    defer string.deinit();

    try string.writer.print("{f}", .{std.json.fmt(data, .{})});
    const result = string.written();

    var buffer = try allocator.alloc(u8, result.len);
    defer allocator.free(buffer);

    var writer = file.writer(buffer[0..]);

    try writer.interface.writeAll(result);
    try writer.interface.flush();
}

pub fn getData() *AppData {
    return &data;
}
