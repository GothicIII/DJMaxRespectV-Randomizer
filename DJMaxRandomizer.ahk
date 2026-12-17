;DJMax Respect V Randomizer
;Provided to you by GothicIII
;ToDo
; Some kind of memory leak with the excluded chart data, after a while charts are excluded despite never been played. Restarting fixes it and they are not written back into the file.
; Also some kind of leakage in table because the remained chart got very high negative numbers. Random.
#include lib\dlcupdate.ahk
#include lib\helper.ahk
#include lib\hotkeys.ahk
#include lib\initpng.ahk
#include lib\inputlist.ahk
#include lib\settingsini.ahk
#include lib\streamdeck.ahk
#include lib\tables.ahk
#include "*i lib\DJMaxDebug%A_IsCompiled%.ahk"
try if DirExist("Exclude_Archive")
		Filecopy("DJMaxExcludeCharts.db","Exclude_Archive\DJMaxExcludeCharts_" A_YYYY "_" A_MM "_" A_DD "_" A_Hour "_" A_Min ".db",1)
; Variable initialization
if A_IsCompiled
	A_IconHidden:=1
#SingleInstance Force
OnMessage(0x5555,Receive_Connection_Data)
Version:="3.1.261217"
songpacks:=[], subsongpacks:=[], kmode:=[], diffmode:=[], stars:=[], dlcpacks:=[], special:=[], settings:=Map(), globwparam:=""

; Create new settings file if it is missing
try if (SubStr(Iniread("DJMaxRandomizer.ini","config","version"),1,3)!=SubStr(Version,1,3))
		throw ValueError()
catch
{
	MsgBox("Generating new config...","Config file missing!",0x40 " T2")
	try FileDelete("DJMaxRandomizer.ini")
	Iniwrite("min=1`nmax=15`nkmodes=1111`ndifficulty=1111`nwinposx=null`nwinposy=null`nadmin=0`nDJMExclude=1`nkeydelay=25`nSorting=1`nsd=0`nprogression=0`nversion=" . Version,"DJMaxRandomizer.ini", "config")
	Iniwrite("roll=104`nreroll=404`ntoggle=194`nexclude=106`npassthrough=0", "DJMaxRandomizer.ini", "keys")
	Iniwrite("packs=1111`nsubpacks=0", "DJMaxRandomizer.ini", "packs_selected")
	Iniwrite("main=0`ncollmus=0`ncollvar=0`nplipak=0`nspecial=0", "DJMaxRandomizer.ini", "dlc_owned")
}

statuswelcome:=["Welcome! Select your Options and Press 'Go!' or F2 :)", "May your skill shine upon the future!", "A great day to improve yourself >)", "Today's weather is recordbreaking!"]
statusplay:=["Are you Ready? Never give up!", "Here goes nothing! Tenseik... Oh, nevermind >.<","Don't screw up or else... Q-Q","May the gods have mercy with you!"]
statusnogame:=["Game window not found! Can't send you straight to the song :(","Remember? No-game-window! ~.~","At least have the game running to guide you!"]
statusexclude:=["Current chart is now excluded and forever gone! :L","Chart goes pooof!","Aaannnd it's gone!","It will be a long way to empty this pool :)"]

