package kernel.game;

import kernel.system.anim.animate.KAnimateFrames;
import h3d.col.Bounds;
import h3d.Vector;
import kernel.system.graphics.K3Sprite;
import kernel.scenes.Gameplay;
import kernel.system.registry.IRegistryGen;
import haxe.Json;
import kernel.game.data.KCharacterData;
import haxe.ds.StringMap;
import kernel.system.anim.KFrameCollection;
import kernel.system.anim.KAtlasFrames;

@:registryConstructor("CharacterRegistry", "characters")
class Character extends K3Sprite implements IRegistryGen<KCharacterData> {
	static final CHARACTER_ANIMATIONS:Array<String> = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];

	public var id:String;
	public var data:KCharacterData;
	public var characterOrigin:Vector;

	public var idleBounds:Bounds;

	var idleQueue:Bool = false;
	var missed:Bool = false;
	var offsetTable:StringMap<Array<Int>> = new StringMap<Array<Int>>();

	var isAnimate:Bool;

	public function new(id:String) {
		super();

		this.id = id;
		this.data = cast Json.parse(Assets.rData('characters/$id.json').toText());

		{
			var f = data.assets[0];

			// u cant combine different type frames
			if (f.type == SPARROW) {
				var atlasFrames = new KAtlasFrames();
				for (asset in data.assets)
					atlasFrames.addAtlas(Assets.loadSparrowFrames(asset.path));
				frames = atlasFrames;
				isAnimate = false;
			} else if (f.type == ANIMATE) {
				var animateFrames = new KAnimateFrames();
				for (asset in data.assets)
					animateFrames.addLibrary(Assets.loadAnimateLib(asset.path));
				frames = animateFrames;
				isAnimate = true;
			}
		}

		flipX = data.flip;
		kScale.set(data.scale, data.scale);

		for (anim in data.animations) {
			if (isAnimate) {
				animator.registerByLabel(anim.name, anim.prefix, anim.fps, anim.loop);
			} else {
				if (anim.indices != null && anim.indices.length > 0)
					animator.registerByIndices(anim.name, anim.prefix, anim.indices, anim.fps, anim.loop);
				else
					animator.registerByPrefix(anim.name, anim.prefix, anim.fps, anim.loop);
			}
			offsetTable.set(anim.name, anim.offsets);
		}

		dance();
	}

	public function setup() {
		Gameplay.instance.audio.addOnBeat((b) -> {
			if (!idleQueue && b % 2 == 0)
				dance();
		});
	}

	var tmr = 0.;

	override function sync(ctx) {
		if (idleQueue) {
			tmr += Util.getDeltaTime();

			if (tmr >= Gameplay.instance.audio.stepDuration * (missed ? 8 : 4))
				dance();
		}

		super.sync(ctx);
	}

	public function dispose() {}

	function playAnim(name:String, force:Bool = true):Bool {
		if (!animator.play(name, force))
			return false;

		final offset = offsetTable.get(name);
		if (offset != null) {
			kOffset.x = offset[0];
			kOffset.y = offset[1];
		}

		return true;
	}

	var idleIdx = 0;

	public function dance() {
		playAnim(data.idleLoop[idleIdx++]);
		idleQueue = false;
		missed = false;
		tmr = 0;

		if (idleBounds == null) {
			updateQuad();
			idleBounds = getBounds();
		}

		if (idleIdx > data.idleLoop.length - 1)
			idleIdx = 0;
	}

	public function playDirection(dir:Int) {
		playAnim(CHARACTER_ANIMATIONS[dir], true);
		idleQueue = true;
		missed = false;
		tmr = 0;
	}

	public function playMissedDirection(dir:Int) {
		playAnim(CHARACTER_ANIMATIONS[dir] + "miss", true);
		idleQueue = true;
		missed = true;
		tmr = 0;
	}
}
