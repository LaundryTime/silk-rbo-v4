extends Control


######################## TO DO TOMORROW ############

## Set up version control


# INFO UI

# Boss list clipping when too many items


####################################################



# References to nodes
@onready var main_menu: MarginContainer = $Panel/mainMenu
@onready var settings_menu: MarginContainer = $Panel/settingsMenu
@onready var history_menu: MarginContainer = $Panel/historyMenu
@onready var info_menu: MarginContainer = $Panel/infoMenu
@onready var full_order_list: Label = $Panel/mainMenu/VBoxContainer/informationDisplay/PanelContainer/VBoxContainer2/ScrollContainer/fullOrderList
@onready var scroll_cont_next: VBoxContainer = $Panel/mainMenu/VBoxContainer/informationDisplay/VBoxContainer
@onready var possible_next_list: Label = $Panel/mainMenu/VBoxContainer/informationDisplay/VBoxContainer/ScrollContainer2/possibleNextList
@onready var scroll_cont_pick: ScrollContainer = $Panel/mainMenu/VBoxContainer/informationDisplay/pickScroll
@onready var picker_list: ItemList = $Panel/mainMenu/VBoxContainer/informationDisplay/pickScroll/ScrollContainer3/pickerList
@onready var seed_dynamic_lbl: Label = $Panel/settingsMenu/VBoxContainer/randomizeSettings/seedOptions/seedDynamicLbl
@onready var all_at_once_check: CheckBox = $Panel/settingsMenu/VBoxContainer/modeSettings/typeSettings/allAtOnce
@onready var one_at_a_time_check: CheckBox = $Panel/settingsMenu/VBoxContainer/modeSettings/typeSettings/oneAtATime
@onready var pick_mode_check: CheckBox = $Panel/settingsMenu/VBoxContainer/modeSettings/typeSettings/pickMode
@onready var act_one_limit_check: CheckBox = $Panel/settingsMenu/VBoxContainer/modeSettings/actLimiters/actOneLimit
@onready var act_two_limit_check: CheckBox = $Panel/settingsMenu/VBoxContainer/modeSettings/actLimiters/actTwoLimit
@onready var act_three_limit_check: CheckBox = $Panel/settingsMenu/VBoxContainer/modeSettings/actLimiters/actThreeLimit
@onready var all_bosses_check: CheckBox = $Panel/settingsMenu/VBoxContainer/otherSettings/otherLeft/allBossesButton
@onready var hard_skips_check: CheckBox = $Panel/settingsMenu/VBoxContainer/otherSettings/otherLeft/hardSkipsButton
@onready var show_warnings: CheckBox = $Panel/settingsMenu/VBoxContainer/otherSettings/otherLeft/showWarnings
@onready var double_gms_check: CheckBox = $Panel/settingsMenu/VBoxContainer/otherSettings/otherRight/doubleGMS
@onready var no_black_threads_check: CheckBox = $Panel/settingsMenu/VBoxContainer/otherSettings/otherRight/blackThreadBosses
@onready var warning_panel: MarginContainer = $Panel/iconPanel
@onready var warning_lace_icon: BaseButton = $Panel/iconPanel/VBoxContainer/warnLace
@onready var warning_shakra_icon: BaseButton = $Panel/iconPanel/VBoxContainer/warnShakra
@onready var warning_key_deep_docks_icon: VBoxContainer = $Panel/iconPanel/VBoxContainer/keyBoxDeep
@onready var warning_key_wormways_icon: VBoxContainer = $Panel/iconPanel/VBoxContainer/keyBoxWorm
@onready var load_splash: Panel = $Panel/loadScreen
@onready var blank_resource: Resource = load("res://resources/blank.tres")
@onready var history_menu_list: Label = $Panel/historyMenu/VBoxContainer/ScrollContainer/prevList
@onready var history_menu_back: Button = $Panel/historyMenu/VBoxContainer/returnButton
@onready var open_history_menu: Button = $Panel/settingsMenu/VBoxContainer/HBoxContainer/historyMenuGo

