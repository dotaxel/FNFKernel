package kernel.game.scripting;

interface IGameplayScriptedClass {
	// Before everything
	public function onCreate():Void;
	// After everything
	public function onReady():Void;

	public function onUpdate(dt:Float):Void;
	public function onRender():Void;

	public function onDispose():Void;
}
