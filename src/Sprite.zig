const rl = @import("raylib");
const std = @import("std");

const Self = @This();

texture: rl.Texture2D,
source_rect: rl.Rectangle = .init(0.0, 0.0, 0.0, 0.0),
color: rl.Color = .white,

position: rl.Vector2 = .init(0.0, 0.0),
origin: rl.Vector2 = .init(0.0, 0.0),
scale: rl.Vector2 = .init(1.0, 1.0),
rotation: f32 = 0.0,

pub fn init(texture: *rl.Texture2D) Self {
    return .{ .texture = texture.* };
}

pub fn from(image_path: [:0]const u8) !Self {
    const image = try rl.loadImage(image_path);
    defer image.unload();
    return .{
        .texture = try .fromImage(image),
        .source_rect = .init(
            0.0,
            0.0,
            @floatFromInt(image.width),
            @floatFromInt(image.height),
        ),
    };
}

pub fn centerOrigin(self: *Self) void {
    self.origin = .init(
        self.source_rect.width,
        self.source_rect.height,
    );
}

pub fn deinit(self: *Self) void {
    self.texture.unload();
    self.texture = undefined;
}

pub fn draw(self: *Self) void {
    self.texture.drawPro(self.source_rect, .init(
        self.position.x,
        self.position.y,
        self.source_rect.width * self.scale.x,
        self.source_rect.height * self.scale.y,
    ), self.origin, self.rotation, self.color);
}
