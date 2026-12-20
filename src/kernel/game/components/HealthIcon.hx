package kernel.game.components;

import kernel.game.data.KCharacterData.KCharacterHealthIcon;
import h2d.RenderContext;
import kernel.system.anim.KTileFrames;
import kernel.system.graphics.K2Sprite;
import kernel.scenes.Gameplay;
import motion.actuators.IGenericActuator;
import motion.Actuate;

// TODO
class HealthIcon extends K2Sprite {
	public static final HEALTH_ICON_SIZE:Int = 150;

	public var id:String;

	public var bopTween:IGenericActuator;
	public var bopScale:Float = 1;

	public function new(id:String) {
		super();

		this.id = id;
	}

	public function setup(data:KCharacterHealthIcon) {
		var asset = Assets.rImages('healthIcons/$id.png');
		if (asset == null)
			asset = Assets.rImages('healthIcons/default.png');

		var tex = asset.toTexture();

		// loadTexture(tex);
		frames = KTileFrames.fromTexture(tex, HEALTH_ICON_SIZE, tex.height);
		animator.registerRaw("idle", [0]);
		animator.registerRaw("losing", [1]);
		animator.play("idle");

		flipX = data.flip;

		updateHitbox();

		Gameplay.instance.audio.addOnStep((step) -> {
			if (step % data.bopEvery == 0) {
				if (bopTween != null)
					@:privateAccess bopTween.stop(null, false, false);

				bopScale = 1.2;
				bopTween = Actuate.tween(this, Gameplay.instance.audio.stepDuration * 2, {bopScale: 1});
			}
		});
	}

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		kScale.set(bopScale, bopScale);
	}
}
