const GameplayScene = @import("scenes/GameplayScene.zig");

const rl = @import("raylib");
const std = @import("std");
const Scene = @import("scene.zig").Scene;

var first_scene = true;

var scene: *Scene = undefined;
var next_scene: ?Scene = null;

pub fn main() !void {
    rl.initWindow(850, 500, "simulador de fumar 2026 edition");
    defer rl.closeWindow();
    rl.setTargetFPS(60);

    rl.initAudioDevice();
    defer rl.closeAudioDevice();

    switchScene(.{ .gameplay = GameplayScene.default() });
    defer scene.deinit();
    while (!rl.windowShouldClose()) {
        if (next_scene) |new_scene| {
            if (!first_scene) {
                scene.deinit();
            }

            scene = @constCast(&new_scene);
            try scene.init();

            next_scene = null;
        }
        scene.update(rl.getFrameTime());

        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.white);

        scene.draw();
    }
}

pub fn switchScene(new_scene: Scene) void {
    next_scene = new_scene;
}

pub inline fn getScene() *Scene {
    return scene;
}
