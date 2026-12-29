package kernel.system;

import h3d.scene.Renderer;
import h3d.scene.Scene;
import h3d.Engine;

@:allow(kernel.system.KSceneMan)
class K3Scene extends Scene implements IKScene {
	public var closed(default, null):Bool = false;

	public function close():Void
		closed = true;

	private function kSceneSync(engine:Engine) {
		if (!allocated)
			onAdd();

		syncOnly(ctx.elapsedTime);
		setElapsedTime(0);
	}

	// renders the sync without the syncing pass
	private function kSceneRender(engine:Engine) @:privateAccess {
		if (!allocated)
			onAdd();

		var t = engine.getCurrentTarget();
		if (t == null)
			camera.screenRatio = engine.width / engine.height;
		else
			camera.screenRatio = t.width / t.height;
		camera.update();

		if (camera.rightHanded)
			engine.driver.setRenderFlag(CameraHandness, 1);

		ctx.start();
		renderer.start();
		renderer.startEffects();

		// #if sceneprof h3d.impl.SceneProf.begin("sync", ctx.frame); #end
		// mark("sync");
		// syncRec(ctx);
		#if sceneprof
		// h3d.impl.SceneProf.end();
		h3d.impl.SceneProf.begin("emit", ctx.frame);
		#end
		mark("emit");
		emitRec(ctx);
		#if sceneprof h3d.impl.SceneProf.end(); #end

		var passes = [];
		var passIndex = -1;
		for (passId in 0...ctx.passes.length) {
			var curPass = ctx.passes[passId];
			if (curPass == null)
				continue;
			var pobjs = ctx.cachedPassObjects[++passIndex];
			if (pobjs == null) {
				pobjs = new h3d.scene.Renderer.PassObjects();
				ctx.cachedPassObjects[passIndex] = pobjs;
			}
			pobjs.name = curPass.pass.name;
			pobjs.passes.init(curPass);
			passes.push(pobjs);
		}

		// send to rendered
		if (lightSystem != null) {
			ctx.lightSystem = lightSystem;
			lightSystem.initLights(ctx);
		}
		renderer.process(passes);

		// check that passes have been rendered
		#if (debug && !editor)
		if (!ctx.computingStatic && checkPasses)
			for (p in passes)
				if (!p.rendered)
					trace("Pass " + p.name + " has not been rendered : don't know how to handle.");
		#end

		if (camera.rightHanded)
			engine.driver.setRenderFlag(CameraHandness, 0);

		ctx.done();
		ctx.wasContextLost = false;
		for (i in 0...passIndex) {
			var p = ctx.cachedPassObjects[i];
			p.name = null;
			p.passes.init(null);
		}
	}
}
