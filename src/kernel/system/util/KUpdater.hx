package kernel.system.util;

import hxd.Timer;

// this class should be used in classes that dont have any update/sync function
// runs after the whole application updated
class KUpdater {
	public static var items:Array<IKUpdatable> = [];
	public static var paused:Bool = false;

	public static function register(obj:IKUpdatable) {
		items.push(obj);
	}

	public static function unregister(obj:IKUpdatable) {
		items.remove(obj);
	}

	public static function reset()
	      items.resize(0);

	public static function run() {
		if (paused)
			return;

		var writeIndex = 0;
		final len = items.length;

		for (readIndex in 0...len) {
			final item = items[readIndex];

			if (item == null)
				continue;

			item.update(Timer.dt);

			items[writeIndex] = item;
			writeIndex++;
		}

		if (writeIndex != len)
			items.resize(writeIndex);
	}
}
