package kernel.game.notes.skin;

import kernel.impl.KSparrow;
import kernel.system.registry.IRegistryGen;
import haxe.Json;
import haxe.ds.StringMap;
import kernel.game.data.KNoteSkinData;
import kernel.system.registry.IRegistryEntry;

@:registryConstructor("NoteSkinRegistry", "noteskins")
class NoteSkin implements IRegistryGen<KNoteSkinData>
{
    public var id:String;
    public var data:KNoteSkinData;

    public var frames:KSparrow;

    public var noteFrames:Array<KSparrowFrame>;
    public var holdBody:Array<KSparrowFrame>;
    public var holdEnd:Array<KSparrowFrame>;

    public var strumStatic:Array<Array<KSparrowFrame>>;
    public var strumPressed:Array<Array<KSparrowFrame>>;
    public var strumConfirm:Array<Array<KSparrowFrame>>;

    var animations:StringMap<Array<KSparrowFrame>>;

    public function new(id:String) {
        this.id = id;
        data = cast Json.parse(Assets.rData('noteskins/$id.json').toText());
    }

    public function setup()
    {
        frames = new KSparrow(Assets.rImages('noteskins/$id/${data.assetName}.png'), Assets.rImages('noteskins/$id/${data.assetName}.xml'));

        animations = new StringMap<Array<KSparrowFrame>>();
        for (animation in data.animations)
        {
            final found = frames.getByPrefix(animation.animation);
            if (found.length == 0)
                trace('NoteSkin "$id": no frames were found for "${animation.type}" (prefix "${animation.animation}")');
            else
                animations.set(animation.type, found);
        }

        noteFrames = [];
        holdBody = [];
        holdEnd = [];
        strumStatic = [];
        strumPressed = [];
        strumConfirm = [];

        for (lane in 0...Constants.LANE_COUNT)
        {
            noteFrames.push(resolve('note.$lane')[0]);
            holdBody.push(resolve('hold.body.$lane')[0]);
            holdEnd.push(resolve('hold.end.$lane')[0]);

            strumStatic.push(resolve('strum.static.$lane'));
            strumPressed.push(resolve('strum.pressed.$lane'));
            strumConfirm.push(resolve('strum.confirm.$lane'));
        }
    }

    public inline function getFrames(type:String):Array<KSparrowFrame>
        return animations.get(type);

    function resolve(type:String):Array<KSparrowFrame>
    {
        final f = animations.get(type);
        if (f == null)
            throw 'NoteSkin "$id" is missing animation "$type"';
        return f;
    }

    public function dispose() {}

    // TODO: find the macro that hardcodes overriding this func
    public function toString() {
        return "NoteSkin";
    }
}
