// hacking/fn_endHack.sqf
/*
 Called as:
  ['success'] call compile preprocessFileLineNumbers 'hacking\fn_endHack.sqf'
  ['abort'] ...
  [] defaults to abort
*/
params ["_reason"];
if (isNil "_reason") then { _reason = "abort"; };

// cleanup UI
private _display = uiNamespace getVariable "HAC_DISPLAY";
if (!isNil "_display") then {
    _display closeDisplay 0;
    uiNamespace setVariable ["HAC_DISPLAY", objNull];
};

// read owner
private _owner = uiNamespace getVariable ["HAC_owner", player];

// notify server
if (_reason == "success") then {
    // notify server: vault opening. Replace 'server_fnc_openVault' with your server-side handler as needed.
    [ _owner, true ] remoteExec ["server_fnc_openVault", 2];
    // client side reward or effect
    hint "Vault access granted. Notify dispatching server event.";
} else {
    [ _owner, false ] remoteExec ["server_fnc_openVault", 2];
    hint "Hack aborted or timed out.";
};

// clear session
uiNamespace setVariable ["HAC_session", []];
uiNamespace setVariable ["HAC_timerEnd", nil];
uiNamespace setVariable ["HAC_owner", nil];
