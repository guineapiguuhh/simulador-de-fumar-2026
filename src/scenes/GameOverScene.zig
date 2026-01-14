const Sprite = @import("../objects/Sprite.zig");
const Text = @import("../objects/Text.zig");
const mouse = @import("../objects/mouse.zig");

const rl = @import("raylib");
const std = @import("std");

const Self = @This();

const game_over_duration: f32 = 5.0;

game_over: Sprite,

music: rl.Music,

game_over_time: f32 = 0.0,

pub fn default() Self {
    return .{
        .game_over = Sprite.init("res/game_over.png") catch unreachable,
        .music = rl.loadMusicStream("res/sad.mp3") catch unreachable,
    };
}

pub fn init(self: *Self) anyerror!void {
    rl.playMusicStream(self.music);
}

pub fn update(self: *Self, delta_time: f32) void {
    self.game_over_time += delta_time / game_over_duration;
    self.game_over.color = rl.colorLerp(.black, .white, self.game_over_time);

    rl.updateMusicStream(self.music);
}

pub fn draw(self: *Self) void {
    self.game_over.draw();
}

pub fn deinit(self: *Self) void {
    self.game_over.deinit();
    self.music.unload();
}
