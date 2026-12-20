package kernel.game.data;

typedef KVec2 = {
      @:default(0)
	var x:Float;
	@:default(0)
	var y:Float;
}

typedef KVec3 = KVec2 & {
	@:default(0) @:optional
	var z:Float;
}

typedef KSpriteAnimationData = {
	var name:String;
	var prefix:String;

	@:optional
	var indices:Array<Int>;

	@:default(24) @:optional
	var fps:Int;
	@:default(true) @:optional
	var loop:Bool;

	@:default({ x: 0, y: 0 }) @:optional
	var offsets:KVec2;
}
