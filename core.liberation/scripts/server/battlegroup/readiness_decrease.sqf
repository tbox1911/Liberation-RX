waitUntil {sleep 1; !isNil "GRLIB_capture_ratio" };
waitUntil {sleep 1; !isNil "combat_readiness" };
waitUntil {sleep 1; !isNil "active_sectors" };

while {true} do {
	waitUntil {sleep 1; count active_sectors == 0 };

	if (combat_readiness > 25) then {
		private _decay = 0.25;
		if (GRLIB_capture_ratio <= 0.10) then { _decay = 0.45 };
		if (GRLIB_capture_ratio >= 0.85) then { _decay = 0.15 };

		combat_readiness = 0 max (combat_readiness - _decay);
		publicVariable "combat_readiness";
	};
	sleep (45 + floor random 45);
};