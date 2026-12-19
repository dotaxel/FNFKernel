package kernel.game.data;

import haxe.DynamicAccess;

typedef KChartData = {
    displayName:String,
    bpm:Float,
    speed:Float,
    vocals:KVocals,
    stage:String,

    characters:Array<String>,
    strumlines: Array<KStrumLine>,
    events:Array<KChartEvent>
}

enum abstract KVocals(String) to String
{
    public var NONE:KVocals = "none";
    public var SINGLE:KVocals = "single";
    public var SPLIT_BY_ROLE:KVocals = "split_by_role";
    public var SPLIT_BY_SINGER:KVocals = "split_by_singer";
}

enum abstract KStrumLineRole(String) to String
{
    public var OPPONENT:KStrumLineRole = "opponent";
    public var PLAYER:KStrumLineRole = "player";
    public var DJ:KStrumLineRole = "dj";
    public var EXTRA:KStrumLineRole = "extra";
}

typedef KChartEvent = {
    event: String,
    time: Float,
    data: DynamicAccess<Dynamic>
}
typedef KStrumLine = {
    singers:Array<String>,
    role: KStrumLineRole,
    visible:Bool,
    pivot:Float,
    spacing:Float,
    notes: Array<KNote>
}

typedef KNote = {
    time:Float,
    length:Float,
    lane:Int
}
