// launchOperation.sqf //

_null=[] spawn { 

	waitUntil { (Alpha_loaded and Bravo_loaded and Charlie_loaded and Delta_loaded and LaunchOperation) || ((vehicle player != player) and LaunchOperation) };
	taskHint ["Insert at LZ", [0, 250, 0, 1], "taskCurrent"];
	tskInsertLZ setTaskState "ASSIGNED";
	missionNamespace setVariable ["tskInsertLZpv",3];
	player setCurrentTask tskInsertLZ;
	hintSilent parseText format ["<t color='#00FF00' size='2.0'>Start The Operation!</t>"];
	if (!isEngineOn Echo1_AH6J_1) then {  
		Echo1_AH6J_1 engineOn true;
		(driver Echo1_AH6J_1) action ["engineOn", Echo1_AH6J_1];  
	};
	if (!isEngineOn Echo1_AH6J_2) then { 
		Echo1_AH6J_2 engineOn true; 
		(driver Echo1_AH6J_2) action ["engineOn", Echo1_AH6J_2];
	}; 
	StartedMission = true; publicVariable "StartedMission"; 
};
