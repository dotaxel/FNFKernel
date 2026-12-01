package kernel;

import haxe.io.Path;
import hxd.res.BitmapFont;
import h2d.Font;
import hxd.Res;
import hxd.res.Any;

using StringTools;

@:keep
@:publicFields
class Assets
{
    static function reoslveRes(path:String)
    {
        if (exists(path))
            return Res.load(path);
        return null;
    }

    static function exists(path:String)
    {
        return Res.loader.fs.exists(path);
    }
    // PATH CALLS //
    static function pImages(path:String)
    {
        return 'images/$path';
    }

    // RESOURCE CALLS //
    static function rImages(path:String)
    {
        return reoslveRes(pImages(path));
    }

    static function rSongs(path:String)
    {
        return reoslveRes('songs/$path');
    }

    static function rData(path:String)
    {
        return reoslveRes('data/$path');
    }

    static function loadFont(name:String):Font
    {
        return new BitmapFont(reoslveRes('fonts/$name.fnt').entry).toFont();
    }
}