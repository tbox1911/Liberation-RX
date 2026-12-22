/*
  name: pSiKO AI Revive - SP/MP - AI
  aka: PAR Revive

Author:
	[AKH] pSiKO

Description:
	give ablitty to ai to revive player or other ai
  unit sharing the same PAR_Grp_ID revive each others

Instructions:
	ExecVM from init.sqf in your mission directory.
  [] execVM "addons\PAR\PAR_AI_Revive.sqf";

Based on:
  AI REVIVE HEAL SCRIPT SP/MP by Pierre MGI
  at : https://forums.bohemia.net/forums/topic/207522-ai-revive-heal-script-spmp/

  Farooq's Revive by farooqaaa
  at : https://forums.bohemia.net/forums/topic/146926-farooqs-revive/
_________________________________________________________________________*/

if (!hasInterface) exitWith {};

PAR_version = "4.5";
diag_log format ["--- LRX PAR Addon v%1 Loading...", PAR_version];
//player globalChat format ["PAR - pSiKO Ai Revive v%1 loading...", PAR_version];

// Init functions
[] call compile preprocessFileLineNumbers "addons\PAR\PAR_global_functions.sqf";

// Seconds until unconscious unit bleeds out and dies.
// PAR_bleedout = 300;    // from settings
PAR_bleedout_extra = 60;

// Enable info killer message
PAR_EnableDeathMessages = true;

// player AI brothers
PAR_AI_bros = [];
// PAR_ai_revive_max = 7;    // from settings
PAR_AI_recover_revive = (20*60);

// PAR message chat
PAR_AI_old_msg = "";

//------------------------------------------//
PAR_BloodSplat = [
    "BloodPool_01_Large_New_F",
    "BloodPool_01_Medium_New_F",
    "BloodSplatter_01_Large_New_F",
    "BloodSplatter_01_Medium_New_F",
    "BloodSplatter_01_Small_New_F"
];

PAR_MedGarbage = [
    "MedicalGarbage_01_3x3_v1_F",
    "MedicalGarbage_01_3x3_v2_F"
];

PAR_graves = [
	"Land_Grave_rocks_F",
	"Land_Grave_forest_F",
	"Land_Grave_dirt_F"
];

// Init grave
if (PAR_grave == 1) then { [] call PAR_init_grave };

// Init player
// [player] call player_init;

// Init player EH
// [player] call player_EH;

waituntil {sleep 1; !isNil {player getVariable ["GRLIB_Rank", nil]}};

// AI Manager
[] spawn PAR_AI_Manager;

private _enabled = ((["PAR_Revive"] call lrx_getParamValue) != 0);
if (_enabled) then {
	waitUntil {!(isNull (findDisplay 46))};
	if (GRLIB_ACE_medical_enabled) then {
		systemChat localize "STR_PAR_AI_REVIVE_ACE_INITIALIZED";
	} else {
		systemChat localize "STR_PAR_AI_REVIVE_INITIALIZED";
	};
};
