package kernel.system.anim;

import hxd.Timer;
import h3d.mat.Texture;
import haxe.ds.StringMap;
import h2d.Tile;

typedef AnimationSet = {
    frames:Array<Tile>,
    framerate: Int,
    loop: Bool,
    flipX: Bool,
    flipY: Bool,
    ?loopPoint:Null<Int>
};

class KAnimator {
    public var texture:Texture;
    public var animations:StringMap<AnimationSet>;

    public var currentAnim:AnimationSet;

    @:redirect(currentAnim?.frames[currentFrameIdx] ?? null)
    public var currentFrame:Null<Tile>;

    public var currentFrameIdx(default, null):Int = 0;
    public var animFinished:Bool = false;

    var tmr = .0;
    var frameDur = 0.;

    public function new(texture)
    {
        this.texture = texture;
        this.animations = new StringMap();
    }

    public function registerAnimation(key:String, set:AnimationSet)
    {
        animations.set(key, set);
    }

    public function playAnimation(key:String, force:Bool = true)
    {
        final next = animations.get(key);
        if (next == null || next.frames.length == 0)
        {
            trace('missing or empty animation: $key');
            return false;
        }
        if (!force && currentAnim == next)
            return false;

        currentAnim = next;
        currentFrameIdx = 0;
        frameDur = 1 / currentAnim.framerate;
        tmr = 0;
        animFinished = false;
        return true;
    }

    public function update()
    {
        if (animFinished || currentAnim == null)
            return;

        final dt = Timer.dt;

        tmr += dt * Main.TIME_SCALE;

        while (tmr >= frameDur && !animFinished)
        {
            tmr -= frameDur;

            if (!isLastFrame())
                currentFrameIdx++;
            else if (currentAnim.loop)
                currentFrameIdx = currentAnim.loopPoint ?? 0;

            if (!currentAnim.loop && isLastFrame())
                animFinished = true;
        }
    }

    inline function isLastFrame()
        return currentFrameIdx >= currentAnim.frames.length - 1;
}