// PAR Actions Manager
// rexec + jip

params ["_unit"];

if (PAR_revive == 0) exitWith {};
if (!hasInterface || isNull _unit) exitWith {};

// Drag
_unit addAction ["<t color='#C90000'>" + localize "STR_PAR_AC_02" + " " + ([_unit] call get_player_name) + "</t>", "addons\PAR\PAR_fn_drag.sqf", ["action_drag"], 9, false, true, "", "_this != _target && alive _target && (isNull objectParent _target) && ([_target] call PAR_is_wounded) && !PAR_isDragging", 3];

// Release
_unit addAction ["<t color='#C90000'>" + localize "STR_PAR_AC_03" + " " + ([_unit] call get_player_name) + "</t>", { PAR_isDragging = false }, ["action_release"], 10, true, true, "", "_this != _target && PAR_isDragging"];

// Heal
[
    _unit,
    "<t color='#00C900'>" + localize "STR_PAR_AC_01" + " " + ([_unit] call get_player_name)+ "</t>",
    "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_reviveMedic_ca.paa","\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_reviveMedic_ca.paa",
    "
        (_this != _target && alive _target && _this distance _target <= 3) &&
        (_target getVariable ['PAR_isUnconscious', false]) &&
        (_target getVariable ['PAR_isDragged',0] == 0) &&
        (PAR_revive == 1 || [_this] call PAR_has_medikit || [_this] call PAR_is_medic)
    ",
    "(alive _target && _caller distance _target <= 3)",
    {
        [(_target getVariable ["PAR_myMedic", objNull]), _target] call PAR_fn_medicRelease;
        _target setVariable ["PAR_myMedic", _caller];
        private _msg = format [localize "STR_PAR_ST_01", name _caller, name _target];
        [_target, _msg] remoteExec ["PAR_fn_globalchat", 0];
        private _bleedOut = _target getVariable ["PAR_BleedOutTimer", 0];
        _target setVariable ["PAR_BleedOutTimer", _bleedOut + PAR_bleedout_extra, true];
        [_target] call PAR_spawn_gargbage;
        if (stance _caller == "PRONE") then {
            _caller switchMove "ainvppnemstpslaywrfldnon_medicother";
            _caller playMoveNow "ainvppnemstpslaywrfldnon_medicother";
        } else {
            _caller switchMove "ainvpknlmstpslaywrfldnon_medicother";
            _caller playMoveNow "ainvpknlmstpslaywrfldnon_medicother";
        };
    },
    {},
    {
        [_target, _caller] spawn PAR_fn_sortie;
    },
    {
        if (animationState _caller == "ainvppnemstpslaywrfldnon_medicother") then {
            _caller switchMove "amovppnemstpsraswrfldnon";
            _caller playMoveNow "amovppnemstpsraswrfldnon";
        } else {
            _caller switchMove "amovpknlmstpsraswrfldnon";
            _caller playMoveNow "amovpknlmstpsraswrfldnon";
        };
        [_caller, _target] call PAR_fn_medicRelease;
    },
    [time],6,12,false
] call BIS_fnc_holdActionAdd;
