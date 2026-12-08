package kernel.game.notes;

enum NoteState {
    Upcoming;
    Holding;
    Missed;
    Uncompleted;
    Done;
}

@:structInit
@:publicFields
class Note
{
    var time:Float;
    var length:Float;
    var lane:Int;
    var player:Int;
    var hit:Bool;
    var missed:Bool;
    var state:NoteState;

    var endTime(get, never):Float;
    inline function get_endTime() return time + length;
    var holdProgress:Float = 0;

    var currentAnim:String = "";
    var currentFrame:Int = -1;
}