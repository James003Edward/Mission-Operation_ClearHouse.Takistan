// nextSong.sqf

if (isNil "musicIndex") then { musicIndex = 0 };

_musicList = ["Track01_Dead_Forest","Track02_Insertion","Track03_First_To_Fight","Track04_Reinforcements","Track05_Warpath","Track09_Movement_To_Contact","Track15_Morning_Sortie"];


// Play current track
5 fadeMusic 1;
playMusic (_musicList select musicIndex);

// Move to next index
musicIndex = musicIndex + 1;

// Loop back to start
if (musicIndex >= count _musicList) then { musicIndex = 0 };