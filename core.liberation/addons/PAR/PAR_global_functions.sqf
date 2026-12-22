// PAR Global Functions - Client side
PAR_AI_Manager = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_AI_Manager.sqf";
PAR_fn_911 = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_911.sqf";
PAR_fn_addActions = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_addAction.sqf";
PAR_fn_checkMedic = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_checkMedic.sqf";
PAR_fn_death = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_death.sqf";
PAR_fn_eject = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_eject.sqf";
PAR_fn_heal = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_heal.sqf";
PAR_fn_medic = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_medic.sqf";
PAR_fn_medicRecall = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_medicRecall.sqf";
PAR_fn_medicRelease = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_medicRelease.sqf";
PAR_fn_nearestMedic = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_nearestMedic.sqf";
PAR_fn_playerWounded = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_playerWounded.sqf";
PAR_fn_revive_ui = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_revive_ui.sqf";
PAR_fn_sortie = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_sortie.sqf";
PAR_fn_unconscious = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_fn_unconscious.sqf";
// PAR_is_wounded = compileFinal preprocessFileLineNumbers "addons\PAR\PAR_is_wounded.sqf";  // moved to shared

PAR_deathSound = {
	params ["_unit"];
	private _deathsound = format ["A3\sounds_f\characters\human-sfx\P%1\hit_max_%2.wss", selectRandom ["03","04","05","06","07","08","09","10","11","12","13","14","15","16","17","18"], selectRandom [1,2,3]];
	playSound3D [_deathsound, _unit, false, getPosASL _unit, 4, 1, 300];
};

PAR_protected_units = {
	params ["_unit"];
	private _my_squad = player getVariable ["my_squad", grpNull];
	if (isNil "_unit") then {
		((PAR_AI_bros + units _my_squad) select { alive _x });
	} else {
		if (_unit in PAR_AI_bros || _unit == player) then {
			(PAR_AI_bros select { alive _x });
		} else {
			(units _my_squad select { alive _x });
		};
	};
};

PAR_unblock_AI = {
	// Unblock unit(s) 0-8-1
	params ["_unit_array"];
	if (player getVariable ["SOG_player_in_tunnel", false]) exitWith {};
	if (isNull (objectParent player) && count _unit_array == 0) then {
		if (surfaceIsWater (getPos player)) then {
			player setPosASL ([getPosASL player, 5] call F_getRandomPos);
			player switchMove "";
			player playMoveNow "";
		} else {
			player setPosATL ([getPosATL player, 5] call F_getRandomPos);
		};
	} else {
		{
			_unit = _x;
			if (isNull (objectParent _unit) && (player distance2D _unit) < 50 && !([_unit] call PAR_is_wounded)) then {
				_unit stop true;
				_unit action ["CancelAction", _unit];
				sleep 1;
				_unit doWatch objNull;
				_unit switchmove "";
				_unit disableAI "ALL";
				private _grp = createGroup [GRLIB_side_friendly, true];
				[_unit] joinSilent _grp;
				sleep 0.2;
				unAssignVehicle _unit;
				[_unit] orderGetIn false;
				[_unit] allowGetIn false;
				sleep 0.2;
				if (surfaceIsWater (getPos _unit)) then {
					_unit setPosASL ([getPosASL player, 5] call F_getRandomPos);
				} else {
					_unit setPosATL ([getPosATL player, 5] call F_getRandomPos);
				};
				sleep 0.2;
				_unit stop false;
				_unit enableAI "ALL";
				[_unit] joinSilent (group player);
				_unit action ["CancelAction", _unit];
				sleep 0.2;
				_unit doFollow player;
				if (surfaceIsWater (getPos _unit)) then {
					_unit switchMove "";
					_unit playMoveNow "";
				} else {
					_unit switchMove "AmovPercMwlkSrasWrflDf";
					_unit playMoveNow "AmovPercMwlkSrasWrflDf";
				};
			} else {
				hintSilent "Unit is in a vehicle or is unconscious,\n or is too far. (max 50m)";
			};
		} forEach _unit_array;
	};
};

PAR_abandon_priso = {
	// Abandon selected prisoners 0-8-2
	params ["_unit_array"];
	if (player getVariable ["SOG_player_in_tunnel", false]) exitWith {};
	if ( count _unit_array > 0 ) then {
		{
			_unit = _x;
			if (!isNil {_unit getVariable "GRLIB_is_prisoner"}) then {
				if (isNull (objectParent _unit) && (player distance2D _unit) < 50) then {
					private _grp = createGroup [GRLIB_side_enemy, true];
					[_unit] joinSilent _grp;
					_unit stop true;
					_unit switchMove "";
					_unit setUnitPos "UP";
					sleep 1;
					_unit disableAI "ANIM";
					_unit disableAI "MOVE";
					_anim = "AmovPercMstpSnonWnonDnon_AmovPercMstpSsurWnonDnon";
					[_unit, _anim] remoteExec ["switchMove", 0];
					[_unit, _anim] remoteExec ["playMoveNow", 0];
					_unit setVariable ["GRLIB_is_prisoner", true, true];
				} else {
					hintSilent "Prisoner is in a vehicle or is too far. (max 50m)";
				};
			};
		} forEach _unit_array;
	};
};

PAR_fn_globalchat = {
	params ["_speaker", "_msg"];
	if (isDedicated || !(local _speaker) || _msg == "") exitWith {};
	if (_msg == PAR_AI_old_msg) exitWith {};
	if (_speaker in PAR_AI_bros || isPlayer _speaker) then {
		gamelogic globalChat _msg;
		PAR_AI_old_msg = _msg;
	};
};

