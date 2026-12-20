package kernel.game;

import kernel.game.components.HealthIcon;
import kernel.game.data.KData;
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
import json2object.JsonParser;

enum abstract CharacterRole(String) to String {
	public var OPPONENT:CharacterRole = "opponent";
	public var PLAYER:CharacterRole = "player";
	public var EXTRA:CharacterRole = "extra";
}

@:registryConstructor("CharacterRegistry", "characters")
class Character extends K3Sprite implements IRegistryGen<KCharacterData> {
	static final parser:JsonParser<KCharacterData> = new JsonParser<KCharacterData>();
	static final CHARACTER_ANIMATIONS:Array<String> = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];

	public var id:String;
	public var data:KCharacterData;
	public var characterOrigin:Vector;

	public var role:CharacterRole;

	public var idleBounds:Bounds;

	var idleQueue:Bool = false;
	var missed:Bool = false;
	var offsets:StringMap<KVec2> = new StringMap<KVec2>();

	public function new(id:String) {
		super();

		this.id = id;
		this.data = cast parser.fromJson(Assets.rData('characters/$id.json').toText(), id);

		// load frames
		switch (data.frames.type) {
			case SPARROW:
				var atlasFrames = new KAtlasFrames();
				for (asset in data.frames.assets)
					atlasFrames.addAtlas(Assets.loadSparrowFrames(asset));
				frames = atlasFrames;
			case ANIMATE:
				var animateFrames = new KAnimateFrames();
				for (asset in data.frames.assets)
					animateFrames.addLibrary(Assets.loadAnimateLib(asset));
				frames = animateFrames;
		}

		flipX = data.flip;
		kScale.set(data.scale, data.scale);

		for (anim in data.animations) {
			switch (data.frames.type) {
				case SPARROW:
					if (anim.indices != null && anim.indices.length > 0)
						animator.registerByIndices(anim.name, anim.prefix, anim.indices, anim.fps, anim.loop);
					else
						animator.registerByPrefix(anim.name, anim.prefix, anim.fps, anim.loop);
				case ANIMATE:
					animator.registerByLabel(anim.name, anim.prefix, anim.indices, anim.fps, anim.loop);
			}
		}

		dance();

		characterOrigin = new Vector(width / 2, height);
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

	public function makeHealthIcon() {
		var icon = new HealthIcon(data.healthIcon.id ?? id);
		icon.setup(data.healthIcon);
		return icon;
	}

	public function dispose() {}

	public function playAnim(name:String, force:Bool = true):Bool {
		if (!animator.play(name, force))
			return false;

		final offset = offsets.get(name);
		if (offset != null) {
			kOffset.x = offset.x;
			kOffset.y = offset.y;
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
