params ["_vehicle"];
if (isNil "_vehicle") exitWith {};

GRLIB_vehicle_lock = false;

[_vehicle] call F_vehicleGetOwnership;
[_vehicle, "unlock"] call F_vehicleLock;

hintSilent format [localize "STR_DO_UNLOCK", [typeOf _vehicle] call F_getLRXName];

if (typeOf _vehicle in uavs_vehicles) then {
	player enableUAVConnectability [_vehicle, true];
};

sleep 0.5;
GRLIB_vehicle_lock = true;
