const Sprite = @import("Sprite.zig");
const rl = @import("raylib");

pub const State = enum {
    parado,
    fumando,
    respirando,
};

const Self = @This();

char: Sprite,

state: State = .parado,

pub fn init() !Self {
    var instance: Self = .{
        .char = try .from("res/sprig.png"),
    };
    instance.char.scale = rl.Vector2.one().scale(0.75);
    return instance;
}

pub fn deinit(self: *Self) void {
    self.char.deinit();
}

pub fn update(self: *Self, delta_time: f32) void {
    _ = self;
    _ = delta_time;
}

pub fn draw(self: *Self) void {
    self.char.draw();
}
