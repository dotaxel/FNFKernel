package kernel.game;

import h3d.col.Bounds;
import h3d.Vector;
import kernel.impl.KSparrow;
import kernel.system.graphics.K3Sprite;
import kernel.scenes.Gameplay;
import kernel.system.registry.IRegistryGen;
import haxe.Json;
import kernel.system.fmt.CharacterFmt;
import haxe.ds.StringMap;

@:registryConstructor("CharacterRegistry", "characters")
class Character extends K3Sprite implements IRegistryGen<CharacterFmt> {
	static final CHARACTER_ANIMATIONS:Array<String> = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];

	public var id:String;
	public var data:CharacterFmt;
	public var characterOrigin:Vector;

	public var idleBounds:Bounds;

	var idleQueue:Bool = false;
	var missed:Bool = false;
	var offsetTable:StringMap<Array<Int>> = new StringMap<Array<Int>>();

	public function new(id:String) {
		// antes de super() solo puedes usar variables locales, no this
		final cfg:CharacterFmt = cast Json.parse(Assets.rData('characters/$id.json').toText());
		final image = cfg.image;

		super();

		this.id = id;
		this.data = cfg;

		loadSparrow(new KSparrow(Assets.rImages('$image.png'), Assets.rImages('$image.xml')));

		for (anim in data.animations) {
			addAnimation(anim.anim, anim.name, anim.fps, anim.loop);
			offsetTable.set(anim.anim, anim.offsets);
		}

		flipX = data.flip_x;
		kScale.set(data.scale, data.scale);

		final idle = animator.get("idle");
		characterOrigin = idle != null
			? new Vector(idle.frames[0].width * kScale.x, idle.frames[0].height * kScale.y)
			: new Vector();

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
		if (!play(name, force))
			return false;

		final o = offsetTable.get(name);
		kOffset.x = o != null ? o[0] : 0;
		kOffset.y = o != null ? -o[1] : 0;
		return true;
	}

	public function dance() {
		playAnim("idle");
		idleQueue = false;
		missed = false;
		tmr = 0;

		if (idleBounds == null)
		{
			Util.setFakeDeltaTime(0);
			updateInternal();
			Util.setFakeDeltaTime();

			idleBounds = getBounds();
		}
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
