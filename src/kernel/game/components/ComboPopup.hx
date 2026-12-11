package kernel.game.components;

import haxe.DynamicAccess;
import h2d.RenderContext;
import kernel.scenes.Gameplay;
import kernel.system.audio.Playback;
import motion.Actuate;
import kernel.system.graphics.KSprite;
import kernel.impl.KSparrow;
import h2d.Object;

typedef PopupData = {
	spr:KSprite,
	vX:Float,
	vY:Float,
	aY:Float
};

class ComboPopup extends Object {
	var _sparrow:KSparrow;
	var _lists:Array<PopupData>;

	public function new() {
		super(null);

		_sparrow = KSparrow.fromPath("noteskins/funkin/popups");

		_lists = [];
	}

	inline function buildJudgementSprite(daRating:Null<String>) {
		final spr = new KSprite();
		spr.loadSparrow(_sparrow);
		spr.addAnimation("_", daRating);
		spr.play("_");
		spr.kScale.set(0.65, 0.65);
		spr.updateBounds();
		spr.centerOffset();
		return spr;
	}
	inline function buildComboNumSprite(digit:Int) {
		final spr = new KSprite();
		spr.loadSparrow(_sparrow);
		spr.addAnimation("_", 'digit-$digit');
		spr.play("_");
		spr.kScale.set(0.45, 0.45);
		spr.updateBounds();
		spr.centerOffset();
		return spr;
	}

	override function sync(ctx:RenderContext) {
		super.sync(ctx);

		for (data in _lists) {
			var velocityX = data.vX;
			var velocityY = data.vY;
			var accelY = data.aY;

			var velocityDelta = 0.5 * (computeVelocity(velocityX, 0, 0, 0, hxd.Timer.dt) - velocityX);
			velocityX += velocityDelta;
			var delta = velocityX * hxd.Timer.dt;
			velocityX += velocityDelta;
			data.spr.x += delta;

			velocityDelta = 0.5 * (computeVelocity(velocityY, accelY, 0, 0, hxd.Timer.dt) - velocityY);
			velocityY += velocityDelta;
			delta = velocityY * hxd.Timer.dt;
			velocityY += velocityDelta;
			data.spr.y += delta;

			data.vX = velocityX;
			data.vY = velocityY;
		}
	}

	public function displayRating(daRating:Null<String>) {
		if (daRating == null)
			daRating = "good";

		var rating:Null<KSprite> = buildJudgementSprite(daRating);
		if (rating == null)
			return;

		rating.x = (Main.WIDTH * 0.474);
		rating.x -= rating.kWidth / 2;
		rating.y = (Main.HEIGHT * 0.45 - 60);
		rating.y -= rating.kHeight / 2;

		final data:PopupData = {
			spr: rating,
			vY: -hxd.Math.lerp(140, 175, Math.random()),
			vX: -hxd.Math.lerp(0, 10, Math.random()),
			aY: 550
		};

		addChild(rating);

		_lists.push(data);

		Actuate.tween(rating.kColor, 0.2, {a: 0}).delay(Gameplay.instance.audio.stepDuration * 4).onComplete(() -> {
			_lists.remove(data);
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
			var numScore:Null<KSprite> = buildComboNumSprite(digit);
			if (numScore == null)
				continue;

			numScore.x = (Main.WIDTH * 0.507) - (36 * daLoop) - 65;
			numScore.y = (Main.HEIGHT * 0.44);

			final data:PopupData = {
				spr: numScore,
				vY: -hxd.Math.lerp(130, 150, Math.random()),
				vX: hxd.Math.lerp(-5, 5, Math.random()),
				aY:hxd.Math.lerp(250, 300, Math.random())
			};

			addChild(numScore);

			_lists.push(data);

			Actuate.tween(numScore.kColor, 0.2, {a: 0}).delay(Gameplay.instance.audio.stepDuration * 4 * 2).onComplete(() -> {
				_lists.remove(data);
				removeChild(numScore);
			});

			daLoop++;
		}
	}

	inline function computeVelocity(Velocity:Float, Acceleration:Float, Drag:Float, Max:Float, Elapsed:Float):Float {
		if (Acceleration != 0) {
			Velocity += Acceleration * Elapsed;
		} else if (Drag != 0) {
			var drag:Float = Drag * Elapsed;
			if (Velocity - drag > 0) {
				Velocity -= drag;
			} else if (Velocity + drag < 0) {
				Velocity += drag;
			} else {
				Velocity = 0;
			}
		}
		if ((Velocity != 0) && (Max != 0)) {
			if (Velocity > Max) {
				Velocity = Max;
			} else if (Velocity < -Max) {
				Velocity = -Max;
			}
		}
		return Velocity;
	}
}
