const Sprite = @import("../objects/Sprite.zig");
const Text = @import("../objects/Text.zig");
const mouse = @import("../objects/mouse.zig");

const main = @import("../main.zig");
const switchScene = main.switchScene;

const rl = @import("raylib");
const std = @import("std");
const rl_utils = @import("../raylib_utils.zig");
const resources = @import("../resources.zig");

const Self = @This();

const button_border_size = 2.5;

game_over_time: f32 = 0.0,

game_over: Sprite,

message_text: Text,
score_text: Text,

music: rl.Music,

button: rl.Rectangle,
button_text: Text,

score: u32,
highscore: u32,

pub fn default(score: u32, highscore: u32) Self {
    return .{
        .game_over = .fromTexture(&resources.game_over),
        .message_text = Text.init(&resources.font),
        .score_text = Text.init(&resources.font),

        .button = .init(0.0, 0.0, 0.0, 0.0),
        .button_text = Text.init(&resources.font),

        .music = resources.sad_music,

        .score = score,
        .highscore = highscore,
    };
}

pub fn init(self: *Self) anyerror!void {
    rl.playMusicStream(self.music);

    const screen_size = rl_utils.getScreenSize();

    self.message_text.text = "Sprig exagerou na fumaça...";
    self.message_text.position.y = 100.0;
    self.message_text.field_width = screen_size.x;
    self.message_text.alignment = .middle;
    self.message_text.size = 40.0;

    self.score_text.text = rl.textFormat("pontuação: %08i (%08i)", .{
        self.score,
        self.highscore,
    });
    self.score_text.position.y = self.message_text.position.y + 80.0;
    self.score_text.field_width = screen_size.x;
    self.score_text.alignment = .middle;

    self.button.width = 400.0;
    self.button.height = 50.0;
    self.button.x = (screen_size.x - self.button.width) / 2.0;
    self.button.y = self.score_text.position.y + 200.0;

    self.button_text.text = "reiniciar";
    self.button_text.color = .black;
    self.button_text.alignment = .middle;
    self.button_text.field_width = self.button.width;
    self.button_text.position.x = self.button.x;
    self.button_text.position.y = self.button.y + 10.0;
}

pub fn deinit(self: *Self) void {
    rl.stopMusicStream(self.music);
    self.* = undefined;
}

pub fn update(self: *Self, delta_time: f32) void {
    rl.updateMusicStream(self.music);

    self.game_over_time += delta_time;
    self.game_over.color = rl.colorLerp(.black, .white, self.game_over_time / 5.0);

    if (rl.isKeyPressed(.r) or rl.checkCollisionPointRec(rl.getMousePosition(), self.button) and rl.isMouseButtonPressed(.left)) {
        switchScene(.{ .gameplay = .default() });
    }
}

pub fn draw(self: *Self) void {
    self.game_over.draw();
    if (self.game_over_time > 5.0) {
        self.message_text.draw();
    }
    if (self.game_over_time > 7.0) {
        self.score_text.draw();
    }
    if (self.game_over_time > 9.0) {
        rl.drawRectanglePro(
            .init(
                self.button.x - button_border_size,
                self.button.y - button_border_size,
                self.button.width + button_border_size * 2.0,
                self.button.height + button_border_size * 2.0,
            ),
            .zero(),
            0.0,
            .black,
        );
        rl.drawRectanglePro(self.button, .zero(), 0.0, .gray);
        self.button_text.draw();
    }
}
