params ["_unit", "_uid"];

if (isNull _unit) exitWith {};

// Remove Dog
private _my_dog = _unit getVariable ["my_dog", nil];
if (!isNil "_my_dog") then { deleteVehicle _my_dog };

// Remove Grave Box
if (PAR_grave == 1) then {
    private _grave_box = _unit getVariable ["PAR_grave_box", objNull];
    deleteVehicle _grave_box;
};

// Delete Body
removeAllWeapons _unit;
removeAllAssignedItems _unit;
removeUniform _unit;
removeVest _unit;
removeBackpack _unit;
removeHeadgear _unit;
removeGoggles _unit;
deleteVehicle _unit;
