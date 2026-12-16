package kernel.game.events;

import haxe.exceptions.NotImplementedException;
import h3d.Vector;
import motion.actuators.GenericActuator;
import motion.easing.IEasing;
import kernel.scenes.Gameplay;
import motion.Actuate;
import kernel.game.data.KChartData;

enum abstract SongEventKind(String) to String
{
    public var FocusCamera:SongEventKind = "focus_camera";
    public var ZoomCamera:SongEventKind = "zoom_camera";

    public var Scripted:SongEventKind = "scripted";
}

// need to think ts out too
@:allow(kernel.game.events.SongEventTimeline)
class SongEvent
{
    public var kind:SongEventKind;
    public var id:Int;

    public var time:Float;

    var active:Bool;

    // should be called after
    private function new()
    {
    }

    public function setup(p:Array<Dynamic>)
    {

    }

    public function update(dt:Float)
    {

    }

    public function fire()
    {

    }

    private function _arg<T>(v:Null<Dynamic>, c:Dynamic):Null<T> {
        return Std.isOfType(v, c) ? cast v : null;
    }

    public static function fromChartEvent(c:KChartEvent):SongEvent
    {
        var ev = null;

        switch (c.event)
        {
            case "FocusCamera":
                ev = new FocusCameraEvent();
                ev.setup(c.params);
            default:
                throw new NotImplementedException();
        }
        ev.time = c.time;
        return ev;
    }
}

enum abstract FocusCameraKind(String) from String
{
      public var FUNKIN:FocusCameraKind = "funkin";
      public var TWEEN:FocusCameraKind = "tween";
      public var INSTANT:FocusCameraKind = "instant";
}

class FocusCameraEvent extends SongEvent
{
    var characterName:Null<String>;
    var x:Float;
    var y:Float;
    var fkind:String;
    var ease:String;
    var duration:Float;

    var easing:IEasing;
    var focusKind:FocusCameraKind;

    override public function setup(p:Array<Dynamic>)
    {
        characterName = p[0];
        x = p[1];
        y = p[2];
        fkind = p[3];
        ease = p[4];
        duration = p[5];

        easing = ease != null ? Util.easeFromString(ease) : null;
        focusKind = fkind;

        if (focusKind == TWEEN && duration == 0)
            focusKind = INSTANT;
    }

    override public function fire()
    {
        final character = Character.registry.fetchByID(characterName);

        Gameplay.instance.focusCamera(focusKind, character, x, y, 0, duration, easing);

        active = false;
    }
}
