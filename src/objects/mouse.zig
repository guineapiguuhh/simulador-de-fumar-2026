const rl = @import("raylib");

var idle: rl.Texture2D = undefined;
var pressed: rl.Texture2D = undefined;

const offset: rl.Vector2 = .init(-35.0, -15.0);
const scale: f32 = 0.8;

pub fn load() !void {
    idle = try .init("res/mouse.png");
    pressed = try .init("res/mouse_segurando.png");
}

pub fn unload() void {
    idle.unload();
    pressed.unload();
}

pub fn draw() void {
    const position = rl.getMousePosition();
    if (rl.isMouseButtonDown(.left)) {
        pressed.drawEx(position.add(offset.scale(scale)), 0.0, scale, .white);
        return;
    }
    idle.drawEx(position.add(offset.scale(scale)), 0.0, scale, .white);
}
