private _heli = _this;

// Enable normal reload animations
_heli enableReload true;

// Turret path for AH-1Z front gunner
private _turret = [0];

// Time-based reload interval (seconds)
private _reloadInterval = 30;

// Main loop
while {alive _heli} do {

    private _mags = _heli magazinesTurret _turret;
    private _needsReload = false;

    {
        private _mag = _x;
        private _ammo = _heli ammoOnTurret [_mag, _turret];

        if (_ammo <= 0) then {
            _needsReload = true;
        };
    } forEach _mags;

    // Time-based reload
    if (time mod _reloadInterval < 1) then {
        _needsReload = true;
    };

    // Event-based reload (example: engine on)
    if (engineOn _heli) then {
         _heli setVehicleAmmo 1;
    };

    if (_needsReload) then {
        _heli setVehicleAmmo 1;
    };

    sleep 1;
};