; Options GUI Initializiation
(DJMaxGuiSubMenu := Gui("","Options")).OnEvent('Close', (*)=>ToggleGui("Options"))
DJMaxGuiSubMenu.BackColor:=0xF0F0F0
DJMaxGuiSubMenu.SetFont("S12 q5")
tabu:=DJMaxGuiSubMenu.Add("Tab3","+Background 0x100",["DLC","General","Keys"])
DJMaxGuiSubMenu.Add("Text", "x20 y45 left","Select the DLCs you bought.`nThis will generate the song table so unplayable songs won't be rolled.")
DJMaxGuiSubMenu.Add("Text", "x20 y+10 w250 left section","Main DLC-Packs").SetFont("Underline")
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ x20 w150 section", "Portable 3"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Trilogy"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Clazziquai"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Black Square"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Stage"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "x+ ys wp", "V Extension 1"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Extension 2"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Extension 3"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Extension 4"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Extension 5"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "x+ ys wp", "V Liberty"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Liberty 2"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Liberty 3"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Liberty 4"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "V Liberty 5"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "x+ ys wp", "Emotional Sense"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Technika 1"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Technika 2"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Technika 3"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp+10", "Technica Tune && Q"))
maindlccount:=dlcpacks.length
DJMaxGuiSubMenu.Add("Text", "x20 y+10 w250 left","Collaboration").SetFont("Underline")
DJMaxGuiSubMenu.Add("Text", "x20 y+ w150 left section","Music Packs").SetFont("Underline")
DJMaxGuiSubMenu.Add("Text", "x+ yp left","Variety Packs").SetFont("Underline")
DJMaxGuiSubMenu.Add("Text", "x+54 yp left","PLI Playlist Packs").SetFont("Underline")
DJMaxGuiSubMenu.Add("Text", "x+27 yp left","Special Cases").SetFont("Underline")
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "x20 y+ w150 section", "Arcaea"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Chunism"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Cytus"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Deemo"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "EZ2ON"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Groove Coaster"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Muse Dash"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "O.N.G.E.K.I."))
musicdlccount:=dlcpacks.length
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "x+ ys wp", "Guilty Gear"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Blue Archive"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Dungeon&&Fighter"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Estimate"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Falcom"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Girls' Frontline"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Maplestory"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Nexon"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Tekken"))
varietydlccount:=dlcpacks.length
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "x+ ys wp", "Tribute #1"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "65414 Part.1"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "Tribute #2"))
dlcpacks.push(DJMaxGuiSubMenu.Add("Checkbox", "y+ wp", "65414 Part.2"))
(dlcpacktoggle := DJMaxGuiSubmenu.Add("Checkbox", "xp y+60 wp Checked", "All DLC")).OnEvent('Click', ToggleMainDLCSongPacks)
(collabpacktoggle := DJMaxGuiSubmenu.Add("Checkbox", "y+ wp Checked", "All Coll/PLI")).OnEvent('Click', ToggleCollSongPacks)
special.push(DJMaxGuiSubMenu.Add("Checkbox", "x+ ys +disabled", "Airwave ~Extended Mix~"))
DJMaxGuiSubMenu.Add("Text", "xp y+ +Disabled", "    (Unlocks with CL and T1)")
special.push(DJMaxGuiSubMenu.Add("Checkbox", "xp y+ +disabled", "Diomedes ~Extended Mix~"))
DJMaxGuiSubMenu.Add("Text", "xp y+ +Disabled", "    (Unlocks with V Liberty 2)")
special.push(DJMaxGuiSubMenu.Add("Checkbox", "xp y+ +disabled", "Flowering ~Original Ver.~"))
DJMaxGuiSubMenu.Add("Text", "xp y+ +Disabled", "    (Unlocks with V Extension 1)")
special.push(DJMaxGuiSubMenu.Add("Checkbox", "xp y+ +disabled", "Here in the Moment ~Extended Mix~"))
DJMaxGuiSubMenu.Add("Text", "xp y+ +Disabled", "    (Unlocks with BS and T1)")
special.push(DJMaxGuiSubMenu.Add("Checkbox", "xp y+ +disabled", "Karma ~Original Ver.~"))
DJMaxGuiSubMenu.Add("Text", "xp y+ +Disabled", "    (Unlocks with V Extension 3)")
special.push(DJMaxGuiSubMenu.Add("Checkbox", "xp y+", "Megingjord"))
special[special.length].OnEvent('Click', (*)=>GenerateSongTable())
DJMaxGuiSubMenu.Add("Text", "xp y+ +Disabled", "    (Unlocks by playing DUKA SE and Sleipnir)")
special.push(DJMaxGuiSubMenu.Add("Checkbox", "xp y+ +disabled", "SON OF SUN ~Extended Mix~"))
DJMaxGuiSubMenu.Add("Text", "xp y+ +Disabled", "    (Unlocks with BS and CL)")
tabu.UseTab(3)
DJMaxGuiSubMenu.Add("Text", "x20 y45 left","Rebinding keys").SetFont("Underline")
(keyrollmod:=DJMaxGuiSubMenu.Add("DropDownList", "x20 y+10 w70 left",modinputlst)).OnEvent('Change', (*)=>SetHk(keyrollmod.Value*100,FnKeyA))
(keyroll:=DJMaxGuiSubMenu.Add("DropDownList", "x+10 w125 left r20",inputlst)).OnEvent('Change', (*)=>SetHk(keyroll.Value,FnKeyA))
DJMaxGuiSubMenu.Add("Text", "x+10 left","Roll songs [Default: F2]")
(keyrerollmod:=DJMaxGuiSubMenu.Add("DropDownList", "x20 y+10 w70 left",modinputlst)).OnEvent('Change', (*)=>SetHk(keyrerollmod.Value*100,FnKeyB))
(keyreroll:=DJMaxGuiSubMenu.Add("DropDownList", "x+10 w125 left r20",inputlst)).OnEvent('Change', (*)=>SetHk(keyreroll.Value,FnKeyB))
DJMaxGuiSubMenu.Add("Text", "x+10 left","Re-roll songs [Default: LCTRL + F2]")
(keytglmod:=DJMaxGuiSubMenu.Add("DropDownList", "x20 y+10 w70 left",modinputlst)).OnEvent('Change', (*)=>SetHk(keytglmod.Value*100,FnKeyC))
(keytgl:=DJMaxGuiSubMenu.Add("DropDownList", "x+10 w125 left r20",inputlst)).OnEvent('Change', (*)=>SetHk(keytgl.Value,FnKeyC))
DJMaxGuiSubMenu.Add("Text", "x+10 left","Min-/Maximize game and get/lose focus [Default: Numpad+]")
(keyexcludemod:=DJMaxGuiSubMenu.Add("DropDownList", "x20 y+10 w70 left",modinputlst)).OnEvent('Change', (*)=>SetHk(keyexcludemod.Value*100,FnKeyD))
(keyexclude:=DJMaxGuiSubMenu.Add("DropDownList", "x+10 w125 left r20",inputlst)).OnEvent('Change', (*)=>SetHk(keyexclude.Value,FnKeyD))
DJMaxGuiSubMenu.Add("Text", "x+10 left","Exclude rolled chart [Default: F4]")
DJMaxGuiSubmenu.Add("Button", "y+9 x20", "Reset").OnEvent('Click', (*)=>InitHotKeys(1))
DJMaxGuiSubMenu.Add("Text", "x20 y+10 left","Key options").SetFont("Underline")
passthrough:=DJMaxGuiSubmenu.Add("Checkbox", "x20 y+", "Enable key passthrough [Default: Off]")
passthrough.OnEvent('Click', InitHotKeys)
tabu.UseTab(2)
DJMaxGuiSubMenu.Add("Text", "x20 y45 left","Randomizer").SetFont("Underline")
admin:=DJMaxGuiSubMenu.Add("Checkbox", "xp y+ left checked", "Ask for Admin-Permissions on start. Enable this if song selection is not working at all.")
djmaxexcludedben := DJMaxGuiSubMenu.Add("Checkbox", "xp y+ left checked", "Enable usage of DJMaxExcludeCharts.db (resets current session)")
djmaxexcludedben.OnEvent('Click', (*)=>PrepareDJMaxExclude(1))
progressioncb:=DJMaxGuiSubMenu.Add("Checkbox", "xp y+ left", "Only allow next difficulty tier to be rolled if previous difficulties are excluded.")
DJMaxGuiSubMenu.Add("Text", "xp y+10 left","Song selection").SetFont("Underline")
delaykeyinput := DJMaxGuiSubMenu.Add("Slider", "xp y+10 w150 Tooltip Range5-50", 30)
DJMaxGuiSubMenu.Add("Text", "x+ left","Keydelay in msec. If song selection often stops on the`nwrong song/difficulty set this higher. Lower values will`nincrease song selection speed. Don't deceed 15 msec!")
sortorder:=DJMaxGuiSubMenu.Add("DropDownList", "x20 y+20 w139 left Disabled",["Title A-Z","Update Newest","Update Oldest"])
DJMaxGuiSubMenu.Add("Text", "x+10 left","Select the sorting type. Please match ingame settings.`nEditable at freeplay on the top middle screen.`nDefault: Title A-Z")
DJMaxGuiSubMenu.Add("Text", "x20 y+10 left","Streamdeck").SetFont("Underline")
sdsupport:=DJMaxGuiSubMenu.Add("Checkbox", "xp y+ left", "Toggle StreamDeck support. Please consult the readme from the github page!")
tabu.UseTab()
DJMaxGuiSubMenu.Add("Link", "x15 y+ left",'Latest version: <a href="https://github.com/GothicIII/DJMaxRespectV-Randomizer/releases">Release page on github</a>').SetFont("s8")
DJMaxGuiSubMenu.Add("Text", "x+410 right", "v" Version).SetFont("s8")

