// hacking/fn_clickTile.sqf
/*
 Args: _clickedIndex (0..15)
 This script runs in the client who opened the dialog.
*/
params ["_clickedIndex"];
private _session = uiNamespace getVariable ["HAC_session", []];
if (count _session == 0) exitWith {};
private _grid = _session select 1;

// find empty index (0)
private _empty = -1;
{
    if (_x == 0) exitWith { _forIndex };
} forEach _grid;
if (isNil "_empty" || {_empty == -1}) then {
    // fallback search
    _empty = _grid find 0;
};

private _rowC = floor(_clickedIndex / 4);
private _colC = _clickedIndex - _rowC * 4;
private _rowE = floor(_empty / 4);
private _colE = _empty - _rowE * 4;

// check adjacency
private _manhattan = abs(_rowC - _rowE) + abs(_colC - _colE);
if (_manhattan == 1) then {
    // swap
    private _tmp = _grid select _clickedIndex;
    _grid set [ _empty, _tmp ];
    _grid set [ _clickedIndex, 0 ];
    // write back
    _session set [1, _grid];
    uiNamespace setVariable ["HAC_session", _session];
    // force UI update quickly
    [ _grid ] call compile preprocessFileLineNumbers "hacking\fn_updateUI.sqf";
}; // if not adjacent do nothing
