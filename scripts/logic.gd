extends Node

#dictionaries
var optionResource = preload("res://resources/opt_file.tres")
var reqResource = preload("res://resources/req_file.tres")
var actions = optionResource.optionDictionary.duplicate(true)
var reqs = reqResource.reqDic.duplicate(true)



#integer dictionary

var integerDict: Dictionary[String,int] = {
	"Old Hearts": 0,
	"Keys Collected": 0,
	"Keys Used": 0,
	"Keys Inventory": 0,
	"Fleas": 0,
	"Maps": 0,
	"Bells": 0,
	"Melodies": 0,
	"Cogheart Pieces": 0,
	"Songclave Wishes": 0
}

#other stuff

var skipSkills: bool = false

#wish function for cleaner code structure

func wishCheck(wishName):
	var counter: int = 0
	if reqs[wishName]["req met"]:
		counter += 1
	return counter

#dictionary storage

var itemDic: Dictionary = {}
var optionName: String = ""
var optionActionTaken: bool = false
var optionAvailable: bool = false
var optionAreaUnlocked: bool = false
var optionNotPenalized: bool = false
var optionAutoExecute: bool = false
var optionCumulative: bool = false
var optionIsExclusive: bool = false
var reqDic: Dictionary = {}
var reqName: String = ""
var reqMet: bool = false
var reqCall: String = ""
var timeTravelBosses: Array = []

# Checks If Conditions for actions has been met
func updateActionConditions():
	for item in actions:
		var excludeArray = []
		for remover in actions[item]["Removers"]:
			if remover != null && not remover.is_empty():
				excludeArray.append(reqs[remover]["req met"])
		if excludeArray.has(true):
			actions[item]["Available"] = false
		else:
			var includeArray = []
			for includer in actions[item]["Conditions"]:
				if includer != null:
					includeArray.append(reqs[includer]["req met"])
			if includeArray.has(false):
					actions[item]["Available"] = false
			else:
				actions[item]["Available"] = true




# Checks if Actions that auto-execute are ready, ands takes those actions, 
# Sets req met in req dictionary for all actions taken,
# Removes event conditions for irrelevent actions 
## (ex. makes entering Sinner's Road chosen automatically if you've already beaten Lace 1, no need to continue checking that req)
func updateAutoActions():
	for item in actions:
		itemDic = actions[item]
		optionAvailable = itemDic["Available"]
		optionAreaUnlocked = itemDic["Area Unlocked"]
		optionNotPenalized = itemDic["Not Penalized"]
		optionAutoExecute = itemDic["Auto Execute"]
		optionIsExclusive = itemDic["Is Exclusive"]
		optionCumulative = itemDic["Cumulative"]
		optionName = itemDic["Action Name"]
		optionActionTaken = itemDic["Action Taken"]
		if not optionIsExclusive:
			reqCall = optionName.left(-4)
		else: reqCall = optionName
		if (optionAvailable && optionAreaUnlocked) && (optionNotPenalized || (optionAutoExecute)):
			actions[item]["Action Taken"] = true
			if reqs.has(reqCall):
				reqs[reqCall]["req met"] = true
		if optionIsExclusive == false && optionCumulative == false && reqs.has(reqCall):
			reqDic = reqs[reqCall]
			reqMet = reqDic["req met"]
			if reqMet:
				actions[item]["Action Taken"] = true
		if optionActionTaken && reqs.has(reqCall):
			reqs[reqCall]["req met"] = true
		if actions[item]["Action Taken"]:
			narrowRemovers(optionName)

# Updates which actions are available
func updateActionReady():
	for item in actions:
		if actions[item]["Available"] && actions[item]["Area Unlocked"]:
			actions[item]["Action Ready"] = true
		else: actions[item]["Action Ready"] = false

# Checks if the area requirement for every action is met, 
# Sets in that case Area Unlocked to true
func updateLocationValues():
	var lookupValue: String = ''
	var lookupBool: bool = false
	for item in actions:
		if actions[item]["Location"] == "MOSS GROTTO":
			actions[item]["Area Unlocked"] = true
		else:
			lookupValue = 'Go to ' + actions[item]["Location"]
			lookupBool = reqs[lookupValue]["req met"]
			actions[item]["Area Unlocked"] = lookupBool
			