;Main + Context GUI
(DJMaxGui := Gui("","DJMax Respect V Freeplay Randomizer by GothicIII")).OnEvent('Close', SaveAndExit)
DJMaxGui.SetFont("s12 q5")
DJMaxGui.Add("Text", "x1 y10 w100 right","Song-Packs:")
songpacks.push(DJMaxGui.Add("Checkbox", "x+10 w65 section", "RE"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "RV"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "P1"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "P2"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "P3"))
songpacks.push(DJMaxGui.Add("Checkbox", "x+ ys wp", "TR"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "CL"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "BS"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "VS"))
songpacks.push(DJMaxGui.Add("Checkbox", "x+ ys wp", "V1"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "V2"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "V3"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "V4"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "V5"))
songpacks.push(DJMaxGui.Add("Checkbox", "x+ ys wp", "VL"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "VL2"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "VL3"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "VL4"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "VL5"))
songpacks.push(DJMaxGui.Add("Checkbox", "x+ ys wp", "ES"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "T1"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "T2"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "T3"))
songpacks.push(DJMaxGui.Add("Checkbox", "y+ wp", "TQ"))

;Init CM/DV/PLI-filter-menu
(cmobj:=DJMaxGui.Add("Checkbox", "vSubA x+ ys w50 check3", "CM")).OnEvent('ContextMenu', ToggleGui)
(cvobj:=DJMaxGui.Add("Checkbox", "vSubB y+ wp check3", "CV")).OnEvent('ContextMenu', ToggleGui)
(pliobj:=DJMaxGui.Add("Checkbox", "vSubC y+ wp check3", "PLI")).OnEvent('ContextMenu', ToggleGui)
cmobj.OnEvent('Click', (*)=>ChangeComboBox(2))
cvobj.OnEvent('Click', (*)=>ChangeComboBox(1))
pliobj.OnEvent('Click', (*)=>ChangeComboBox(0))
songpacks.push(cmobj)
songpacks.push(cvobj)
songpacks.push(pliobj)

(DJMaxGuiColl := Gui("","Collaboration Songs")).OnEvent('Close', (*)=>ToggleGui("SubA"))
DJMaxGuiColl.SetFont("s12 q5")
DJMaxGuiColl.Add("Text","left section","Collab.`nMusic").SetFont("Underline")
CreateCheckboxSubSP(musicdlccount-maindlccount, maindlccount)
collabmusic:=subsongpacks.length
DJMaxGuiColl.Add("Text","left ys section","Collab.`nVariation").SetFont("Underline")
CreateCheckboxSubSP(varietydlccount-musicdlccount, musicdlccount)
collabvar:=subsongpacks.length
DJMaxGuiColl.Add("Text","left ys section","Playlist`nPacks").SetFont("Underline")
CreateCheckboxSubSP(dlcpacks.length-varietydlccount, dlcpacks.length-1)
collabpli:=subsongpacks.length
; End FilterMenu
for each in songpacks
		each.OnEvent('Click', (*)=>Checkfilter())
DJMaxGui.Add("Text", "y+ wp hp", "")
(songpacktoggle := DJMaxGui.Add("Checkbox", "y+ wp Checked", "All")).OnEvent('Click', ToggleAllSongPacks)
DJMaxGui.Add("Button", "vOptions section y+ hp", "Options").OnEvent('Click', ToggleGui)
DJMaxGui.Add("Button", "vStats y+ wp hp", "Stats").OnEvent('Click', ToggleGui)
DJMaxGui.Add("Picture", "vSubD y20 xp+32 w52 h39 BackgroundTrans", ".\png\rmb.png").OnEvent('ContextMenu',ToggleGui)
DJMaxGui.Add("Text", "x1 ys+20 w100 right","K-Modes:")
kmode.push(DJMaxGui.Add("Checkbox", "x+10 yp w65", "4k"))
kmode.push(DJMaxGui.Add("Checkbox", "x+ wp", "5k"))
kmode.push(DJMaxGui.Add("Checkbox", "x+ wp", "6k"))
kmode.push(DJMaxGui.Add("Checkbox", "x+ wp", "8k"))
DJMaxGui.Add("Text", "x1 yp+40 w100 right","Difficulty:")
diffmode.push(DJMaxGui.Add("Checkbox", "x+10 w65", "NM"))
diffmode.push(DJMaxGui.Add("Checkbox", "x+ wp", "HD"))
diffmode.push(DJMaxGui.Add("Checkbox", "x+ wp", "MX"))
diffmode.push(DJMaxGui.Add("Checkbox", "x+ wp", "SC"))
DJMaxGui.Add("Text", "x1 y+20 w100 right","Min:")
(mindiff := DJMaxGui.Add("Slider", "yp x+ w378 Range1-15 ToolTip", 1)).OnEvent('Change', (*)=>UpdateSlider(1,1))
stars.push(DJMaxGui.Add("Text", "xp+1 y+-4 w25 h30 center","★   "))
while A_Index<15
	stars.push(DJMaxGui.Add("Text", "x+ wp hp center","★   "))
DJMaxGui.Add("Text", "x1 y+ w100 right","Max:")
(maxdiff := DJMaxGui.Add("Slider", "yp x+ w378 Left Range1-15 ToolTip section", 15)).OnEvent('Change', (*)=>UpdateSlider(1))
DJMaxGui.Add("Button", "x20 y+ Default w80 h50", "Go!").OnEvent('Click', (*)=>RollSong(songpacks, kmode, diffmode, mindiff, maxdiff))
DJMaxGui.Add("Button", "x20 y+ Default w80 h50", "Save&&Exit").OnEvent('Click', SaveAndExit)
DJMaxGui.Add("Text", "xs+7 ys+50","Song: ")
guisongname	:= DJMaxGui.Add("Text", "x+ ys+52 w378 h30 section"," ")
guisongname.SetFont("S10")
guikmode		:= DJMaxGui.Add("Text", "xp y+ w30"," ")
guidiff 		:= DJMaxGui.Add("Text", "x+ w30"," ")
(excludebox := DJMaxGui.Add("Checkbox", "x+120 left","Exclude Chart?")).OnEvent('Click', (*)=>FnKeyD())
excludebox.Visible:=0, excludebox.Enabled:=0
guistarsy 	:= DJMaxGui.Add("Text", "xs y+ w90 h30"," ")
guistarso	:= DJMaxGui.Add("Text", "x+ yp wp hp"," ")
guistarsr	:= DJMaxGui.Add("Text", "x+ yp wp hp"," ")
statusbar := DJMaxGui.Add("StatusBar",, "")
if not FileExist("SongList.db")
{
	if (MsgBox("SongList.db not found!`nVisit the github page to download the current one (OK).`nAlternatively you could generate a SongList.db using GetSongData() from DJMaxDetection.h!","Critical error! SongList.db missing!",0x31)="OK")
		run("https://github.com/GothicIII/DJMaxRespectV-Randomizer/blob/main/SongList.db")
	ExitApp
}

