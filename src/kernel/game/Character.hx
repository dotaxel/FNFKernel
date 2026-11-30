package kernel.game;

import kernel.impl.KSparrow;
import kernel.impl.sparrow.SparrowSprite;
import h3d.scene.Mesh;
import kernel.system.Updater;
import kernel.system.IUpdatable;
import kernel.system.audio.Playback;
import kernel.scenes.Gameplay;
import kernel.system.registry.IRegistryGen;
import haxe.Json;
import kernel.system.fmt.CharacterFmt;
import haxe.ds.StringMap;

// TODO: allow altlases and sheets, make BaseCharacter
@:registryClassName("CharacterRegistry")
class Character extends SparrowSprite implements IRegistryGen<CharacterFmt>
{
	static var CHARACTER_ANIMATIONS:Array<String> = ['singLEFT', 'singDOWN', 'singUP', 'singRIGHT'];

	public var id:String;
	public var data:CharacterFmt;

	var idleQueue:Bool = false;
	var missed:Bool = false;

	var offsetTable:StringMap<Array<Int>> = new StringMap<Array<Int>>();

	public function new(id:String) {
		this.id = id;
		this.data = cast Json.parse(Assets.pData('characters/$id.json').toText());

		super(new KSparrow(Assets.pImages('${data.image}.png'), Assets.pImages('${data.image}.xml')));

		scaleX = scaleY = data.scale;

		for (anim in data.animations) {
			addAnimation(anim.anim, anim.name, anim.fps, anim.loop);
			offsetTable.set(anim.anim, anim.offsets);
		}

		flipX = data.flip_x;

		animationScale.set(data.scale, data.scale);

		dance();
	}

	public function setup() {
		Gameplay.instance.audio.addOnBeat((b) -> {
			if (!idleQueue && b % 2 == 0)
				dance();
		});
	}

	var tmr = 0.;
	override public function update(dt:Float)
	{
		if (idleQueue)
		{
			tmr += dt;

			if (tmr >= Gameplay.instance.audio.stepDuration * (missed ? 8 : 4))
				dance();
		}

		super.update(dt);
	}

	public function dispose() {}

	function playAnim(name:String, force = true):Bool
	{
		if (!animator.playAnimation(name, force))
			return false;

		final o = offsetTable.get(name);
		animationOffset.x = o != null ? o[0] : 0;
		animationOffset.y = o != null ? o[1] : 0;
		return true;
	}

	public function dance()
	{
		playAnim("idle");
		idleQueue = false;
		missed = false;
		tmr = 0;
	}

	public function playDirection(dir:Int)
	{
		playAnim(CHARACTER_ANIMATIONS[dir], true);
		idleQueue = true;
		missed = false;
		tmr = 0;
	}

	public function playMissedDirection(dir:Int)
	{
		playAnim(CHARACTER_ANIMATIONS[dir] + "miss", true);
		idleQueue = true;
		missed = true;
		tmr = 0;
	}
}
