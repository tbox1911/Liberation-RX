private  ["_vehicle", "_distvehclose"];

sleep 10;

while {true} do {
	waitUntil {sleep 1; GRLIB_player_spawned};
	if (GRLIB_player_near_fob) then {
		private _nearrecycl = (nearestObjects [player, GRLIB_recycleable_classnames + GRLIB_vehicle_whitelist, 30]) select {
			(_x distance2D lhd > GRLIB_fob_range) &&
			(getObjectType _x >= 8) &&
			([player, _x] call is_owner) &&
			isNil {_x getVariable "GRLIB_recycle_action"}
		};

		{
			_vehicle = _x;
			_distvehclose = 5;
			if ([_vehicle, vehicle_big_units] call F_itemIsInClass) then {
				_distvehclose = _distvehclose * 3;
			};
			_vehicle addAction ["<t color='#FFFF00'>" + localize "STR_RECYCLE_MANAGER" + "</t> <img size='1' image='res\ui_recycle.paa'/>","scripts\client\actions\do_recycle.sqf","",-505,false,true,"","GRLIB_player_is_menuok && [_target] call is_recyclable",_distvehclose];
			_vehicle addAction ["<t color='#00FF00'>" + localize "STR_LOCK" + " POSITION</t> <img size='1' image='R3F_LOG\icons\r3f_lock.paa'/>",{ (_this select 0) setVariable ["R3F_LOG_disabled", true, true] },"",-504,false,true,"","[_target, _this] call GRLIB_checkAction_LockPos", _distvehclose];
			_vehicle setVariable ["GRLIB_recycle_action", true];
			sleep 0.1;
		} forEach _nearrecycl;
	};
	sleep 3;
};
