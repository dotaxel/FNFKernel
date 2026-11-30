package kernel.game;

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
class Stage extends Object implements IRegistryGen<StageFmt> implements IUpdatable
{
    public var id:String;
    public var data:StageFmt;

    public function new(id:String) {
        super(null);

        this.id = id;
        data = cast Json.parse(Assets.pData('stages/$id.json').toText());
    }

    public function addProp(o)
        addChild(o);

    public function addCharacter(c:Character)
        addChild(c);

    public function setup()
    {
        Updater.register(this);
    }

    public function update(dt)
    {
    }

    public function dispose() {}
}