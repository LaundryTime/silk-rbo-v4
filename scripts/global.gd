extends Node 

# Seed and rng
var rng = RandomNumberGenerator.new()

# Boss tracking Variables 
var nextAction = ""
var prevActionsArray = []
var currActionsArray = []
var actionReadyArray = []
var removerArray = []

# counter variables for performance checking
var start = Time.get_ticks_usec()
var end = Time.get_ticks_usec()

# Other settings bools
var modeAllAtOnce: bool = true
var settingDoubleGMS: bool = false
var settingNoBlackThreads: bool = false
var endAtActOne: bool = false
var endAtActTwo: bool = false
var settingAllBosses: bool = false
var settingHardSkips: bool = false
var modePickCustom: bool = false
var showWarnings: bool = false



##### MAIN FUNCTIONS

# Main function for randomizing boss order
func chooseRandomBoss(): # ~2,3 sec
	var loopBreak = false
	updateDictionaries()
	getAvailableActions()
	if modeAllAtOnce == true:
		while loopBreak == false:
			if not actionReadyArray.is_empty():
				nextAction = actionReadyArray[rng.randi_range(0, actionReadyArray.size() - 1)]
				Logic.actions[nextAction]["Action Taken"] = true
				prevActionsArray.append(Logic.actions[nextAction]["Action Name"])
				actionReadyArray.erase(Logic.actions[nextAction]["Action Name"])
				nextAction = ""
				updateDictionaries()
				getAvailableActions()
			else:loopBreak = true
	else: 
		while loopBreak == false:
			if not actionReadyArray.is_empty():
				nextAction = actionReadyArray[rng.randi_range(0, actionReadyArray.size() - 1)]
				Logic.actions[nextAction]["Action Taken"] = true
				prevActionsArray.append(Logic.actions[nextAction]["Action Name"])
				currActionsArray.append(Logic.actions[nextAction]["Action Name"])
				actionReadyArray.erase(Logic.actions[nextAction]["Action Name"])
				var actionType = Logic.actions[nextAction]["Action Type"]
				nextAction = ""
				updateDictionaries()
				getAvailableActions()
				if actionType == "Boss":
					loopBreak = true
			else: loopBreak = true

func chooseCustomBoss(boss):
	nextAction = boss["Action Name"]
	Logic.actions[nextAction]["Action Taken"] = true
	prevActionsArray.append(Logic.actions[nextAction]["Action Name"])
	actionReadyArray.erase(Logic.actions[nextAction]["Action Name"])
	nextAction = ""
	updateDictionaries()
	getAvailableActions()


func updateDictionaries():
	var compareLoop = true
	while compareLoop == true:
		var compareOptions = Logic.actions.duplicate(true) # ~1000
		var compareReqs = Logic.reqs.duplicate(true) # ~200
		var compareInts = Logic.integerDict.duplicate(true) # ~10
		Logic.updateLocationValues()   	## ~500
		Logic.updateSpecReqs()         	## ~20
		Logic.updateAreaReqs()         	## ~6000
		Logic.updateIntegerReqs()      	## ~1500
		Logic.updateActionConditions() 	## ~1000
		Logic.updateAutoActions()       	## ~1500
		Logic.updateActionReady() 		# ~400
		updateRemovers() 			# ~200
		if Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash() && Logic.integerDict.hash() == compareInts.hash():
			compareLoop = false
# Puts Available Actions in the Action Ready Array
func getAvailableActions(): # ~379
	#debugPerformance(0)
	for item in Logic.actions:
		if Logic.actions[item]["Action Ready"] == true && Logic.actions[item]["Action Taken"] == false && not actionReadyArray.has(Logic.actions[item]["Action Name"]) && not prevActionsArray.has(Logic.actions[item]["Action Name"]):
			if not Logic.nestedDictLookup(Logic.actions,prevActionsArray,"StringUI").has(Logic.actions[item]["StringUI"]) || Logic.actions[item]["Action Type"] != "Boss":
				actionReadyArray.append(Logic.actions[item]["Action Name"])
	var actionBufferArray = actionReadyArray.duplicate(true)
	for item in actionBufferArray:
		if Logic.nestedDictLookup(Logic.actions,prevActionsArray,"StringUI").has(Logic.actions[item]["StringUI"]) && not Logic.actions[item]["Action Type"] != "Boss":
			actionReadyArray.erase(item)
		if actionReadyArray.count(item) > 1:
			actionReadyArray.erase(item)
	for item in actionBufferArray:
		if Logic.actions[item]["Action Ready"] == false:
			actionReadyArray.erase(item)

# Create initial remover array
func updateRemovers():
		removerArray = []
		for action in Logic.actions:
			if not Logic.actions[action]["Removers"].is_empty() && not Logic.actions[action]["Action Taken"]:
				for remover in Logic.actions[action]["Removers"]:
					if not removerArray.has(remover):
						removerArray.append(remover) 