; Initialization
GetSettings()
if admin.value and !A_IsAdmin
	if Msgbox("DJMaxRespectV Randomizer has no Admin-Rights.`n`nInfo: If sending keys to the game works without,`nthen disable this check in Settings->General`n`nRestart with elevated rights?","Warning! No admin persmissions!",0x34)="Yes"
		if A_IsCompiled
            Run '*RunAs "' A_ScriptFullPath '" /restart'
        else
            Run '*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"'
PrepareDJMaxExclude()
InitHotKeys()
SpecialCase()
UpdateSlider(0)

; Draw GUI
DJMaxGui.Show((winposx="null" ? "" : "x" . winposx . "y" winposy))

; New buttons 'Stats' will open following subgui
InitGuiStat()
statusbar.SetText(statuswelcome[Random(1,statuswelcome.length)])
if A_Args.length>0
	Receive_Connection_Data(A_Args[1])

;creates object for statistics. Inside are ★/pattern difficulties and a sum for each.
class chartsstat
{
	__New()
	{
		this.4k	:= {}
		this.5k	:= {}
		this.6k	:= {}
		this.8k	:= {}
		this.ak:= {}

		for md in [4,5,6,8,"a"]
			for df in ["NM", "HD", "MX", "SC"]
			{
				this.%md%k.%df% := {}
				this.%md%k.%df%.sum := 0
				loop 15
					this.%md%k.%df%.lv%A_Index% := "-"
			}
	}
}

; Chart data definition in memory
class Generate_Chart_Data
{
	__New(name, songgroup, fourkdata, fivekdata, sixkdata, eightkdata, songid, newdb:=0)
	{
		global minarray, maxarray
		static alphaarr := fillarr(26,0), numeric:=0
		if newdb=1
		{
			numeric:=0
			alphaarr:=fillarr(26,0)
			minarray:=fillarr(16,0)
			maxarray:=fillarr(16,16)
		}
		esg:=EvaluateSongGroup(songgroup)
		this.name 	:= name
		this.realsg := RetLongSG(songgroup)
		this.id		:= songid
		;if this.name="#mine (feat. Riho Iwamoto)"
		;Msgbox(this.name "`n" ord(strupper(this.name))-64 "`n" (ord(strupper(this.name))-64<1?"Yes":"No") "`n" MOd(esg,2)=0?"UhOh":"Puh")

		;if esg=0 or esg=2 or esg=4 or esg=6
		if Mod(esg,2)=0
			this.order:=-1
		else
			if ord(strupper(this.name))-64 < 1
				this.order:=++numeric
			else
				this.order	:= ++alphaarr[ord(strupper(this.name))-64]
				;	Msgbox("O:" strupper(this.name))
		if !A_IsCompiled
			debugfunc(A_Index, this.name, this.order, songgroup)
		this.4k	:= {}
		this.5k	:= {}
		this.6k	:= {}
		this.8k:= {}
		for d in ["nm","hd","mx","sc"]
		{
			this.4k.%d% := fourkdata[A_Index]
			this.5k.%d% := fivekdata[A_Index]
			this.6k.%d% := sixkdata[A_Index]
			this.8k.%d% := eightkdata[A_Index]
		}
		this.sg := songgroup
		;Msgbox(this.name " " esg ":" esg>>1)
		if esg>>1=3
			this.sg := "PLI"
		if esg>>1=2
			this.sg := "CV"
		if esg>>1=1
			this.sg := "CM"
		while A_Index<=4 and this.order>-1 and EvaluateSongGroup(songgroup,0)
		{
			if fourkdata[A_Index] > minarray[4 * A_Index - 3]
				minarray[4*A_Index-3] := fourkdata[A_Index]
			if fivekdata[A_Index] > minarray[4 * A_Index - 2]
				minarray[4*A_Index-2] := fivekdata[A_Index]
			if sixkdata[A_Index] > minarray[4 * A_Index - 1]
				minarray[4*A_Index-1] := sixkdata[A_Index]
			if eightkdata[A_Index] > minarray[4 * A_Index]
				minarray[4*A_Index] := eightkdata[A_Index]

			if fourkdata[A_Index] < maxarray[4 * A_Index - 3] and fourkdata[A_Index]>0
				maxarray[4*A_Index-3] := fourkdata[A_Index]
			if fivekdata[A_Index] < maxarray[4 * A_Index - 2] and fivekdata[A_Index]>0
				maxarray[4*A_Index-2] := fivekdata[A_Index]
			if sixkdata[A_Index] < maxarray[4 * A_Index - 1] and sixkdata[A_Index]>0
				maxarray[4*A_Index-1] := sixkdata[A_Index]
			if eightkdata[A_Index] < maxarray[4 * A_Index] and eightkdata[A_Index]>0
				maxarray[4*A_Index] := eightkdata[A_Index]
		}
	}
}

CacheSongSelection(song:="", kmode:="", songdif:="", run:=1)
{
	static sg:="", km:="", sd:=""
	if song and kmode and songdif
		sg:=song, km:=kmode, sd:=songdif
	if !sg
		Return
	if globwparam
		try Send_WM_Copydata(sg.Name ";" sg.Realsg ";" km ";" sg.%km%.%sd% ";" sd, globwparam)
	if run
		SelectSong(sg, km, sd)
}

