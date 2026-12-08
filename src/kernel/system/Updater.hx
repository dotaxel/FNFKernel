package kernel.system;

import hxd.Timer;

// this class should be used in classes that dont have any update/sync function
// runs after the whole application updated
class Updater {
    public static var items:Array<IUpdatable> = [];
    public static var paused:Bool = false;

    public static function register(obj:IUpdatable)
    {
        items.push(obj);
    }

    public static function unregister(obj:IUpdatable)
    {
        items.remove(obj);
    }

    public static function run()
    {
        var r = [];

        for (i=>item in items)
        {
            if (item == null)
            {
                r.push(i);

                continue;
            }
            
            item.update(Timer.dt);
        }


        for (i in r)
            items.splice(i, 1);
    }
}