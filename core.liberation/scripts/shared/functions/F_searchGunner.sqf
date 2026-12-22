params ["_vehicle", ["_dist", 120]];

private _blufor_nearby = (([_vehicle, GRLIB_sector_size, GRLIB_side_friendly, 1] call F_getUnitsCount) > 0);

private _gunner = objNull;
if (_blufor_nearby) then {
    private _gunner_nearby = (units GRLIB_side_enemy) select {
        (_x distance2D _vehicle < _dist) &&
        (alive _x) && (isNull objectParent _x) &&
        (isNil {_x getVariable "GRLIB_is_prisoner"}) &&
        (isNil {_x getVariable "GRLIB_is_kamikaze"}) &&
        (secondaryWeapon _x == "")
    };
    if (count _gunner_nearby > 0) then {
        private _gunner_sorted = _gunner_nearby apply {[_x distance2D _vehicle, _x]};
        _gunner_sorted sort true;
        _gunner = (_gunner_sorted select 0 select 1);
        [_gunner] call F_fixPosUnit;
        _gunner assignAsGunner _vehicle;
        [_gunner] orderGetIn true;
        //_gunner moveInGunner _vehicle;

        // Exta roles
        private _grp = group _gunner;
        private _count = count (units _grp);
        if (_count >= 2) then {
            _driver = (units _grp - [_gunner]) select 0;
            _driver assignAsDriver _vehicle;
            [_driver] orderGetIn true;
            _grp selectLeader _gunner;
            (units _grp) doFollow leader _grp;
        };
        if (_count >= 3) then {
            _commander = (units _grp - [_gunner, _driver]) select 0;
            _commander assignAsCommander _vehicle;
            [_commander] orderGetIn true;
        };        
    };
};

_gunner;
