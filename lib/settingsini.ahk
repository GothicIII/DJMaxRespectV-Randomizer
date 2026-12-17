; Read settings from ini and apply them
GetSettings()
{
	settings.Set("admin",iniread("DJMaxRandomizer.ini", "config", "admin"))
	settings.Set("collmus",iniread("DJMaxRandomizer.ini", "dlc_owned", "collmus"))
	settings.Set("collvar",iniread("DJMaxRandomizer.ini", "dlc_owned", "collvar"))
	settings.Set("difficulty",iniread("DJMaxRandomizer.ini", "config", "difficulty"))
	settings.Set("djmexclude",iniread("DJMaxRandomizer.ini", "config", "DJMExclude"))
	settings.Set("exclude",iniread("DJMaxRandomizer.ini", "keys", "exclude"))
	settings.Set("keydelay",iniread("DJMaxRandomizer.ini", "config", "keydelay"))
	settings.Set("kmodes",iniread("DJMaxRandomizer.ini", "config", "kmodes"))
	settings.Set("main",iniread("DJMaxRandomizer.ini", "dlc_owned", "main"))
	settings.Set("max",Iniread("DJMaxRandomizer.ini", "config", "max"))
	settings.Set("min",Iniread("DJMaxRandomizer.ini", "config", "min"))
	settings.Set("packs",iniread("DJMaxRandomizer.ini","packs_selected", "packs"))
	settings.Set("passthrough",iniread("DJMaxRandomizer.ini", "keys", "passthrough"))
	settings.Set("plipack",iniread("DJMaxRandomizer.ini", "dlc_owned", "plipak"))
	settings.Set("progression",iniread("DJMaxRandomizer.ini", "config", "progression"))
	settings.Set("reroll",iniread("DJMaxRandomizer.ini", "keys", "reroll"))
	settings.Set("roll",iniread("DJMaxRandomizer.ini", "keys", "roll"))
	settings.Set("sorting",iniread("DJMaxRandomizer.ini", "config", "Sorting"))
	settings.Set("special",iniread("DJMaxRandomizer.ini", "dlc_owned", "special"))
	settings.Set("streamdeck",iniread("DJMaxRandomizer.ini", "config", "sd"))
	settings.Set("subpacks",iniread("DJMaxRandomizer.ini","packs_selected", "subpacks"))
	settings.Set("toggle",iniread("DJMaxRandomizer.ini", "keys", "toggle"))
	settings.Set("winposx",iniread("DJMaxRandomizer.ini", "config", "winposx"))
	settings.Set("winposy",iniread("DJMaxRandomizer.ini", "config", "winposy"))
	passthrough.value:=settings.Get("passthrough")
	admin.value:=settings.Get("admin")
	djmaxexcludedben.value:=settings.Get("djmexclude")
	progressioncb.value:=settings.Get("progression")
	delaykeyinput.value:=settings.Get("keydelay")
	sortorder.value:=settings.Get("sorting")
	sdsupport.value:=settings.Get("streamdeck")
	mindiff.value:=settings.Get("min")
	maxdiff.value:=settings.Get("max")
	loop parse settings.Get("kmodes")
		kmode[A_Index].value:=A_Loopfield
	loop parse settings.Get("difficulty")
		diffmode[A_Index].value:=A_Loopfield
	global winposx:=settings.Get("winposx"), winposy:=settings.Get("winposy")
	; fix if no songpacks are enabled
	if settings.Get("packs")=0
		settings.Set("packs",1)
	loop parse settings.Get("packs")
		songpacks[A_Index].value:=(A_Loopfield=2?-1:A_Loopfield)
	; main dlcpacks
	if settings.Get("main")="0"
		loop maindlccount-1
			settings.Set("main", settings.Get("main") . "0")
	loop parse settings.Get("main")
		dlcpacks[A_Index].value:=A_Loopfield, songpacks[A_Index+4].Enabled:=A_Loopfield

	; dlcmus
	if settings.Get("collmus")=0
		songpacks[songpacks.length-2].enabled:=0
	loop parse settings.Get("collmus")
		dlcpacks[A_Index+maindlccount].value:=A_Loopfield
	; dlcvar
	if settings.Get("collvar")=0
		songpacks[songpacks.length-1].enabled:=0
	loop parse settings.Get("collvar")
		dlcpacks[A_Index+musicdlccount].value:=A_Loopfield
	; dlcpli	
	if settings.Get("plipack")=0
		songpacks[songpacks.length].enabled:=0
	loop parse settings.Get("plipack")
		dlcpacks[A_Index+varietydlccount].value:=A_Loopfield
	; subsongpacks
	loop parse settings.Get("subpacks")
	{
		subsongpacks[A_Index].value:=A_Loopfield
		if !dlcpacks[maindlccount+A_Index].value
			subsongpacks[A_Index].Enabled:=0
	}
	;Special case for Megingjord
	special[6].Value:=settings.Get("special")
}

