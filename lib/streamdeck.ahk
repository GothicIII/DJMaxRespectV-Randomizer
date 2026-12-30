OnMessage(0x004A,Receive_Connection_Data)

Receive_Connection_Data(wParam,lParam,*)
{
	if !sdsupport.value
		Return
	;1: hwnd, 2: context_b, 3: context_m, 4: context_e
	global allcontext:=StrSplit(StrGet(NumGet(lParam, 2*A_PtrSize, "Ptr")),"_")
	if allcontext.length<4
	{
		Msgbox "Error receiving data!"
		Return
	}
	
	if globwparam and globwparam!=allcontext[4]
		statusbar.SetText("Connection to StreamDeck reestablished!")
	else 
		statusbar.SetText("Connection to StreamDeck established!")
	global globwparam:=allcontext[4]

	ConstructJson(allcontext[2], "showOk")
}

ResetTiles()
{
	ConstructJSON(allcontext[1], "setTitle", Map("title","DJ\n\nM\na\nx"))
	ConstructJSON(allcontext[1], "setImage", Map("image", "Icons/DJMax/0_ostar_@2x.png"))
	ConstructJSON(allcontext[1], "setState", Map("state", 0))
	ConstructJSON(allcontext[2], "setTitle", Map("title","Respect\nV"))
	ConstructJSON(allcontext[2], "setImage", Map("image", "Icons/DJMax/0_ostar_@2x.png"))
	ConstructJSON(allcontext[3], "setState", Map("state", 0))
	ConstructJSON(allcontext[3], "setTitle", Map("title","Random\ni\nz\ne\nr"))
	ConstructJSON(allcontext[3], "setImage", Map("image", "Icons/DJMax/0_ostar_@2x.png"))
}

;Send_WM_Copydata(sg.Name ";" sg.Realsg ";" km ";" sg.%km%.%sd% ";" sd, globwparam)
SendTiles(sgname, sgrealsg, km, dfs, sd)
{
	ConstructJSON(allcontext[1], "setTitle", Map("title", FormatStrForSDTile(sgname)))
	ConstructJSON(allcontext[1], "setImage", Map("image", "Icons/DJMax/" (dfs>=5?5:dfs) "_ystar" (sd="SC"?"_sc_":"_") "@2x.png"))
	ConstructJSON(allcontext[1], "setState", Map("state", StrLen(sgname)>9?0:1))
	ConstructJson(allcontext[2], "setTitle", Map("title", FormatStrForSDTile(StrReplace(sgrealsg,"&",,,,1))))
	ConstructJSON(allcontext[2], "setImage", Map("image", "Icons/DJMax/" (dfs>=10?5: dfs-5>0?dfs-5:0) "_ostar" (sd="SC"?"_sc_":"_") "@2x.png"))
	ConstructJSON(allcontext[3], "setState", Map("state", 1))
	ConstructJSON(allcontext[3], "setTitle", Map("title", km " " sd))
	ConstructJSON(allcontext[3], "setImage", Map("image", "Icons/DJMax/" (dfs>10?dfs-10:0) "_rstar" (sd="SC"?"_sc_":"_") "@2x.png"))
}

SendData(str)
{  
    SizeInBytes := (StrLen(str)+1)*2
	CopyDataStruct := Buffer(3*A_PtrSize)
    NumPut( "Ptr", SizeInBytes, "Ptr", StrPtr(str), CopyDataStruct, A_PtrSize)
	try Sendmessage(0x004A,0,CopyDataStruct,,"ahk_id" globwparam)
	catch
	{
		Msgbox("Ups, could not connect to StreamDeck API!`nPossibly a permission problem, please run as admin and retry.`n`nNOTE: To permanently run as admin enable 'Admin-Permissions' in options. ","Error!")
		global globwparam:=""
	}
}

ConstructJson(context, event, mapdata:="")
{
	SendData('{"context":"' context '","event":"' event '"' (mapdata?',"payload":{' hMaptoJSONStr(mapdata) '}}':'}'))
}

; Recursive helper Function to convert a Map object back to a JSON-String 
hMaptoJSONStr(mapobj)
{
	for nam,val in mapobj
		if type(val)="Map"
			stringchain .= chr(34) nam chr(34) ":{" hMapToJSONStr(val) "},"
		else
		{
			;simple test for numerical vars
			try val := val+0
			catch
				if val!="false" and val!="true"
					val := chr(34) val chr(34)
			stringchain .=  chr(34) nam chr(34) ":" (substr(val,2,5)="_str_"? chr(34) substr(val,7) : val) ","
		}
	Return substr(stringchain,1,-1)
}

;str := "Bunny Bunny CarroA CarroB CarroC CarroD"
;str := "Tekken Tag Tournament Piano Intro -Massive True Mix-"
;str := "sO mUCH iN LUV ~Melodic Twisted Mix~"
;We have 12 chars room at char size 6, keep in mind some are wide like 'L'
;Recheck replace variable, there is surely a case which is not tested
FormatStrForSDTile(str,len:=10)
{
	position:=1, breaklist:=[0], lastblank:=0, lastsymbol:=0
	loop parse str
	{
		if A_Loopfield=" "
			lastblank:=A_Index
		else if A_Loopfield~="[^a-zA-Z0-9 ]"
			lastsymbol:=A_Index
		if Mod(position-breaklist[breaklist.length],len+1)=0
		{
			if lastblank>position-len and lastblank>0
				breaklist.push(lastblank)
			else if lastsymbol>position-len and lastsymbol>0
				breaklist.push(lastsymbol)
			else
				breaklist.push(position)
			data_two .= SubStr(str,breaklist[breaklist.length-1]+1,breaklist[breaklist.length]-breaklist[breaklist.length-1]-(breaklist[breaklist.length]=lastblank?1:0)) "\n"
		}
		position++
	}
	Return data_two .= SubStr(str,breaklist[breaklist.length]+1)
}