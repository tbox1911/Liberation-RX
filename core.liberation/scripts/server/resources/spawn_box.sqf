params ["_sector", "_type"];

diag_log format ["Spawn Resources %1 at %2", ([_type] call F_getLRXName), _sector];

private _spawn_pos = ([(markerPos _sector), 80] call F_getRandomPos);
private _box = [_type, _spawn_pos, false] call boxSetup;
