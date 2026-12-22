params ["_vehicle"];

private _vehicle_class = typeOf _vehicle;
if (_vehicle_class isKindOf "Air" || _vehicle_class isKindOf "StaticWeapon") exitWith {};
if (_vehicle_class in (static_vehicles_AI + uavs_vehicles)) exitWith {};
sleep 30;
if ((!alive _vehicle) || surfaceIsWater (getPos _vehicle)) exitWith {};

private _vehicle_roles = [];
{ _vehicle_roles pushBack (_x select 1)} forEach (fullCrew [_vehicle, "", true]);
if (count _vehicle_roles == 0) exitWith {};
if !("gunner" in _vehicle_roles) exitWith {};

while { alive _vehicle && local _vehicle } do {
    waitUntil {
        sleep 10;
        ({alive _x} count (crew _vehicle) == 0)
    };

    if ((!alive _vehicle) || surfaceIsWater (getPos _vehicle)) exitWith {};

    [_vehicle] call F_vehicleUnflip;
    private _gunner = [_vehicle] call F_searchGunner;

    if (!isNull _gunner) then {
        sleep 60;
        private _grp = group _gunner;
        private _count = count (units _grp);
        if (_count >= 2) then {
            sleep 60;
            // waituntil driver is onboard + timer
            // waitUntil {
            //     sleep 10;
            //     !isNull (driver _vehicle)
            // };
            if (!isNull (driver _vehicle)) then {
                [_grp, getPos _vehicle, GRLIB_sector_size] spawn defence_ai;
            };
        };
    };
};
