const rl = @import("raylib");
const resources = @import("../resources.zig");

const offset: rl.Vector2 = .init(-35.0, -15.0);
const scale: f32 = 0.8;

pub fn draw() void {
    const position = rl.getMousePosition();
    const slice: f32 = if (rl.isMouseButtonDown(.left)) 1.0 else 0.0;
    const w: f32, const h: f32 = .{ 91.0, 127.0 };
    resources.mouse.drawPro(
        .init(
            w * slice,
            0.0,
            w,
            h,
        ),
        .init(position.x - 35.0, position.y - 15.0, w * scale, h * scale),
        .zero(),
        0.0,
        .white,
    );
}
