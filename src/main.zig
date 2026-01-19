const GameplayScene = @import("scenes/GameplayScene.zig");

const rl = @import("raylib");
const std = @import("std");
const Scene = @import("scene.zig").Scene;
const resources = @import("resources.zig");
const save = @import("save.zig");
const mouse = @import("objects/mouse.zig");

// SAFETY: defined in main
pub var gpa: std.heap.GeneralPurposeAllocator(.{}) = undefined;

var first_scene = true;

// SAFETY: defined in main
var scene: *Scene = undefined;
var next_scene: ?Scene = null;

pub fn main() !void {
    rl.initWindow(850, 500, "simulador de fumar 2026 edition");
    defer rl.closeWindow();
    rl.setTargetFPS(60);
    rl.hideCursor();

    rl.initAudioDevice();
    defer rl.closeAudioDevice();

    gpa = .{};
    defer if (gpa.deinit() == .leak) {
        @panic("memory leak!");
    };

    try save.init(gpa.allocator());
    errdefer {
        save.flush(gpa.allocator()) catch @panic("error on flush");
        save.deinit();
    }

    try resources.init();
    defer resources.deinit();

    switchScene(.{ .gameplay = .default() });
    defer scene.deinit();
    while (!rl.windowShouldClose()) {
        if (next_scene) |new_scene| {
            if (!first_scene) {
                scene.deinit();
            } else {
                first_scene = false;
            }

            var lf_scene = new_scene;
            scene = &lf_scene;
            try scene.init();

            next_scene = null;
        }
        scene.update(rl.getFrameTime());

        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.white);
        defer mouse.draw();

        scene.draw();
    }
}

pub inline fn switchScene(new_scene: Scene) void {
    next_scene = new_scene;
}

pub inline fn getScene() *Scene {
    return scene;
}