var nonActionColor: Color = Color(Color(0.645, 0.68, 0.397))


# Debug nodes
@onready var opt_list: Label = $DebugPanel/MarginContainer/ScrollContainer/ScrollContainer/Label
@onready var req_list: Label = $DebugPanel/MarginContainer/ScrollContainer/ScrollContainer2/Label
@onready var debug_input: LineEdit = $DebugPanel/MarginContainer/ScrollContainer/VBoxContainer/TextEdit

# Strings for functions use
var fullOrderUIString: String = ""			
var possibleNextUIString: String = ""
var prevActionsString: String = ""
var lacePos: int = 0
var conchPos: int = 0
var phantPos: int = 0
var currentSeedList: = []
var wormKeyFuture: bool = false
var deepKeyFuture: bool = false
var defeatedBossesStringArray = []
var currentItem: String = ""
var choiceList: Array = []
var dictionaryRemoverStorage: Array = []
var dictionaryConditionStorage: Array = []

##### RUNTIME FUNCTION

# Sets everything up at runtime
func _ready() -> void:
	Global.rng.randomize()
	for item in Logic.actions:
		dictionaryRemoverStorage.append(Logic.actions[item]["Removers"].duplicate())
		if Logic.actions[item]["Conditions"] == [null]:
			dictionaryConditionStorage.append([null])
		else: dictionaryConditionStorage.append(Logic.actions[item]["Conditions"].duplicate())
	seed_dynamic_lbl.set_text(str(Global.rng.seed))
	#Global.getBossesDefeatedNEW()
	resetDictionaries()
	Global.updateDictionaries()
	updateBossListFull()

	full_order_list.set_text(fullOrderUIString)
	history_menu_list.set_text("")
	checkButtons()

##### STRING UI FUNCTIONS

# Updates bosslist to full boss order list in UI
func updateBossListFull():
	fullOrderUIString = "Moss Mother 1"
	for item in Global.prevActionsArray:
		if Logic.actions[item]["Action Type"] == "Boss":
			if not defeatedBossesStringArray.has(Logic.actions[item]["StringUI"]):
				defeatedBossesStringArray.append(Logic.actions[item]["StringUI"])
	for item in defeatedBossesStringArray:
		fullOrderUIString += "\n" + item

# Adds next boss to list in UI
func updateBossListOne():
	var loop = true
	while loop == true && not Global.currActionsArray.is_empty():
		currentItem = Global.currActionsArray[0]
		if Logic.actions[currentItem]["Action Type"] == "Boss":
			if not defeatedBossesStringArray.has(Logic.actions[currentItem]["StringUI"]):
				defeatedBossesStringArray.append(Logic.actions[currentItem]["StringUI"])
				fullOrderUIString += "\n" + Logic.actions[currentItem]["StringUI"]
				full_order_list.set_text(fullOrderUIString)
				loop = false
			else: Global.currActionsArray.pop_front()
		else: Global.currActionsArray.pop_front()

# Adds picked boss to list in UI
func updateBossListPick(ActionDict):
	if ActionDict["Action Type"] == "Boss":
		defeatedBossesStringArray.append(ActionDict["StringUI"])
		fullOrderUIString += "\n" + ActionDict["StringUI"]
		full_order_list.set_text(fullOrderUIString)
		

# Calculates possible future bosses
func updatePossibleNext():
	Logic.timeTraveler()
	possibleNextUIString = ""
	var possibleNextArray = []
	if not Logic.timeTravelBosses.is_empty():
		for item in Logic.timeTravelBosses:
			var OptionStringUI = Logic.actions[item]["StringUI"]
			if OptionStringUI != '' && not possibleNextArray.has(OptionStringUI):
				if defeatedBossesStringArray.has(OptionStringUI):
					Logic.timeTravelBosses.erase(item)
		for item in Logic.timeTravelBosses:
			var OptionStringUI = Logic.actions[item]["StringUI"]
			if OptionStringUI != '' && not possibleNextArray.has(OptionStringUI):
				if not defeatedBossesStringArray.has(OptionStringUI):
					possibleNextArray.append(OptionStringUI)
					possibleNextUIString += "\n" + Logic.actions[item]["StringUI"]
				else: Logic.timeTravelBosses.erase(item)
			possible_next_list.set_text(possibleNextUIString)
	else: possible_next_list.set_text("\n...")
	possibleNextArray.clear()
	Logic.timeTravelBosses.clear()

