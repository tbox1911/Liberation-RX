params ["_vehicle"];

if (isNil "_vehicle") exitWith {};

if (!local _vehicle) exitWith { hintSilent "Vehicle is Not local.\nRetry later..." };
if (!([player, _vehicle] call is_owner)) exitWith { hintSilent "Wrong Vehicle Owner.\nAccess is Denied !" };
if ([_vehicle] call F_vehicleNeedRepair) exitWith { hintSilent "Damaged Vehicles cannot be Painted !" };
if ([_vehicle, GRLIB_vehicle_blacklist] call F_itemIsInClass) exitWith { hintSilent "This Vehicle cannot be Painted !" };

VAM_targetvehicle = _vehicle;
VAM_cargo_class_names = [] + VAM_cargo_class_names_def; 
private _score = player getVariable ["GREUH_score_count", 0];
{
	if (!(( _x select 0) in (uavs_vehicles + static_vehicles_AI)) && (_x select 4) <= _score) then {
		VAM_cargo_class_names pushBackUnique (_x select 0);
	};
} forEach static_vehicles;

VAM_arsenal_class_names = VAM_cargo_class_names + VAM_inventory_class_names;

createDialog "VAM_GUI";
waitUntil { dialog };
[] spawn fnc_VAM_GUI_check;
