// hacking/fn_startHack.sqf
/*
 Call on client who is hacking:
   [] execVM 'hacking\fn_startHack.sqf'
 Optional: pass difficulty string on stack
*/

params ["_difficulty"];
if (isNil "_difficulty") then { _difficulty = "medium"; };

// Prepare session (creates grid in uiNamespace)
[_difficulty] execVM "hacking\fn_initHackSession.sqf";

// Read session
private _session = uiNamespace getVariable ["HAC_session", []];
if (count _session == 0) exitWith { hint "Failed to create hack session."; };

private _owner = _session select 0;
private _grid = (_session select 1) call compile ""; // actually already array
_grid = _session select 1;
private _timeLimit = _session select 2;
private _startTime = time;

// open dialog
createDialog "HAC_HackingDialog";

// create 16 square buttons (4x4)
private _display = uiNamespace getVariable "HAC_DISPLAY";
private _left = 0.26; private _top = 0.20;
private _size = 0.12; // width/height per tile
private _gap = 0.014;

for "_i" from 0 to 15 do {
    private _row = floor(_i / 4);
    private _col = _i - _row * 4;
    private _x = _left + (_size + _gap) * _col;
    private _y = _top + (_size + _gap) * _row;
    private _idc = 1600 + _i;
    private _text = str ((_grid select _i) select 0) /* defensive */;
    private _btn = _display ctrlCreate ["RscButton", _idc];
    _btn ctrlSetPosition [_x, _y, _size, _size];
    _btn ctrlSetText ((_grid select _i) call {_x = _this; if (_x == 0) exitWith { "" }; str _x});
    // action: call local script to handle click with index
    private _code = format["[ %1 ] call (compile preprocessFileLineNumbers 'hacking\\fn_clickTile.sqf')", _i];
    _btn ctrlAddEventHandler ["ButtonClick", _code];
};

// store update function/time in uiNamespace
uiNamespace setVariable ["HAC_timerEnd", (_startTime + _timeLimit)];
uiNamespace setVariable ["HAC_owner", _owner];

// kickoff loop: update UI and check timeout/solve
private _tick = {
    while { (!isNull (uiNamespace getVariable "HAC_DISPLAY")) } do {
        private _session2 = uiNamespace getVariable ["HAC_session"];
        private _grid2 = _session2 select 1;
        // update tile texts
        [ _grid2 ] call compile preprocessFileLineNumbers "hacking\fn_updateUI.sqf";
        // update timer
        private _end = uiNamespace getVariable "HAC_timerEnd";
        private _remaining = _end - time;
        if (_remaining < 0) then {
            // timeout -> fail
            hintSilent "Hack failed: timer expired.";
            [] spawn { "abort" call compile preprocessFileLineNumbers "hacking\fn_endHack.sqf"; };
            break;
        };
        // show remaining mm:ss
        private _min = floor(_remaining / 60);
        private _sec = floor(_remaining - _min * 60);
        private _timerStr = format["<t align='center'>%1:%2</t>", _min, _sec select 0];
        ((uiNamespace getVariable "HAC_DISPLAY") displayCtrl 1001) ctrlSetStructuredText _timerStr;
        // check solved
        private _solved = _session2 select 4;
        if (_grid2 isEqualTo _solved) exitWith {
            hintSilent "Hack successful!";
            [] spawn { "success" call compile preprocessFileLineNumbers "hacking\fn_endHack.sqf"; };
        };
        sleep 0.6;
    };
};
[_tick] spawn;
