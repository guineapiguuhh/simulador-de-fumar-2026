const rl = @import("raylib");

pub fn getScreenSize() rl.Vector2 {
    return .init(
        @floatFromInt(rl.getScreenWidth()),
        @floatFromInt(rl.getScreenHeight()),
    );
}
