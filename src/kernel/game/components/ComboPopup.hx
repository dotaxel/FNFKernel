package kernel.game.components;

import kernel.system.anim.KFrameCollection;
import haxe.DynamicAccess;
import h2d.RenderContext;
import kernel.scenes.Gameplay;
import kernel.system.audio.PlaybackConductor;
import motion.Actuate;
import kernel.system.graphics.K2Sprite;
import kernel.impl.KSparrow;
import h2d.Object;

typedef PopupData = {
	spr:K2Sprite,
	vX:Float,
	vY:Float,
	aY:Float
};

// TODO: do this (this is temporal,  from vslice)
class ComboPopup extends Object {
	var _sparrow:KFrameCollection;
	var _items:Array<PopupData>;

	public function new() {
		super(null);

		_sparrow = KFrameCollection.fromSparrow(Assets.rImages("noteskins/funkin/popups.png"), Assets.rImages("noteskins/funkin/popups.xml"));
		_items = [];
	}

	inline function buildJudgementSprite(daRating:Null<String>) {
		final spr = new K2Sprite();
		spr.frames = _sparrow;
		spr.animator.registerByPrefix("_", daRating);
		spr.animator.play("_");
		spr.kScale.set(0.65, 0.65);
		spr.updateHitbox();
		return spr;
	}

	inline function buildComboNumSprite(digit:Int) {
		final spr = new K2Sprite();
		spr.frames = _sparrow;
		spr.animator.registerByPrefix("_", 'digit-$digit');
		spr.animator.play("_");
		spr.kScale.set(0.45, 0.45);
		spr.updateHitbox();
		return spr;
	}

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		for (data in _items) {
			var velocityX = data.vX;
			var velocityY = data.vY;
			var accelY = data.aY;

			var velocityDelta = 0.5 * (velocityX - velocityX);
			velocityX += velocityDelta;
			data.spr.x += velocityX * hxd.Timer.dt;
			velocityX += velocityDelta;

			var velocityDelta = 0.5 * ((velocityY + accelY * hxd.Timer.dt) - velocityY);
			velocityY += velocityDelta;
			data.spr.y += velocityY * hxd.Timer.dt;
			velocityY += velocityDelta;

			data.vX = velocityX;
			data.vY = velocityY;
		}
	}

	public function displayRating(daRating:Null<String>) {
		if (daRating == null)
			daRating = "good";

		var rating:Null<K2Sprite> = buildJudgementSprite(daRating);
		if (rating == null)
			return;

		rating.x = (Kernel.WIDTH * 0.474);
		rating.x -= rating.width / 2;
		rating.y = (Kernel.HEIGHT * 0.45 - 60);
		rating.y -= rating.height / 2;

		final data:PopupData = {
			spr: rating,
			vY: -hxd.Math.lerp(140, 175, Math.random()),
			vX: -hxd.Math.lerp(0, 10, Math.random()),
			aY: 550
		};

		addChild(rating);

		_items.push(data);

		Actuate.tween(rating.kColor, 0.2, {a: 0}).delay(Gameplay.instance.audio.stepDuration * 4).onComplete(() -> {
			_items.remove(data);
			removeChild(rating);
		});
	}

	public function displayCombo(combo:Int = 0):Void {
		var seperatedScore:Array<Int> = [];
		var tempCombo:Int = combo;

		while (tempCombo != 0) {
			seperatedScore.push(tempCombo % 10);
			tempCombo = Std.int(tempCombo / 10);
		}
		while (seperatedScore.length < 3)
			seperatedScore.push(0);

		var daLoop:Int = 1;
		for (digit in seperatedScore) {
			var numScore:Null<K2Sprite> = buildComboNumSprite(digit);
			if (numScore == null)
				continue;

			numScore.x = (Kernel.WIDTH * 0.507) - (36 * daLoop) - 65;
			numScore.y = (Kernel.HEIGHT * 0.44);

			final data:PopupData = {
				spr: numScore,
				vY: -hxd.Math.lerp(130, 150, Math.random()),
				vX: hxd.Math.lerp(-5, 5, Math.random()),
				aY: hxd.Math.lerp(250, 300, Math.random())
			};

			addChild(numScore);

			_items.push(data);

			Actuate.tween(numScore.kColor, 0.2, {a: 0}).delay(Gameplay.instance.audio.stepDuration * 4 * 2).onComplete(() -> {
				_items.remove(data);
				removeChild(numScore);
			});

			daLoop++;
		}
	}
}
