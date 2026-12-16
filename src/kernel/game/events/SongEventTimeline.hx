package kernel.game.events;

import kernel.game.data.KChartData;

class SongEventTimeline
{
    var events:Array<SongEvent>;
    var idx:Int;

    var activeEvents:Array<SongEvent>;

    public function new() {
        events = [];
        activeEvents = [];
        idx = 0;
    }

    public function build(list:Array<KChartEvent>)
    {
        events = [];

        for (chartEvent in list)
        {
            var event = SongEvent.fromChartEvent(chartEvent);
            event.active = false;
            events.push(event);
        }
    }
    public function update(time:Float)
    {
        while (idx <= events.length - 1 && events[idx].time <= time)
        {
            final ev = events[idx];
            activeEvents.push(ev);

            ev.fire();
            ev.active = true;

            idx++;
        }

        var i = 0;
        while (i <= activeEvents.length - 1)
        {
            final ev = activeEvents[i];

            if (!ev.active)
                activeEvents.remove(ev);
            else
                i++;
        }
    }
}
