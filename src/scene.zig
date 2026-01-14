const GameplayScene = @import("scenes/GameplayScene.zig");
const GameOverScene = @import("scenes/GameOverScene.zig");

// add our scenes here!
pub const Scene = union(enum) {
    gameplay: GameplayScene,
    game_over: GameOverScene,

    pub fn init(self: *Scene) !void {
        switch (self.*) {
            inline else => |*x| try x.init(),
        }
    }

    pub fn deinit(self: *Scene) void {
        switch (self.*) {
            inline else => |*x| x.deinit(),
        }
    }

    pub fn update(self: *Scene, delta_time: f32) void {
        switch (self.*) {
            inline else => |*x| x.update(delta_time),
        }
    }

    pub fn draw(self: *Scene) void {
        switch (self.*) {
            inline else => |*x| x.draw(),
        }
    }
};
