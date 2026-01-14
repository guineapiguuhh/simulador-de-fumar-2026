const Sprite = @import("../objects/Sprite.zig");
const Text = @import("../objects/Text.zig");
const mouse = @import("../objects/mouse.zig");
const Sprig = @import("../objects/Sprig.zig");

const scenes = @import("scenes");
const GameOverScene = @import("GameOverScene.zig");

const main = @import("../main.zig");
const switchScene = main.switchScene;

const rl = @import("raylib");
const rl_utils = @import("../raylib_utils.zig");
const std = @import("std");

const Self = @This();

const gain_duration_oxigenio: f32 = 22.5;
const duration_oxigenio: f32 = 5.0;

camera: rl.Camera2D,

info_text: Text,
sprig: Sprig,

tempo_fumando: f32 = 0.0,
oxigenio: f32 = 1.0,

pub fn default() Self {
    var font = rl.getFontDefault() catch unreachable;

    return .{
        .camera = rl.Camera2D{
            .target = .zero(),
            .offset = .zero(),
            .rotation = 0,
            .zoom = 1,
        },
        .info_text = .init(&font),
        .sprig = Sprig.init() catch unreachable,
    };
}

pub fn init(self: *Self) anyerror!void {
    try mouse.load();
    rl.hideCursor();

    self.info_text.position = .init(10.0, 10.0);
    self.info_text.color = .black;

    const screen_size = rl_utils.getScreenSize();
    self.sprig.oxigenio_value = &self.oxigenio;
    self.sprig.char.position = rl.Vector2.init(
        screen_size.x / 2.0,
        screen_size.y - self.sprig.char.source_rect.height * self.sprig.char.scale.y / 2.0 - 20.0,
    );
}

pub fn update(self: *Self, delta_time: f32) void {
    self.handle_sprig_states(delta_time);
    self.sprig.update(delta_time);

    self.info_text.text = rl.textFormat(
        \\Pontos: %08.0f
    , .{self.tempo_fumando * 100.0});

    self.camera.target = self.camera.target.lerp(rl.getMousePosition().subtract(
        rl_utils.getScreenSize().scale(0.5),
    ).scale(0.05), 10.0 * delta_time);
}

pub fn draw(self: *Self) void {
    defer mouse.draw();
    self.info_text.draw();

    self.camera.begin();
    defer self.camera.end();

    self.sprig.draw();
}

pub fn deinit(self: *Self) void {
    self.sprig.deinit();
    mouse.unload();
}

fn handle_sprig_states(self: *Self, delta_time: f32) void {
    switch (self.sprig.state) {
        .parado => if (rl.isMouseButtonPressed(.left)) {
            self.sprig.switchState(.fumando);
        },
        .respirando => {
            self.oxigenio += delta_time / gain_duration_oxigenio;
            if (self.oxigenio >= 1.0) {
                self.sprig.switchState(.parado);
            }

            if (rl.isMouseButtonPressed(.left)) {
                self.sprig.switchState(.fumando);
            }
        },
        .fumando => {
            self.tempo_fumando += delta_time / duration_oxigenio;

            self.oxigenio -= delta_time / duration_oxigenio;
            if (self.oxigenio < 0.0) switchScene(.{ .game_over = GameOverScene.default() });

            if (rl.isMouseButtonReleased(.left)) {
                self.sprig.switchState(.respirando);
            }
        },
    }
}