# Checks if the requirements for accumulative checks have been met
func updateSpecReqs():
	if integerDict["Old Hearts"] >= 3:
		reqs["3 Old Hearts"]["req met"] = true
	if integerDict["Fleas"] >= 5:
		reqs["5 Fleas"]["req met"] = true
	if reqs["Go to BLASTED STEPS"]["req met"] || reqs["Go to SINNERS ROAD"]["req met"] || reqs["Go to WEAVENEST ATLA"]["req met"]:
		reqs["Lace 1 Disappear"]["req met"] = true
	if reqs["Go to GREYMOOR w Flea Caravan"]["req met"] || reqs["Go to BELLHART"]["req met"]:
		reqs["Moorwing 1 Disappear"]["req met"] = true
	if skipSkills == true:
		reqs["Skip Skills"]["req met"] = true
	if integerDict["Maps"] == 14:
		reqs["All Shakras Maps"]["req met"] = true
	if integerDict["Melodies"] >= 2:
		reqs["2 Melodies"]["req met"] = true
	if integerDict["Melodies"] == 3:
		reqs["Threefold Song"]["req met"] = true
	if integerDict["Bells"] == 5:
		reqs["5 Bells"]["req met"] = true
	if integerDict["Cogheart Pieces"] == 3:
		reqs["3 Cogheart Pieces"]["req met"] = true
	if integerDict["Songclave Wishes"] >= 2:
		reqs["2 Songclave Wishes"]["req met"] = true
	if integerDict["Songclave Wishes"] >= 4:
		reqs["4 Songclave Wishes"]["req met"] = true
	if integerDict["Songclave Wishes"] >= 5:
		reqs["5 Songclave Wishes"]["req met"] = true
	if reqs["Go to WORMWAYS"]["req met"] == true && integerDict["Keys Collected"] == 1 && reqs["Simple Key Used In Deep Docks"]["req met"] == false:
		reqs["Simple Key Used In Wormways"]["req met"] = true
	if actions["Go to FAR FIELDS Key"]["Action Taken"] == true && integerDict["Keys Collected"] == 1 && reqs["Simple Key Used In Wormways"]["req met"] == false: 
		reqs["Simple Key Used In Deep Docks"]["req met"] = true
	if integerDict["Keys Inventory"] > 0:
		reqs["1 Simple Key"]["req met"] = true
	if integerDict["Keys Inventory"] < 1:
		reqs["1 Simple Key"]["req met"] = false

# Updates the areas currently unlocked
func updateAreaReqs():
	for item in reqs:
		var boolArray = []
		if reqs[item]["req name"].begins_with("Go to"):
			for action in actions:
				if actions[action]["Action Name"].begins_with(reqs[item]["req name"]):
					boolArray.append(actions[action]["Action Taken"])
			if boolArray.has(true):
				reqs[item]["req met"] = true
			else: reqs[item]["req met"] = false
						

# Updates the integer dictionary
func updateIntegerReqs():
	#Old hearts
	var accHearts: int = 0
	for item in actions:
		if actions[item]["Action Name"].ends_with("Heart") && actions[item]["Action Taken"]:
			accHearts += 1
	integerDict["Old Hearts"] = accHearts
	#Simple Keys Aquired
	var accKeys: int = 0
	for item in actions:
		if actions[item]["Action Name"].begins_with("Simple Key") && actions[item]["Action Taken"]:
			accKeys += 1
	integerDict["Keys Collected"] = accKeys
	#Simple Keys Used
	var accUsedKeys = 0
	for item in actions:
		if actions[item]["Conditions"].has("1 Simple Key") && actions[item]["Action Taken"]:
			accUsedKeys += 1
	integerDict["Keys Used"] = accUsedKeys
	#Keys in inventory
	integerDict["Keys Inventory"] = accKeys - accUsedKeys
	#Fleas Rescued
	var accFleas: int = 0
	for item in actions:
		if actions[item]["Action Name"].begins_with("Flea") && actions[item]["Action Taken"]:
			accFleas += 1
	integerDict["Fleas"] = accFleas
	#Bells rung
	var accBells: int = 0
	for item in actions:
		if actions[item]["Action Name"].ends_with("Bell") && actions[item]["Action Taken"]:
			accBells += 1
	if actions["Deep Docks Bell Bss"]["Action Taken"] || actions["Deep Docks Bell Skp"]["Action Taken"]:
		accBells += 1
	integerDict["Bells"] = accBells
	#Maps Aquired
	var accMaps: int = 0
	for item in actions:
		if actions[item]["Action Name"].ends_with("Map") && actions[item]["Action Taken"]:
			accMaps += 1
	integerDict["Maps"] = accMaps
	#Melodies Aquired
	var accMelodies: int = 0
	for item in actions:
		if actions[item]["Action Name"].ends_with("Melody") && actions[item]["Action Taken"]:
			accMelodies += 1
	integerDict["Melodies"] = accMelodies
	#Cogheart Pieces Aquired
	var accCoghearts: int = 0
	for item in actions:
		if actions[item]["Action Name"].begins_with("Cogheart Piece") && actions[item]["Action Taken"]:
			accCoghearts += 1
	integerDict["Cogheart Pieces"] = accCoghearts
	#Songclave Wishes Granted
	var accWishes: int = 0
	accWishes += wishCheck("Balm for the Wounded Wish END")
	accWishes += wishCheck("Building Up Songclave Wish")
	accWishes += wishCheck("The Wandering Merchant Wish")
	accWishes += wishCheck("Fine Pins Wish")
	accWishes += wishCheck("Strengthening Songclave Wish")
	accWishes += wishCheck("The Lost Merchant Wish")
	accWishes += wishCheck("Final Audience Wish")
	accWishes += wishCheck("Silk and Soul Wish")
	accWishes += wishCheck("Cloaks of the Choir Wish")
	accWishes += wishCheck("The Wailing Mother Wish")
	accWishes += wishCheck("Pain Anguish and Misery Wish")
	integerDict["Songclave Wishes"] = accWishes

