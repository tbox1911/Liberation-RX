params ["_vehicle"];

if (count crew _vehicle > 0) exitWith {};

if (!local _vehicle) then {
	gamelogic globalChat format ["%1 request control of %2...", name player, [_vehicle] call F_getLRXName];
    private _timer = time + 5;
	[_vehicle , clientOwner] remoteExec ["setOwner", 2];
	waitUntil {sleep 1; local _vehicle || time > _timer};
	sleep 3;
};
