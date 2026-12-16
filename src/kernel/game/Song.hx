package kernel.game;

import haxe.Json;
import kernel.system.registry.IRegistryGen;
import kernel.game.data.KChartData;
import kernel.game.data.KSongData;

@:registryConstructor("SongRegistry", "songs")
class Song implements IRegistryGen<KSongData> {
      public var id:String;
      public var data:KSongData;

      public var chart:KChartData;

      public function new(id)
      {
            this.id = id;
            this.data = cast Json.parse(Assets.rData('songs/$id.json').toText());
            this.chart = cast Json.parse(Assets.rData('songs/$id/chart.json').toText());
      }

      public function setup()
      {

      }

      public function dispose()
      {

      }
}
