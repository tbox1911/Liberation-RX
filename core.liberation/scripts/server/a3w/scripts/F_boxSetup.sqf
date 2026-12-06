// Setup Ammo Box

if (!isServer) exitWith {};
params ["_type", "_pos", "_locked"];

private _spawn_pos = [_pos, 3, -1, 50, false] call F_findSafePlace;
if (count _spawn_pos == 0) exitWith {};

private _box = createVehicle [_type, zeropos, [], 100, "CAN_COLLIDE"];
_box allowDamage false;
_box addMPEventHandler ["MPKilled", {_this spawn kill_manager}];
[_box, _spawn_pos] call F_fixPosObject;
[_box] call F_clearCargo;

if (isNil "_locked") then { _locked = false};
if (_locked) then {
	_box setVariable ["R3F_LOG_disabled", true, true];
	_box setVariable ["GRLIB_vehicle_owner", "server", true];
	[_box] call F_aceLockVehicle;
} else {
	_box setVariable ["R3F_LOG_disabled", false, true];
	_box setVariable ["GRLIB_vehicle_owner", "", true];
	[_box] call F_aceInitVehicle;
};

if (["A3_", GRLIB_mod_west, true] call F_startsWith && _type == basic_weapon_typename) then {
	private _box_refill = selectRandom ["mission_Ammo","mission_USLaunchers","mission_USSpecial","mission_Main_A3snipers","mission_Ammo"];
	[_box, _box_refill] call fn_refillbox;
};

sleep 0.5;
_box spawn { sleep 3; _this allowDamage true };
_box;
