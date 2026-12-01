package kernel.game;

import kernel.system.graphics.K3Sprite;
import kernel.system.interfaces.IKSprite;
import h3d.scene.RenderContext;
import kernel.scenes.Gameplay;
import kernel.system.Updater;
import kernel.system.IUpdatable;
import kernel.system.registry.IRegistryGen;
import h3d.scene.Object;
import hxd.Window;
import haxe.Json;
import kernel.system.fmt.StageFmt;

// This is like the main scene

@:registryClassName("StageRegistry")
class Stage extends Object implements IRegistryGen<StageFmt> implements IUpdatable {
	public var id:String;
	public var data:StageFmt;

	var _parallaxProps:Array<ParallaxProp>;

	public function new(id:String) {
		super(null);

		this.id = id;
		data = cast Json.parse(Assets.rData('stages/$id.json').toText());

		_parallaxProps = [];
	}

	override function sync(ctx:RenderContext) {
		var cam = ctx.camera;

        var dx = cam.target.x - Main.HWIDTH;
        var dy = cam.target.y - Main.HHEIGHT;

        for (e in _parallaxProps)
        {
            e.wrap.x = dx * (1 - e.spr.kParallax.x);
            e.wrap.y = dy * (1 - e.spr.kParallax.y);
        }

		super.sync(ctx);
	}

	override function addChild(o:Object) {
		super.addChild(o);

		if (Std.isOfType(o, K3Sprite)) {
			var wrap = new Object(this);
			wrap.addChild(o);
			_parallaxProps.push({wrap: wrap, spr: cast o});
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

	public function addCharacter(c:Character)
		addChild(c);

	public function setup()
		Updater.register(this);

	public function update(dt) {}

	public function dispose() {}
}

private typedef ParallaxProp = {wrap:Object, spr:IKSprite};
