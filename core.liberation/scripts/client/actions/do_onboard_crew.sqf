params ["_target", "_caller", "_actionId", "_arguments"];

private _vehicle = objectParent _target;
if (isNull _vehicle) exitWith {};

gamelogic globalChat format [localize "STR_ONBOARD_ALL_CREW", [_vehicle] call F_getLRXName];

private _list_board = (units _target) select { (isNull objectParent _x) && (_x distance2D _target <= 30) && !([_x] call PAR_is_wounded) };
{ _x moveInAny _vehicle; sleep 0.5 } forEach _list_board;
