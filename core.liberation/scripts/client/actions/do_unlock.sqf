params ["_vehicle"];
if (isNil "_vehicle") exitWith {};

GRLIB_vehicle_lock = true;

private _lock_timer = 1;
if (local _vehicle) then {
	[_vehicle, "unlock"] call F_vehicleLock;
} else {
	[_vehicle, "unlock"] remoteExec ["F_vehicleLock", 2];
	sleep 1;
	gamelogic globalChat format ["%1 request control of %2...", name player, [_vehicle] call F_getLRXName];
	[_vehicle , clientOwner] remoteExec ["setOwner", 2];
	_lock_timer = 10;
};

{_x reveal [_vehicle, 4]} forEach (groups GRLIB_side_friendly);

hintSilent format [localize "STR_DO_UNLOCK", [typeOf _vehicle] call F_getLRXName];

if (typeOf _vehicle in uavs_vehicles) then {
	player enableUAVConnectability [_vehicle, true];
};

sleep _lock_timer;
GRLIB_vehicle_lock = false;