func updatePickerList():
	picker_list.clear()
	choiceList.clear()
	var controlList = []
	Global.updateDictionaries()
	Global.getAvailableActions()
	for action in Global.actionReadyArray:
		if Logic.actions[action]["StringUI"] != '' && not choiceList.has(Logic.actions[action]) && not controlList.has(Logic.actions[action]["StringUI"]):
			choiceList.append(Logic.actions[action])
			controlList.append(Logic.actions[action]["StringUI"])
	for item in choiceList:
		picker_list.add_item(item["StringUI"])
	for i in range(picker_list.item_count):
		picker_list.set_item_icon(i,blank_resource)
	for i in range(picker_list.item_count):
		if choiceList[i]["Action Type"] != "Boss":
			picker_list.set_item_custom_fg_color(i,nonActionColor)
	#picker_list.set_item_custom_bg_color(1,"Green")


##### WARNER FUNCTIONS


# Creates a full bosslist ahead of UI, to give warnings ahead of time 
func createSeedLookahead():
	var previusMode = Global.modeAllAtOnce
	var prevDicts: Dictionary = { 
		"A": Logic.actions.duplicate(true),
		"R": Logic.reqs.duplicate(true),
		"I": Logic.integerDict.duplicate(true),
		"P": Global.prevActionsArray.duplicate(true)
	}
	Global.modeAllAtOnce = true
	Global.chooseRandomBoss()
	updateBossListFull()
	currentSeedList = defeatedBossesStringArray.duplicate(true)
	if Logic.reqs["Simple Key Used In Wormways"]["req met"]:
		wormKeyFuture = true
	else: wormKeyFuture = false
	if Logic.reqs["Simple Key Used In Deep Docks"]["req met"]:
		deepKeyFuture = true
	else: deepKeyFuture = false
	Global.modeAllAtOnce = previusMode
	checkWarnings(currentSeedList)
	resetSeed()
	Logic.actions = prevDicts["A"]
	Logic.reqs = prevDicts["R"]
	Logic.integerDict = prevDicts["I"]
	Global.prevActionsArray = prevDicts["P"]
	Global.updateDictionaries()
	Global.getAvailableActions()
	defeatedBossesStringArray.clear()
	updateBossListFull()
	full_order_list.set_text(fullOrderUIString)
	
	
# Checks if the list provided needs warnings
func checkWarnings(bossList):
	if Global.modeAllAtOnce == true:
		lacePos = bossList.find("Lace 1")
		conchPos = bossList.find("Great Conchflies")
		phantPos = bossList.find("Phantom")
		if (phantPos > 0 || conchPos > 0) && lacePos == -1:
			warning_lace_icon.show()
		elif conchPos > 0:
			if lacePos > conchPos:
				warning_lace_icon.show()
			else: warning_lace_icon.hide()
		elif phantPos > 0:
			if lacePos > phantPos:
				warning_lace_icon.show()
			else: warning_lace_icon.hide()
		else: warning_lace_icon.hide()
	else: warning_lace_icon.hide()
	if (bossList.find("Shakra") < bossList.find("Last Judge")) && bossList.find("Shakra") != -1:
		warning_shakra_icon.show()
	elif (bossList.find("Last Judge") == -1 && bossList.has("Shakra")):
		warning_shakra_icon.show()
	else: warning_shakra_icon.hide()
	if deepKeyFuture == true:
		warning_key_deep_docks_icon.show()
	else: warning_key_deep_docks_icon.hide()
	if wormKeyFuture == true:
		warning_key_wormways_icon.show()
	else: warning_key_wormways_icon.hide()

##### CHECKMARK UPDATE FUNCTION