ChangeComboBox(boxno,*)
{
	switch boxno
	{
		case 2:
			cur := lim := collabmusic
		case 1:
			cur := collabvar-collabmusic
			lim := collabvar
		case 0:
			cur := collabpli-collabvar
			lim := collabpli
	}
	if songpacks[songpacks.length-boxno].value<=0
		songpacks[songpacks.length-boxno].value:=0
	else
		songpacks[songpacks.length-boxno].value:=1
	for pack in subsongpacks
	{
		if A_Index<=(lim-cur)
			continue
		if dlcpacks[maindlccount+A_Index].value
			pack.value:=songpacks[songpacks.length-boxno].value
		if A_Index=lim
			break
	}
}

; CM/CV/PLI changes boxval from r-click submenu
CheckboxEnDis(*)
{
	boxcheck:=0, boxenabled:=0
	for pack in subsongpacks
	{
		if pack.value
			boxcheck++
		if pack.Enabled
			boxenabled++
		switch A_Index
		{
			case collabmusic:
				offset := 2
			case collabvar:
				offset := 1
			case collabpli:
				offset := 0
		}
		if (A_Index=collabmusic) or (A_Index=collabvar) or (A_Index=collabpli)
		{	
			curpack:=songpacks.length-offset
			if boxcheck=boxenabled and boxcheck>0
				songpacks[curpack].value:=1
			else if !boxcheck
				songpacks[curpack].value:=0
			else
				songpacks[curpack].value:=-1
			boxcheck:=0, boxenabled:=0
		}
		else
			continue
	}
	Checkfilter()
}

;Safetycheck for Filter settings (kmode, diffmode)
;Updates db in memory if different filtersettings are found.
CheckFilter(update:=1)
{
	static enabledsongpacks:=0, enabledsubsongpacks:=0
	if update=1
		Statusbar.SetText("")
	if enabledsongpacks!=ArrToStr(songpacks) or enabledsubsongpacks!=ArrToStr(subsongpacks) or (excludebox.Value and !excludebox.Visible)
	{
		enabledsongpacks:=ArrToStr(songpacks)
		enabledsubsongpacks:=ArrToStr(subsongpacks)
		excludebox.Value:=0
		GenerateSongTable()
	}
	SetMinMaxBoundaries()
	checkk:=0, checkd:=0
	while A_Index<=4
	{
	if kmode[A_Index].Value=0 or kmode[A_Index].Enabled=0
		checkk++
	if diffmode[A_Index].Value=0 or diffmode[A_Index].Enabled=0
		checkd++
	}
	if checkk=4 or checkd=4
	{
		while A_Index<=4
			kmode[A_Index].Enabled:=1,diffmode[A_Index].Enabled:=1
		statusbar.SetText("Please adjust your settings. That combination leads nowhere @_@")
		Return 1
	}
}

CheckSongPack(sg, rsg)
{
	if sg="CM" or sg="CV" or sg="PLI"
	{
		for pack in subsongpacks
			if rsg=pack.text and pack.value=1
				Return 1
		Return 0
	}
	for pack in songpacks
		if sg=pack.text and (pack.value=1 or pack.value=-1)
			Return 1
	Return 0
}

CMVPLIPacksCall(dlccount)
{
	static calls:=dlccount
	calls++
	Return dlcpacks[calls].Text
}

CreateCheckboxSubSP(dlccount, dlcb)
{
	while (dlccount-A_Index)>=0
	{
		subsongpacks.push(curbox:=DJMaxGuiColl.Add("Checkbox", "y+", CMVPLIPacksCall(dlcb)))
		curbox.OnEvent('Click', CheckboxEnDis)
	}
}

;Returns hash and checks for collision
;Note: Caching ntdll does not increase loading times, because it is already cached.
;mode: 0 - no collision check
CreateID(str, mode:=0)
{
	static collisiontest:=Map() ;, hmod:=DllCall("Kernel32.dll\LoadLibrary", "Str", "Ntdll.dll")
	crc_hash := Format("{:x}", DllCall("ntdll\RtlComputeCrc32", "UInt",0, "Str", str, "Int", strlen(str), "UInt"))
	if collisiontest.Has(crc_hash) and mode=1
	{
		Msgbox("Collision found!`n" str  "`n" Format("{:08x}", "0x" . crc_hash) "`n`n" collisiontest.Get(crc_hash) "`n`nProgram will now exit...","Hash collision detected!", 0x30)
		ExitApp
	}
	collisiontest.Set(crc_hash, str)
	Return Format("{:08x}", "0x" . crc_hash)
}

ExcludeChart(songid, kmod, songd, key)
{
	if !djmaxexcludedben.value
		Return 1
	keyar := StrSplit(key," & "), excludebox.Value := 1, pressedagain:=0
	loop 3
	{
		
		if globwparam
			Send_WM_Copydata(";;" kmod "k;;;_str_" 4-A_Index, globwparam)
		sleep 150
		if keyar.Has(1)
			if keyar.length<2 and KeyWait(keyar[1], "D T1")
				pressedagain++
			else if keyar.Has(2) and KeyWait(keyar[1], "D T1") and KeyWait(keyar[2], "D T1")
				pressedagain++
		if pressedagain>0 or !excludebox.Value
		{
			if globwparam
				Send_WM_Copydata(";;" . kmod . "k;;;✗", globwparam)
			excludebox.Value := 0
			Return 1
		}
	}
	
	kshift:=((kmod-0x4)*0x4<0xC ? (kmod-0x4)*0x4 : 0xC)
	Switch songd
	{
		Case "NM":
			dshift:=0x0
		Case "HD":
			dshift:=0x1
		Case "MX":
			dshift:=0x2
		Case "SC":
			dshift:=0x3
	}
	; Safety measure against race-condition
	if !djmaxexcludedben.value
		Return 1
	excludedb.Set(songid, (excludedb.Has(songid)?excludedb.Get(songid):0x0) + ((0x1<<dshift) << kshift))
	excludebox.Enabled := 0, excludebox.Visible:=0
	if globwparam
		Send_WM_Copydata(";;;;;✓", globwparam)
	SetFilter(0)
	;Fixes Race-Condition with F4/F2.
	sleep 1000
}

