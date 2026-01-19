const Text = @import("../objects/Text.zig");
const Sprig = @import("../objects/Sprig.zig");

const main = @import("../main.zig");
const switchScene = main.switchScene;

const resources = @import("../resources.zig");
const rl = @import("raylib");
const rl_utils = @import("../raylib_utils.zig");
const save = @import("../save.zig");

const Self = @This();

const gain_duration_oxigenio: f32 = 22.5;
const duration_oxigenio: f32 = 5.0;

var highscore: u32 = 0;

camera: rl.Camera2D,

score_text: Text,
sprig: Sprig,

tempo_fumando: f32 = 0.0,
oxigenio: f32 = 1.0,

score: u32 = 0,

pub fn default() Self {
    return .{
        .camera = rl.Camera2D{
            .target = .zero(),
            .offset = .zero(),
            .rotation = 0,
            .zoom = 1,
        },
        .score_text = .init(&resources.font),
        .sprig = Sprig.init(),
    };
}

pub fn init(self: *Self) anyerror!void {
    highscore = save.getData().highscore;

    const screen_size = rl_utils.getScreenSize();
    self.score_text.position = .init(0.0, 25.0);
    self.score_text.color = .black;
    self.score_text.alignment = .middle;
    self.score_text.field_width = screen_size.x;
    self.score_text.size = 30.0;

    self.sprig.oxigenio_value = &self.oxigenio;
    self.sprig.char.position = rl.Vector2.init(
        screen_size.x / 2.0,
        screen_size.y - self.sprig.char.source_rect.height * self.sprig.char.scale.y / 2.0 - 20.0,
    );
}

pub fn update(self: *Self, delta_time: f32) void {
    self.handle_sprig_states(delta_time);
    self.sprig.update(delta_time);

    self.score_text.text = rl.textFormat(
        \\pontuação: %08i (%08i)
    , .{ self.score, highscore });

    self.camera.target = self.camera.target.lerp(rl.getMousePosition().subtract(
        rl_utils.getScreenSize().scale(0.5),
    ).scale(0.05), 10.0 * delta_time);
}

pub fn draw(self: *Self) void {
    self.score_text.draw();

    self.camera.begin();
    defer self.camera.end();

    self.sprig.draw();
}

pub fn deinit(self: *Self) void {
    var data = save.getData();
    data.highscore = highscore;
    save.flush(main.gpa.allocator()) catch @panic("error on save!");
    self.* = undefined;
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

            self.score = @intFromFloat(self.tempo_fumando * 100.0);
            if (self.score > highscore) {
                highscore = self.score;
            }

            self.oxigenio -= delta_time / duration_oxigenio;
            if (self.oxigenio < 0.0) switchScene(.{ .game_over = .default(
                self.score,
                highscore,
            ) });

            if (rl.isMouseButtonReleased(.left)) {
                self.sprig.switchState(.respirando);
            }
        },
    }
}