# Checks so that all checkboxes values are set to corresponding values
func checkButtons():
	if Global.modeAllAtOnce == true:
		all_at_once_check.button_pressed = true
		one_at_a_time_check.button_pressed = false
		pick_mode_check.button_pressed = false
	elif Global.modeAllAtOnce == false:
		all_at_once_check.button_pressed = false
		if Global.modePickCustom == true:
			one_at_a_time_check.button_pressed = false
			pick_mode_check.button_pressed = true
		else:
			all_at_once_check.button_pressed = false
			one_at_a_time_check.button_pressed = true
			pick_mode_check.button_pressed = false
	if Global.endAtActOne == true:
		act_one_limit_check.button_pressed = true
		act_two_limit_check.button_pressed = false
		act_three_limit_check.button_pressed = false
	elif Global.endAtActTwo == true:
		act_one_limit_check.button_pressed = false
		act_two_limit_check.button_pressed = true
		act_three_limit_check.button_pressed = false
	elif Global.endAtActOne == false && Global.endAtActTwo == false:
		act_one_limit_check.button_pressed = false
		act_two_limit_check.button_pressed = false
		act_three_limit_check.button_pressed = true
	if Global.settingDoubleGMS == true:
		double_gms_check.button_pressed = true
	else: double_gms_check.button_pressed = false
	if Global.settingNoBlackThreads == true:
		no_black_threads_check.button_pressed = true
	else: no_black_threads_check.button_pressed = false
	if Global.settingHardSkips == true:
		hard_skips_check.button_pressed = true
	else: hard_skips_check.button_pressed = false
	if Global.settingAllBosses == true:
		all_bosses_check.button_pressed = true
	else: all_bosses_check.button_pressed = false
	if Global.modePickCustom == true:
		scroll_cont_next.hide()
		scroll_cont_pick.show()
		#checkWarnings(Global.randomBossList)	BROKEN
	else:
		scroll_cont_next.show()
		scroll_cont_pick.hide()
		
	if Global.showWarnings == true:
		show_warnings.button_pressed = true
		warning_panel.show()
	else:
		show_warnings.button_pressed = false
		warning_panel.hide()

##### RESET FUNCTIONS

# Resets everything while keeping the rng seed
func resetSeed():
	clearArrays()
	resetDictionaries()
#	Global.getBossesDefeated() BROKEN
	Global.updateDictionaries()
	Global.getAvailableActions()
#	Global.getPossibleNextNEW() BROKEN
	updateBossListFull()
	full_order_list.set_text(fullOrderUIString)
	checkButtons()
	Global.updateSettingRequirements()
	updatePickerList()
	history_menu_list.set_text("")
	Global.rng.seed = int(seed_dynamic_lbl.text)
	

# Resets diciontaries to default values
func resetDictionaries():
	for item in Logic.actions:
		Logic.actions[item]["Action Taken"] = false
	for item in Logic.reqs:
		Logic.reqs[item]["req met"] = false
	for item in Logic.integerDict:
		Logic.integerDict[item] = 0
	for item in Logic.actions:
		Logic.actions[item]["Removers"].clear()
		Logic.actions[item]["Conditions"].clear()
	for item in Logic.actions:
		var index = Logic.actions[item]["Index"]
		for remover in dictionaryRemoverStorage[index]:
			Logic.actions[item]["Removers"].append(remover)
		for condition in dictionaryConditionStorage[index]:
			Logic.actions[item]["Conditions"].append(condition)


	
	Logic.actions["Moss Mother 1"]["Action Taken"] = true

# Clears all arrays, for resetting
func clearArrays():
	defeatedBossesStringArray.clear()
	Global.prevActionsArray.clear()
	Global.actionReadyArray.clear()
	Global.currActionsArray.clear()
	Global.removerArray.clear()
	prevActionsString = ""
	history_menu_list.set_text("")

##### UI CONNECTED FUNCTIONS

