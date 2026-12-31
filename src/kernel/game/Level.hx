package kernel.game;

import haxe.Json;
import kernel.system.registry.IRegistryGen;
import kernel.game.data.KChartData;
import kernel.game.data.KLevelData;

@:registryConstructor("LevelRegistry", "levels")
class Level implements IRegistryGen<KLevelData> {
	public var id:String;
	public var data:KLevelData;

	public function new(id) {
		this.id = id;
		this.data = cast Json.parse(Assets.rData('levels/$id.json').toText());
	}

	public function setup() {}
	public function update() {}

	public function dispose() {}
}
