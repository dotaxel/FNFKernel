package kernel.game;

import h3d.Vector;
import kernel.system.graphics.K3Sprite;
import kernel.system.graphics.IKSprite;
import h3d.scene.RenderContext;
import kernel.scenes.Gameplay;
import kernel.system.registry.IRegistryGen;
import h3d.scene.Object;
import hxd.Window;
import haxe.Json;
import kernel.game.data.KStageData;
import json2object.JsonParser;

// This is like the main scene

@:registryConstructor("StageRegistry", "stages")
class Stage extends Object implements IRegistryGen<KStageData> {
	static final parser:JsonParser<KStageData> = new JsonParser<KStageData>();

	public var id:String;
	public var data:KStageData;

	var _parallaxProps:Array<ParallaxProp>;

	public function new(id:String) {
		super(null);

		this.id = id;
		this.data = cast parser.fromJson(Assets.rData('stages/$id.json').toText(), id);

		_parallaxProps = [];
	}

	function buildStage() {
		for (i => prop in data.props) {
			var propSpr = new K3Sprite();
			propSpr.x = prop.position.x;
			propSpr.y = prop.position.y;
			propSpr.z = prop.position.z;
			propSpr.kScale.set(prop.scale.x, prop.scale.y, prop.scale.z);
			propSpr.kParallax.set(prop.parallax.x, prop.parallax.y);
			propSpr.kRotation.set(prop.rotation.x, prop.rotation.y, prop.rotation.z);
			propSpr.material.mainPass.layer = prop.zIndex;

			switch (prop.asset.type) {
				case SOLID:
					propSpr.loadSolid(Util.colorFromString(prop.asset.path), prop.scale.x, prop.scale.y);
				case TEXTURE:
					propSpr.loadTexture(Assets.rImages(prop.asset.path + ".png").toTexture());
				case SPARROW:
					propSpr.frames = Assets.loadSparrowFrames(prop.asset.path);

					for (anim in prop.animations) {
						if (anim.indices != null && anim.indices.length > 0)
							propSpr.animator.registerByIndices(anim.name, anim.prefix, anim.indices, anim.fps, anim.loop);
						else
							propSpr.animator.registerByPrefix(anim.name, anim.prefix, anim.fps, anim.loop);
					}
					if (prop.defaultAnimation != null)
					      propSpr.animator.play(prop.defaultAnimation);
			}
			addProp(propSpr);
		}
	}

	public function updateParallax(cameraPosition:Vector) {
		var dx = cameraPosition.x - Kernel.HWIDTH;
		var dy = cameraPosition.y - Kernel.HHEIGHT;

		// workaround to get parallax working without getting on the rendering limbs
		for (_ in _parallaxProps) {
			_.wrap.x = dx * (1 - _.prop.kParallax.x);
			_.wrap.y = dy * (1 - _.prop.kParallax.y);
		}
	}

	override function sync(ctx:RenderContext) {
		var cam = ctx.camera;

		super.sync(ctx);

		update(Util.getDeltaTime());
	}

	override function addChild(o:Object) {
		super.addChild(o);

		if (Std.isOfType(o, K3Sprite)) {
			final spr:K3Sprite = cast o;
			var wrap = new Object();
			addChild(wrap);

			wrap.addChild(o);
			_parallaxProps.push({
				wrap: wrap,
				prop: spr
			});
		}
	}

	override function removeChild(o:Object) {
		super.removeChild(o);

		for (e in _parallaxProps) {
			if (e.prop == cast o) {
				removeChild(e.wrap);
				removeChild(o);

				_parallaxProps.remove(e);
				return;
			}
		}
	}

	public function addProp(o)
		addChild(o);

	public function getCharacterData(character:Character):Null<KStageChar> {
		var charData:KStageChar = null;
		for (data in data.characters) {
			if (character.role == data.name || character.data.name == data.name) {
				charData = data;
				break;
			}
		}
		return charData;
	}

	public function addCharacter(character:Character) {
		var charData:KStageChar = getCharacterData(character);
		if (charData != null) {
			character.x = charData.position.x - character.characterOrigin.x;
			character.y = charData.position.y - character.characterOrigin.y;
			character.z = charData.position.z;

			character.kScale.set(charData.scale.x, charData.scale.y, charData.scale.z);
			character.kRotation.set(charData.rotation.x, charData.rotation.y, charData.rotation.z);
			character.kParallax.set(charData.parallax.x, charData.parallax.y);
			character.material.mainPass.layer = charData.zIndex;
			// trace(character.role, charData);
		}

		character.x += character.data.position.x;
		character.y += character.data.position.y;
		character.z += character.data.position.z;
		character.kScale.scale(character.data.scale);

		addChild(character);
	}

	public function setup() {
		buildStage();
	}

	public function update(dt) {}

	public function dispose() {}
}

private typedef ParallaxProp = {wrap:Object, prop:IKSprite};
