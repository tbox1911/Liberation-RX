if (!isServer && hasInterface) exitWith {};
params [ "_vehicle", "_cmd", ["_uid",""]];

if (isNil "_vehicle") exitWith {};
if (!alive _vehicle) exitWith {};

private _owner = remoteExecutedOwner;
if (_owner == 0) exitWith {};

_vehicle setOwner _owner;
sleep 0.1;
[_vehicle, _cmd, _uid] remoteExec ["F_vehicleLock", _owner];
