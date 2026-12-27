// allRoundDefense.sqf //
private["_pos", "_radius", "_unit", "_units", "_validUnits", "_grp", "_move_fnc1",
"_count", "_move_fnc1", "_movePosArray", "_diff", "_degree", "_newPos",
"_watchPos"];
_pos = _this select 0;
_radius = _this select 1;
_unit = _this select 2;
_grp = group _unit;
_units = units _grp;
_validUnits = [];
{
    if (vehicle _x == _x) then {
        _validUnits = _validUnits + [_x];
    };
} forEach _units;

//hint format ["%1",_validUnits];
_count = count _validUnits;
if (_count == 0) exitWith {};

_move_fnc1 = {
	private ["_unit","_posArray","_movePos", "_watchPos"];
	_unit = _this select 0;
	_posArray = _this select 1;
	_movePos = _posArray select 0;
	_watchPos = _posArray select 1;
	_unit doMove _movePos;
	_unit setBehaviour "AWARE";
	_unit setCombatMode "RED";
	_unit setSpeedMode "NORMAL";
	_unit setUnitPos "MIDDLE";
	_unit doWatch _watchPos;
	//uisleep 1;
	//_unit commandFollow (leader _unit);
};
{if (vehicle _x != _x) then {waitUntil {(vehicle _x == _x)}} forEach _units;};
_diff = 360/_count;
_movePosArray = [];
for "_i" from 0 to (_count - 1) do {
	_degree = 1 + _i*_diff;
	_newPos = 	[[_radius*(sin _degree), _radius*(cos _degree), 0], [_pos select 0,_pos select 1, 0]] call BIS_fnc_vectorAdd;
	_watchPos = [[100*(sin _degree), 100*(cos _degree), 0], [_pos select 0, _pos select 1, 0]] call BIS_fnc_vectorAdd;
	_movePosArray = _movePosArray + [[_newPos, _watchPos]];
};
for "_i" from 0 to (_count - 1) do {
	_unit = _validUnits select _i;
	[_unit, _movePosArray select _i] spawn _move_fnc1;

	if ((((behaviour _unit) == "STEALTH") || ((behaviour _unit) == "COMBAT"))) then  {_unit setUnitPos "DOWN"};

	if ((((behaviour _unit) == "AWARE") || ((behaviour _unit) == "SAFE"))) then  {_unit setUnitPos "AUTO"};
};

//hint format ["%1",_movePosArray]; copyToClipboard format ["%1",_movePosArray];
_unit groupChat (["Form a circle.", "Watch all directions.", "360 Formation."] call BIS_fnc_selectRandom);
uisleep 10;
{_x setUnitPos "AUTO"} forEach _units;
/*
_radius = 100;
_x and _y = "coordinates or the position of an object/marker";
_dir = random 360;
_pos = [(_x + (random _radius) * sin _dir), (_y + (random _radius) * cos _dir), 0];
unit doMove _pos;
*/
