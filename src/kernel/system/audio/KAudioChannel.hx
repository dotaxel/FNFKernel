package kernel.system.audio;

import hl.Bytes;
import bass.BASS.BassHStream;

typedef KAudioChannel = {
	current:BassHStream,
	buffer:Null<Bytes>
}
