package kernel.game.notes.mod.db;

import kernel.game.Song;
import kernel.Assets;
import kernel.Kernel;
import kernel.scenes.Gameplay;
import kernel.Constants;
import kernel.game.notes.mod.Easing;
import h2d.Text;
import h2d.Object;
import h2d.filter.Outline;

class MDBPlayerMods extends Object
{
      var txt:Text;
      var plr = 0;

      public function new(plr)
      {
            super(null);

            this.plr = plr;

		txt = new Text(Assets.loadBitmapFont("consolas"));
		txt.font.resizeTo(38);
		txt.textAlign = Align.MultilineCenter;
		txt.filter = new Outline(1.5);
		txt.smooth = true;
		addChild(txt);
      }

      function fmtNum(value:Float, decimals:Int):String {
      	var sign = value < 0 ? "-" : "+";
      	var factor = Math.pow(10, decimals);
      	var n = Std.int(Math.abs(value) * factor + 1e-9);
      	var f = Std.int(factor);
      	var frac = StringTools.lpad(Std.string(n % f), "0", decimals);
      	return decimals > 0 ? '$sign${Std.int(n / f)}.$frac' : '$sign${Std.int(n / f)}';
      }

      public function updateInfo()
      {
            final game = Gameplay.instance;
            final modman = game.modman;

            txt.text = "";

            var totalUnused = 0;
            var totalUsed = 0;
            var segs = [];
            var pos = 0;

            inline function add(str:String, c:Int = 0xFFFFFFFF)
            {
                txt.text += str;
                segs.push(pos);
                segs.push(c);
                pos += str.length;
            }

            @:privateAccess
            for (mod => id in modman.mods.rNameToID)
            {
                  var vals = [];
                  var total = 0.;
                  for (i in 0...4)
                  {
                        final v = modman.mods.getValue(id, 0, i);
                        vals.push(v);
                        total += v;
                  }

                  if (total == 0)
                  {
                        totalUnused++;
                        continue;
                  }
                  totalUsed++;

                  add('$mod: ', 0xFFffea00);
                  for (v in vals)
                        add('${fmtNum(v, 2)}, ', 0xFF64e1fa);

                  add('\n');
            }
            add('${totalUsed}', 0xFFf7a3ff);
            add(' mods used');
            add(', ');
            add('${totalUnused}', 0xFFf7a3ff);
            add(' mods unused');

            txt.x = -txt.textWidth * .5;
            txt.y = -txt.textHeight * .5;
            txt.setColorSegments(segs);
      }
}
