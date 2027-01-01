#!/usr/bin/env python3

"""
Check that data/wild/wild_mon_stages.asm agrees with data/pokemon/evos_attacks.asm. With --write, make the
table again. Run it from anywhere.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TABLE = ROOT / 'data/wild/wild_mon_stages.asm'

# They don't evolve, but they're as strong as if they had.
LEGENDS = 'ARTICUNO ZAPDOS MOLTRES MEWTWO MEW RAIKOU ENTEI SUICUNE LUGIA HO_OH CELEBI'.split()

def read_species():
	"""Return the names of all species, in order."""
	text = (ROOT / 'constants/pokemon_constants.asm').read_text(encoding='utf-8')
	names = re.findall(r'^\tconst ([A-Z0-9_]+) +; [0-9a-f]{2}$', text, re.M)
	return names[:names.index('CELEBI') + 1]

def read_evolutions(species):
	"""Return the species that each one evolves into."""
	text = (ROOT / 'data/pokemon/evos_attacks.asm').read_text(encoding='utf-8')
	blocks = re.split(r'^\w+EvosAttacks:$', text, flags=re.M)[1:]
	assert len(blocks) == len(species) == 251
	return {name: re.findall(r'EVOLVE_\w+,.*?(\w+)\s*(?:;.*)?$', block, re.M) for name, block in zip(species, blocks)}

def get_stages():
	species = read_species()
	evolutions = read_evolutions(species)
	evolved = {target for targets in evolutions.values() for target in targets}
	stages = {}
	for name in species:
		if name in LEGENDS:
			stages[name] = 'LAST'
		elif evolutions[name]:
			stages[name] = 'MIDDLE' if name in evolved else 'FIRST'
		else:
			stages[name] = 'LAST' if name in evolved else 'MIDDLE'
	return stages

def main():
	stages = get_stages()
	lines = [f'\tdb STAGE_{stage:6} ; {name}' for name, stage in stages.items()]
	text = TABLE.read_text(encoding='utf-8')
	old = re.findall(r'^\tdb STAGE_\w+ +; \w+$', text, re.M)
	if '--write' in sys.argv:
		start = text.index('\ttable_width 1\n') + len('\ttable_width 1\n')
		end = text.index('\tassert_table_length')
		TABLE.write_text(text[:start] + '\n'.join(lines) + '\n' + text[end:], encoding='utf-8')
		return 0
	wrong = [line for line in lines if line not in old]
	for line in wrong:
		print('should be:' + line)
	if wrong or len(old) != len(lines):
		print('The stages are wrong. Use --write to fix them.')
		return 1
	print('All stages are right.')
	return 0

if __name__ == '__main__':
	sys.exit(main())
