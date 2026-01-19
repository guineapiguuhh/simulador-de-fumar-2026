const rl = @import("raylib");
const std = @import("std");

const Self = @This();

pub const TextAlign = enum {
    left,
    middle,
    right,
};

text: [:0]const u8 = "",
font: rl.Font,
field_width: f32 = 0.0,
alignment: TextAlign = .left,
size: f32 = 30.0,
spacing: f32 = 4.0,
color: rl.Color = .white,

position: rl.Vector2 = .init(0.0, 0.0),
origin: rl.Vector2 = .init(0.0, 0.0),
scale: rl.Vector2 = .init(1.0, 1.0),
rotation: f32 = 0.0,

pub fn init(font: *rl.Font) Self {
    return .{ .font = font.* };
}

pub fn from(font_path: [:0]const u8) !Self {
    return .{ .font = try .init(font_path) };
}

pub fn draw(self: *Self) void {
    const size = rl.measureTextEx(
        self.font,
        self.text,
        self.size,
        self.spacing,
    );
    const mult: f32 = switch (self.alignment) {
        .left => 0.0,
        .middle => 0.5,
        .right => 1.0,
    };

    rl.drawTextPro(
        self.font,
        self.text,
        self.position.add(.init((self.field_width - size.x) * mult, 0.0)),
        self.origin,
        self.rotation,
        self.size,
        self.spacing,
        self.color,
    );
}
