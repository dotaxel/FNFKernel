package kernel.game.events;

import haxe.DynamicAccess;
import haxe.exceptions.NotImplementedException;
import h3d.Vector;
import motion.actuators.GenericActuator;
import motion.easing.IEasing;
import kernel.scenes.Gameplay;
import motion.Actuate;
import kernel.game.data.KChartData;

enum abstract SongEventKind(String) to String {
	public var FocusCamera:SongEventKind = "focus_camera";
	public var ZoomCamera:SongEventKind = "zoom_camera";

	public var Scripted:SongEventKind = "scripted";
}

// TODO: abstract?
typedef SongEventData = DynamicAccess<Dynamic>;

@:allow(kernel.game.events.SongEventTimeline)
class SongEvent {
	public var kind:SongEventKind;

	public var data:SongEventData;
	public var id:Int;

	public var time:Float;

	var active:Bool;

	// should be called after
	private function new() {}

	public function setup(p:SongEventData) {}

	public function update(dt:Float) {}

	public function fire() {}

	private function AString(name:String):Null<String>
		return Reflect.field(data, name) ?? null;

	private function AFloat(name:String):Null<Float>
		return Reflect.field(data, name) ?? null;

	private function AInt(name:String):Null<Int>
		return Reflect.field(data, name) ?? null;

	private function ABool(name:String):Null<Bool>
		return Reflect.field(data, name) ?? null;

	public static function fromChartEvent(c:KChartEvent):SongEvent {
		var ev:SongEvent = null;

		switch (c.event) {
			case "FocusCamera":
				ev = new FocusCameraEvent();
				ev.setup(c.data);
			case "ZoomCamera":
				ev = new ZoomCameraEvent();
				ev.setup(c.data);
			default:
				throw new NotImplementedException();
		}
		ev.time = c.time;
		return ev;
	}
}

enum abstract ZoomCameraKind(String) from String {
	public var TWEEN:ZoomCameraKind = "tween";
	public var INSTANT:ZoomCameraKind = "instant";
}

class ZoomCameraEvent extends SongEvent {
	var zoom:Float;
	var zoomKind:ZoomCameraKind;
	var stageRelative:Bool;
	var easing:IEasing;
	var duration:Float;
	var direct:Bool;

	override public function setup(data:SongEventData) {
		this.data = data;

		zoom = AFloat("zoom") ?? 1;
		zoomKind = AString("kind") ?? ZoomCameraKind.INSTANT;
		stageRelative = ABool("stageRelative") ?? false;
		easing = Util.easeFromString(AString("easing"));
		duration = AFloat("duration") ?? 4;
		direct = ABool("direct") ?? true;
	}

	override public function fire() {
		switch (zoomKind) {
			case TWEEN:
				Gameplay.instance.tweenCameraZoom(zoom, stageRelative, duration, easing);
			case INSTANT:
				Gameplay.instance.tweenCameraZoom(zoom, stageRelative);
		}

		active = false;
	}
}

enum abstract FocusCameraKind(String) from String {
	public var FOCUS:FocusCameraKind = "focus";
	public var TWEEN:FocusCameraKind = "tween";
	public var INSTANT:FocusCameraKind = "instant";
}

class FocusCameraEvent extends SongEvent {
	var characterName:Null<String>;
	var x:Float;
	var y:Float;
	var z:Float;
	var focusKind:FocusCameraKind;
	var easing:IEasing;
	var duration:Float;

	override public function setup(data:SongEventData) {
		this.data = data;

		characterName = AString("character") ?? "";
		x = AFloat("x") ?? 0;
		y = AFloat("y") ?? 0;
		z = AFloat("z") ?? 0;

		focusKind = AString("kind") ?? FocusCameraKind.INSTANT;
		easing = Util.easeFromString(AString("easing"));
		duration = AFloat("duration") ?? 4;
	}

	override public function fire() {
		final character = Character.registry.fetchByID(characterName);

		switch (focusKind) {
			case FOCUS:
				Gameplay.instance.focusCameraPos(character, x, y, z);
			case TWEEN:
				Gameplay.instance.tweenCameraPos(character, x, y, z, easing, duration);
			case INSTANT:
				Gameplay.instance.setCameraPos(character, x, y, z);
		}

		active = false;
	}
}