; If Songtable is empty it will generate it
GenerateSongTable(resetstats:=0)
{
	static SongsDB := sort(sort(FileRead("SongList.db","UTF-8")),,CallBack), firstrun:=1
	global songsdbmem:=[], chartsmiss:=chartsstat(), charts:=chartsstat(), chartsmiss_old, charts_old
	if resetstats
		charts_old:=charts, chartsmiss_old:=chartsmiss
	loop parse SongsDB, "`n"
	{
		if firstrun
			songid := CreateID(A_Loopfield,1)
		else
			songid := CreateID(A_Loopfield)
		song_data := strsplit(A_Loopfield, ";")
		if song_data.length=0
			break
		sd_index:=3
		; Special unlock conditions. Throws away entries since those songs are hidden by default
		if (song_data[1]="Airwave ~Extended Mix~" and Special[1].Value=0)
			or (song_data[1]="Diomedes ~Extended Mix~" and Special[2].Value=0)
			or (song_data[1]="Flowering ~Original Ver.~" and Special[3].Value=0)
			or (song_data[1]="Here in the Moment ~Extended Mix~" and Special[4].Value=0)
			or (song_data[1]="Karma ~Original Ver.~" and Special[5].Value=0)
			or (song_data[1]="Megingjord" and Special[6].Value=0)
			or (song_data[1]="SON OF SUN ~Extended Mix~" and Special[7].Value=0)
		{
			A_Index--
			continue
		}
		for k in [4,5,6,8]
			for d in ["NM","HD","MX","SC"]
			{
				if !RetrieveChartFromExcludeDb(songid,k,d) 
				{
					if song_data[sd_index]>0
					{
						if chartsmiss.%k%k.%d%.lv%song_data[sd_index]%="-"
							chartsmiss.%k%k.%d%.lv%song_data[sd_index]%:=0
						chartsmiss.%k%k.%d%.lv%song_data[sd_index]%++
						chartsmiss.%k%k.%d%.sum++
						if chartsmiss.ak.%d%.lv%song_data[sd_index]%="-"
							chartsmiss.ak.%d%.lv%song_data[sd_index]%:=0
						chartsmiss.ak.%d%.lv%song_data[sd_index]%++
						chartsmiss.ak.%d%.sum++
					}
					song_data[sd_index]:=-1
				}
				else if song_data[sd_index]>0
				{
					if charts.%k%k.%d%.lv%song_data[sd_index]%="-"
						charts.%k%k.%d%.lv%song_data[sd_index]%:=0
					charts.%k%k.%d%.lv%song_data[sd_index]%++
					charts.%k%k.%d%.sum++
					if charts.ak.%d%.lv%song_data[sd_index]%="-"
						charts.ak.%d%.lv%song_data[sd_index]%:=0
					charts.ak.%d%.lv%song_data[sd_index]%++
					charts.ak.%d%.sum++
				}
				sd_index++
			}
		songsdbmem.push(Generate_Chart_Data(song_data[1],song_data[2], [song_data[3],song_data[4],song_data[5],song_data[6]], [song_data[7],song_data[8],song_data[9],song_data[10]], [song_data[11],song_data[12],song_data[13],song_data[14]], [song_data[15],song_data[16],song_data[17],song_data[18]], songid, A_Index))
		;FileAppend(songid ":" song_data[1] "`n", "SongID.txt")
	}
	if firstrun
		charts_old := charts, chartsmiss_old := chartsmiss
	statusbar.SetText("Songtable updated successfully! Table has " charts.ak.NM.sum+charts.ak.HD.sum+charts.ak.MX.sum+charts.ak.SC.sum " charts!")
	firstrun:=0
}

InitGuiStat()
{
global DJMaxGuiStat := Gui("","Chart-Statistic"), filter4k, filter5k, filter6k, filter8k, filterak
DJMaxGuiStat.SetFont("q5 s11","Consolas")
(filter4k := DJMaxGuiStat.Add("Button", "section x+ y+ w50","4K")).OnEvent('Click', (*)=>SetFilter("4k"))
(filter5k := DJMaxGuiStat.Add("Button", "section x+ yp wp","5K")).OnEvent('Click', (*)=>SetFilter("5k"))
(filter6k := DJMaxGuiStat.Add("Button", "section x+ yp wp","6K")).OnEvent('Click', (*)=>SetFilter("6k"))
(filter8k := DJMaxGuiStat.Add("Button", "section x+ yp wp","8K")).OnEvent('Click', (*)=>SetFilter("8k"))
(filterak := DJMaxGuiStat.Add("Button", "section x+ yp wp","ALLK")).OnEvent('Click', (*)=>SetFilter("ak"))
filterak.Opt("+Default")
SetFilter("ak")
}

;Called when Edit menu is closed. Enables/Disables checkboxes
;dlc.value - if DLC is owned or not (submenu)
;songpacks - every dlc including the first 4 base DLC
;element - songpack categories:
;		<=maindlccount - all main DLC, each has its own checkbox so this value is variable
;		<=musicdlccount - will be fixed songpacks.length-2 for CM
;		<=varietydlccount - will be fixed songpacks.length-1 for CV
;		else songpacks.length - for PLI
;CM/CV/PLI each is combined into one checkbox. So the element for them is fixed.
ModifySettings(*)
{
	;Msgbox(dlc.text ":" dlc.value " '" SubStr(curset,A_Index,1) "' -> '" ArrToStr(dlcpacks,A_Index,A_Index) "'`n" curset "`n" ArrToStr(dlcpacks))
	static curset:=settings.Get("main") settings.Get("collmus") settings.Get("collvar") settings.Get("plipack")
	boxcheck:=0
	for dlc in dlcpacks
	{
		if A_Index>maindlccount
			boxcheck+=dlc.value
		element := (A_Index<=maindlccount?A_Index+4: A_Index<=musicdlccount?songpacks.length-2: A_Index<=varietydlccount?songpacks.length-1:songpacks.length)	
		if (A_Index=musicdlccount) or (A_Index=varietydlccount) or (A_Index=dlcpacks.length) 
		{
			if !boxcheck
				songpacks[element].Enabled:=0
			else
				songpacks[element].Enabled:=1
			boxcheck:=0
		}		
		if SubStr(curset,A_Index,1)=ArrToStr(dlcpacks,A_Index,A_Index)
			continue
		else 
			curset:=UpdateSettings(A_Index,curset)
		If A_Index<=maindlccount
			songpacks[A_Index+4].value:=dlc.value, songpacks[A_Index+4].Enabled:=dlc.value
		else
			subsongpacks[A_Index-maindlccount].value:=dlc.value, subsongpacks[A_Index-maindlccount].Enabled:=dlc.value
	}
	SpecialCase()
	CheckboxEnDis()
	Checkfilter()
}