# Removes irrelevant removers
func narrowRemovers(actionTaken):
	if Global.removerArray.has(actionTaken):
		for action in Logic.actions:
			if Logic.actions[action]["Removers"].has(actionTaken):
				Logic.actions[action]["Removers"] = [actionTaken]

# Helper Function for getting an array of actions with a set value
func nestedDictFilter(dict: Dictionary,key: String,condition: Variant) -> Array:
	var returnArray = []
	for item in dict:
		if dict[item][key] == condition:
			returnArray.append(item)
	return returnArray

#Helper Function for looking up values from a set array
func nestedDictLookup(dict: Dictionary,input: Array, key: String) -> Array:
	var returnArray = []
	for item in input:
		returnArray.append(dict[item][key])
	return returnArray

# Main function for finding possible bosses. Uses recursive functions to check which bosses are available if one of the non-boss actions are taken.
## EDITOR NOTES: 	This was the problem I was struggling with the most, especially since creating 
##					new copies of dictionaries felt a like it could go out of hand. The end result
##					is satisfying as heck though. It is slow when there are many paths to take,
##					some calculation times go up to 10 seconds, but often it is a lot quicker. Don't
##					know if I should be "proud" of this piece of code, but as someone just starting
##					programming, I am so excited I actually manage to solve this problem. 
func timeTraveler():
	# Updates dictionaries and actions available to make sure it is up to date.
	Global.updateDictionaries()
	Global.getAvailableActions()
	# What n to start the loop at on the first layer
	var masterItemToLoop = Global.actionReadyArray.size()
	# Create copies of current dictionaries and arrays to reset after the function is done
	var savedOptions = actions.duplicate(true)
	var savedReqs = reqs.duplicate(true)
	var savedIntegers = integerDict.duplicate(true)
	var savedActionReadyArray = Global.actionReadyArray.duplicate(true)
	var savedPrevActions = Global.prevActionsArray.duplicate(true)
	var savedNextAction = String(Global.nextAction)
	var savedCurrAction = Global.currActionsArray.duplicate(true)
	# Start first layer
	timeLoop(masterItemToLoop)
	# Reset values to what it was before
	actions = savedOptions
	reqs = savedReqs
	integerDict = savedIntegers
	Global.actionReadyArray = savedActionReadyArray
	Global.prevActionsArray = savedPrevActions
	Global.nextAction = savedNextAction
	Global.currActionsArray = savedCurrAction
	# Remove duplicates
	var timeTravelBufferArray = timeTravelBosses.duplicate(true)
	for item in timeTravelBufferArray:
		if timeTravelBosses.count(item) > 1:
			timeTravelBosses.erase(item)

# Recursion sub-function
func timeLoop(n):
	# save current instace of dictionaries to restore later
	var echoOptions = actions.duplicate(true)
	var echoReqs = reqs.duplicate(true)
	var echoIntegers = integerDict.duplicate(true)
	var echoActionReadyArray = Global.actionReadyArray.duplicate(true)
	var echoPrevActions = Global.prevActionsArray.duplicate(true)
	var echoNextAction = String(Global.nextAction)
	var echoCurrAction = Global.currActionsArray.duplicate(true)
	var loopBreak = false
	while loopBreak == false:
		# n == paths available & not completely checked
		if n != 0:
			# Runs basically the normal boss randomizer, but chooses the first item every time.
			Global.nextAction = Global.actionReadyArray[0]
			var actionType = Logic.actions[Global.nextAction]["Action Type"]
			# If taken action is a boss, add it to the final boss array, then remove the action, lower n by 1 and go to next action
			if actionType == "Boss":
				timeTravelBosses.append(Global.nextAction)
				Global.actionReadyArray.erase(Logic.actions[Global.nextAction]["Action Name"])
				n -= 1
			# If taken action is not a boss, takes that action, add it to the arrays like normal, checks next available actions and go down path into new loop.
			if actionType != "Boss":
				Logic.actions[Global.nextAction]["Action Taken"] = true				
				Global.prevActionsArray.append(Logic.actions[Global.nextAction]["Action Name"])
				Global.currActionsArray.append(Logic.actions[Global.nextAction]["Action Name"])
				Global.actionReadyArray.erase(Logic.actions[Global.nextAction]["Action Name"])
				Global.nextAction = ""
				Global.updateDictionaries()
				Global.getAvailableActions()
				var itemToLoop = Global.actionReadyArray.size()
				timeLoop(itemToLoop)
				# After pathway is checked fully, lower n by 1, and go to next item
				n -= 1
		# When n == 0, all paths have been checked, so it resets dictionaries to the state it started in, so it syncs with next item in layer above
		else: 
			actions = echoOptions
			reqs = echoReqs
			integerDict = echoIntegers
			Global.actionReadyArray = echoActionReadyArray
			Global.prevActionsArray = echoPrevActions
			Global.nextAction = echoNextAction
			Global.currActionsArray = echoCurrAction
			loopBreak = true
	return
