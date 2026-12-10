package kernel.game;

import haxe.Json;
import kernel.system.registry.IRegistryGen;
import kernel.system.fmt.ChartFmt;
import kernel.system.fmt.SongFmt;

@:registryConstructor("SongRegistry", "songs")
class Song implements IRegistryGen<SongFmt> {
      public var id:String;
      public var data:SongFmt;

      public var chart:ChartFmt;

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
