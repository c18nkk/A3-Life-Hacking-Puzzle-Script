// hacking/fn_updateUI.sqf
/*
 Args: _grid array [0..15]
 Updates controls 1600..1615 text to numbers or blank for 0.
*/
params ["_grid"];
private _display = uiNamespace getVariable "HAC_DISPLAY";

for "_i" from 0 to 15 do {
    private _ctrl = _display displayCtrl (1600 + _i);
    private _val = _grid select _i;
    private _txt = if (_val == 0) then { "" } else { str _val };
    _ctrl ctrlSetText _txt;
};
