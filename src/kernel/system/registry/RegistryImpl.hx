package kernel.system.registry;

import haxe.io.Path;
import hxd.Res;
import haxe.exceptions.NotImplementedException;
import haxe.ds.StringMap;
import kernel.system.registry.IRegistryEntry;

/**
 * heavly based on vslice
 *
 * IDEA FOR VERSIONING: we could have like a json or xml with the versions
 * it gets parsed by a macro and conveted to an array of data
 * then there we say if it does have breaking changes
 * then with that inf we compare the entry version with the current
 * or pasts and check changes ns tuff
 *
 * no fucking clue what i was tellin up there
 */
abstract class RegistryImpl<T:IRegistryEntry<J>, J> {
	public var registryIdent:String;
	public var dataFolder:String;

	public var entriesLookupID:StringMap<T>;
	public var entriesArray:Array<T>;

	public function new(registryIdent:String, dataFolder:String) {
		this.registryIdent = registryIdent;
		this.dataFolder = dataFolder;

		entriesArray = [];
		entriesLookupID = new StringMap();
	}

	public function fetchByID(id:String):Null<T> {
		if (!entriesLookupID.exists(id)) {
			log('No entry with id "$id" exists.');
		}
		return entriesLookupID.get(id);
	}

	public function getClassNames():Array<String> {
		throw new NotImplementedException();
	}

	public function createScriptedEntry(clsName:String):T {
		throw new NotImplementedException();
	}

	public function createEntry(id:String):T {
		throw new NotImplementedException();
	}

	public function clearEntries() {
		for (entry in entriesArray)
			entry.dispose();

		entriesArray.resize(0);
		entriesLookupID.clear();
	}

	public function log(cnt:String) {
		trace('[ $registryIdent ] $cnt');
	}

	public function registerEntry(id:String, entry:T) {
		entriesArray.push(entry);
		entriesLookupID.set(id, entry);
	}

	public function loadEntries():Void {
		clearEntries();

		//
		// SCRIPTED ENTRIES
		//
		var scriptedEntryClassNames:Array<String> = getClassNames();
		log('Parsing ${scriptedEntryClassNames.length} SCRIPTED entries...');

		for (entryCls in scriptedEntryClassNames) {
			var entry:Null<T> = null;
			try {
				entry = createScriptedEntry(entryCls);
			} catch (e) {
				log('Failed to create scripted entry (${entryCls})');
				continue;
			}

			if (entry != null) {
				log('Successfully created scripted entry (${entryCls} = ${entry.id})');
				registerEntry(entry.id, entry);
			} else {
				log('Failed to create scripted entry (${entryCls})');
			}
		}

		//
		// UNSCRIPTED ENTRIES
		//
		var dataFolderRead = Res.loader.fs.dir(Assets.pData(dataFolder));
		var unscriptedEntryIdList = [];

		for (fileEntry in dataFolderRead) {
		      final name = Path.withoutExtension(fileEntry.name);

			if (!entriesLookupID.exists(name))
				unscriptedEntryIdList.push(name);
		}

		log('Parsing ${unscriptedEntryIdList.length} UNSCRIPTED entries...');

		for (entryId in unscriptedEntryIdList) {
			var entry:Null<T> = null;
			try {
				entry = createEntry(entryId);
			} catch (e) {
				log('Failed to create unscripted entry (${entryId}) $e');
				continue;
			}

			if (entry != null) {
				log('Successfully created unscripted entry (${entryId} = ${entry.id})');
				registerEntry(entry.id, entry);
			} else {
				log('Failed to create unscripted entry (${entryId}), entry is null');
			}
		}
	}
}
