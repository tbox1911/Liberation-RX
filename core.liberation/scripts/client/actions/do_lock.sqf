params ["_vehicle"];
if (isNil "_vehicle") exitWith {};

GRLIB_vehicle_lock = false;

private _new_owner = ((_vehicle getVariable ["GRLIB_vehicle_owner", ""]) != PAR_Grp_ID);

[_vehicle] call F_vehicleGetOwnership;
[_vehicle, "lock", PAR_Grp_ID] call F_vehicleLock;

{
	if !(_x getVariable ["GRLIB_vehicle_owner", ""] in ["public", "server"]) then {
		_x setVariable ["GRLIB_vehicle_owner", PAR_Grp_ID, true];
	};
} forEach (_vehicle getVariable ["R3F_LOG_objets_charges", []]) + (_vehicle getVariable ["GRLIB_ammo_vehicle_load", []]);

if (typeOf _vehicle in uavs_vehicles) then {
	player disableUAVConnectability [_vehicle, true];
	player connectTerminalToUAV objNull;
};

hintSilent format [localize "STR_DO_LOCK", [typeOf _vehicle] call F_getLRXName];

if (_new_owner) then {
	gamelogic globalChat localize "STR_DO_LOCK_MSG";
};

sleep 0.5;
GRLIB_vehicle_lock = true;