;format: {id},8k6k5k4k => 0x0 not excluded 0x{1nm,2hd,4mx,8sc} excluded. This is additive - 0xF every chart excluded
PrepareDJMaxExclude(update:=0)
{
	global excludedb := Map()
	if djmaxexcludedben.value
		try loop read, "DJMaxExcludeCharts.db", "`n"
		{
			exclude_data := strsplit(A_LoopReadLine,";")
			if exclude_data.Has(2) and !(exclude_data[2]<=0xFFFF)
				throw Error()
			excludedb.Set(exclude_data[1], exclude_data[2])
		}
		catch
		{
			Msgbox("DJMaxExcludeCharts.db has errors or does not exist!`nA new file will be created.","Errors with DJMaxExcludeCharts.db",0x40 " T2")
			try FileMove("DJMaxExcludeCharts.db", "DJMaxExcludeCharts_" . version . "_bak.db", 1)
		}
	if update=1
	{
		ToggleGui("Stats", 1)
		DJMaxGuiStat.Destroy()
		GenerateSongTable(1)
		InitGuiStat()
	}
	excludebox.Enabled:=djmaxexcludedben.value
}

RetrieveChartFromExcludeDb(songid, kmod, songd, songn:=0, debug:=0)
{
	global excludedb, songsdbmem
	kshift:=((kmod-0x4)*0x4<0xC ? (kmod-0x4)*0x4 : 0xC)
	Switch songd
	{
		Case "NM":
			dshift:=0x0
		Case "HD":
			dshift:=0x1
		Case "MX":
			dshift:=0x2
		Case "SC":
			dshift:=0x3
	}
	if progressioncb.value and songn>0
		for d in ["NM","HD","MX","SC"]
		{
			if d=songd
				break
			if songsdbmem[songn].%kmod%k.%d%=0
				continue
			if !(((excludedb.Has(songid)?excludedb.Get(songid):0x0)>>kshift & 0xF)>>(A_Index-1) & 0x1)
				Return 0
		}
	Return !(((excludedb.Has(songid)?excludedb.Get(songid):0x0)>>kshift & 0xF)>>dshift & 0x1)
}

;Sets difficulty boundaries and disables checkboxes according to slider value
;Min/MaxArray are dynamically adjusted values for min/max difficulty on each mode depending on selected song pack:
SetMinMaxBoundaries()
{
	global minarray,maxarray
	indexkdisable:=fillarr(4,0), safetykmode:=4
	for indexd in diffmode
	{
		B_Index:=A_Index-1, indexddisable:=0
		for indexk in kmode
			if indexk.value=1 and (mindiff.value>minarray[4 * B_Index + A_Index] or maxdiff.value<maxarray[4 * B_Index + A_Index])
				indexkdisable[A_Index]++, indexddisable++
			else
			{
				if indexd.value=0
					indexkdisable[A_Index]++
				if indexk.value=0
					indexddisable++
			}
		if indexddisable=4
			indexd.enabled:=0
		else
			indexd.enabled:=1
	}
	while A_Index<=kmode.length
		if indexkdisable[A_Index]=4
			kmode[A_Index].enabled:=0
		else
			kmode[A_Index].enabled:=1
}

; Determines the song to play and updates the GUI when found
RollSong(songpacks, kmodes, songdiff, mindiff, maxdiff)
{
	if CheckFilter()
		Return
	loop
	{
		if A_Index>maxtries:=3000000
		{
			statusbar.SetText("We are out of charts! Would you please widen up your settings?:)")
			Return
		}
		;Select Random k-Mode
		kmode:=""
		while kmode=""
		{
			randomnum := Random(1,4)
			if kmodes[randomnum].value=1 and kmodes[randomnum].enabled=1
				Switch randomnum
				{
					Case 1:
						kmode:="4k"
					Case 2:
						kmode:="5k"
					Case 3:
						kmode:="6k"
					Case 4:
						kmode:="8k"
				}
		}

		;Select Random Difficulty.
		songdif:=""
		while songdif=""
		{
			maximum:=maxdiff.value
			minimum:=mindiff.value
			randomnum := Random(1,4)
			if songdiff[randomnum].value=1 and songdiff[randomnum].enabled=1
				Switch randomnum
				{
					Case 1:
						songdif:="NM"
						color:="00FF00"
					Case 2:
						songdif:="HD"
						color:="00FFFF"
					Case 3:
						songdif:="MX"
						color:="FF8E55"
					Case 4:
						songdif:="SC"
						color:="FF00FF"
				}
		}
		if Mod(A_Index,10000)=0
			statusbar.SetText("Be patient... rolling dice! Tries left: " Format("{:d}",(maxtries-A_Index)/10000) "k")
	} until songsdbmem[songnumber:=Random(1,songsdbmem.length)].%kmode%.%songdif%>0
		and songsdbmem[songnumber].%kmode%.%songdif%<=maximum
		and songsdbmem[songnumber].%kmode%.%songdif%>=minimum
		and CheckSongPack(songsdbmem[songnumber].sg, songsdbmem[songnumber].realsg)
		and songsdbmem[songnumber].order>-1
		and RetrieveChartFromExcludeDb(songsdbmem[songnumber].id, RTrim(kmode,"k"), songdif, songnumber)
	guisongname.Text:=songsdbmem[songnumber].Name
	guikmode.Text:=StrUpper(kmode)
	guidiff.SetFont("W700 C" . color)
	guidiff.Text:=songdif
	if songdif="SC"
		starcolors:=["DF0074", "C604E3", "3C65FF"]
	else
		starcolors:=["FFFD55", "FF8E55", "FF0000"]
	guistarsy.SetFont("s19 W700 C" . starcolors[1])
	guistarsy.Text:=""
	guistarso.SetFont("s19 W700 C" . starcolors[2])
	guistarso.Text:=""
	guistarsr.SetFont("s19 W700 C" . starcolors[3])
	guistarsr.Text:=""
	while A_Index<=Songsdbmem[songnumber].%kmode%.%songdif%
		if A_Index<=5
			guistarsy.Text:=guistarsy.Text . "★"
		else if A_Index>5 and A_Index<=10
			guistarso.Text:=guistarso.Text . "★"
		else
			guistarsr.Text:=guistarsr.Text . "★"
	global kmod:=RTrim(kmode,"k"), songd:=songdif, songid:=songsdbmem[songnumber].id
	if djmaxexcludedben.value
		excludebox.Enabled := 1
	excludebox.Value:= 0, excludebox.Visible := 1
	SelectSong(Songsdbmem[songnumber], kmode, songdif)
	CacheSongSelection(Songsdbmem[songnumber], kmode, songdif, 0)
}

