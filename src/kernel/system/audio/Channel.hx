package kernel.system.audio;

import hl.Bytes;
import bass.BASS.BassHStream;

typedef Channel = {
	current:BassHStream,
	buffer:Null<Bytes>
}