# "Generate" button
func _on_rando_button_pressed() -> void:
	if Global.modeAllAtOnce == true:
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		Global.chooseRandomBoss()
		updateBossListFull()
		full_order_list.set_text(fullOrderUIString)
		updatePossibleNext()
		load_splash.hide()
		
	if Global.modeAllAtOnce == false:
		Global.chooseRandomBoss()
		updateBossListOne()
		possible_next_list.set_text("\n...")
	prevActionsString = ""
	for item in Global.prevActionsArray:
		prevActionsString += "\n- " + item
	history_menu_list.set_text(prevActionsString)

# "Reset seed" button
func _on_reset_seed_button_pressed() -> void:
	resetSeed()

# "Restart" button
func _on_restart_button_pressed() -> void:
	load_splash.show()
	await get_tree().create_timer(0.1).timeout
	resetSeed()
	Global.rng.randomize()
	seed_dynamic_lbl.set_text(str(Global.rng.seed))
	if Global.showWarnings: createSeedLookahead()
	load_splash.hide()

# "Show possible next bosses" button
func _on_show_bosses_calc_pressed() -> void:
	load_splash.show()
	await get_tree().create_timer(0.1).timeout
	updatePossibleNext()
	if possible_next_list.text == "\n...":
		possible_next_list.set_text(" ")
	load_splash.hide()

# Boss selection list
func _on_picker_list_item_activated(index: int) -> void:
	Global.chooseCustomBoss(choiceList[index])
	updateBossListPick(choiceList[index])
	updatePickerList()
	
	prevActionsString = ""
	for item in Global.prevActionsArray:
		prevActionsString += "\n- " + item
	history_menu_list.set_text(prevActionsString)


## BROKEN
# "Enter seed" input box
func _on_enter_seed_lbl_text_submitted(new_text: String) -> void:
	resetSeed()	
	Global.rng.seed = int(new_text)
	seed_dynamic_lbl.set_text(str(Global.rng.seed))
	
# "Random seed" button
func _on_random_seed_btn_pressed() -> void:
	resetSeed()	
	Global.rng.randomize()
	seed_dynamic_lbl.set_text(str(Global.rng.seed))
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()



# "All at once" checkbox
func _on_all_at_once_pressed() -> void:
	Global.modeAllAtOnce = true
	Global.modePickCustom = false
	resetSeed()	
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()

# "One at a time" checkbox
func _on_one_at_a_time_pressed() -> void:
	Global.modeAllAtOnce = false
	Global.modePickCustom = false
	resetSeed()
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()

# "Pick" checkbox
func _on_pick_mode_pressed() -> void:
	Global.modePickCustom = true
	Global.modeAllAtOnce = false
	resetSeed()	

# "Act 1" checkbox
func _on_act_one_limit_pressed() -> void:
	Global.endAtActOne = true
	Global.endAtActTwo = false
	resetSeed()
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()


# "Act 2" checkbox
func _on_act_two_limit_pressed() -> void:
	Global.endAtActTwo = true
	Global.endAtActOne = false
	resetSeed()
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()

# "Act 3" checkbox
func _on_act_three_limit_pressed() -> void:
	Global.endAtActOne = false
	Global.endAtActTwo = false
	resetSeed()
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()

# "Include all bosses" checkbox
func _on_all_bosses_button_pressed() -> void:
	Global.settingAllBosses = not Global.settingAllBosses
	resetSeed()
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()

# "Include hard skips" checkbox
func _on_hard_skips_button_pressed() -> void:
	Global.settingHardSkips = not Global.settingHardSkips
	resetSeed()
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()

# "Show warnings" checkbox
func _on_warning_check_box_pressed() -> void:
	Global.showWarnings = not Global.showWarnings
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
	checkButtons()
	load_splash.hide()

# "GMS before S&S" checkbox
func _on_double_gms_pressed() -> void:
	Global.settingDoubleGMS = not Global.settingDoubleGMS
	resetSeed()
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()