; Sends Input to game
SelectSong(song, kmode, songdif)
{
	try WinActivate("ahk_exe DJMax Respect V.exe")
	catch
	{
		statusbar.SetText(statusnogame[random(1,statusnogame.length)])
		Return
	}
	SendFunc("PgUp")
	statusbar.SetText("Sending Input..." song.order "x " substr(song.name,1,1))
	;In future need to implement song.order for # and !@#-Groups
	if ord(strupper(song.name))-64 < 1
	{
		SendFunc("z")
		SendFunc("PgDn")
		SendFunc("down", song.order-1)
	}
	else
		SendFunc(strlower(substr(song.name,1,1)), song.order)
	oldletter:=strlower(substr(song.name,1,1))
	SendFunc(RTrim(kmode,"k"))
	if (songdif="HD" or songdif="MX" or songdif="SC") and (song.%kmode%.hd>0 or song.%kmode%.hd=-1)
		SendFunc("right")
	if (songdif="MX" or songdif="SC") and (song.%kmode%.mx>0 or song.%kmode%.mx=-1)
		SendFunc("right")
	if songdif="SC" and (song.%kmode%.sc>0 or song.%kmode%.sc=-1)
		SendFunc("right")
	statusbar.SetText(statusplay[random(1,statusplay.length)])
}

SendFunc(key, repeat:=1)
{
	while (repeat-->0)
	{
		If key="right"
			Sleep 2*delaykeyinput.value
		Send "{" . key . " down}"
		Sleep delaykeyinput.value
		Send "{" . key . " up}"
		Sleep delaykeyinput.value
	}
}

;Evaluate special unlock conditions
SpecialCase()
{
	for song in special
		switch song.Text
		{
			Case "Airwave ~Extended Mix~":
				dlcpacks[sp.Get("CL")-4].Value and dlcpacks[sp.Get("T1")-4].Value?song.Value:=1:song.Value:=0
			Case "Diomedes ~Extended Mix~":
				dlcpacks[sp.Get("VL2")-4].Value?song.Value:=1:song.Value:=0	
			Case "Flowering ~Original Ver.~":
				dlcpacks[sp.Get("V1")-4].Value?song.Value:=1:song.Value:=0
			Case "Here in the Moment ~Extended Mix~":
				dlcpacks[sp.Get("BS")-4].Value and dlcpacks[sp.Get("T1")-4].Value?song.Value:=1:song.Value:=0
			Case "Karma ~Original Ver.~":
				dlcpacks[sp.Get("V3")-4].Value?song.Value:=1:song.Value:=0
			Case "SON OF SUN ~Extended Mix~":
				dlcpacks[sp.Get("CL")-4].Value and dlcpacks[sp.Get("BS")-4].Value?song.Value:=1:song.Value:=0
			Case "Megingjord":
				dlcpacks[sp.Get("VL3")-4].Value and dlcpacks[sp.Get("VL5")-4].Value?song.Enabled:=1:(song.Enabled:=0,song.Value:=0)
		}
}

ToggleAllSongPacks(*)
{
	for packs in songpacks
		if packs.enabled=1
			if songpacktoggle.value=1
				packs.value:=1
			else
				packs.value:=0
	ChangeComboBox(2)
	ChangeComboBox(1)
	ChangeComboBox(0)
	Checkfilter()
}

ToggleCollSongPacks(*)
{
	for packs in dlcpacks
	{
		if A_Index<=maindlccount
			continue
		if packs.enabled=1
			if collabpacktoggle.value=1
				packs.value:=1
			else
				packs.value:=0
	}
	Checkfilter()
}

ToggleGui(guiel:="", force:=0, *)
{
	static shown:=[0,0,0]
	if type(guiel)="Gui.Checkbox" or type(guiel)="Gui.Pic" or type(guiel)="Gui.Button"
		str:=guiel.Name
	else
		str:=guiel
	switch str
	{
		Case "Options":
			el:=1
			guimenu:=DjMaxGuiSubMenu
			command:="ModifySettings"
		Case "Stats":
			el:=2
			guimenu:=DJMaxGuiStat
			command:=""
		Case "SubA","SubB","SubC","SubD":
			el:=3
			guimenu:=DJMaxGuiColl
			command:=""
		Default:
			Msgbox("Menu: " str " does not exist!","Warning!",0x40)
			Return
	}
	if force
	{
		shown[el]:=0
		Return
	}
	if shown[el]
	{
		guimenu.Hide
		if command
			%command%()
	}
	else
		guimenu.Show(DJMaxGui.GetClientPos(&x,&y,&w) "x" x+w "y" y-30 )

	shown[el]?shown[el]:=0:shown[el]:=1
}

ToggleMainDLCSongPacks(*)
{
	for packs in dlcpacks
		if packs.enabled=1
		{
			if A_index>maindlccount
				break
			if dlcpacktoggle.value=1
				packs.value:=1
			else
				packs.value:=0
		}
	Checkfilter()
}

UpdateSlider(update:=1,slider:=0)
{
	if update
		statusbar.SetText("")
	if mindiff.value>maxdiff.value and slider=1
		mindiff.value:=maxdiff.value
	else if maxdiff.value<mindiff.value and slider=0
		maxdiff.value:=mindiff.value
	while A_Index<=15
		if A_Index<=5 and mindiff.value<=A_Index and maxdiff.value>=A_Index
			stars[A_Index].SetFont("s20 CFFFD55 W700")
		else if A_Index>5 and A_Index<=10 and mindiff.value<=A_Index and maxdiff.value>=A_Index
			stars[A_Index].SetFont("s20 CFF8E55 W700")
		else if A_Index>10 and A_Index<=13 and mindiff.value<=A_Index and maxdiff.value>=A_Index
			stars[A_Index].SetFont("s20 CFF0000 W700")
		else if A_Index>13 and A_Index<=15 and mindiff.value<=A_Index and maxdiff.value>=A_Index
			stars[A_Index].SetFont("s20 CFF00FF W700")
		else
			stars[A_Index].SetFont("s20 CFFFFFF W700")
	if update
		CheckFilter(0)
}