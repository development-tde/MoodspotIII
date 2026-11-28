;* ------------------------------------------------------------------------
;*  Title     :	IZI-Link equates include file
;*  Version   :	V0.01
;*  File      :	IZI-Link_equates.inc
;*  Part of   :	-
;*  Author    :	J.M. Fortanier
;*  Project   :	-
;*  Purpose   :	-
;*  Created   :	2015
;*  Modified  :	2021
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  IZI-Devices:
;* ------------------------------------------------------------------------

; WildCard
.equ	WildCardDevice=$00

; Level0 Devices:
.equ	IZIDMXSplitter=$71
.equ	IZISplitterMerger=$72
.equ	IZIUSBInterface=$73

; Level1 Devices:
.equ	IZILinkDriver=$61

; Level2 Devices:
.equ	MoodSpot1000=$01
.equ	MoodSpot2000=$02
.equ	MoodSpotRGBW=$03
.equ	IZITwoChannel=$04
.equ	IZIDriveCC4=$05
.equ	IZIDriveCV4=$06
.equ	MoodSpotII=$07
.equ	MoodSpotII_TW1000=$07
.equ	MoodSpotII_TW2000=$08
.equ	MoodSpotII_RGBW=$09
.equ	IZIDriveCC2=$0A
.equ	MoodSpotIIa=$0B
.equ	MoodSpotIIa_TW1000=$0B
.equ	MoodSpotIIa_TW2000=$0C
.equ	MoodSpotIIa_RGBW=$0D
.equ	IZIToDMX=$0E
.equ	IZILC6MKIII=$0F
.equ	IZILC6MKIIIpwm=$10

.equ	IZIControl1V=$11			; Hotel Slave Device
.equ	IZIControl3V=$12			; Hotel Slave Device
.equ	RCU_Z14244=$13				; Hotel Controller Allways ID= 0x00000100

;.equ	MoodSpot_WD3000=$14
;.equ	MoodSpot_TW3000=$15

.equ	IZIDriveCC1S4=$16
.equ	IZIDriveCC1=$17
.equ	IZIDriveCC1S4plus=$18
.equ	IZIDriveCC1plus=$19

.equ	MoodspotIIIwf=$1A			; 25W World Forum Version
.equ	MoodspotIII=$1B				; 35W Standard Version
.equ	MoodSpotIII_TW2000=$1C
.equ	MoodSpotIII_WD3000=$1D
.equ	MoodSpotIII_Var2=$1E
.equ	MoodSpotIII_Var3=$1F
.equ	MoodSpotIII_Var4=$20
.equ	MoodSpotIII_ATW=$21

.equ	DeviceTypeError=$40

; Miscellaneous Devices:
.equ	ZokuAC1=$41
.equ	LC16CM=$42
.equ	LC12SB=$43
.equ	IZIAC1=$44
.equ	LC12SBII=$45
.equ	LC16CMII=$46
.equ	LC16SBE1=$47

;* ------------------------------------------------------------------------
;*  IZI-Commands:
;* ------------------------------------------------------------------------

; Bit6 must be '0'

.equ	Command_NULL=$00
.equ	Command_VersionStateRequest=$01
.equ	Command_JumpToBootloader=$02
.equ	Command_JumpToApplication=$03
.equ	Command_CheckApplicationCRC=$04

.equ	Command_SpotOn=$06
.equ	Command_LockBaudrate=$07
.equ	Command_Discover=$08
.equ	Command_Withdraw=$09
.equ	Command_Identify=$0A
.equ	Command_SetAddressMode=$0B
.equ	Command_AnalogRequest=$0C
.equ	Command_MonitorRequest=$0C
.equ	Command_RequestAddressMode=$0F
.equ	Command_RequestAddressTable=$10
.equ	Command_DisableUplink=$11
.equ	Command_FactoryDefault=$12
.equ	Command_WriteText=$13
.equ	Command_RequestText=$14
.equ	Command_UpdateTable=$15
.equ	Command_RequestMasterStatus=$16
.equ	Command_MasterProceed=$17
.equ	Command_GoMasterMode=$18

.equ	Command_SendControl=$19		; Hotel Command

.equ	Command_WriteRegisters=$20
.equ	Command_ReadRegisters=$21

.equ	Command_WriteFlashPage=$80
.equ	Command_WriteFlashPageSecure=$81
.equ	Command_WriteProductionData=$82
.equ	Command_ReadProductionData=$83
.equ	Command_WriteExternProductionData=$84
.equ	Command_ReadExternProductionData=$85
.equ	Command_UpdateEmitter=$86
.equ	Command_SendEmitterData=$87
.equ	Command_WriteEmitterTable=$88

.equ	Command_UI=6			; Command bit6 is Command from USB-Interface

;* ------------------------------------------------------------------------
;*  Command Codes:
;* ------------------------------------------------------------------------

.equ	PhasedGroupcastLevel2=$FB	; Groupcast for Hotel System. All Slaves will reply

.equ	GroupcastLevel0=$FC
.equ	GroupcastLevel1=$FD
.equ	GroupcastLevel2=$FE
.equ	Broadcast=$FF

.equ	DataStart=$23
.equ	DMXStart=$24
.equ	CommandStart=$26
.equ	ReplyStart=$40
.equ	EndOfFrame=$0D
.equ	Preamble=$00

;* ------------------------------------------------------------------------
;*  SIG60:
;* ------------------------------------------------------------------------

;Register1:
.equ	F1nF0=0		; F1 not F0
.equ	RLBCK=1		; Remote Loopback
.equ	IFHOPEN=2		; Interference Hop Enable
.equ	LONGWUM=3		;
.equ	nAUTOSLEEP=4
.equ	nAUTOWUM=5
.equ	nLOOPBACK=6
.equ	IFDET=7		; Interference detected

;* ------------------------------------------------------------------------
;*  DMX Fail
;* ------------------------------------------------------------------------

.equ	FailStartOff=$00
.equ	FailStartHold=$01
.equ	FailStartMax=$02
.equ	FailStartWave=$0F
.equ	FailOperationOff=$00
.equ	FailOperationHold=$10
.equ	FailOperationMax=$20
.equ	FailOperationWave=$F0

;* ------------------------------------------------------------------------
;*  Status:
;* ------------------------------------------------------------------------

.equ	ST_Ok=0
.equ	ST_Idle=1

.equ	ST_OverTemp=128
.equ	ST_LedOverTemp=129
.equ	ST_Led1OverTemp=130
.equ	ST_Led2OverTemp=131
.equ	ST_UnderVoltage=132
.equ	ST_OverVoltage=133
.equ	ST_OverCurrent=134
.equ	ST_OutputOpen=135
.equ	ST_OutputShort=136
.equ	ST_Output1Open=137
.equ	ST_Output1Short=138
.equ	ST_Output2Open=139
.equ	ST_Output2Short=140
.equ	ST_Output3Open=141
.equ	ST_Output3Short=142
.equ	ST_Output4Open=143
.equ	ST_Output4Short=144
.equ	ST_OverLoad=145
.equ	ST_PLCerror=146
.equ	ST_TableError=147
.equ	ST_BadComQuality=148
.equ	ST_DacError=149
.equ	ST_ProductiondataError=150
.equ	ST_ELFError=151

;* ------------------------------------------------------------------------
;*  Booleans:
;* ------------------------------------------------------------------------

.equ	Ok=$00
.equ	nOk=$01

.equ	False=$00
.equ	True=$01
.equ	UnknownCommand=$02
.equ	WrongType=$03

.equ	StateApplication=$01
.equ	StateBootloader=$02
