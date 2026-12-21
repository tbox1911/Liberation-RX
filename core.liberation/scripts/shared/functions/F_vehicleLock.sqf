params [ "_vehicle", "_cmd", ["_uid",""]];
if (isNull _vehicle) exitWith {};

if (!local _vehicle) then { diag_log format ["--- LRX Error: Vehicle %1 is not local! (%2)", _vehicle, _cmd] };

private _cargo_path = (_vehicle emptyPositions ["Cargo", true]);
private _turret_path = allTurrets [_vehicle, true];

switch (_cmd) do {
	case "lock" : {
		_vehicle lockCargo true;
		_vehicle lockDriver true;
		for "_i" from 0 to _cargo_path do { _vehicle lockCargo [_i, true] };
		{ _vehicle lockTurret [_x, true] } forEach _turret_path;
		_vehicle setVariable ["R3F_LOG_disabled", true, true];
		_vehicle setVariable ["GRLIB_vehicle_owner", _uid, true];
		_vehicle setVariable ["GRLIB_counter_TTL", nil, true];
		_vehicle setVariable ["GRLIB_last_killer", nil, true];
		_vehicle setVariable ["GRLIB_mission_AI", nil, true];
		_vehicle engineOn false;
		_vehicle setVehicleLock "LOCKED";
		[_vehicle , "LOCKED"] remoteExec ["setVehicleLock", 2];
	};
	case "unlock" : {
		_vehicle setVehicleLock "UNLOCKED";
		if (!isServer) then {
			[_vehicle , "UNLOCKED"] remoteExec ["setVehicleLock", 2];
			sleep 1;
		};
		_vehicle lockCargo false;
		_vehicle lockDriver false;
		for "_i" from 0 to _cargo_path do { _vehicle lockCargo [_i, false] };
		{ _vehicle lockTurret [_x, false] } forEach _turret_path;
		_vehicle setVariable ["R3F_LOG_disabled", false, true];
		[_vehicle] spawn F_aceInitVehicle;
	};
	case "abandon" : {
		_vehicle setVehicleLock "UNLOCKED";
		if (!isServer) then {
			[_vehicle , "UNLOCKED"] remoteExec ["setVehicleLock", 2];
			sleep 1;
		};
		_vehicle lockCargo false;
		_vehicle lockDriver false;
		for "_i" from 0 to _cargo_path do { _vehicle lockCargo [_i, false] };
		{ _vehicle lockTurret [_x, false] } forEach _turret_path;
		_vehicle setVariable ["R3F_LOG_disabled", false, true];
		_vehicle setVariable ["GRLIB_vehicle_owner", "", true];
		[_vehicle] spawn F_aceInitVehicle;
		[_vehicle] spawn RPT_fnc_ResetVehicle;
	};
};

// {_x reveal [_vehicle, 4]} forEach (units GRLIB_side_friendly);
