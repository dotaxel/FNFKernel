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
				case TEXTURE:
					propSpr.loadTexture(Assets.rImages(prop.asset.path + ".png").toTexture());
				case SPARROW:
					throw 'a';
			}
			addProp(propSpr);
		}
	}

	public function updateParallax(cameraPosition:Vector) {
		var dx = cameraPosition.x - Kernel.HWIDTH;
		var dy = cameraPosition.y - Kernel.HHEIGHT;

		for (e in _parallaxProps) {
			e.wrap.x = dx * (1 - e.spr.kParallax.x);
			e.wrap.y = dy * (1 - e.spr.kParallax.y);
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
			var wrap = new Object(this);
			wrap.addChild(o);
			_parallaxProps.push({wrap: wrap, spr: spr});
		}
	}

	override function removeChild(o:Object) {
		super.removeChild(o);

		for (e in _parallaxProps)
			if (e.spr == cast o) {
				o.remove();
				e.wrap.remove();
				_parallaxProps.remove(e);
				return;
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

private typedef ParallaxProp = {wrap:Object, spr:IKSprite};
