package kernel.game.components;

import kernel.system.anim.KTileFrames;
import kernel.system.graphics.K2Sprite;

// TODO
class HealthIcon extends K2Sprite
{
      public function new(icon:String)
      {
            super();

            final tex = Assets.rImages('healthIcons/$icon.png');
            frames = KTileFrames.fromTexture(tex, tex.width / 2, 0);
            animator.registerRaw("idle", [0]);
            animator.registerRaw("losing", [1]);
      }
}
