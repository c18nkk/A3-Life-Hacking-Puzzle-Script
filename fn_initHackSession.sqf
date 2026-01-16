// hacking/fn_initHackSession.sqf
/*
 Args:
 0 - difficulty string: "easy"|"medium"|"hard" (optional, default "medium")
 Returns: none. Puts session into uiNamespace variables:
   uiNamespace getVariable ['HAC_session', ...]
 Session structure:
   session = [
     ownerPlayer,    // the player who started it
     gridArray,      // [0..15] numbers 1..15 with 0 for empty
     timeLimit,      // seconds
     startTime,      // time when started
     solvedState     // sorted target [1..15,0]
   ]
*/
params ["_difficulty"];
if (isNil "_difficulty") then {_difficulty = "medium";};

_private owner = player;
_private solved = [];
{
    solved pushBack _x;
} forEach ([1,2,3,4,5,6,7,8,9,10,11,12,13,14,15] + [0]);

// difficulty -> time limit (seconds) & shuffle moves
private _timeLimit = switch (_difficulty) do {
    case "easy": { 240 };
    case "medium": { 180 };
    case "hard": { 120 };
    default { 180 };
};

private _shuffleMoves = switch (_difficulty) do {
    case "easy": { 60 };
    case "medium": { 140 };
    case "hard": { 350 };
    default { 140 };
};

// Start with solved array, then apply random legal moves so puzzle remains solvable
private _grid = copy solved;

// helper: get adjacent indices
private _adj = {
    params ["_index"];
    private _row = floor(_index / 4);
    private _col = _index - _row * 4;
    private _neighbors = [];
    // up
    if (_row > 0) then { _neighbors pushBack (_index - 4); };
    // down
    if (_row < 3) then { _neighbors pushBack (_index + 4); };
    // left
    if (_col > 0) then { _neighbors pushBack (_index - 1); };
    // right
    if (_col < 3) then { _neighbors pushBack (_index + 1); };
    _neighbors
};

// random legal shuffle
private _emptyIndex = 15; // empty at end
for "_i" from 1 to _shuffleMoves do {
    private _n = [_emptyIndex] call _adj;
    private _choice = selectRandom _n;
    // swap empty and choice
    private _tmp = _grid select _choice;
    _grid set [ _emptyIndex, _tmp ];
    _grid set [ _choice, 0 ];
    _emptyIndex = _choice;
};

// store session
private _session = [
    owner,
    _grid,
    _timeLimit,
    time,
    solved
];
uiNamespace setVariable ["HAC_session", _session];
