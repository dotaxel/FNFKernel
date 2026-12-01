package kernel.system.registry;

import haxe.exceptions.NotImplementedException;
import haxe.ds.StringMap;
import kernel.system.registry.IRegistryEntry;

/**
 * heavly based on vslice one
 * BUT we require a script ALWAYS, fuck unscripted entries
 * 
 * FUCK YOU AXEL FROM MONTHS AGO
 * TOODO: UNSCRIPTED ENTRIES
 * 
 * IDEA FOR VERSIONING: we could have like a json or xml with the versions
 * it gets parsed by a macro and conveted to an array of data
 * then there we say if it does have breaking changes
 * then with that inf we compare the entry version with the current
 * or pasts and check changes ns tuff 
 */
abstract class RegistryImpl<T:IRegistryEntry<J>, J> {
	public var registryIdent:String;

	public var entriesLookupID:StringMap<T>;
	public var entriesArray:Array<T>;

	public function new(registryIdent:String) {
        this.registryIdent = registryIdent;

        entriesArray = [];
        entriesLookupID = new StringMap();
    }

	public function fetchByID(id:String):Null<T> {
		if (!entriesLookupID.exists(id))
		{
			log('No entry with id "$id" exists.');
		}
		return entriesLookupID.get(id);
	}

	public function getClassNames():Array<String> {
		throw new NotImplementedException();
	}

	public function createEntry(clsName:String):T {
		throw new NotImplementedException();
	}

	public function clearEntries() {
		for (entry in entriesArray)
			entry.dispose();

		entriesArray.resize(0);
		entriesLookupID.clear();
	}
    public function log(cnt:String)
    {
        trace('[ $registryIdent ] $cnt');
    }

    public function registerEntry(id:String, entry:T)
    {
        entriesArray.push(entry);
        entriesLookupID.set(id, entry);
    }

	public function loadEntries():Void {
		clearEntries();

		//
		// SCRIPTED ENTRIES
		//
		var scriptedEntryClassNames:Array<String> = getClassNames();
		log('Parsing ${scriptedEntryClassNames.length} entries...');

		for (entryCls in scriptedEntryClassNames) {
			var entry:Null<T> = null;
			try {
				entry = createEntry(entryCls);
			} catch (e) {
				log('Failed to create entry (${entryCls})');
				continue;
			}

			if (entry != null) {
				log('Successfully created entry (${entryCls} = ${entry.id})');
                registerEntry(entry.id, entry);
			} else {
				log('Failed to create entry (${entryCls})');
			}
		}
	}
}
