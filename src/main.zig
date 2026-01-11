const game = @import("game.zig");
const rl = @import("raylib");

pub fn main() !void {
    rl.initWindow(650, 500, "simulador de fumar 2026 edition");
    defer rl.closeWindow();

    rl.setTargetFPS(60);
    try game.init();
    defer game.deinit();
    while (!rl.windowShouldClose()) {
        game.update(rl.getFrameTime());

        rl.beginDrawing();
        defer rl.endDrawing();

        rl.clearBackground(.white);
        game.draw();
    }
}
