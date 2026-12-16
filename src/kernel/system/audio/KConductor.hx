package kernel.system.audio;

import emitter.signals.SignalType.SignalType1;
import emitter.Emitter;
import bass.BASS;
import kernel.system.util.IKUpdatable;
import kernel.system.util.KUpdater;

//  TODO: ts
typedef TimeChange = {
	time:Float,
	bpm:Float
};

class KConductor implements IClockSource implements IKUpdatable {
	public static inline final signalType:SignalType1<Int->Void, Int> = "rhythm_callback";

	public var mixer:BassHStream;

	var _channels:Array<KAudioChannel>;

	public var time(get, null):Float;

	inline function get_time()
		return BASS.channel_bytes2seconds(mixer, BASS.channel_getposition(mixer, 0));

	var stepsPerBeat:Int = 4;
	var beatsPerBar:Int = 4;

	var lastStep:Int = -1;
	var lastBeat:Int = -1;
	var lastBar:Int = -1;

	public var stepDuration(get, never):Float;

	inline function get_stepDuration()
		return 60 / bpm / stepsPerBeat;

	public var timeChanges:Array<TimeChange>;
	public var currentTimeChange:TimeChange;
	var currentTimeChangeIdx:Int = 0;
	public var bpm:Float;

	public var currentStep:Int;
	public var currentBeat:Int;
	public var currentBar:Int;

	public var currentDecStep:Float;
	public var currentDecBeat:Float;
	public var currentDecBar:Float;

	public var onStep:Emitter;
	public var onBeat:Emitter;
	public var onBar:Emitter;

	public function new() {
		onStep = new Emitter();
		onBeat = new Emitter();
		onBar = new Emitter();

		timeChanges = [];

		mixer = BASS.mixer_streamcreate(44100, 2, 0);

		_channels = [];

		KUpdater.register(this);
	}

	public function addOnStep(fn:Int->Void) {
		onStep.on(signalType, fn);
	}

	public function addOnBeat(fn:Int->Void) {
		onBeat.on(signalType, fn);
	}

	public function addOnBar(fn:Int->Void) {
		onBar.on(signalType, fn);
	}

	public function update(dt) {
	      while (timeChanges.length - 1 > currentTimeChangeIdx  && timeChanges[currentTimeChangeIdx].time - time <= 0)
		{
		      currentTimeChange = timeChanges[currentTimeChangeIdx];
		      currentTimeChangeIdx++;
		}

		currentDecStep = time * (bpm * stepsPerBeat / 60);
		currentDecBeat = currentDecStep / stepsPerBeat;
		currentDecBar = currentDecBeat / beatsPerBar;

		currentStep = Math.floor(currentDecStep);
		currentBeat = Math.floor(currentDecBeat);
		currentBar = Math.floor(currentDecBar);

		if (currentStep != lastStep)
			onStep.emit(signalType, currentStep);

		if (currentBeat != lastBeat)
			onBeat.emit(signalType, currentBeat);

		if (currentBar != lastBar)
			onBar.emit(signalType, currentBar);

		lastStep = currentStep;
		lastBeat = currentBeat;
		lastBar = currentBar;
	}

	public function uploadChannel(channel:KAudioChannel) {
		BASS.mixer_addchannel(mixer, channel.current, 0);
		_channels.push(channel);
	}

	public function getCurrentTime() {
		return time;
	}

	public function play(loop = false) {
		BASS.channel_play(mixer, loop);
	}

	public function stop() {
		BASS.channel_stop(mixer);
	}

	public function pause() {
		BASS.channel_pause(mixer);
	}
}
