package kernel.game.events;

import haxe.exceptions.NotImplementedException;
import h3d.Vector;
import motion.actuators.GenericActuator;
import motion.easing.IEasing;
import kernel.scenes.Gameplay;
import motion.Actuate;
import kernel.system.fmt.ChartFmt;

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

    public var step:Float;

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
        ev.step = c.step;
        return ev;
    }
}

class FocusCameraEvent extends SongEvent
{
    var characterName:Null<String>;
    var x:Float;
    var y:Float;
    var ease:String;
    var duration:Float;

    var easing:IEasing;

    override public function setup(p:Array<Dynamic>)
    {
        characterName = p[0];
        x = p[1];
        y = p[2];
        ease = p[3];
        duration = p[4];

        easing = Util.easeFromString(ease);
    }

    override public function fire()
    {
        final character = Character.registry.fetchByID(characterName);

        Gameplay.instance.focusCamera(character, x, y, 0, duration, easing);

        // Actuate.stop(Gameplay.instance.cameraPosition);

        // tween = Actuate.tween(Gameplay.instance.cameraPosition, duration, { 
        //     x: desiredX,
        //     y: desiredY
        // }).ease(easing);

        active = false;
    }
}