#!/usr/bin/env python3

"""
Check that each biome of the generated world has its own family of Pokemon, and that it lives nowhere else
(see data/wild/wilds.asm). Run it from anywhere, without arguments.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# family: the places where it lives, the biome first; the others are the caves like it
FAMILIES = {
	'MEOWTH PERSIAN': ['grassland'],
	'PINECO FORRETRESS': ['forest', 'grassland cave', 'shaken trees'],
	'SANDSHREW SANDSLASH': ['desert', 'sandsear cave'],
	'TEDDIURSA URSARING': ['snowfield', 'ice cave', 'icy cave'],
	'MACHOP MACHOKE MACHAMP': ['highlands', 'spacious cave'],
	'DODUO DODRIO': ['savanna'],
	'BULBASAUR IVYSAUR VENUSAUR': ['deep forest'],
	'POLIWAG POLIWHIRL POLIWRATH POLITOED': ['swamp', 'swampy cave'],
	'GASTLY HAUNTER GENGAR': ['graveyard'],
	'CHARMANDER CHARMELEON CHARIZARD': ['volcano', 'lava cave', 'volcanic cave'],
	'SQUIRTLE WARTORTLE BLASTOISE': ['beach'],
	'HORSEA SEADRA KINGDRA': ['water', 'sea floor', 'sunken ruins'],
	'GRIMER MUK': ['acid cave'],
	'OMANYTE OMASTAR': ['primeval cave', 'primeval lake', 'fossils'],
	'KABUTO KABUTOPS': ['primeval cave', 'primeval lake', 'fossils'],
	'DRATINI DRAGONAIR DRAGONITE': ['sky normal', 'sky lakes'],
	'CHIKORITA BAYLEEF MEGANIUM': ['sky jungle'],
	'MAGNEMITE MAGNETON': ['sky magnet'],
	'MAREEP FLAAFFY AMPHAROS': ['sky storm'],
	'SMOOCHUM JYNX': ['sky ice'],
	'CYNDAQUIL QUILAVA TYPHLOSION': ['sky fire'],
}

HABITATS = [
	'grassland', 'forest', 'desert', 'snowfield', 'highlands', 'savanna', 'deep forest', 'swamp', 'graveyard',
	'volcano', 'beach', 'water', 'sea floor', 'cave', 'ice cave', 'lava cave', 'sunken ruins', 'spacious cave',
	'icy cave', 'volcanic cave', 'grassland cave', 'riverbank cave', 'sandsear cave', 'dazzling cave',
	'swampy cave', 'primeval cave', 'acid cave', 'primeval lake',
]
MOUNTAINS = ['snowfield', 'highlands', 'volcano']

SKY_LISTS = {
	'Day': 'normal', 'Night': 'normal', 'Jungle': 'jungle', 'HighJungle': 'jungle', 'Magnet': 'magnet',
	'HighMagnet': 'magnet', 'Ice': 'ice', 'HighIce': 'ice', 'Storm': 'storm', 'HighStorm': 'storm',
	'Fire': 'fire', 'HighFire': 'fire', 'Lava': 'fire',
	# WildSkyChooseMon takes DRATINI and DRAGONAIR out of these if the islands aren't normal ones.
	'Grotto': 'lakes', 'Water': 'lakes',
}

def read(path):
	return (ROOT / path).read_text(encoding='utf-8')

def section(text, start, end):
	"""Return the code between two lines, without comments."""
	text = text[text.index(start) + len(start):]
	return re.sub(r';.*', '', text[:text.index(end)])

def names(text):
	return [name for name in re.findall(r'\b[A-Z][A-Z_0-9]+\b', text) if name in SPECIES]

SPECIES = set(re.findall(r'^\tconst ([A-Z_0-9]+)', read('constants/pokemon_constants.asm'), re.M))

def get_places():
	"""Return a list of (place, Pokemon there)."""
	places = []
	wilds = read('data/wild/wilds.asm')
	rows = []
	for line in section(wilds, '\nWildsMons:\n', '\tassert_table_length').split('\n'):
		if line.startswith('\tdb '):
			rows.append(names(line))
			assert len(rows[-1]) == len(set(rows[-1])) == 7, line
		elif line.startswith('\tds '):
			count = eval(line[4:].replace('NUM_WILDS_SLOTS', '7')) // 7
			rows += [[]] * count
	assert len(rows) == (len(HABITATS) * 3 + len(MOUNTAINS) * 2) * 2, len(rows)
	for i, row in enumerate(rows):
		mountain = i - len(HABITATS) * 6
		places.append((HABITATS[i // 6] if mountain < 0 else MOUNTAINS[mountain // 4], row))
	friendly = section(wilds, '\nWildsFriendlyMons:\n', '\tassert_table_length').split('\tdb ')[1:]
	assert len(friendly) == len(HABITATS)
	places += [(habitat, names(row)) for habitat, row in zip(HABITATS, friendly)]

	sky = read('engine/overworld/wildsky.asm')
	lists = re.findall(r'^\.(\w+)Mons::$', sky, re.M)
	assert sorted(lists) == sorted(SKY_LISTS)
	for name in lists:
		places.append(('sky ' + SKY_LISTS[name], names(section(sky, f'\n.{name}Mons::\n', '\tassert'))))

	auras = read('data/wild/wild_auras.asm')
	for label in ('WildTreeMons', 'WildNightTreeMons'):
		places.append(('shaken trees', names(section(auras, f'\n{label}:\n', '\tassert'))))
	harvests = read('data/wild/wild_harvests.asm')
	for label in ('WildSummitMons', 'WildSkySummitMons', 'WildPitMons', 'WildFossilMons'):
		place = 'fossils' if label == 'WildFossilMons' else 'guards'
		places.append((place, names(section(harvests, f'\n{label}:\n', '\tassert'))))
	fish = read('data/wild/fish.asm')
	pond = section(fish, '\n.Pond_Old:\n', '\n.Dratini_Old:')
	places.append(('fishing', names(pond)))
	times = re.findall(r'^\tdb .*', fish[fish.index('\nTimeFishGroups:\n'):], re.M)
	places += [('fishing', names(times[int(n)])) for n in re.findall(r'time_group (\d+)', pond)]
	starters = section(read('engine/overworld/wildharvest.asm'), '\nWildStarters:\n', '\tassert')
	places.append(('starters', names(starters)))
	disguises = section(read('engine/overworld/wildtricks.asm'), '\n.NaturalDisguises:\n', '\n.NoDisguises')
	places.append(('disguises', names(disguises)))
	assert all(row for _, row in places[-12:]), 'an empty list'
	return places

def main():
	places = get_places()
	errors = []
	for family, allowed in FAMILIES.items():
		family = family.split()
		for place, row in places:
			for name in family:
				if name in row and place not in allowed:
					errors.append(f'{name} should not be in: {place}')
		for name in family:
			if not any(name in row for place, row in places if place == allowed[0]):
				errors.append(f'{name} is missing in: {allowed[0]}')
	for error in errors:
		print(error, file=sys.stderr)
	if errors:
		sys.exit(1)
	print(f'{len(FAMILIES)} families live only where they should.')

if __name__ == '__main__':
	main()
