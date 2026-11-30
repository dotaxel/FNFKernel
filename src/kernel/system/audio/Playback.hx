package kernel.system.audio;

import emitter.signals.SignalType.SignalType1;
import emitter.Emitter;
import hl.Bytes;
import bass.BASS;

class Playback implements IClockSource implements IUpdatable
{
	public static inline final signalType:SignalType1<Int->Void, Int> = "rhythm_callback";

	public var mixer:BassHStream;

	var _channels:Array<Channel>;

	public var time(get, null):Float;

	inline function get_time()
		return BASS.channel_bytes2seconds(mixer, BASS.channel_getposition(mixer, 0));

	var stepsPerBeat:Int = 4;
	var beatsPerMeasure:Int = 4;

	var lastStep:Int = -1;
	var lastBeat:Int = -1;
	var lastMeasure:Int = -1;

	public var stepDuration(get, never):Float;
	inline function get_stepDuration()
		return 60 / bpm / stepsPerBeat;

	public var bpm:Float;

	public var currentStep:Int;
	public var currentBeat:Int;
	public var currentMeasure:Int;

	public var currentDecStep:Float;
	public var currentDecBeat:Float;
	public var currentDecMeasure:Float;

	public var onStep:Emitter;
	public var onBeat:Emitter;
	public var onMeasure:Emitter;

	public function new() {
		onStep = new Emitter();
		onBeat = new Emitter();
		onMeasure = new Emitter();

		mixer = BASS.mixer_streamcreate(44100, 2, 0);

		_channels = [];

		Updater.register(this);
	}

	public function addOnStep(fn:Int->Void)
	{
		onStep.on(signalType, fn);
	}

	public function addOnBeat(fn:Int->Void)
	{
		onBeat.on(signalType, fn);
	}

	public function addOnMeasure(fn:Int->Void)
	{
		onMeasure.on(signalType, fn);
	}

	public function update(dt) {
		currentDecStep = time * (bpm * stepsPerBeat / 60);
		currentDecBeat = currentDecStep / stepsPerBeat;
		currentDecMeasure = currentDecBeat / beatsPerMeasure;

		currentStep = Math.floor(currentDecStep);
		currentBeat = Math.floor(currentDecBeat);
		currentMeasure = Math.floor(currentDecMeasure);

		if (currentStep != lastStep)
			onStep.emit(signalType, currentStep);

		if (currentBeat != lastBeat)
			onBeat.emit(signalType, currentBeat);

		if (currentMeasure != lastMeasure)
			onMeasure.emit(signalType, currentMeasure);

		lastStep = currentStep;
		lastBeat = currentBeat;
		lastMeasure = currentMeasure;
	}

	public function uploadChannel(channel:Channel) {
		BASS.mixer_addchannel(mixer, channel.current, 0);
		_channels.push(channel);
	}

	public function getCurrentTime()
	{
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