; Write settings to ini and close StreamDeck connection
SaveAndExit(quit:=1,*)
{
	if settings["admin"]!=admin.value
		iniwrite(admin.value,"DJMaxRandomizer.ini", "config", "admin")
	if settings["min"]!=mindiff.value
		iniwrite(mindiff.value,"DJMaxRandomizer.ini", "config", "min")
	if settings["max"]!=maxdiff.value
		iniwrite(maxdiff.value,"DJMaxRandomizer.ini", "config", "max")
	if settings["kmodes"]!=ArrToStr(kmode)	
		iniwrite(ArrToStr(kmode), "DJMaxRandomizer.ini", "config", "kmodes")
	if settings["difficulty"]!=ArrToStr(diffmode)	
		iniwrite(ArrToStr(diffmode),"DJMaxRandomizer.ini", "config", "difficulty")
	DJMaxGui.GetClientPos(&x,&y)
	if settings["winposx"]!=x
		iniwrite(x,"DJMaxRandomizer.ini", "config", "winposx")
	if settings["winposy"]!=y
		iniwrite(y,"DJMaxRandomizer.ini", "config", "winposy")
	if settings["djmexclude"]!=djmaxexcludedben.value	
		iniwrite(djmaxexcludedben.value,"DJMaxRandomizer.ini", "config", "DJMExclude")
	if settings["keydelay"]!=delaykeyinput.value
		iniwrite(delaykeyinput.value, "DJMaxRandomizer.ini", "config", "keydelay")
	if settings["progression"]!=progressioncb.value
		iniwrite(progressioncb.value, "DJMaxRandomizer.ini", "config", "progression")
	if settings["sorting"]!=sortorder.value
		iniwrite(sortorder.value, "DJMaxRandomizer.ini", "config", "Sorting")
	if settings["streamdeck"]!=sdsupport.value
		iniwrite(sdsupport.value, "DJMaxRandomizer.ini", "config", "sd")	
	if settings["roll"]!=keyrollmod.Value*100+keyroll.Value
		iniwrite(keyrollmod.Value*100+keyroll.Value, "DJMaxRandomizer.ini", "keys", "roll")	
	if settings["reroll"]!=keyrollmod.Value*100+keyroll.Value
		iniwrite(keyrerollmod.Value*100+keyreroll.Value, "DJMaxRandomizer.ini", "keys", "reroll")		
	if settings["toggle"]!=keytglmod.Value*100+keytgl.Value
		iniwrite(keytglmod.Value*100+keytgl.Value, "DJMaxRandomizer.ini", "keys", "toggle")		
	if settings["exclude"]!=keyexcludemod.Value*100+keyexclude.Value
		iniwrite(keyexcludemod.Value*100+keyexclude.Value, "DJMaxRandomizer.ini", "keys", "exclude")		
	if settings["passthrough"]!=passthrough.Value
		iniwrite(passthrough.Value, "DJMaxRandomizer.ini", "keys", "passthrough")			
	if settings["packs"]!=ArrToStr(songpacks)
		iniwrite(ArrToStr(songpacks),"DJMaxRandomizer.ini", "packs_selected", "packs")
	if settings["subpacks"]!=ArrToStr(subsongpacks)
		iniwrite(ArrToStr(subsongpacks),"DJMaxRandomizer.ini", "packs_selected", "subpacks")
	if settings["main"]!=ArrToStr(dlcpacks,1,maindlccount)
		iniwrite(ArrToStr(dlcpacks,1,maindlccount),"DJMaxRandomizer.ini", "dlc_owned", "main")
	if settings["collmus"]!=ArrToStr(dlcpacks,maindlccount+1,musicdlccount)
		iniwrite(ArrToStr(dlcpacks,maindlccount+1,musicdlccount),"DJMaxRandomizer.ini", "dlc_owned", "collmus")
	if settings["collvar"]!=ArrToStr(dlcpacks,musicdlccount+1,varietydlccount)
		iniwrite(ArrToStr(dlcpacks,musicdlccount+1,varietydlccount),"DJMaxRandomizer.ini", "dlc_owned", "collvar")
	if settings["plipack"]!=ArrToStr(dlcpacks,varietydlccount+1,dlcpacks.length)
		iniwrite(ArrToStr(dlcpacks,varietydlccount+1,dlcpacks.length),"DJMaxRandomizer.ini", "dlc_owned", "plipak")
	if settings["special"]!=Special[6].Value
		iniwrite(Special[6].Value,"DJMaxRandomizer.ini", "dlc_owned", "special")
	if djmaxexcludedben.Value
	{	
		filedb:=fileopen("DJMaxExcludeCharts.db","w")
		global excludedb, songsdbmem
		validid:=Map()
		;Sorry for beeing shit. This is temporary until I have a better solution.
		for song in songsdbmem
			validid.Set(song.id,1)
		skip:=0
		for id, data in excludedb
			if validid.Has(id)
			{
				filedb.pos:=16*(A_Index-1-skip)
				filedb.write(id . ";" . Format("0x{:04x}", data) . "`n")
			}
			else
				skip++
		filedb.close()
	}
	if quit
	{
		if globwparam
			Close_Connection(globwparam)
		ExitApp
	}
}

; Settings has to be updated for one position only else multiple changes will be ignored. 
UpdateSettings(position,curset)
{
	loop parse curset
		if position=A_Index
			newsettings .= !A_Loopfield
		else
			newsettings .= A_Loopfield
	return newsettings
}