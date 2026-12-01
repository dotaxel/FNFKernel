package kernel.scenes;

import haxe.Json;
import h2d.animate.AnimateJson.AnimationJson;
import h2d.animate.AnimateLibrary;
import h2d.animate.Animate;
import h2d.Scene;

class AnimateTest extends Scene
{
    var animate:Animate;

    public function new() {
        super();

        final atlas = AnimateLibrary.fromAnimate("images/characters/darnell");

        animate = new Animate(this, atlas);
        animate.addAnimBySymbol("idle", "Darnell Idle", true);
        animate.play("idle");
    }
}