# "No Black Thread versions" checkbox
func _on_black_thread_bosses_pressed() -> void:
	Global.settingNoBlackThreads = not Global.settingNoBlackThreads
	resetSeed()
	if Global.showWarnings: 
		load_splash.show()
		await get_tree().create_timer(0.1).timeout
		createSeedLookahead()
		load_splash.hide()

# "Copy Seed" button
func _on_copy_seed_pressed() -> void:
	DisplayServer.clipboard_set(str(Global.rng.seed))

# "Copy Bosslist" button
func _on_copy_seed_2_pressed() -> void:
	var bossArrayString = "Moss Mother 1"
	for i in defeatedBossesStringArray:
		bossArrayString += "\n" + i
	DisplayServer.clipboard_set(bossArrayString)

# "Info" button
func _on_info_button_pressed() -> void:
	main_menu.visible = not main_menu.visible
	info_menu.visible = not info_menu.visible

# Debug input
func _on_picker_text_submitted(new_text: String) -> void:
	var dict = "o"
	var item = new_text
	var attr = "Action Taken"
	print("dict: " + dict + "  item: "+item+"  attr: "+attr)
	if dict == "o":
		Logic.actions[item][attr] = not Logic.actions[item][attr]
	if dict == "r":
		Logic.reqs[item][attr] = not Logic.reqs[item][attr]
	setTextDebug()

