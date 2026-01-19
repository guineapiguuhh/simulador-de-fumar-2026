const Sprite = @import("Sprite.zig");

const rl = @import("raylib");
const std = @import("std");
const resources = @import("../resources.zig");

pub const State = enum(u32) {
    parado = 0,
    respirando = 1,
    fumando = 2,
};

const Self = @This();

const default_scale: f32 = 1.0;
const lerp_factor: f32 = 5.5;

const fumaca_respirando_duration: f32 = 1.0;
const fumaca_respirando_offset: rl.Vector2 = .init(35.0, 25.0);
const fumaca_respirando_to: rl.Vector2 = .init(70.0, -25.0);

const fumaca_offset: rl.Vector2 = .init(100.0, -125.0);

var suor_offset_x: f32 = 0.0;

char: Sprite,

fumaca_respirando: Sprite,
fumaca_respirando_time: f32 = 1.0,

fumaca: Sprite,
fumaca_time: f32 = 0.0,
fumaca_fps: f32 = 24.0,
fumaca_frame: u32 = 0,

suor: Sprite,
suor_time: f32 = 1.0,

oxigenio_value: *f32,

state: State = .parado,

pub fn init() Self {
    var self: Self = .{
        .char = .fromTexture(&resources.sprig),
        .fumaca_respirando = .fromTexture(&resources.fumaca_respirando),
        .fumaca = .fromTexture(&resources.fumaca),
        .suor = .fromTexture(&resources.suor),

        .oxigenio_value = undefined,
    };
    self.char.source_rect.width /= 3.0;
    self.char.scale = rl.Vector2.one().scale(default_scale);
    self.char.centerOrigin();

    self.fumaca.source_rect.width /= 3.0;
    self.fumaca.centerOrigin();

    self.fumaca_respirando.centerOrigin();

    self.suor.centerOrigin();
    return self;
}

pub fn deinit(self: *Self) void {
    self.char.deinit();
}

pub fn update(self: *Self, delta_time: f32) void {
    self.char.source_rect.x = 287.0 * @as(f32, @floatFromInt(@intFromEnum(self.state)));
    self.char.scale = self.char.scale.lerp(.init(
        default_scale,
        default_scale,
    ), lerp_factor * delta_time);

    {
        const invert_oxigenio = 1.0 - self.oxigenio_value.*;
        self.char.color = rl.colorLerp(.white, .red, invert_oxigenio);

        const screen_width: f32 = @floatFromInt(rl.getScreenWidth());
        const random: f32 = @floatFromInt(rl.getRandomValue(-150, 150));
        const clamp_oxigenio = std.math.clamp(invert_oxigenio - 0.85, 0.0, 1.0);
        self.char.position.x = screen_width / 2.0 + random * clamp_oxigenio;
    }

    if (self.fumaca_respirando_time < 1.0) {
        self.fumaca_respirando_time += delta_time / fumaca_respirando_duration;

        const sprite = &self.fumaca_respirando;
        sprite.position = self.char.position.add(fumaca_respirando_offset);
        sprite.position = sprite.position.add(
            fumaca_respirando_to.scale(self.fumaca_respirando_time),
        );
        sprite.rotation += 100.0 * delta_time;
        sprite.rotation *= 0.98;

        const a: u8 = @intFromFloat(std.math.clamp(
            255.0 - self.fumaca_respirando_time * 255.0,
            0.0,
            255.0,
        ));
        sprite.color = .init(a, a, a, a);
    }
    if (self.fumaca_respirando_time >= 1.0 and self.state == .respirando) {
        self.reset_fumaca_respirando();
    }

    if (self.suor_time < 1.0) {
        self.suor_time += delta_time / fumaca_respirando_duration;

        const sprite = &self.suor;
        sprite.position = self.char.position;
        sprite.position.x += suor_offset_x;
        sprite.position = sprite.position.add(
            rl.Vector2.init(0.0, 50.0).scale(self.suor_time),
        );

        const a: u8 = @intFromFloat(std.math.clamp(
            255.0 - self.suor_time * 255.0,
            0.0,
            255.0,
        ));
        sprite.color = .init(255, 255, 255, a);
    }
    if (self.suor_time >= 1.0 and self.state == .respirando) {
        self.reset_suor();
    }

    {
        self.fumaca_time += delta_time / self.fumaca_fps;
        self.fumaca_frame = @as(u32, @intFromFloat(self.fumaca_time * 100)) % 3;
        self.fumaca.source_rect.x = 139.0 * @as(f32, @floatFromInt(self.fumaca_frame));
    }
}

pub fn switchState(self: *Self, new_state: State) void {
    self.state = new_state;
    self.char.scale = rl.Vector2.one().scale(1.1);

    switch (self.state) {
        .respirando => {
            if (self.fumaca_respirando_time >= 1.0) {
                self.reset_fumaca_respirando();
            }
            if (self.suor_time >= 1.0) {
                self.reset_suor();
            }
        },
        .fumando => self.reset_fumaca(),
        else => {},
    }
}

pub fn reset_fumaca_respirando(self: *Self) void {
    self.fumaca_respirando.position = self.char.position.add(fumaca_respirando_offset);
    self.fumaca_respirando.rotation = 0.0;
    self.fumaca_respirando_time = 0.0;
}

pub fn reset_fumaca(self: *Self) void {
    self.fumaca.position = self.char.position.add(fumaca_offset);
    self.fumaca_frame = 0;
}

pub fn reset_suor(self: *Self) void {
    self.suor.position = self.char.position;
    suor_offset_x = @floatFromInt(rl.getRandomValue(-50, 50));

    self.suor_time = 0.0;
}

pub fn draw(self: *Self) void {
    self.char.draw();
    if (self.suor_time < 1.0) {
        self.suor.draw();
    }
    if (self.fumaca_respirando_time < 1.0) {
        self.fumaca_respirando.draw();
    }
    if (self.state == .fumando) {
        self.fumaca.draw();
    }
}
