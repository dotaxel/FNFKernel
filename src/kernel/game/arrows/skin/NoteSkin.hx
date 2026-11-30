package kernel.game.arrows.skin;

import kernel.impl.KSparrow;
import kernel.system.registry.IRegistryGen;
import haxe.Json;
import haxe.ds.StringMap;
import kernel.system.fmt.NoteSkinFmt;
import kernel.system.registry.IRegistryEntry;

@:registryClassName("NoteSkinRegistry")
class NoteSkin implements IRegistryGen<NoteSkinFmt>
{
    public var id:String;
    public var data:NoteSkinFmt;

    public var frames:KSparrow;

    public var noteFrames:Array<SparrowFrame>;
    public var holdBody:Array<SparrowFrame>;
    public var holdEnd:Array<SparrowFrame>;

    public var strumStatic:Array<Array<SparrowFrame>>;
    public var strumPressed:Array<Array<SparrowFrame>>;
    public var strumConfirm:Array<Array<SparrowFrame>>;

    var animations:StringMap<Array<SparrowFrame>>;

    public function new(id:String) {
        this.id = id;
        data = cast Json.parse(Assets.pData('noteskins/$id.json').toText());
    }

    public function setup()
    {
        frames = new KSparrow(Assets.pImages('noteskins/$id/${data.assetName}.png'), Assets.pImages('noteskins/$id/${data.assetName}.xml'));

        animations = new StringMap<Array<SparrowFrame>>();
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

    public inline function getFrames(type:String):Array<SparrowFrame>
        return animations.get(type);

    function resolve(type:String):Array<SparrowFrame>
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
