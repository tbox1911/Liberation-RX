params ["_vehicle"];
if (isNil "_vehicle") exitWith {};

GRLIB_vehicle_lock = true;

if (local _vehicle) then {
	[_vehicle, "abandon"] call F_vehicleLock;
} else {
	[_vehicle, "abandon"] remoteExec ["F_vehicleLock", 2];
};

{
    if !(_x getVariable ["GRLIB_vehicle_owner", ""] in ["public", "server"]) then {
        _x setVariable ["GRLIB_vehicle_owner", "", true];
    };
} forEach (_vehicle getVariable ["R3F_LOG_objets_charges", []]) + (_vehicle getVariable ["GRLIB_ammo_vehicle_load", []]);

hintSilent format [localize "STR_DO_ABANDON", [typeOf _vehicle] call F_getLRXName];

sleep 1;
GRLIB_vehicle_lock = false;
