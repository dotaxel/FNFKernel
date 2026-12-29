package kernel.system;

enum KDynamicScene {
	S2D(s2d:KScene);
	S3D(s3d:K3Scene);
}

// TODO: separate render and sync pass so pausing works
class KSceneMan {
	public var currentScene(default, null):KDynamicScene;
	public var subScenes(default, null):Array<KDynamicScene>;

	public function new() {
		currentScene = null;
		subScenes = [];
	}

	public function setScene(scene:KDynamicScene) {
		_setScene(scene);
	}

	public function pushSubscene(subscene:KDynamicScene) {
		if (subscene == null)
			return;

		subScenes.push(subscene);

		_resolveScene(subscene, (s2d, s3d) -> {
			if (s2d != null)
				Kernel.instance.sevents.addScene(s2d, 0);
			else if (s3d != null)
				Kernel.instance.sevents.addScene(s3d);
		});
	}

	public function popSubscene(subscene:KDynamicScene) {
		if (subscene == null)
			return;

		var index = subScenes.indexOf(subscene);

		if (index == -1)
			return;

		subScenes.splice(index, 1);
		_disposeSubscene(subscene);
	}

	public function setScene2(scene:KScene)
		_setScene(S2D(scene));

	public function pushSubscene2(subscene:KScene)
		pushSubscene(S2D(subscene));

	public function popSubscene2(subscene:KScene)
		popSubscene(S2D(subscene));

	public function setScene3(scene:K3Scene)
		_setScene(S3D(scene));

	public function pushSubscene3(subscene:K3Scene)
		pushSubscene(S3D(subscene));

	public function popSubscene3(subscene:K3Scene)
		popSubscene(S3D(subscene));

	public function render(e) {
		var hasSubscenes = subScenes[0] != null ? switch (subScenes[0]) {
			case S3D(s): !s.closed;
			case S2D(s): !s.closed;
		} : false;

		if (currentScene != null) {
			_resolveScene(currentScene, (s2d, s3d) -> {
				if (s2d != null) {
					if (!hasSubscenes)
						s2d.kSceneSync(e);
					s2d.kSceneRender(e);
				} else if (s3d != null) {
					if (!hasSubscenes)
						s3d.kSceneSync(e);
					s3d.kSceneRender(e);
				}
			});
		}

		var toRemove:Array<KDynamicScene> = [];

		// TODO: recursive pausing
		for (subscene in subScenes) {
			var closed = false;

			_resolveScene(subscene, (s2d, s3d) -> {
				if (s2d != null) {
					if (!s2d.closed)
						s2d.render(e);
					else
						closed = true;
				}

				if (s3d != null) {
					if (!s3d.closed)
						s3d.render(e);
					else
						closed = true;
				}
			});

			if (closed)
				toRemove.push(subscene);
		}

		for (subscene in toRemove)
			popSubscene(subscene);
	}

	function _disposeSubscene(subscene:KDynamicScene) {
		_resolveScene(subscene, (s2d, s3d) -> {
			if (s2d != null) {
				Kernel.instance.sevents.removeScene(s2d);
				s2d.dispose();
			}

			if (s3d != null) {
				Kernel.instance.sevents.removeScene(s3d);
				s3d.dispose();
			}
		});
	}

	public function dispose() {
		_setScene(null);
	}

	function _setScene(newScene) {
		final disposePrevious = true;
		final oldScene = this.currentScene;

		_resolveScene(oldScene, (old2D, old3D) -> {
			if (old2D != null) {
				Kernel.instance.sevents.removeScene(old2D);
				old2D.dispose();
			} else if (old3D != null) {
				Kernel.instance.sevents.removeScene(old3D);
				old3D.dispose();
			}
		});

		this.currentScene = newScene;

		if (newScene == null)
			return;

		_resolveScene(newScene, (new2D, new3D) -> {
			if (new2D != null)
				Kernel.instance.sevents.addScene(new2D, 0);
			else if (new3D != null)
				Kernel.instance.sevents.addScene(new3D);
		});
	}

	function _resolveScene(sc:KDynamicScene, fn:(s2d:Null<KScene>, s3d:Null<K3Scene>) -> Void) {
		if (sc == null)
			return;

		var s2d:Null<KScene> = null;
		var s3d:Null<K3Scene> = null;

		switch (sc) {
			case S2D(s):
				s2d = s;
			case S3D(s):
				s3d = s;
		}

		fn(s2d, s3d);
	}
}
