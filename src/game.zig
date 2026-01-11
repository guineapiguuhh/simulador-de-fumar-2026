const Sprite = @import("Sprite.zig");
const Text = @import("Text.zig");
const Sprig = @import("Sprig.zig");

var sprig: Sprig = undefined;

pub fn init() !void {
    sprig = try .init();
}

pub fn update(delta_time: f32) void {
    sprig.update(delta_time);
}

pub fn draw() void {
    sprig.draw();
}

pub fn deinit() void {
    sprig.deinit();
}
