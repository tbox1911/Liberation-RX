waitUntil {sleep 1; !isNil "GRLIB_init_server"};

private _total_sectors = count sectors_allSectors;
private _blufor_sectors = [];

active_sectors = [];
publicVariable "active_sectors";

sector_timer = 0;
publicVariable "sector_timer";

private _loop = ([] call F_getValid);
while { _loop } do {
	unitcap = {alive _x && !(captive _x) && (_x distance2D lhd) >= 200} count (units GRLIB_side_friendly);
	opforcap = {alive _x && !(captive _x)} count (units GRLIB_side_enemy);
	civcap = {alive _x && !(captive _x) && (isNil {_x getVariable "GRLIB_vehicle_owner"})} count (units GRLIB_side_civilian);
	opfor_sectors = (sectors_allSectors - blufor_sectors);

	if !(blufor_sectors isEqualTo _blufor_sectors) then {
		_blufor_sectors = blufor_sectors;
		publicVariable "blufor_sectors";
	};

	GRLIB_capture_ratio = ((count blufor_sectors) / _total_sectors);
	opforcap_max = (opforcap >= GRLIB_opforcap);

	publicVariable "civcap";
	publicVariable "unitcap";
	publicVariable "opforcap_max";
	publicVariable "combat_readiness";
	publicVariable "resources_intel";

	sleep 5;
	stats_playtime = stats_playtime + 5;
};