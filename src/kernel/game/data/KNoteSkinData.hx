package kernel.game.data;

typedef KNoteSkinData = {
    id: String,
    assetName:String,
    ?keyCount:Int,

    ?scaleX:Float,
    ?scaleY:Float,

    animations:Array<NoteSkinAnimation>
}

typedef NoteSkinAnimation = {
    type:String,
    animation:String,

    ?flipX:Bool,
    ?flipY:Bool,

    ?offsetX:Float,
    ?offsetY:Float
}