# Debug button
func _on_button_pressed() -> void:
	var loopnum = 10
	var loopydoop = 0
	while loopydoop < loopnum:
		restartDebug()
		generateDebug()
		print(defeatedBossesStringArray.size()+1 ,"       ", Global.rng.seed, "    Skips:",Global.settingHardSkips, "    Double:",Global.settingDoubleGMS, "   Black:",Global.settingNoBlackThreads)
		if defeatedBossesStringArray.size()+1 != 45:
			if Global.settingDoubleGMS == true:
				if defeatedBossesStringArray.size()+1 != 46:
					print("ERROR!!!")
			else: print("ERROR!!!")
		loopydoop += 1
	
	Global.settingHardSkips = true
	Global.settingDoubleGMS = false
	Global.settingNoBlackThreads = false
	
	
	loopydoop = 0
	while loopydoop < loopnum:
		restartDebug()
		generateDebug()
		print(defeatedBossesStringArray.size()+1 ,"       ", Global.rng.seed, "    Skips:",Global.settingHardSkips, "    Double:",Global.settingDoubleGMS, "   Black:",Global.settingNoBlackThreads)
		if defeatedBossesStringArray.size()+1 != 45:
			if Global.settingDoubleGMS == true:
				if defeatedBossesStringArray.size()+1 != 46:
					print("ERROR!!!")
			else: print("ERROR!!!")
		loopydoop += 1

	Global.settingHardSkips = false
	Global.settingDoubleGMS = true
	Global.settingNoBlackThreads = false
	
	
	loopydoop = 0
	while loopydoop < loopnum:
		restartDebug()
		generateDebug()
		print(defeatedBossesStringArray.size()+1 ,"       ", Global.rng.seed, "    Skips:",Global.settingHardSkips, "    Double:",Global.settingDoubleGMS, "   Black:",Global.settingNoBlackThreads)
		if defeatedBossesStringArray.size()+1 != 45:
			if Global.settingDoubleGMS == true:
				if defeatedBossesStringArray.size()+1 != 46:
					print("ERROR!!!")
			else: print("ERROR!!!")
		loopydoop += 1

	Global.settingHardSkips = true
	Global.settingDoubleGMS = true
	Global.settingNoBlackThreads = false
	
	
	loopydoop = 0
	while loopydoop < loopnum:
		restartDebug()
		generateDebug()
		print(defeatedBossesStringArray.size()+1 ,"       ", Global.rng.seed, "    Skips:",Global.settingHardSkips, "    Double:",Global.settingDoubleGMS, "   Black:",Global.settingNoBlackThreads)
		if defeatedBossesStringArray.size()+1 != 45:
			if Global.settingDoubleGMS == true:
				if defeatedBossesStringArray.size()+1 != 46:
					print("ERROR!!!")
			else: print("ERROR!!!")
		loopydoop += 1

	Global.settingHardSkips = false
	Global.settingDoubleGMS = false
	Global.settingNoBlackThreads = true
	
	
	loopydoop = 0
	while loopydoop < loopnum:
		restartDebug()
		generateDebug()
		print(defeatedBossesStringArray.size()+1 ,"       ", Global.rng.seed, "    Skips:",Global.settingHardSkips, "    Double:",Global.settingDoubleGMS, "   Black:",Global.settingNoBlackThreads)
		if defeatedBossesStringArray.size()+1 != 45:
			if Global.settingDoubleGMS == true:
				if defeatedBossesStringArray.size()+1 != 46:
					print("ERROR!!!")
			else: print("ERROR!!!")
		loopydoop += 1

	Global.settingHardSkips = true
	Global.settingDoubleGMS = false
	Global.settingNoBlackThreads = true
	
	
	loopydoop = 0
	while loopydoop < loopnum:
		restartDebug()
		generateDebug()
		print(defeatedBossesStringArray.size()+1 ,"       ", Global.rng.seed, "    Skips:",Global.settingHardSkips, "    Double:",Global.settingDoubleGMS, "   Black:",Global.settingNoBlackThreads)
		if defeatedBossesStringArray.size()+1 != 45:
			if Global.settingDoubleGMS == true:
				if defeatedBossesStringArray.size()+1 != 46:
					print("ERROR!!!")
			else: print("ERROR!!!")
		loopydoop += 1

	Global.settingHardSkips = false
	Global.settingDoubleGMS = true
	Global.settingNoBlackThreads = true
	
	
	loopydoop = 0
	while loopydoop < loopnum:
		restartDebug()
		generateDebug()
		print(defeatedBossesStringArray.size()+1 ,"       ", Global.rng.seed, "    Skips:",Global.settingHardSkips, "    Double:",Global.settingDoubleGMS, "   Black:",Global.settingNoBlackThreads)
		if defeatedBossesStringArray.size()+1 != 45:
			if Global.settingDoubleGMS == true:
				if defeatedBossesStringArray.size()+1 != 46:
					print("ERROR!!!")
			else: print("ERROR!!!")
		loopydoop += 1

	Global.settingHardSkips = true
	Global.settingDoubleGMS = true
	Global.settingNoBlackThreads = true
	
	
	loopydoop = 0
	while loopydoop < loopnum:
		restartDebug()
		generateDebug()
		print(defeatedBossesStringArray.size()+1 ,"       ", Global.rng.seed, "    Skips:",Global.settingHardSkips, "    Double:",Global.settingDoubleGMS, "   Black:",Global.settingNoBlackThreads)
		if defeatedBossesStringArray.size()+1 != 45:
			if Global.settingDoubleGMS == true:
				if defeatedBossesStringArray.size()+1 != 46:
					print("ERROR!!!")
			else: print("ERROR!!!")
		loopydoop += 1




func restartDebug():
	resetSeed()
	Global.rng.randomize()
	seed_dynamic_lbl.set_text(str(Global.rng.seed))
	if Global.showWarnings: createSeedLookahead()

func generateDebug():
		Global.chooseRandomBoss()
		updateBossListFull()
		full_order_list.set_text(fullOrderUIString)
		updatePossibleNext()


# Debug menu text setter
func setTextDebug():
	var optText: String = ""
	for item in Logic.actions:
		optText += str(Logic.actions[item]["Action Name"])
		optText += " - "
		optText += str(Logic.actions[item]["Action Taken"])
		optText += "\n"
	opt_list.set_text(optText)
	var reqText: String = ""
	for item in Logic.reqs:
		reqText += str(Logic.reqs[item]["req name"])
		reqText += " - "
		reqText += str(Logic.reqs[item]["req met"])
		reqText += "\n"
	req_list.set_text(reqText)


func _on_history_menu_go_pressed() -> void:
	settings_menu.hide()
	history_menu.show()


func _on_return_button_pressed() -> void:
	history_menu.hide()
	settings_menu.show()
