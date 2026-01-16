// hacking/initLaptopAction.sqf
/*
 Run on server or in init.sqf:
 [] execVM 'hacking\initLaptopAction.sqf';
 Make sure an object in Eden is named hack_laptop
*/
private _obj = missionNamespace getVariable "hack_laptop";
if (isNull _obj) exitWith { hint "Place a laptop object and set its variable name to 'hack_laptop'."; };

_obj addAction ["Use Terminal (Hack)", {
    params ["_target", "_caller", "_actionId", "_arguments"];
    // open the hack UI on the caller client
    [_caller] remoteExecCall ["hacking_fnc_clientStart", _caller];

}, nil, 6, true, true, "", "(_this select 1) == player"];
