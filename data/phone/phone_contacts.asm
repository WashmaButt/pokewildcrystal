MACRO phone
; trainer class, trainer id, map, callee time, callee script, caller time, caller script
	db \1, \2
	map_id \3
	db \4
	dba \5
	db \6
	dba \7
ENDM

PhoneContacts:
; entries correspond to PHONE_* constants
; Only BILL calls, when the storage system has no room for a caught Pokémon.
	table_width PHONE_CONTACT_SIZE
for x, NUM_PHONE_CONTACTS + 1
	if x == PHONE_BILL
		phone TRAINER_NONE, PHONECONTACT_BILL, N_A, 0, UnusedPhoneScript, 0, BillPhoneCallerScript
	else
		phone TRAINER_NONE, PHONE_00, N_A, 0, UnusedPhoneScript, 0, UnusedPhoneScript
	endc
endr
	assert_table_length NUM_PHONE_CONTACTS + 1