# Function that modifies requirements according to current settings
func updateSettingRequirements():
	if endAtActOne:
		for action in Logic.actions:
			if Logic.actions[action]["Action Name"].begins_with("Start Act 2"):
				Logic.actions[action]["Conditions"].append("LOCKED")
			Logic.actions[action]["Removers"].append("Last Judge")
			Logic.actions[action]["Removers"].append("Phantom")
	if endAtActTwo:
		for action in Logic.actions:
			if Logic.actions[action]["Action Name"].begins_with("Start Act 3"):
				Logic.actions[action]["Conditions"].append("LOCKED")
		Logic.actions["Grand Mother Silk"]["Conditions"].erase("Silk and Soul Wish")
	if settingAllBosses:
		var skipArray = []
		var tempReq = ""
		for action in Logic.actions:
			if Logic.actions[action]["Skippable"]:
				for remover in Logic.actions[action]["Removers"]:
					if Logic.actions[action]["Is Exclusive"]:
						tempReq = Logic.actions[action]["Action Name"]
					else: tempReq = Logic.actions[action]["Action Name"].left(-4)
					skipArray.append([remover,tempReq])
		for action in Logic.actions:
			if Logic.actions[action]["Not Penalized"] == false:
				for item in skipArray:
					if Logic.actions[action]["Action Name"].begins_with(item[0]):
						Logic.actions[action]["Conditions"].append(item[1])
	if settingHardSkips:
		Logic.reqs["Skip Skills"]["req met"] = true
	if settingDoubleGMS:
		Logic.actions["Grand Mother Silk SaS"]["Conditions"].erase("LOCKED")
		Logic.actions["Start Act 3"]["Conditions"].append("Grand Mother Silk SaS")
		Logic.actions["Grand Mother Silk"]["Conditions"].erase("Silk and Soul Wish")
	if settingNoBlackThreads:
		for action in Logic.actions:
			if Logic.actions[action]["Black-Threaded"]:
				Logic.actions["Start Act 3"]["Conditions"].append(Logic.actions[action]["StringUI"])


##### DEBUG FUNCTIONS

# Debug function for checking code runtimes
func debugPerformance(mode):
	if mode == 0:
		start = Time.get_ticks_usec()
	if mode == 1:
			end = Time.get_ticks_usec()
			var worker_time = (end-start)/1000000.0
			var stack = get_stack()
			worker_time = (end-start)/1000000.0
			print(worker_time , "    line:"+str(stack[1]["line"]))
			start = Time.get_ticks_usec()
	if mode == 2:
			end = Time.get_ticks_usec()
			var worker_time = (end-start)/1000000.0
			var stack = get_stack()
			worker_time = (end-start)/1000000.0
			print(worker_time , "    line:"+str(stack[1]["line"]))

# Compares dictionary states and finding differences
func debugCompareDicts(optionsnew,optionsold,reqsnew,reqsold):
	var printline = ''
	if str(optionsnew.hash() != optionsold.hash()):
		for item in optionsnew:
			for action in optionsnew[item]:
				if optionsnew[item][action] != optionsold[item][action]:
					printline += ("\n" + str(item) + "\n" + str(action) + "\n" +  "New: " + str(optionsnew[item][action]) + "Old: " + str(optionsold[item][action]) + "\n")
	if str(reqsnew.hash() != reqsold.hash()):
		for item in reqsnew:
			for action in reqsnew[item]:
				if reqsnew[item][action] != reqsold[item][action]:
					printline += ("\n" + str(item) + "\n" + str(action) + "\n" +  "New: " + str(reqsnew[item][action]) + "   Old: " + str(reqsold[item][action])+"\n")
	if printline != '':
		print("-------------------------LOOP START\n\n\n" + printline)

func debugGetAvailableActions():
	var choiceList = "\n AVAILABLE: \n"
	for item in Logic.actions:
		if Logic.actions[item]["Action Ready"] == true && Logic.actions[item]["Action Taken"] == false :
			choiceList += str(Logic.actions[item]["Action Name"] + "\n")
	print(choiceList)
	
func debugCheckOtherReqs():
	var compareLoop = true
	while compareLoop == true:
		var compareOptions = Logic.actions.duplicate(true)
		var compareReqs = Logic.reqs.duplicate(true)
		var stack = get_stack()[1]["line"]
		var stackBool = stack == 170
		Logic.updateLocationValues()   ## UPDATES Options: Area Unlocked	LOOKS	Reqs (Level): req met
		if stackBool && (Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash()) == false: 
			print("UPDATELOCATIONVALUES")
			debugCompareDicts(Logic.actions,compareOptions,Logic.reqs,compareReqs)
		Logic.updateSpecReqs()         ## UPDATES Reqs (Goals): req met		LOOKS	goal variables
		if stackBool && (Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash()) == false: 
			print("UPDATESPECREQS")
			debugCompareDicts(Logic.actions,compareOptions,Logic.reqs,compareReqs)
		Logic.updateAreaReqs()         ## UPDATES Reqs (Level): req met		LOOKS	Options: Action Taken
		if stackBool && (Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash()) == false: 
			print("UPDATEAREAREQS")
			debugCompareDicts(Logic.actions,compareOptions,Logic.reqs,compareReqs)
		Logic.updateIntegerReqs()      ##  UPDATES goal variables			LOOKS	Options: Action Taken
		if stackBool && (Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash()) == false: 
			print("UPDATEINTEGERREQS")
			debugCompareDicts(Logic.actions,compareOptions,Logic.reqs,compareReqs)
		Logic.updateActionConditions() ## UPDATES Options: Available		LOOKS 	Reqs: req met
		if stackBool && (Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash()) == false: 
			print("UPDATEACTIONCONDITIONS")
			debugCompareDicts(Logic.actions,compareOptions,Logic.reqs,compareReqs)
		Logic.updateAutoActions()       ## UPDATES Options: Action Taken		LOOKS	Options: Available
		if stackBool && (Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash()) == false: 
			print("UPDATEAUTOACTION")
			debugCompareDicts(Logic.actions,compareOptions,Logic.reqs,compareReqs)
		Logic.updateActionReady()
		if stackBool && (Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash()) == false: 
			print("UPDATEACTIONREADY")
			debugCompareDicts(Logic.actions,compareOptions,Logic.reqs,compareReqs)
		updateRemovers()
		if stackBool && (Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash()) == false: 
			print("UPDATEREMOVERS")
			debugCompareDicts(Logic.actions,compareOptions,Logic.reqs,compareReqs)
		if Logic.actions.hash() == compareOptions.hash() && Logic.reqs.hash() == compareReqs.hash():
			compareLoop = false