PAR_fn_fixPos = {
	params ["_medic", "_wnded"];
	{
		if (local _x) then {
			private _pos = getPosASL _x;
			if (surfaceIsWater _pos) then {
				if (isPlayer _x) then {
					_x switchMove ""; // reset
					_x playMoveNow "";
				} else {
					private _zpos = _pos select 2;
					if (_zpos < -1.2) then { _pos set [2, -1.2 max _zpos] };
					_x setPosASL _pos;
				};
			};
		};
	} forEach [_medic, _wnded];
};

PAR_is_medic = {
	params ["_unit"];
	(getNumber (configOf _unit >> "attendant") == 1);
};

PAR_has_medikit = {
	params ["_unit"];
	(PAR_AidKit in (items _unit) || PAR_Medikit in (items _unit));
};

PAR_public_EH = {
	params ["_EH", "_target"];
	private _killed = _target select 0;
	private _killer = _target select 1;

	// PAR_deathMessage
	if (_EH == "PAR_deathMessage") then {
		if (isPlayer _killed) then {
			if (isNull _killer) then {
				gamelogic globalChat format ["%1 was injured for an unknown reason", name _killed];
			} else {
				gamelogic globalChat format ["%1 was injured by %2", name _killed, name _killer];
			};
		};
	};

	// PAR_tkMessage
	if (_EH == "PAR_tkMessage") then {
		if (isPlayer _killer && isPlayer _killed ) then {
			gamelogic globalChat format ["%1 has committed TK on %2",name _killer, name _killed];
		};
	};
};

PAR_revive_max = {
	params ["_unit"];
	(PAR_ai_revive_max + (GRLIB_rank_level find (rank _unit)));
};

PAR_revive_cur = {
	params ["_unit"];
	(([_unit] call PAR_revive_max) - count (_unit getVariable ["PAR_revive_history", []]));
};

PAR_revive_dec = {
	params ["_unit"];
	private _cur_revive = ([_unit] call PAR_revive_cur);
	private _msg = format ["%1, %2 Revive left.", name _unit, _cur_revive];
	if (_cur_revive == 0) then { _msg = format ["CRITICAL! %1 LAST Revive !!", name _unit] };
	[_unit, _msg] call PAR_fn_globalchat;
	private _history = _unit getVariable ["PAR_revive_history", []];
	_history pushBack round (time + PAR_AI_recover_revive);
	_unit setVariable ["PAR_revive_history", _history];
};

PAR_spawn_gargbage = {
	params ["_target"];
	private _pos = getPos _target;
	if (surfaceIsWater _pos) exitWith {};
	if (_pos select 2 > 10) exitWith {};
	private _grbg = createVehicle [(selectRandom PAR_MedGarbage), _pos, [], 0, "CAN_COLLIDE"];
	_grbg spawn {sleep (60 + floor(random 30)); deleteVehicle _this};
};

PAR_spawn_blood = {
	params ["_target"];
	private _pos = getPos _target;
	if (surfaceIsWater _pos) exitWith {objNull};
	if (_pos select 2 > 10) exitWith {objNull};
	private _grbg = createVehicle [(selectRandom PAR_BloodSplat), _pos, [], 0, "CAN_COLLIDE"];
	_grbg;
};

PAR_init_grave = {
	// Grave Box
	PAR_grave_box = createVehicle [PAR_grave_box_typename, ([] call F_getFreePos), [], 0, "NONE"];
	[PAR_grave_box, playerbox_cargospace] remoteExec ["setMaxLoad", 2];
	PAR_grave_box allowDamage false;
	PAR_grave_box enableSimulationGlobal false;
	PAR_grave_box setVariable ["R3F_LOG_disabled", true, true];
	PAR_grave_box setVariable ["GRLIB_vehicle_owner", PAR_Grp_ID, true];
	player setvariable ["PAR_grave_box", PAR_grave_box, true];
	PAR_backup_loadout = [];
	PAR_weapons_state = ["", "", ""];

	// Grave Marker
	_marker = createMarkerLocal ["PAR_grave_box_marker", markers_reset];
	_marker setMarkerShapeLocal "ICON";
	_marker setMarkerTypeLocal "KIA";
	_marker setMarkerTextlocal format ["%1's Grave.", name player];

	// Grave Name
	addMissionEventHandler ["Draw3D",{
		private _near_grave = nearestObjects [player, PAR_graves, 2];
		if (count (_near_grave) > 0) then {
			private _grave = _near_grave select 0;
			private _grave_pos = ASLToAGL getPosASL _grave;
			drawIcon3D [getMissionPath "res\skull.paa", [1,1,1,1], _grave_pos vectorAdd [0, 0, 1], 2, 2, 0, (_grave getVariable ["PAR_grave_message", ""]), 2, 0.05, "RobotoCondensed", "center"];
		};
	}];
};

// AI Section
PAR_fn_AI_Damage_EH = {
	params ["_unit"];
	if (_unit getVariable ["PAR_EH_Installed", false]) exitWith {};
	_unit setVariable ["PAR_EH_Installed", true];
	[_unit] call player_EHP;
	[_unit] call player_EH;
	_unit addMPEventHandler ["MPKilled", {_this spawn kill_manager}];
	_unit setVariable ["PAR_isUnconscious", false, true];
	_unit setVariable ["ACE_isUnconscious", false, true];
	_unit setVariable ["PAR_isDragged", 0, true];
	_unit setVariable ["PAR_Grp_AI", group _unit];
	_unit setVariable ["ace_sys_wounds_uncon", false];
	_unit setVariable ["PAR_AI_score", ((GRLIB_rank_level find (rank _unit)) + 1) * 5, true];
	_unit setVariable ["PAR_revive_history", []];
	_unit setVariable ["GRLIB_can_speak", true, true];
	[_unit] remoteExec ["PAR_fn_addActions", 0, _unit];
};
