;* ------------------------------------------------------------------------
;*  Title     :	TDE-lighttech MoodspotIII
;*  Version   :	Application V3.28 Bootloader V4.3
;*  File      :	MoodspotIII_V3.28_V4.3.asm
;*  Part of   :	ATXMEGA32A4(U) @ 4MHz, PCB: 21010606
;*  Author    :	J.M. Fortanier
;*  Project   :	MoodspotIII
;*  Purpose   :	-
;*  Created   :	2021
;*  Modified  :	2026
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------ 
;*  Firmware Revision:
.equ	FW_Major=3
.equ	FW_Minor=28
;*
;*  IZI-Link Protocol Revision:
.equ	Protocol_Major=1
.equ	Protocol_Minor=5
;* ------------------------------------------------------------------------

#define Application
;#define Bootloader

;#define CRC_Off
;#define TESTING
;#define NoLEDRed
;#define NoLEDGreen

;#define TableFromFlash
;#define WRGBtable_V0_1_0		; World Forum Den Haag versie 25W`
;#define WRGBtable_V27_1_0		; Versie 35W
;#define WRGBtable_V27_1_1		; Versie 37W

;#define MeasureTWTable
;#define RandomOff
;#define TestPin

;* ------------------------------------------------------------------------
;* V1.9	Initial version 
;* V1.10	Identical to V1.9, but no Emitter programming
;* V1.11	Max IntTemp bug solved
;*	OverTempLed Flag bug solved
;* V1.12	Logging added
;*	UNIO pin to input after read
;*	PWM bugs solved
;*	EmitterTable bug solved (CCT >= 252 in 6500K mode)
;*	Power Calculator bug solved, NOT TESTED!!!
;*	Fixed maximum Power for device added
;*	Test for DeviceMode write added
;*	TempTable bug solved
;*	DMXfail bug solved
;* V2.0	Device Identity from Emitter
;*	  26: MoodSpotIII 25W World Forum Version
;*	  27: MoodSpotIII 35W Standard Version
;*	TODO: Output Open/Short detection
;*	TODO: production data table fault indication
;* V2.1	MoodSpot power increased from 25 to 35W
;*	Internal Temp limits updated
;* V2.2	MCP4725A0/A1/A2/A3 supported
;*	Bug: Blink_GreenDatafail
;* V3.0	Compatible with Extended Table
;*	Table from Flash possible
;*	WD3000 EmmiterTable added (From Flash)
;*	ToDo: Output only for TW?????
;* V3.1	Ch2/3/4 LM3409 EN signals on GPIO Outputs
;*	ATxmegaA4/ATxmegaA4U detection
;*	No DAC outputs for ATxmegaA4
;*	All Channels start at 2kHz PWM for ATxmegaA4
;*	PWM frequencies differ for all channels
;*	Cap switching faster
;*	Temperature Correction bug solved
;*	Low output PWM correction on all channels for XmegaA4
;*	Mode M5 DMXfail bug solved
;*	PWM4_Count bug solved
;* V3.2	HF/MF/LF table bug solved for DAC=255
;*	Set index to 255 for NoDAC in HF/MF/LF Table
;*	PWM Filtering & Refresh @100Hz
;*	Cap switching faster again
;* V3.3	Switch/BlinkTimer timing in TimerE0 restored, because of 100Hz
;* V3.4	ProcessorType (A4/A4U) from REVID rather than from FUSEBYTE5
;*	ELFerror from REVID/FUSEBYTE5
;*	Processor added to Monitor Parameters
;*	Powerup Counter added to Monitor Parameters
;*	Reset Cause added to Monitor Parameters
;*	Sequence Counter bug fixed
;*	TimerInit for ParallelMode bug solved
;*	PWM2off pin bug solved
;*	NoData Timeout to 3sec for IZI-LED Data
;* V3.5	DacMinimumHF increased to 32
;*	Xover/Identify DAC set bug solved
;* V3.6	Channels Different PWM bug solved
;*	LFMFHF Table bug solved
;* V3.7	DACs always on, Ch3 DAC refresh at +/-100kHz for ATxmega32A4 
;* V3.8	PWM not 'inverted'
;*	Ch1 LM3409 EN signal on GPIO Output
;*	Multiply Functions improved
;*	Random generator added
;*	DAC increases from DMX= 0
;*	DAC minumum Values changed
;*	DACimmediateHF changed
;*	DACmax bug solved
;*	PWM Frequency Slope changed
;*	Power Calculator improved
;*	Ch4 Risetime Correction bug solved
;* V3.9	Ch4 Frequency slope as in V3.7 only in RGBW modes
;* V3.10	Random amount depends on DAC value
;*	DataFail bug solved
;*	Default Mode= M6
;* V3.11	Only fade to DataFail, not back to normal DMX
;* V3.12	Modes with ControlChannel, switch Mode immedeately if Master=0
;*	Power Calculator improved
;*	Power Limiter improved
;*	MaxPower 35W -> 37W
;*	Mode M8 added
;* V3.13	Mode M8 removed
;*	TWD CCT Config added
;* V3.14	ParallelMode bugs solved
;*	Emmitter programming commands added, IZI-Manager >= V1.8.16
;* V3.15	RS485 communication bug solved
;* V3.16	2200K - 3000K CCT mode added
;* V3.17	Brownout voltage 42->40V
;* V3.26	Built on V3.17 (not on V3.18..V3.25): RGBW colours as V3.17, each
;*	channel its own DAC current from its own level. V3.22..V3.25 took one
;*	shared DAC from the highest channel; mixed colours then looked less
;*	like the MoodSpot+ (whose short PWM pulses lose light) than V3.17 did.
;*	Only the Dynamic mode switch work of V3.20..V3.25 is taken over:
;*	- Control Timeout every 10ms, 174 = 1.74s (V3.20, was 2*50 * 20ms)
;*	- Dynamic Mode Switch Filter: 4s crossfade of the outputs at a
;*	  Dynamic mode switch instead of starting from black (V3.20)
;*	- Switch to TrueWD on Master 0: ControlMode = WD (was the Control
;*	  value); Mode M6 RGBW wait jumped to the wrong TrueTW label (V3.20)
;*	- Input filters reset to the NEW mode's inputs at a switch (V3.21)
;*	- Sensitivity applied before the crossfade, so each channel fades in a
;*	  straight line from its old to its new light (V3.25)
;*	- CalculateMaxCurrent clears the MF/LF band flags only for a blocked
;*	  band: no short dip at a TW <-> RGBW switch (V3.24)
;*	- New: the DAC level of every channel crossfades from the old mode's
;*	  (TW: Master) to the new mode's (RGBW: own level before the
;*	  sensitivity), so a channel's current does not jump at the switch
;*	Not taken over: V3.18/V3.19 Parallel fixes, WDled mode, Brownout 35V,
;*	the shared DAC (V3.22..V3.25), MaxCurrent crossfade (V3.23)
;* V3.27	Dynamic mode switch crossfades the LIGHT of each channel (PWM x
;*	current) instead of its PWM and its current separately. A channel's
;*	light is PWM x own current, and in V3.26 both moved with the
;*	crossfade, so the light moved as its square: a leaving channel went
;*	out early (TW 1400K -> RGBW Green: red faded almost linearly instead
;*	of fast-then-slow as the MoodSpot+) and an arriving one came in late
;*	(a dip, RGBW Red <-> TW 1400K). The filter now runs on the light
;*	(PWM level x DAC value) and the PWM level is that light / the
;*	channel's present DAC value; the DAC still fades as in V3.26. At both
;*	ends this is exactly the V3.26 / V3.17 PWM and current, so nothing
;*	jumps. Outside a switch nothing changes (CalculateFade)
;* V3.28	During a Dynamic mode switch the current of a channel no longer
;*	fades: it holds the higher of its old and new value (DacHold), as
;*	the MoodSpot+ keeps one high current for all channels during its
;*	crossfade. V3.27 swept a leaving channel's DAC from ~239 to 25
;*	through the LF/MF/HF switching bands, where the real current is not
;*	proportional to the DAC value (the DAC sets the peak, the ripple per
;*	band differs), so the faded light still dipped and looked slow. Now
;*	a leaving channel keeps its current and only its PWM fades, and an
;*	arriving channel gets its new current at the start, while its PWM is
;*	still 0: both fade exactly. A channel lit at both ends with a lower
;*	new current steps to it when the switch ends (light / DAC model)
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;* Emitter Types MoodspotIII:
;*
;* 0= 25W WRGB (LE3543RGBW37)		; HW Variant 0
;* 27= 35W WRGB (LE3543RGBW37 8W/mK PCB)	; HW Variant 1
;* 29= WD3000 (35W), Table from Flash	; HW Variant 2
;* 30= VAR2 (35W), Table from Flash		; HW Variant 3
;* 31= VAR3 (35W), Table from Flash		; HW Variant 4
;* 32= VAR4 (35W), Table from Flash		; HW Variant 5
;*
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;* Device Modes MoodspotIII WRGB:
;*
.equ	MaxModes=7		; Max DeviceMode= M7
;*
;* Mode M1: Master RGBW Mode
;* Mode M2: RGBW Mode
;* Mode M3: TrueTW Mode
;* Mode M4: TrueWD Mode
;* Mode M5: Dynamic Auto 6 Channel
;* Mode M6: Dynamic Select 6 Channel (default)
;* Mode M7: Dynamic Select 7 Channel
;*
;* ------------------------------------------------------------------------
 
;* ------------------------------------------------------------------------
;* Status LED Blink Codes: 
;*
;* SIG60 Communication Error	1x
;* Emitter Table Fault		2x
;* Input Overvoltage		3x
;* Input Undervoltage		4x
;* Internal Overtemperature	5x
;* LED Overtemperature		6x
;* Overpower Limit		7x
;* DAC Error		8x
;* Output Short		9x
;* Output Open		10x
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  GPIO-ASSIGNMENT 			
;*  ATXmega32A4U	21010601/02				21010603
;* ------------------------------------------------------------------------
;*
;*	PA0	FRQ3_0		(GPIO Output)	Idem
;*	PA1	FRQ3_1		(GPIO Output)	Idem
;*	PA2	Internal NTC2	(ADC Input)		Idem
;*	PA3	Internal NTC1	(ADC Input)		Idem
;*	PA4	Vch4		(ADC Input)		Idem
;*	PA5	Vch3		(ADC Input)		Idem
;*	PA6	InputVoltage	(ADC Input)		Idem
;*	PA7	Vch1		(ADC Input)		Idem
;*
;*	PB0	Vch2		(ADC Input)		Idem
;*	PB1	Emitter NTC		(ADC Input)		Idem
;*	PB2	DAC4		(DAC Output)	Idem
;*	PB3	DAC3		(DAC Output)	Idem
;*
;*	PC0	PWM4		(PWM Output)	Idem
;*	PC1	FRQ4_0		(GPIO Output)	PWM4_EN	(PWM Output)
;*	PC2	FRQ4_1		(GPIO Output)	FRQ1_0	(GPIO Output)
;*	PC3	FRQ1_0		(GPIO Output)	FRQ1_1	(GPIO Output)
;*	PC4	PWM2		(PWM Output)	Idem
;*	PC5	FRQ1_1		(GPIO Output)	PWM2_EN	(PWM Output)
;*	PC6	FRQ2_0		(GPIO Output)	Idem
;*	PC7	FRQ2_1		(GPIO Output)	Idem
;*
;*	PD0	PWM1		(PWM Output)	Idem
;*	PD1	PWM1_EN		(GPIO Output)	Idem
;*	PD2	RXD		(USART Input)	Idem
;*	PD3	TXD		(USART Output)	Idem
;*	PD4	PWM3		(PWM Output)	Idem
;*	PD5	PWM2_EN		(GPIO Output)	PWM3_EN	(PWM Output)
;*	PD6	PWM4_EN		(GPIO Output)	FRQ4_0	(GPIO Output)
;*	PD7	PWM3_EN		(GPIO Output)	FRQ4_1	(GPIO Output)
;*
;*	PE0	SDA		(TWI Data)		Idem
;*	PE1	SCL		(TWI Clock)		Idem
;*	PE2	PLC_TXON		(GPIO Input)	Idem
;*	PE3	PLC_TXEN		(GPIO Output)	Idem
;*
;*	PR0	EE_IO/nSwitch	(GPIO In/Output)	Idem
;*	PR1	Clock		(Clock Input)	Idem
;*
;* ------------------------------------------------------------------------	

;* ------------------------------------------------------------------------
;* EEPROM Memory Map:
;* ------------------------------------------------------------------------
;*	
;*	0x1000 - 0x101F	Device Settings
;*	0x1020 - 0x103F	Text
;*	0x1040 - 0x105F	Max Temperatures
;*	0x1060 - 0x107F	Production Data
;*
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;* Emitter EEPROM Memory Map:
;* ------------------------------------------------------------------------
;*	
;*	0x0000 - 0x000F	Production Data
;*	0x0010 - 0x004F	Emitter Parameters
;*	0x0050 - 0x0051	Total Table Size
;*	0x0052 - 0x0151	Ch1 Table
;*	0x0152 - 0x0251	Ch2 Table
;*	0x0252 - 0x0351	Ch3 Table
;*	0x0352 - 0x0451	Ch4 Table
;*	0x0452 - 0x0453	CRC over 0x0010-0x0451
;*
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  Includes:
;* ------------------------------------------------------------------------

.include "IZI-Link_equates.inc"

;* ------------------------------------------------------------------------
;*  Equates:
;* ------------------------------------------------------------------------

.equ	Device_Type=MoodspotIIIwf	; 0x1A=IZI-MoodSpotIIIWF = Initial Type..

.equ	LED_NTCTempHysteresis=2		; Hysteresis for External NTC temperature derating

.equ	VBrownOut=40		; Brown-Out Voltage
.equ	VBrownOutHyst=1		; Brown-Out Hysteresis

.equ	VOverVoltage=52
.equ	VOverVoltageHyst=1

.equ	PWM_HighFrequency=22000		; High PWM Frequency
.equ	PWM_LowFrequency=3400		; Low PWM Frequency (min 2000)

.equ	Core_Clock=30000000
.equ	PWM_ClockHiRes=Core_Clock*4

;Misc:
.equ	Preambles=25
.equ	PAGESIZE=64			; FLASH PageSize

.equ	DMX_DimSpeed=4		; Dimming filter speed @100Hz	2=Fast, 7=Slow
.equ	PowerDerate_Speed=5

.equ	Data_Timeout=20		; 20= 0,4sec Timeout
.equ	IZIData_Timeout=150		; 150= 3sec Timeout
.equ	Switch_PushTimeOut=100		; 100= 2sec
.equ	LED_Timeout=25		; 25= 0.5sec Timeout
.equ	Reply_Timeout485=2		; 2ms Reply Timeout
.equ	Reply_TimeoutPLC=1		; 1ms Reply Timeout
.equ	Reply_TimeoutDiscover485=1	; 1ms Reply Timeout
.equ	TestMode_Timeout=5		; Testmode Timeout. Max 1310 (sec) 
.equ	Control_Timeout=174		; Control Timeout. Max 255 (* 10msec) (V3.26 as V3.20)
.equ	UpdateEmitter_Timeout=(5*50)	; 5*50= 5sec

.equ	ADC_Prescaler=4		; Prescaler for 8 channel, Each channel sampled at +/- 250Hz

.equ	RXBufferSize=138

;* ------------------------------------------------------------------------
;*  Hardware Dependent MoodspotIII:
;* ------------------------------------------------------------------------

.equ	Maximum_Power=37		; 37Watt max for MoodspotIII (<= 42W)

.equ	Int_ADCNTCThresholdTemp=6480	; Threshold at 103degC= 6480
.equ	Int_ADCNTCOffTemp=5728		; Fully derated at 108degC= 5728

.equ	MaxCurrentHF=244		; Theoretical maximum currents for DAC(256) (A*256)
.equ	MaxCurrentMF=237		;
.equ	MaxCurrentLF=217		;

;*  Minimum DAC values to prevent discontinuous switching:
.equ	DacMinimumHF=25		; DACminimum=17 for High Switching Frequency
				; Must be > EfactorHF / Dfactor
.equ	DacMinimumMF=80		; DACminimum=33 for Mid Switching Frequency
.equ	DacMinimumLF=125		; DACminimum=84 for Low Switching Frequency

.equ	DACimmediate=40		; Immediately go to HF if DAC below DACimmediate

;* 'A' factors (1000*Roff*Coff)/(2*L):
.equ	AfactorHF=25;20
.equ	AfactorMF=49;40
.equ	AfactorLF=125;101

;* 'C' factor ((1024/1000)*5*Rsns*(256/DACref)*Rdiv):
.equ	Cfactor=268

;* Ripple currents ((Roff*Coff)/L) (mA):
.equ	IrippleHF=40
.equ	IrippleMF=79
.equ	IrippleLF=202

;* Maximum ripplecurrent (%*256/100):
.equ	MaxRipple=102		; 40% ripple (256*0.40= 102)

;* Power Calculator:
.equ	Dfactor=332
.equ	EfactorHF=2133
.equ	EfactorMF=4266
.equ	EfactorLF=10860
.equ	IdlePower=885		; 0.57W * 6*256 = 885

;* Vin/Vf Calculator:
.equ	Ffactor=226

;* Power Limiter:
.equ	Gfactor=250
.equ	HfactorHF=1609
.equ	HfactorMF=3218
.equ	HfactorLF=8191

;* ------------------------------------------------------------------------
;*  IO Definitions:
;* ------------------------------------------------------------------------

; IO's:
; Port A:
.equ	Pin_FRQ3_0=0
.equ	PortSET_FRQ3_0=PORTA_OUTSET
.equ	PortCLR_FRQ3_0=PORTA_OUTCLR

.equ	Pin_FRQ3_1=1
.equ	PortSET_FRQ3_1=PORTA_OUTSET
.equ	PortCLR_FRQ3_1=PORTA_OUTCLR

.equ	PortSET_Caps3=PORTA_OUTSET
.equ	PortCLR_Caps3=PORTA_OUTCLR

; Port B:

; Port C:
.equ	PIN_PWM4=0
.equ	PortSET_PWM4=PORTC_OUTSET
.equ	PortCLR_PWM4=PORTC_OUTCLR

.equ	Pin_FRQ4_0a=1			; For PCB < 21010603
.equ	PortSET_FRQ4_0a=PORTC_OUTSET		;
.equ	PortCLR_FRQ4_0a=PORTC_OUTCLR		;
.equ	PortDIRSET_FRQ4_0a=PORTC_DIRSET		;

.equ	PIN_PWM4_ENb=1			; For PCB >= 21010603
.equ	PortSET_PWM4_ENb=PORTC_OUTSET		;
.equ	PortCLR_PWM4_ENb=PORTC_OUTCLR		;
.equ	PortDIRSET_PWM4_ENb=PORTC_DIRSET		;

.equ	Pin_FRQ4_1a=2			; For PCB < 21010603
.equ	PortSET_FRQ4_1a=PORTC_OUTSET		;
.equ	PortCLR_FRQ4_1a=PORTC_OUTCLR		;
.equ	PortDIRSET_FRQ4_1a=PORTC_DIRSET		;

.equ	PortSET_Caps4a=PORTC_OUTSET
.equ	PortCLR_Caps4a=PORTC_OUTCLR

.equ	Pin_FRQ1_0b=2			; For PCB >= 21010603
.equ	PortSET_FRQ1_0b=PORTC_OUTSET		;
.equ	PortCLR_FRQ1_0b=PORTC_OUTCLR		;

.equ	Pin_FRQ1_0a=3			; For PCB < 21010603
.equ	PortSET_FRQ1_0a=PORTC_OUTSET		;
.equ	PortCLR_FRQ1_0a=PORTC_OUTCLR		;

.equ	Pin_FRQ1_1b=3			; For PCB >= 21010603
.equ	PortSET_FRQ1_1b=PORTC_OUTSET		;
.equ	PortCLR_FRQ1_1b=PORTC_OUTCLR		;

.equ	PIN_PWM2=4
.equ	PortSET_PWM2=PORTC_OUTSET
.equ	PortCLR_PWM2=PORTC_OUTCLR

.equ	Pin_FRQ1_1a=5			; For PCB < 21010603
.equ	PortSET_FRQ1_1a=PORTC_OUTSET		;
.equ	PortCLR_FRQ1_1a=PORTC_OUTCLR		;

.equ	PortSET_Caps1=PORTC_OUTSET
.equ	PortCLR_Caps1=PORTC_OUTCLR

.equ	PIN_PWM2_ENb=5			; For PCB >= 21010603
.equ	PortSET_PWM2_ENb=PORTC_OUTSET		;
.equ	PortCLR_PWM2_ENb=PORTC_OUTCLR		;
.equ	PortDIRSET_PWM2_ENb=PORTC_DIRSET		;

.equ	Pin_FRQ2_0=6
.equ	PortSET_FRQ2_0=PORTC_OUTSET
.equ	PortCLR_FRQ2_0=PORTC_OUTCLR

.equ	Pin_FRQ2_1=7
.equ	PortSET_FRQ2_1=PORTC_OUTSET
.equ	PortCLR_FRQ2_1=PORTC_OUTCLR

.equ	PortSET_Caps2=PORTC_OUTSET
.equ	PortCLR_Caps2=PORTC_OUTCLR

; Port D:
.equ	PIN_PWM1=0
.equ	PortSET_PWM1=PORTD_OUTSET
.equ	PortCLR_PWM1=PORTD_OUTCLR
.equ	PortIN_PWM1=PORTD_IN

.equ	PIN_PWM1_EN=1
.equ	PortSET_PWM1_EN=PORTD_OUTSET
.equ	PortCLR_PWM1_EN=PORTD_OUTCLR
.equ	PortDIRSET_PWM1_EN=PORTD_DIRSET

.equ	PIN_RXD=2
.equ	PortDirSET_RXD=PORTD_DIRSET
.equ	PortDirCLR_RXD=PORTD_DIRCLR

.equ	PIN_TXD=3
.equ	PortSET_TXD=PORTD_OUTSET
.equ	PortDirSET_TXD=PORTD_DIRSET
.equ	PortDirCLR_TXD=PORTD_DIRCLR

.equ	PIN_PWM3=4
.equ	PortSET_PWM3=PORTD_OUTSET
.equ	PortCLR_PWM3=PORTD_OUTCLR
.equ	PortIN_PWM3=PORTD_IN

.equ	PIN_PWM2_ENa=5			; For PCB < 21010603
.equ	PortSET_PWM2_ENa=PORTD_OUTSET		;
.equ	PortCLR_PWM2_ENa=PORTD_OUTCLR		;
.equ	PortDIRSET_PWM2_ENa=PORTD_DIRSET		;

.equ	PIN_PWM3_ENb=5			; For PCB >= 21010603
.equ	PortSET_PWM3_EN=PORTD_OUTSET		;
.equ	PortCLR_PWM3_EN=PORTD_OUTCLR		;
.equ	PortDIRSET_PWM3_EN=PORTD_DIRSET		;

.equ	PIN_PWM4_ENa=6			; For PCB < 21010603
.equ	PortSET_PWM4_ENa=PORTD_OUTSET		;
.equ	PortCLR_PWM4_ENa=PORTD_OUTCLR		;
.equ	PortDIRSET_PWM4_ENa=PORTD_DIRSET		;

.equ	Pin_FRQ4_0b=6			; For PCB >= 21010603
.equ	PortSET_FRQ4_0b=PORTD_OUTSET		;
.equ	PortCLR_FRQ4_0b=PORTD_OUTCLR		;
.equ	PortDIRSET_FRQ4_0b=PORTD_DIRSET		;

.equ	PIN_PWM3_ENa=7			; For PCB < 21010603

.equ	Pin_FRQ4_1b=7			; For PCB >= 21010603
.equ	PortSET_FRQ4_1b=PORTD_OUTSET		;
.equ	PortCLR_FRQ4_1b=PORTD_OUTCLR		;
.equ	PortDIRSET_FRQ4_1b=PORTD_DIRSET		;

.equ	PortSET_Caps4b=PORTD_OUTSET
.equ	PortCLR_Caps4b=PORTD_OUTCLR

; Port E:
.equ	PIN_TXON=2
.equ	PortIN_TXON=PORTE_IN

.equ	Pin_TXEN=3
.equ	PortSET_TXEN=PORTE_OUTSET
.equ	PortCLR_TXEN=PORTE_OUTCLR

; Port R:
.equ	Pin_EE_IO=0
.equ	PortIN_EE_IO=PORTR_IN
.equ	PortSET_EE_IO=PORTR_OUTSET
.equ	PortCLR_EE_IO=PORTR_OUTCLR
.equ	PortTGL_EE_IO=PORTR_OUTTGL
.equ	PortDIRSET_EE_IO=PORTR_DIRSET
.equ	PortDIRCLR_EE_IO=PORTR_DIRCLR

.equ	Pin_Switch=0
.equ	PortIN_Switch=PORTR_IN
.equ	PortTGL_Switch=PORTR_OUTTGL

;* ------------------------------------------------------------------------
;*  IO Expander Output Pins:
;* ------------------------------------------------------------------------

.equ	Pin_PLC485=0
.equ	Pin_PLCrst=1
.equ	Pin_HDC=2
.equ	Pin_LedRed=3
.equ	Pin_LedGreen=4
.equ	Pin_DMX_DE=6

;* ------------------------------------------------------------------------
;*  Flags:
;* ------------------------------------------------------------------------

;Flags1:
.def	F_InputPLC=R16		; 0= Input RS485 1= Input SIG60
.equ	InputPLC=0			; Preserve InputPLC on R16.0 when jumping from Application to Bootloader!

.def	F_IZILink=R16		; 0= Protocol DMX 1= Protocol IZI-Link
.equ	IZILink=1

.def	F_DataFail=R16		; No valid data is detected after timeout
.equ	DataFail=2

.def	F_DataValid=R16		; Valid data is detected
.equ	DataValid=3

.def	F_PCcontrol=R16		; Device is PC-IZI-Link Control Mode
.equ	PCcontrol=4

.def	F_SecByte=R16		; The second byte of a two byte number is to be received or transmitted
.equ	SecByte=5

.def	F_SecBit=R16		; The second UNIO bit is to be received or transmitted
.equ	SecBit=5

.def	F_DecodeIZIDMXdata=R16
.equ	DecodeIZIDMXdata=6

.def	F_WriteFromFlash=R16		; UNIO write source is from Flash
.equ	WriteFromFlash=6		; rather than from SRAM

.def	F_CopyIZIdata=R16
.equ	CopyIZIdata=7

;Flags2:
.def	F_LEDdata=R17		; A LED data frame is received from DMX or IZI-Link
.equ	LEDdata=0

.def	F_TestMode=R17		; Device is in Channel Test mode, Green LED is On
.equ	TestMode=1

.def	F_IZICommand=R17		; IZI Command is received and pending
.equ	IZICommand=2

.def	F_SendReply=R17		; Device will send a reply downlink
.equ	SendReply=3

.def	F_IZIReply=R17		; Device is busy sending a reply downlink
.equ	IZIReply=4

.def	F_StartUp=R17
.equ	StartUp=5

.def	F_TimerIRQ=R17		; A Timer Interrupt occurred and is pending
.equ	TimerIRQ=6

.def	F_TableError=R17
.equ	TableError=7

;Flags3:
.def	F_IdentifyActive=R18		; Device is in Identify mode, Red/Green LED Flashes, Outputs flash
.equ	IdentifyActive=0

.def	F_SpotOnActive=R18		; Device is in Spot On mode, Outputs max On
.equ	SpotOnActive=1

.def	F_ADCok=R18
.equ	ADCok=2

.def	F_DacError=R18
.equ	DacError=3

.def	F_QualityMode=R18		; Device is in Quality Mode, LED output according to communication quality
.equ	QualityMode=4

.def	F_OverTempInt=R18		; Overtemperature detected, Device is Power Derating
.equ	OverTempInt=5

.def	F_BrownOut=R18		; Supply voltage brownout detected, Outputs are shut off
.equ	BrownOut=6

.def	F_PWMLock=R18		; PWM Update is locked
.equ	PWMLock=7

;Flags4:
.def	F_EnableMF1=R19
.equ	EnableMF1=0

.def	F_EnableLF1=R19
.equ	EnableLF1=1

.def	F_EnableMF2=R19
.equ	EnableMF2=2

.def	F_EnableLF2=R19
.equ	EnableLF2=3

.def	F_EnableMF3=R19
.equ	EnableMF3=4

.def	F_EnableLF3=R19
.equ	EnableLF3=5

.def	F_EnableMF4=R19
.equ	EnableMF4=6

.def	F_EnableLF4=R19
.equ	EnableLF4=7

;Flags5:
.def	F_BlockMF=R20
.equ	BlockMF=0

.def	F_BlockLF=R20
.equ	BlockLF=1

.def	F_OverPower=R20
.equ	OverPower=2

.def	F_OutputOpen=R20
.equ	OutputOpen=3

.def	F_OutputShort=R20
.equ	OutputShort=4

.def	F_OverVoltage=R20
.equ	OverVoltage=5

.def	F_OverTempLed=R20		; Overtemperature detected, Device is Power Derating
.equ	OverTempLed=6

.def	F_BlockLED=R20
.equ	BlockLED=7

;Flags6:
.def	F_ValidStart=R21		; A valid start charcacter or DMX Startbyte is received
.equ	ValidStart=0

.def	F_DMX_BreakMark=R21		; DMX Break and Marktime is received
.equ	DMX_BreakMark=1

.def	F_DMXflags=R21

.def	F_CopyDMXchannels=R21
.equ	CopyDMXchannels=2

.def	F_PLCerror=R21
.equ	PLCerror=3

.def	F_SwitchDebounce=R21		; Flag for Switch readout debouncing
.equ	SwitchDebounce=4

.def	F_SwitchPushed=R21		; Switch is pushed at this moment
.equ	SwitchPushed=5

.def	F_TunableMode=R21
.equ	TunableMode=6

.def	F_UNIOReadbit=R21
.equ	UNIOReadbit=7

;Flags7:
.def	F_EnableHFim1=R22
.equ	EnableHFim1=0

.def	F_EnableHFim2=R22
.equ	EnableHFim2=1

.def	F_EnableHFim3=R22
.equ	EnableHFim3=2

.def	F_EnableHFim4=R22
.equ	EnableHFim4=3

.def	F_PCB_V03=R22
.equ	PCB_V03=4

.def	F_Parallel=R22
.equ	Parallel=5

.def	F_XmegaA4=R22
.equ	XmegaA4=6

;* ------------------------------------------------------------------------
;*  Timer Equates:
;* ------------------------------------------------------------------------

.equ	Ch1_CC_bp=TC0_CCAEN_bp
.equ	Ch2_CC_bp=TC1_CCAEN_bp
.equ	Ch3_CC_bp=TC1_CCAEN_bp
.equ	Ch4_CC_bp=TC0_CCAEN_bp

;* ------------------------------------------------------------------------
;*  ADC Channels:
;* ------------------------------------------------------------------------

.equ	ADC_GND=0
.equ	ADC_Vin=6
.equ	ADC_LedNTC=9
.equ	ADC_IntNTC1=3
.equ	ADC_IntNTC2=2
.equ	ADC_Vch1=7
.equ	ADC_Vch2=8
.equ	ADC_Vch3=5
.equ	ADC_Vch4=4

;* ------------------------------------------------------------------------
;*  I2C Slaves:
;* ------------------------------------------------------------------------

.equ	Slave_TCA9555=0x40
.equ	Slave_MCP4725A0_Ch1=0xC0
.equ	Slave_MCP4725A0_Ch2=0xC2
.equ	Slave_MCP4725A1_Ch1=0xC4
.equ	Slave_MCP4725A1_Ch2=0xC6
.equ	Slave_MCP4725A2_Ch1=0xC8
.equ	Slave_MCP4725A2_Ch2=0xCA
.equ	Slave_MCP4725A3_Ch1=0xCC
.equ	Slave_MCP4725A3_Ch2=0xCE

;* ------------------------------------------------------------------------
;*  IO Expander Registers:
;* ------------------------------------------------------------------------

.equ	IOExp_In0=0x00
.equ	IOExp_In1=0x01
.equ	IOExp_Out0=0x02
.equ	IOExp_Out1=0x03
.equ	IOExp_PolInv0=0x04
.equ	IOExp_PolInv1=0x05
.equ	IOExp_Config0=0x06
.equ	IOExp_Config1=0x07

;* ------------------------------------------------------------------------
;*  UNIO:
;* ------------------------------------------------------------------------

.equ	UNIO_Slave=0xA0
.equ	UNIO_Start=0x55

.equ	UNIO_C_READ=0x03
.equ	UNIO_C_CRRD=0x06
.equ	UNIO_C_WRITE=0x6C
.equ	UNIO_C_WREN=0x96
.equ	UNIO_C_WRDI=0x91
.equ	UNIO_C_RDSR=0x05
.equ	UNIO_C_WRSR=0x6E
.equ	UNIO_C_ERAL=0x6D
.equ	UNIO_C_SETAL=0x67

;* ------------------------------------------------------------------------
;*  Registers:
;* ------------------------------------------------------------------------

;.DEF =R0			;
;.DEF =R1			;
.DEF Zero=R2		; Register allways 0x00
.DEF FF=R3			; Register allways 0xFF
.DEF Reg3=R4		;
.DEF Reg4=R5		;
.DEF Reg5=R6		;
.DEF Reg6=R7		;
.DEF Reg7=R8		;
.DEF Reg8=R9		;
.DEF Reg9=R10		;
.DEF TmpSRegL=R11		;
.DEF TmpRegM1=R12		;
.DEF TmpRegM2=R13		;
.DEF TmpRegH=R14		;
.DEF TmpSRegM=R15		;

.DEF Flags1=R16		;
.DEF Flags2=R17		;
.DEF Flags3=R18		;
.DEF Flags4=R19		;
.DEF Flags5=R20		; 
.DEF Flags6=R21		; 
.DEF Flags7=R22		;
.DEF Reg2=R23		;
.DEF Reg0=R24		;
.DEF Reg1=R25		;
.DEF xl=R26			; Use only in USART_RX!
.DEF xh=R27			; Use only in USART_RX!
.DEF yl=R28			;
.DEF yh=R29			;
.DEF zl=R30			;
.DEF zh=R31			;

;* ------------------------------------------------------------------------
;*  SRAM Locations:
;* ------------------------------------------------------------------------

.DSEG
.ORG 0x2000

WDRCount1:	.BYTE 1		; Watchdog reset counter
WDRCount2:	.BYTE 1		; Watchdog reset counter copy
WDRChecksum:.BYTE 1		; Watchdog reset counter Checksum = 0xFF-WDRCount1-WDRCount2

LockbaudTimeoutH:.BYTE 1	; Do not move LockbaudTimeout Bytes!!
LockbaudTimeoutL:.BYTE 1	;
LockbaudTimeout:.BYTE 1		;

ReplyBuffer:.BYTE 1		; Command Reply Buffer
DeviceType:	.BYTE 1		; DeviceType 0x1A= MoodspotIIIWF, 0x1B= MoodspotIII
DeviceID3:	.BYTE 1		; DeviceID number highest byte
DeviceID2:	.BYTE 1		;
DeviceID1:	.BYTE 1		;
DeviceID0:	.BYTE 1		; DeviceID number lowest byte
ReplyBuffer_:.BYTE 18		; Remainder of Command Reply Buffer

DriverID3:	.BYTE 1		; Associated DriverID number highest byte
DriverID2:	.BYTE 1		;
DriverID1:	.BYTE 1		;
DriverID0:	.BYTE 1		; Associated DriverID number lowest byte

ProcessorType:.BYTE 1		; bit0= 'U'
			; bit1= 16k
			; bit2= 32k
			; bit3= 64k
RevID:	.BYTE 1		; 0= Rev A, uP= A4
			; 1= Rev B, uP= A4
			; 2= Rev C, Does not exist
			; 3= Rev D, Does not exist
			; 4= Rev E, uP= A4U
DataCount:	.BYTE 1
StartByte:	.BYTE 1
FrameSize:	.BYTE 1
FirstByte:	.BYTE 1
SecondByte:	.BYTE 1
Checksum:	.BYTE 1

ADCprescaler:.BYTE 1

ELFerror:	.BYTE 1		; If ELFerror= 0xFF wrong .elf file was used

Random:	.BYTE 1
DiscoverReplyDelay:.BYTE 1
WithdrawDiscover:.BYTE 1

DataTimeout:.BYTE 1
DataTimeoutCounter:.BYTE 1
LEDTimeout:	.BYTE 1
LEDdataTimeout:.BYTE 1

;PowerUpFailTimeout:.BYTE 1

IdentifyTimeout2:.BYTE 1
IdentifyTimeout1:.BYTE 1
IdentifyTimeout0:.BYTE 1

SpotOnTimeout2:.BYTE 1
SpotOnTimeout1:.BYTE 1
SpotOnTimeout0:.BYTE 1

PCcontrolTimeout1:.BYTE 1
PCcontrolTimeout0:.BYTE 1

TestModeTimeout1:.BYTE 1
TestModeTimeout0:.BYTE 1

UpdateEmitterTimeout:.BYTE 1

MasterChannel:.BYTE 1
MasterCounter:.BYTE 1

ControlChannel:.BYTE 1
ControlChannel_:.BYTE 1
ControlTimeout:.BYTE 1
ControlMode:.BYTE 1
ControlMode_:.BYTE 1

BlinkTimer:	.BYTE 1
BlinkSequence:.BYTE 1
BlinkCount:	.BYTE 1

SIG60_Reg0:	.BYTE 1
SIG60_Reg0_:.BYTE 1
SIG60_Reg1:	.BYTE 1
SIG60_Reg1_:.BYTE 1

DeviceMode:	.BYTE 1		; Mode setting 0= M1, 1= M2 .. 
MaximumOutput_:.BYTE 1

ModeType:	.BYTE 1
ModeFlagsH:	.BYTE 1
ModeFlagsL:	.BYTE 1
.equ	ModeTunable=0	; TunableWhite Mode
.equ	ModeChangeOver=1	; Crossover Mode
.equ	ModeParallel=2	; Ch1/2 & Ch3/4 Parallel Mode
.equ	ModeNoTempComp=3	; No ColorMix Temperature Compensation

SwitchMode:	.BYTE 1
SwitchTimeout:.BYTE 1

TestChannel:.BYTE 1

IZIChannelsFail:.BYTE 1
DataFailMode:.BYTE 1

ReplyTimeout:.BYTE 1
TimerIRQCount:.BYTE 1
DACprescaler:.BYTE 1
PreambleCount:.BYTE 1

SecondCount:.BYTE 1
MinuteCount:.BYTE 1
QuarterCount:.BYTE 1
Count50Hz:	.BYTE 1
Count20ms:	.BYTE 1

DataFailMin:.BYTE 1
DataFailMax:.BYTE 1

NrChannels:	.BYTE 1
NrOutputs:	.BYTE 1
MaxCurrent:	.BYTE 1

MaxRippleCurrent:.BYTE 1

Tmp_yl:	.BYTE 1
Tmp_yh:	.BYTE 1

RX_yl:	.BYTE 1
RX_yh:	.BYTE 1

TX_yl:	.BYTE 1
TX_yh:	.BYTE 1

ADC_VinH:	.BYTE 1
ADC_VinL:	.BYTE 1
ADC_Vin0:	.BYTE 1
VinH:	.BYTE 1
VinL:	.BYTE 1

ADC_Vch1RawH:.BYTE 1
ADC_Vch1RawL:.BYTE 1
ADC_Vch2RawH:.BYTE 1
ADC_Vch2RawL:.BYTE 1
ADC_Vch3RawH:.BYTE 1
ADC_Vch3RawL:.BYTE 1
ADC_Vch4RawH:.BYTE 1
ADC_Vch4RawL:.BYTE 1

ADC_Vch1H:	.BYTE 1
ADC_Vch1L:	.BYTE 1
ADC_Vch10:	.BYTE 1
ADC_Vch2H:	.BYTE 1
ADC_Vch2L:	.BYTE 1
ADC_Vch20:	.BYTE 1
ADC_Vch3H:	.BYTE 1
ADC_Vch3L:	.BYTE 1
ADC_Vch30:	.BYTE 1
ADC_Vch4H:	.BYTE 1
ADC_Vch4L:	.BYTE 1
ADC_Vch40:	.BYTE 1

Ch1_DACH:	.BYTE 1
Ch1_DACL:	.BYTE 1
Ch2_DACH:	.BYTE 1
Ch2_DACL:	.BYTE 1
Ch3_DACH:	.BYTE 1
Ch3_DACL:	.BYTE 1
Ch4_DACH:	.BYTE 1
Ch4_DACL:	.BYTE 1

ADC_LedTempH:.BYTE 1
ADC_LedTempL:.BYTE 1
ADC_LedTemp0:.BYTE 1

ADCLedThresholdTempH:.BYTE 1
ADCLedThresholdTempL:.BYTE 1
ADCLedTempHysteresisH:.BYTE 1
ADCLedTempHysteresisL:.BYTE 1

ADC_IntNTC1TempH:.BYTE 1
ADC_IntNTC1TempL:.BYTE 1
ADC_IntNTC1Temp0:.BYTE 1
ADC_IntNTC2TempH:.BYTE 1
ADC_IntNTC2TempL:.BYTE 1
ADC_IntNTC2Temp0:.BYTE 1
IntTemp1:	.BYTE 1
IntTemp2:	.BYTE 1

ADC_OffsetH:.BYTE 1
ADC_OffsetL:.BYTE 1
ADC_Offset0:.BYTE 1

TempDeratingH:.BYTE 1
TempDeratingL:.BYTE 1
PowerDerating:.BYTE 1

Trise:	.BYTE 1

Ch1_TempFiltH:.BYTE 1
Ch1_TempFiltL:.BYTE 1
Ch2_TempFiltH:.BYTE 1
Ch2_TempFiltL:.BYTE 1
Ch3_TempFiltH:.BYTE 1
Ch3_TempFiltL:.BYTE 1

DMXaddressH:.BYTE 1
DMXaddressL:.BYTE 1

DMX_Ch1:	.BYTE 1		; Received DMX Data Channels
DMX_Ch2:	.BYTE 1		; Max. 7 for MoodSpotIII RGBW
DMX_Ch3:	.BYTE 1		;
DMX_Ch4:	.BYTE 1		;
DMX_Ch5:	.BYTE 1		;
DMX_Ch6:	.BYTE 1		;
DMX_Ch7:	.BYTE 1		;

PrevCCT:	.BYTE 1

Ch1_DmxH:	.BYTE 1		; Channel1 DMX value
Ch1_DmxL:	.BYTE 1		;
Ch2_DmxH:	.BYTE 1		; Channel2 DMX value
Ch2_DmxL:	.BYTE 1		;
Ch3_DmxH:	.BYTE 1		; Channel3 DMX value
Ch3_DmxL:	.BYTE 1		;
Ch4_DmxH:	.BYTE 1		; Channel4 DMX value
Ch4_DmxL:	.BYTE 1		;

DIM_Ch1_Filt_H:.BYTE 1		; LowPass filtered Channel1 Intensity Setting
DIM_Ch1_Filt_L:.BYTE 1		;
DIM_Ch2_Filt_H:.BYTE 1		; LowPass filtered Channel2 Intensity Setting
DIM_Ch2_Filt_L:.BYTE 1		;
DIM_Ch3_Filt_H:.BYTE 1		; LowPass filtered Channel3 Intensity Setting
DIM_Ch3_Filt_L:.BYTE 1		;
DIM_Ch4_Filt_H:.BYTE 1		; LowPass filtered Channel4 Intensity Setting
DIM_Ch4_Filt_L:.BYTE 1		;

Master_DimH:.BYTE 1
Master_DimL:.BYTE 1
Ch1_DimH:	.BYTE 1		; Channel1 DIM Setting
Ch1_DimL:	.BYTE 1		;
Ch2_DimH:	.BYTE 1		; Channel2 DIM Setting
Ch2_DimL:	.BYTE 1		;
Ch3_DimH:	.BYTE 1		; Channel3 DIM Setting
Ch3_DimL:	.BYTE 1		;
Ch4_DimH:	.BYTE 1		; Channel4 DIM Setting
Ch4_DimL:	.BYTE 1		;

Ch1_PwmE:	.BYTE 1		; Channel1 PWM Setting
Ch1_PwmH:	.BYTE 1		;
Ch1_PwmL:	.BYTE 1		;
Ch2_PwmE:	.BYTE 1		; Channel2 PWM Setting
Ch2_PwmH:	.BYTE 1		;
Ch2_PwmL:	.BYTE 1		;
Ch3_PwmE:	.BYTE 1		; Channel3 PWM Setting
Ch3_PwmH:	.BYTE 1		;
Ch3_PwmL:	.BYTE 1		;
Ch4_PwmH:	.BYTE 1		; Channel4 PWM Setting
Ch4_PwmL:	.BYTE 1		;

DAC1_H:	.BYTE 1		; Ch1 DAC Setting
DAC1_L:	.BYTE 1		;
DAC2_H:	.BYTE 1		; Ch2 DAC Setting
DAC2_L:	.BYTE 1		;

XO_DacH:	.BYTE 1
XO_DacL:	.BYTE 1

Ch1_MFHFCompFactorH:.BYTE 1
Ch1_MFHFCompFactorL:.BYTE 1
Ch1_LFMFCompFactorH:.BYTE 1
Ch1_LFMFCompFactorL:.BYTE 1

Ch2_MFHFCompFactorH:.BYTE 1
Ch2_MFHFCompFactorL:.BYTE 1
Ch2_LFMFCompFactorH:.BYTE 1
Ch2_LFMFCompFactorL:.BYTE 1

Ch3_MFHFCompFactorH:.BYTE 1
Ch3_MFHFCompFactorL:.BYTE 1
Ch3_LFMFCompFactorH:.BYTE 1
Ch3_LFMFCompFactorL:.BYTE 1

Ch4_MFHFCompFactorH:.BYTE 1
Ch4_MFHFCompFactorL:.BYTE 1
Ch4_LFMFCompFactorH:.BYTE 1
Ch4_LFMFCompFactorL:.BYTE 1

Ch1_PerH:	.BYTE 1
Ch1_PerL:	.BYTE 1
Ch2_PerH:	.BYTE 1
Ch2_PerL:	.BYTE 1
Ch3_PerH:	.BYTE 1
Ch3_PerL:	.BYTE 1
Ch4_PerH:	.BYTE 1
Ch4_PerL:	.BYTE 1

Ch1_CC:	.BYTE 1
Ch2_CC:	.BYTE 1
Ch3_CC:	.BYTE 1
Ch4_CC:	.BYTE 1

Ch1_CCH:	.BYTE 1
Ch1_CCL:	.BYTE 1
Ch2_CCH:	.BYTE 1
Ch2_CCL:	.BYTE 1
Ch3_CCH:	.BYTE 1
Ch3_CCL:	.BYTE 1
Ch4_CCH:	.BYTE 1
Ch4_CCL:	.BYTE 1

PWM1_FreqCapsOnHF:.BYTE 1
PWM1_FreqCapsOnMF:.BYTE 1
PWM1_FreqCapsOnLF:.BYTE 1
PWM1_FreqCapsOffHF:.BYTE 1
PWM1_FreqCapsOffMF:.BYTE 1
PWM1_FreqCapsOffLF:.BYTE 1

PWM2_FreqCapsOnHF:.BYTE 1
PWM2_FreqCapsOnMF:.BYTE 1
PWM2_FreqCapsOnLF:.BYTE 1
PWM2_FreqCapsOffHF:.BYTE 1
PWM2_FreqCapsOffMF:.BYTE 1
PWM2_FreqCapsOffLF:.BYTE 1

PWM3_FreqCapsOnHF:.BYTE 1
PWM3_FreqCapsOnMF:.BYTE 1
PWM3_FreqCapsOnLF:.BYTE 1
PWM3_FreqCapsOffHF:.BYTE 1
PWM3_FreqCapsOffMF:.BYTE 1
PWM3_FreqCapsOffLF:.BYTE 1

PWM4_FreqCapsOnHF:.BYTE 1
PWM4_FreqCapsOnMF:.BYTE 1
PWM4_FreqCapsOnLF:.BYTE 1
PWM4_FreqCapsOffHF:.BYTE 1
PWM4_FreqCapsOffMF:.BYTE 1
PWM4_FreqCapsOffLF:.BYTE 1

PWM1_CapsOn:.BYTE 1
PWM1_CapsOff:.BYTE 1
PWM2_CapsOn:.BYTE 1
PWM2_CapsOff:.BYTE 1
PWM3_CapsOn:.BYTE 1
PWM3_CapsOff:.BYTE 1
PWM4_CapsOn:.BYTE 1
PWM4_CapsOff:.BYTE 1

PWM1_CompHM:.BYTE 1
PWM1_CompML:.BYTE 1
PWM2_CompHM:.BYTE 1
PWM2_CompML:.BYTE 1
PWM3_CompHM:.BYTE 1
PWM3_CompML:.BYTE 1
PWM4_CompHM:.BYTE 1
PWM4_CompML:.BYTE 1

PWM1_Count:	.BYTE 1
PWM2_Count:	.BYTE 1
PWM3_Count:	.BYTE 1
PWM4_Count:	.BYTE 1

PIN_PWM1En_CLR:.BYTE 1
PIN_PWM1En_SET:.BYTE 1
PIN_PWM2En_CLR:.BYTE 1
PIN_PWM2En_SET:.BYTE 1
PIN_PWM3En_CLR:.BYTE 1
PIN_PWM3En_SET:.BYTE 1
PIN_PWM4En_CLR:.BYTE 1
PIN_PWM4En_SET:.BYTE 1

State_Vf1h:	.BYTE 1
State_Vf1l:	.BYTE 1
State_Vf2h:	.BYTE 1
State_Vf2l:	.BYTE 1
State_Vf3h:	.BYTE 1
State_Vf3l:	.BYTE 1
State_Vf4h:	.BYTE 1
State_Vf4l:	.BYTE 1

FailCount:	.BYTE 1

RXBuffer:	.BYTE RXBufferSize	; Receive buffer (Checksum is not stored)
CMDBuffer:	.BYTE RXBufferSize	; Command Buffer (Checksum is not stored)
DMXBuffer:	.BYTE 512

SettingsMaj:.BYTE 1
SettingsMin:.BYTE 1

LastSequenceID:.BYTE 1
SequenceCount1:.BYTE 1
SequenceCount0:.BYTE 1
SequenceCount_:.BYTE 1
ComQuality255:.BYTE 1

StatusByte:	.BYTE 1

TWISlave:	.BYTE 1
TWIWrite:	.BYTE 1		; TWI Nr of bytes to be transmitted (incl Slave Address)
TWIRead:	.BYTE 1		; TWI Nr of bytes to be received

TWI_WriteBuffer:.BYTE 16

Slave_MCP4725_Ch1:.BYTE 1
Slave_MCP4725_Ch2:.BYTE 1

IOExp_InReg0:.BYTE 1		; 
IOExp_OutReg1:.BYTE 1		; 
IOExp_OutReg1_:.BYTE 1		; 

UNIOtimer:	.BYTE 1
UNIOwait:	.BYTE 1

UNIOaddressH:.BYTE 1
UNIOaddressL:.BYTE 1

UNIOwriteBuffer:.BYTE 5

UNIOnrBytesH:.BYTE 1
UNIOnrBytesL:.BYTE 1

UNIObitRead:.BYTE 1
UNIObitWrite:.BYTE 1

StatusBuffer:.BYTE 16
StatusCount:.BYTE 1
StatusIndex:.BYTE 1

LogFlags:	.BYTE 1
.equ	LoggingError=0

WriteCountH:.BYTE 1
WriteCountL:.BYTE 1

PowerUp2:	.BYTE 1
PowerUp1:	.BYTE 1
PowerUp0:	.BYTE 1

LedOn2:	.BYTE 1
LedOn1:	.BYTE 1
LedOn0:	.BYTE 1

LedTemp702:	.BYTE 1
LedTemp701:	.BYTE 1
LedTemp700:	.BYTE 1

LedTemp802:	.BYTE 1
LedTemp801:	.BYTE 1
LedTemp800:	.BYTE 1

LedTemp902:	.BYTE 1
LedTemp901:	.BYTE 1
LedTemp900:	.BYTE 1

PcbTemp702:	.BYTE 1
PcbTemp701:	.BYTE 1
PcbTemp700:	.BYTE 1

PcbTemp802:	.BYTE 1
PcbTemp801:	.BYTE 1
PcbTemp800:	.BYTE 1

PcbTemp902:	.BYTE 1
PcbTemp901:	.BYTE 1
PcbTemp900:	.BYTE 1

PcbTemp1002:.BYTE 1
PcbTemp1001:.BYTE 1
PcbTemp1000:.BYTE 1

MonitorArray:.BYTE 1			; Dummy
M_Vin:	.BYTE 1			; RefID 1
M_Current:	.BYTE 1			; RefID 2
M_LedTemp:	.BYTE 1			; RefID 3
M_IntTemp:	.BYTE 1			; RefID 4
M_Ch1Temp:	.BYTE 1			; RefID 5
M_Ch2Temp:	.BYTE 1			; RefID 6
M_HWVariant:.BYTE 1			; RefID 7
M_PCBRevision:.BYTE 1			; RefID 8
M_MfgYear:	.BYTE 1			; RefID 9
M_MfgWeek:	.BYTE 1			; RefID 10
M_PWMVoltage:.BYTE 1			; RefID 11
M_MaxLedTemp:.BYTE 1			; RefID 12
M_MaxIntTemp:.BYTE 1			; RefID 13
M_MaxCh1Temp:.BYTE 1			; RefID 14
M_MaxCh2Temp:.BYTE 1			; RefID 15
M_EmitterRevision_:.BYTE 1		; RefID 16
M_SupplyVoltageF1:.BYTE 1		; RefID 17
M_SupplyVoltageF2:.BYTE 1		; RefID 18
M_ComQuality100:.BYTE 1			; RefID 19
M_PowerDiv20:.BYTE 1			; RefID 20
M_Status:	.BYTE 1			; RefID 21
M_PowerDiv6:.BYTE 1			; RefID 22
M_Output:	.BYTE 1			; RefID 23
M_PowerDiv3:.BYTE 1			; RefID 24
M_ActiveContacts:.BYTE 1		; RefID 25
M_OutputPower:.BYTE 1			; RefID 26
M_OutputsActive:.BYTE 1			; RefID 27
M_InputsActive:.BYTE 1			; RefID 28
M_OutputCurrentMax:.BYTE 1		; RefID 29
M_ForwardVoltage1:.BYTE 1		; RefID 30
M_ForwardVoltage2:.BYTE 1		; RefID 31
M_UpTime:	.BYTE 1			; RefID 32
M_OnTimeCh1:.BYTE 1			; RefID 33
M_OnTimeCh2:.BYTE 1			; RefID 34
M_OnTime:	.BYTE 1			; RefID 35

M_PowerUpCountH:.BYTE 1			; RefID 36
M_PowerUpCountL:.BYTE 1			; RefID 37
M_LastReset:.BYTE 1			; RefID 38

ConfigArray:.BYTE 1			; Dummy
CurrentSet:	.BYTE 1			; RefID 1
PWMMode:	.BYTE 1			; RefID 2
Bitrate:	.BYTE 1			; RefID 3
C_PWMVoltage:.BYTE 1			; RefID 4
PWMFrequency10:.BYTE 1			; RefID 5
AUX1Preset:	.BYTE 1			; RefID 6
AUX2Preset:	.BYTE 1			; RefID 7
AUX3Preset:	.BYTE 1			; RefID 8
AUX4Preset:	.BYTE 1			; RefID 9
FadeUp:	.BYTE 1			; RefID 10
FadeDown:	.BYTE 1			; RefID 11
NTC1TempProtect:.BYTE 1			; RefID 12
NTC2TempProtect:.BYTE 1			; RefID 13
CCTColorRange:.BYTE 1			; RefID 14
ChannelSwap2:.BYTE 1			; RefID 15
ChannelSwap4:.BYTE 1			; RefID 16
DMXFail8:	.BYTE 1			; RefID 17
DMXFail5:	.BYTE 1			; RefID 18
MergerMode:	.BYTE 1			; RefID 19
Address:	.BYTE 1			; RefID 20
StationNumber:.BYTE 1			; RefID 21
PWMFrequency16:.BYTE 1			; RefID 22
WDTWCrossover:.BYTE 1			; RefID 23
DMXFail2:	.BYTE 1			; RefID 24
FadeTime:	.BYTE 1			; RefID 25
MaximumOutput:.BYTE 1			; RefID 26
OutputVoltage:.BYTE 1			; RefID 27
DMXFail11:	.BYTE 1			; RefID 28
CurvedLineair:.BYTE 1			; RefID 29
OVP:	.BYTE 1			; RefID 30
Control:	.BYTE 1			; RefID 31
TTWCCTColorRange:.BYTE 1		; RefID 32
Contact1Mapping:.BYTE 1			; RefID 33
FilterMode:	.BYTE 1			; RefID 34
C_DimCurve:	.BYTE 1			; RefID 35
Contact2Mapping:.BYTE 1			; RefID 36
Contact3Mapping:.BYTE 1			; RefID 37
Contact4Mapping:.BYTE 1			; RefID 38
Encoder1Mapping:.BYTE 1			; RefID 39
CurrentSet_:.BYTE 1			; RefID 40
TWDCCTColorRange:.BYTE 1		; RefID 41

RandomTable:.BYTE 48*2

Ch1_PWM_Table:.BYTE 16*10
Ch2_PWM_Table:.BYTE 16*10
Ch3_PWM_Table:.BYTE 16*10
Ch4_PWM_Table:.BYTE 16*10

Ch1_yh:	.BYTE 1
Ch1_yl:	.BYTE 1
Ch2_yh:	.BYTE 1
Ch2_yl:	.BYTE 1
Ch3_yh:	.BYTE 1
Ch3_yl:	.BYTE 1
Ch4_yh:	.BYTE 1
Ch4_yl:	.BYTE 1

CCTmode:	.BYTE 1
; bit0 = TTW CCT 0=1400-4000 1=1400-6500
; bit1 = TWD CCT 0=1400-3000 1=1800-3000
; bit2 = TWD CCT 0=1400-3000 1=2200-3000

SwitchFilter1:.BYTE 1		; Dynamic Mode Switch Filter: 10ms -> 100ms prescaler (V3.20)
SwitchFilter0:.BYTE 1		; Dynamic Mode Switch Filter: 40..0 * 100ms (V3.20)
Filterspeed:.BYTE 1		; Dynamic Mode Switch Filter speed, 0 = no switch (V3.20)
SwitchReset:.BYTE 1		; Mode switch: reset the input filters after CalculateModes (V3.21)

DynFilt_Ch1_H:.BYTE 1		; Dynamic Mode Switch Filter states (V3.20)
DynFilt_Ch1_L:.BYTE 1
DynFilt_Ch2_H:.BYTE 1
DynFilt_Ch2_L:.BYTE 1
DynFilt_Ch3_H:.BYTE 1
DynFilt_Ch3_L:.BYTE 1
DynFilt_Ch4_H:.BYTE 1
DynFilt_Ch4_L:.BYTE 1
DynFilt_Master_H:.BYTE 1
DynFilt_Master_L:.BYTE 1

Ch1_Dim_H:	.BYTE 1		; Levels after the Dynamic Mode Switch Filter (V3.20)
Ch1_Dim_L:	.BYTE 1
Ch2_Dim_H:	.BYTE 1
Ch2_Dim_L:	.BYTE 1
Ch3_Dim_H:	.BYTE 1
Ch3_Dim_L:	.BYTE 1
Ch4_Dim_H:	.BYTE 1
Ch4_Dim_L:	.BYTE 1
Master_Dim_H:.BYTE 1
Master_Dim_L:.BYTE 1

Ch1_DacTgtH:.BYTE 1		; DAC target per channel: own level BEFORE the sensitivity (V3.26)
Ch1_DacTgtL:.BYTE 1
Ch2_DacTgtH:.BYTE 1
Ch2_DacTgtL:.BYTE 1
Ch3_DacTgtH:.BYTE 1
Ch3_DacTgtL:.BYTE 1
Ch4_DacTgtH:.BYTE 1
Ch4_DacTgtL:.BYTE 1

Ch1_DacSrcH:.BYTE 1		; DAC source per channel, crossfaded at a mode switch (V3.26)
Ch1_DacSrcL:.BYTE 1
Ch2_DacSrcH:.BYTE 1
Ch2_DacSrcL:.BYTE 1
Ch3_DacSrcH:.BYTE 1
Ch3_DacSrcL:.BYTE 1
Ch4_DacSrcH:.BYTE 1
Ch4_DacSrcL:.BYTE 1

FadeActive:	.BYTE 1		; CalculateFade: <> 0 = Dynamic mode switch crossfade running (V3.27)
FadeDivH:	.BYTE 1		; CalculateFade: present DAC value of the channel, divisor in FadePwm (V3.27)
FadeDivL:	.BYTE 1		;

Ch1_DacHoldH:.BYTE 1		; Held DAC source per channel during a switch (V3.28)
Ch1_DacHoldL:.BYTE 1
Ch2_DacHoldH:.BYTE 1
Ch2_DacHoldL:.BYTE 1
Ch3_DacHoldH:.BYTE 1
Ch3_DacHoldL:.BYTE 1
Ch4_DacHoldH:.BYTE 1
Ch4_DacHoldL:.BYTE 1

;* ------------------------------------------------------------------------

ExternProdData:.BYTE 16		; Maintain the following Order until SRAM End!!

EmitterType:.BYTE 1		; 1= Emitter Type
EmitterRevision:.BYTE 1		; 2= Emitter Revision
TableRevision:.BYTE 1		; 3= Emitter Table Revision, Inlcudes Binning variant

EmitterMaxItwH:.BYTE 1		; 4= Emitter Maximum Current TWmode
EmitterMaxItwL:.BYTE 1		;
EmitterMaxT:.BYTE 1		; 6= Emitter Maximum Temperature
EmitterMaxP:.BYTE 1		; 7= Emitter Maximum Power

TWSens:	.BYTE 1		; 8= TW Sensitivity Correction

SensCh1:	.BYTE 1		; 9= RGBW Sensitivity Correction
SensCh2:	.BYTE 1		;
SensCh3:	.BYTE 1		;
SensCh4:	.BYTE 1		;

RiseTimeCh1:.BYTE 1		; 13= Risetime @ 50mA (ns)
RiseTimeCh2:.BYTE 1		;
RiseTimeCh3:.BYTE 1		;
RiseTimeCh4:.BYTE 1		;

TestCh1H:	.BYTE 1		; 17= Testmode Level
TestCh1L:	.BYTE 1		;
TestCh2H:	.BYTE 1		;
TestCh2L:	.BYTE 1		;
TestCh3H:	.BYTE 1		;
TestCh3L:	.BYTE 1		;
TestCh4H:	.BYTE 1		;
TestCh4L:	.BYTE 1		;

VfMinCh1:	.BYTE 1		; 25= Typical Minimum Forward Voltage
VfMinCh2:	.BYTE 1		;
VfMinCh3:	.BYTE 1		;
VfMinCh4:	.BYTE 1		;

VfMaxCh1:	.BYTE 1		; 29= Typical Maximum Forward Voltage
VfMaxCh2:	.BYTE 1		;
VfMaxCh3:	.BYTE 1		;
VfMaxCh4:	.BYTE 1		;

EmitterCCT3000:.BYTE 1		; 33= 3000K value in Table		
EmitterCCT4000:.BYTE 1		; 34= 4000K value in Table	

Ch1_CorrTjc:.BYTE 1		; 35= Ch1 Correction Tjc= Vf*RTjc*2^4
Ch1_CorrTemp:.BYTE 1		; 36= Ch1 Temp derating correction Referenced to Ch4= ((Ch4@120C/Ch1@120C)-1)/Trisemax*2^14
Ch2_CorrTjc:.BYTE 1		;
Ch2_CorrTemp:.BYTE 1		; 
Ch3_CorrTjc:.BYTE 1		;
Ch3_CorrTemp:.BYTE 1		; 

EmitterMaxIrgbwH:.BYTE 1	; 41= Emitter Maximum Current RGBWmode
EmitterMaxIrgbwL:.BYTE 1	;

CCTstartH:	.BYTE 1		; 43= CCT Table Start
CCTstartL:	.BYTE 1		;
CCTendH:	.BYTE 1		; 45= CCT Table End
CCTendL:	.BYTE 1		;

DefaultMode:.BYTE 1		;
IdentifyChannel:.BYTE 1		;

Reserved:	.Byte 16

TableCh1:	.BYTE 256
TableCh2:	.BYTE 256
TableCh3:	.BYTE 256
TableCh4:	.BYTE 256

Key:	.BYTE 2		; If Key= 0xAB, 0xBA, Then Table is Extended

MonitorDef:	.BYTE 32
ConfigDef:	.BYTE 32

ModeDefM1:	.BYTE 4		; ModeType, NrChannels<<4|NrOutputs, ModeFlags(16bit)
; ModeType:
; 0= Not Defined
; 1= 1:1 Mode
; 2= Master + 1:1 Mode
; 3= TW Mode
; 4= WD Mode
; 5= Special1
; 6= Special2
; 7= Special3

ModeDefM2:	.BYTE 4
ModeDefM3:	.BYTE 4
ModeDefM4:	.BYTE 4
ModeDefM5:	.BYTE 4
ModeDefM6:	.BYTE 4
ModeDefM7:	.BYTE 4
ModeDefM8:	.BYTE 4
ModeDefM9:	.BYTE 4
ModeDefM10:	.BYTE 4
ModeDefM11:	.BYTE 4
ModeDefM12:	.BYTE 4
ModeDefM13:	.BYTE 4
ModeDefM14:	.BYTE 4
ModeDefM15:	.BYTE 4
ModeDefM16:	.BYTE 4

TableCRC2H:	.BYTE 1
TableCRC2L:	.BYTE 1

SRAM_END:	.BYTE 1		; Dummy byte indicating end of SRAM definitions

;* ------------------------------------------------------------------------
;*  EEPROM:
;* ------------------------------------------------------------------------

.DSEG			; 
.ORG MAPPED_EEPROM_START	;

EEPROM_Settings:.BYTE 32	; 
EEPROM_Text:.BYTE 32		;
EEPROM_Logging:.BYTE 32		;
EEPROM_ProductionData:.BYTE 32	; Byte 0 .. 3   Serial (Little endian)
			; Byte 4 .. 13  Batch (string, Meestal met 4 karakters, met week en jaar nummer)
			; Byte 14       Plant (1 karakter)
			; Byte 15       Checksum
EEPROM_Spare1:.BYTE 32		;
EEPROM_Spare2:.BYTE 32		;
EEPROM_Spare3:.BYTE 32		;
EEPROM_LogIndex:.BYTE 32	;
EEPROM_Log:.BYTE 32*24		;

;* ------------------------------------------------------------------------
;*  Emitter EEPROM:
;* ------------------------------------------------------------------------

.equ	EmitterEEPROM_ProductionDataOld=0x0000
.equ	EmitterEEPROM_Parameters=0x0010
.equ	EmitterEEPROM_ProductionData=0x0600

#ifdef Application
;* ------------------------------------------------------------------------
;*  Interrupt Vectors:
;* ------------------------------------------------------------------------

.CSEG
.ORG 0x0000	jmp 	Reset	; RESET		Reset Vector
.ORG 0x0002	jmp 	No_Int	; OSCF_INT		Crystal oscillator failure interrupt vector (NMI)

.ORG 0x0004	jmp	No_Int	; PORTC_INT		Port C Interrupt vector0
.ORG 0x0006	jmp	No_Int	; PORTC_INT		Port C Interrupt vector1

.ORG 0x0008	jmp	No_Int	; PORTR_INT		Port R Interrupt vector0
.ORG 0x000A	jmp	No_Int	; PORTR_INT		Port R Interrupt vector1

.ORG 0x000C	jmp	No_Int	; DMA_CH0		DMA Controller Channel0 Interrupt vector
.ORG 0x000E	jmp	No_Int	; DMA_CH1		DMA Controller Channel1 Interrupt vector
.ORG 0x0010	jmp	No_Int	; DMA_CH2		DMA Controller Channel2 Interrupt vector
.ORG 0x0012	jmp	No_Int	; DMA_CH3		DMA Controller Channel3 Interrupt vector

.ORG 0x0014	jmp	No_Int	; RTC_OVF		Real time counter Overflow interrupt vector
.ORG 0x0016	jmp	No_Int	; RTC_COMP		Real time counter Compare Match interrupt vector

.ORG 0x0018	jmp	No_Int	; TWIC_SLAVE	Two-wire interface on Port C Slave interrupt
.ORG 0x001A	jmp	No_Int	; TWIC_MASTER	Two-wire interface on Port C Master interrupt

.ORG 0x001C	jmp	No_Int	; TCC0_OVF		Timer/counter 0 on port C Overflow interrupt
.ORG 0x001E	jmp	No_Int	; TCC0_ERR		Timer/counter 0 on port C Error interrupt
.ORG 0x0020	jmp	TimerC0_CCA	; TCC0_CCA		Timer/counter 0 on port C Compare A interrupt
.ORG 0x0022	jmp	TimerC0_CCB	; TCC0_CCB		Timer/counter 0 on port C Compare B interrupt
.ORG 0x0024	jmp	No_Int	; TCC0_CCC		Timer/counter 0 on port C Compare C interrupt
.ORG 0x0026	jmp	No_Int	; TCC0_CCD		Timer/counter 0 on port C Compare D interrupt

.ORG 0x0028	jmp	No_Int	; TCC1_OVF		Timer/counter 1 on port C Overflow interrupt
.ORG 0x002A	jmp	No_Int	; TCC1_ERR		Timer/counter 1 on port C Error interrupt
.ORG 0x002C	jmp	TimerC1_CCA	; TCC1_CCA		Timer/counter 1 on port C Compare A interrupt
.ORG 0x002E	jmp	TimerC1_CCB	; TCC1_CCB		Timer/counter 1 on port C Compare B interrupt

.ORG 0x0030	jmp	No_Int	; SPIC_INT		SPI on port C interrupt vector

.ORG 0x0032	jmp	No_Int	; USARTC0_RXC	USART0 on port C Recieve Complete interrupt
.ORG 0x0034	jmp	No_Int	; USARTC0_DRE	USART0 on port C Data Register Empty interrupt
.ORG 0x0036	jmp	No_Int	; USARTC0_TXC	USART0 on port C Transmit Complete interrupt

.ORG 0x0038	jmp	No_Int	; USARTC1_RXC	USART1 on port C Recieve Complete interrupt
.ORG 0x003A	jmp	No_Int	; USARTC1_DRE	USART1 on port C Data Register Empty interrupt

.ORG 0x003C	jmp	No_Int	; USARTC1_TXC	USART1 on port C Transmit Complete interrupt

.ORG 0x003E	jmp	No_Int	; AES_INT		AES interrupt vector

.ORG 0x0040	jmp	No_Int	; NVM_EE		Non-Volatile Memory EEPROM interrupt
.ORG 0x0042	jmp	No_Int	; NVM_SPM		Non-Volatile Memory SPM interrupt

.ORG 0x0044	jmp	No_Int	; PORTB_INT		Port B Interrupt vector0
.ORG 0x0046	jmp	No_Int	; PORTB_INT		Port B Interrupt vector1

.ORG 0x0056	jmp	No_Int	; PORTE_INT		Port E Interrupt vector0
.ORG 0x0058	jmp	No_Int	; PORTE_INT		Port E Interrupt vector1

.ORG 0x005A	jmp	No_Int	; TWIE_SLAVE	Two-wire interface on Port E Slave interrupt
.ORG 0x005C	jmp	No_Int	; TWIE_MASTER	Two-wire interface on Port E Master interrupt

.ORG 0x005E	jmp	TimerE0	; TCE0_OVF		Timer/counter 0 on port E Overflow interrupt
.ORG 0x0060	jmp	No_Int	; TCE0_ERR		Timer/counter 0 on port E Error interrupt
.ORG 0x0062	jmp	No_Int	; TCE0_CCA		Timer/counter 0 on port E Compare A interrupt
.ORG 0x0064	jmp	No_Int	; TCE0_CCB		Timer/counter 0 on port E Compare B interrupt
.ORG 0x0066	jmp	No_Int	; TCE0_CCC		Timer/counter 0 on port E Compare C interrupt
.ORG 0x0068	jmp	No_Int	; TCE0_CCD		Timer/counter 0 on port E Compare D interrupt

.ORG 0x006A	jmp	No_Int	; TCE1_OVF		Timer/counter 1 on port E Overflow interrupt
.ORG 0x006C	jmp	No_Int	; TCE1_ERR		Timer/counter 1 on port E Error interrupt
.ORG 0x006E	jmp	No_Int	; TCE1_CCA		Timer/counter 1 on port E Compare A interrupt
.ORG 0x0070	jmp	No_Int	; TCE1_CCB		Timer/counter 1 on port E Compare B interrupt

.ORG 0x0074	jmp	No_Int	; USARTE0_RXC	USART0 on port E Recieve Complete interrupt
.ORG 0x0076	jmp	No_Int	; USARTE0_DRE	USART0 on port E Data Register Empty interrupt
.ORG 0x0078	jmp	No_Int	; USARTE0_TXC	USART0 on port E Transmit Complete interrupt

.ORG 0x0080	jmp	No_Int	; PORTD_INT		Port D Interrupt vector0
.ORG 0x0082	jmp	No_Int	; PORTD_INT		Port D Interrupt vector1

.ORG 0x0084	jmp	No_Int	; PORTA_INT		Port A Interrupt vector0
.ORG 0x0086	jmp	No_Int	; PORTA_INT		Port A Interrupt vector1

.ORG 0x0088	jmp	No_Int	; ACA_COMP0		Analog comparator0 on Port A interrupt
.ORG 0x008A	jmp	No_Int	; ACA_COMP2		Analog comparator2 on Port A interrupt
.ORG 0x008C	jmp	No_Int	; ACA_WINDOW	Analog comparator on Port A Window interrup

.ORG 0x008E	jmp	ADC_RDY	; ADCA_CH0		Analog-to-Digital Converter on Port A Channel 0 Interrupt Vector
.ORG 0x0090	jmp	No_Int	; ADCA_CH1		Analog-to-Digital Converter on Port A Channel 1 Interrupt Vector
.ORG 0x0092	jmp	No_Int	; ADCA_CH2		Analog-to-Digital Converter on Port A Channel 2 Interrupt Vector
.ORG 0x0094	jmp	No_Int	; ADCA_CH3		Analog-to-Digital Converter on Port A Channel 3 Interrupt Vector

.ORG 0x009A	jmp	No_Int	; TCD0_OVF		Timer/counter 0 on port D Overflow interrupt
.ORG 0x009C	jmp	No_Int	; TCD0_ERR		Timer/counter 0 on port D Error interrupt
.ORG 0x009E	jmp	TimerD0_CCA	; TCD0_CCA		Timer/counter 0 on port D Compare A interrupt
.ORG 0x00A0	jmp	TimerD0_CCB	; TCD0_CCB		Timer/counter 0 on port D Compare B interrupt
.ORG 0x00A2	jmp	No_Int	; TCD0_CCC		Timer/counter 0 on port D Compare C interrupt
.ORG 0x00A4	jmp	No_Int	; TCD0_CCD		Timer/counter 0 on port D Compare D interrupt

.ORG 0x00A6	jmp	No_Int	; TCD1_OVF		Timer/counter 1 on port D Overflow interrupt
.ORG 0x00A8	jmp	No_Int	; TCD1_ERR		Timer/counter 1 on port D Error interrupt
.ORG 0x00AA	jmp	TimerD1_CCA	; TCD1_CCA		Timer/counter 1 on port D Compare A interrupt
.ORG 0x00AC	jmp	TimerD1_CCB	; TCD1_CCB		Timer/counter 1 on port D Compare B interrupt

.ORG 0x00AE	jmp	No_Int	; SPID_INT		SPI on port D interrupt vector

.ORG 0x00B0	jmp	USART_RX	; USARTD0_RXC	USART0 on port D Recieve Complete interrupt
.ORG 0x00B2	jmp	USART_TX	; USARTD0_DRE	USART0 on port D Data Register Empty interrupt
.ORG 0x00B4	jmp	No_Int	; USARTD0_TXC	USART0 on port D Transmit Complete interrupt

.ORG 0x00B6	jmp	No_Int	; USARTD1_RXC	USART1 on port D Recieve Complete interrupt
.ORG 0x00B8	jmp	No_Int	; USARTD1_DRE	USART1 on port D Data Register Empty interrupt
.ORG 0x00BA	jmp	No_Int	; USARTD1_TXC	USART1 on port D Transmit Complete interrupt

.ORG 0x00FA	jmp	No_Int	; USB_BUSEVENT	USB SOF, Suspend, Resume, BusReset, CRC, Underflow, Overflow & Stall Error Interrupts
.ORG 0x00FC	jmp	No_Int	; USB_TRNCOMPL	USB Transaction Complete Interrupt

;* ------------------------------------------------------------------------
;*  Program Execution Starts Here:
;* ------------------------------------------------------------------------
.CSEG
.ORG 0x0100

CodeStart:	.db	Device_Type			; 0x1A=IZI-MoodSpotIIIWF = Initial Type..
ApplVersion:.db	FW_Major,FW_Minor		; Firmware Version Major, Minor
CRC_Address:.db	high(CRC*2),low(CRC*2)

Reset:	
	wdr
	cli

	ldi	Reg0,high(RAMEND)		; Set StackPointer
	out	CPU_SPH,Reg0		;
	ldi	Reg0,low(RAMEND)		;
	out	CPU_SPL,Reg0		;

	call	ClearRegisters		; Clear all Registers
	dec	FF			; Set FF to 0xFF

	ldi	Reg0,NVM_EEMAPEN_bm		; Map EEPROM in data memory
	sts	NVM_CTRLB,Reg0		;

	call	ClearSRAM			; Clear entire SRAM
	sbr	F_StartUp,(1<<StartUp)		; Set flag: StartUp
	sbr	F_BrownOut,(1<<BrownOut)	; Set Flag: BrownOut
	sbr	F_OverVoltage,(1<<OverVoltage)	; Set Flag: OverVoltage

	call	InitIO_I2C			; Init IO I2C Pins only

;* ------------------------------------------------------------------------
;*  Get Processor Type (A4/A4U):
;* ------------------------------------------------------------------------

	ldi	Reg2,(1<<2)|(1<<0)		; Set uP to 32A4U

	lds	Reg0,MCU_REVID
	sts	RevID,Reg0

	cpi	Reg0,4
	brcc	SetProcessor_A4U
	cbr	Reg2,(1<<0)			; Remove 'U'
	sbr	F_XmegaA4,(1<<XmegaA4)	
SetProcessor_A4U:

;* ------------------------------------------------------------------------
;*  Check FUSEBYTE5 to check for correct .elf:
;* ------------------------------------------------------------------------

	call	WaitNVMbusy			; Check for NVM Command complete

	sts	NVM_ADDR2,Zero		; Read FUSEBYTE5
	sts	NVM_ADDR1,Zero		;
	ldi	Reg0,FUSE_FUSEBYTE5		;
	sts	NVM_ADDR0,Reg0		;

	ldi	Reg0,NVM_CMD_READ_FUSES_gc
	sts	NVM_CMD,Reg0

	ldi	Reg0,NVM_CMDEX_bm
	ldi	Reg1,CCP_IOREG_gc		; Write signature to CCP
	out	CPU_CCP,Reg1		;
	sts	NVM_CTRLA,Reg0

	ldi	Reg0,NVM_CMD_NO_OPERATION_gc	; Clear NVM Command
	sts	NVM_CMD,Reg0		;

	lds	Reg0,NVM_DATA0		; DATA0= FUSEBYTE5
	andi	Reg0,0x07			; Isolate BOD bits, BOD level must be 3V0!

	ldi	Reg1,0x02			; FUSEBYTE5 & 0x07= 0x02, Type is A4
	sbrc	Reg2,0			; Reg2= ProcessorType, bit0= 'U'
	clr	Reg1			; FUSEBYTE5 & 0x07= 0x00, Type is A4U

	cpse	Reg0,Reg1
	sts	ELFerror,FF
	
	cpse	Reg0,Reg1
	sbr	Reg2,(1<<7)			; Set Wrong .elf bit
	sts	ProcessorType,Reg2

;* ------------------------------------------------------------------------
;*  Get PCB Revision & Variant:
;* ------------------------------------------------------------------------

	call	Init_TWI
	call	Init_IOExpander
	call	IOExpander_Read

	lds	Reg0,IOExp_InReg0		;
	andi	Reg0,0x0F			;
	sts	M_HWVariant,Reg0		;

	lds	Reg0,IOExp_InReg0
	swap	Reg0
	andi	Reg0,0x0F
	inc	Reg0
	cpi	Reg0,4			; PCB Rev6 is erroneously Rev4..
	brne	Store_PCBRevision		;
	ldi	Reg0,6			;
Store_PCBRevision:				;
	sts	M_PCBRevision,Reg0

	cpi	Reg0,3
	brcs	PCB_Old
	sbr	F_PCB_V03,(1<<PCB_V03)
PCB_Old:

	call	InitIO

;* ------------------------------------------------------------------------
;*  Scan for I2C DACs:
;* ------------------------------------------------------------------------

	call	Search_I2S

;* ------------------------------------------------------------------------
;*  Emitter Table & Device Type:
;* ------------------------------------------------------------------------

#ifdef TableFromFlash
	ldi	zh,high(2*EmitterTable)
	ldi	zl,low(2*EmitterTable)
	call	ReadTableFromFlash

	cbr	F_TableError,(1<<TableError)

	lds	Reg0,EmitterType
	tst	Reg0
	brne	SetDeviceType
	ldi	Reg0,MoodspotIIIwf
#else

	sts	EmitterRevision,FF
	sts	TableRevision,FF
	sbr	F_TableError,(1<<TableError)
		
	call	ReadEmitter

	ldi	Reg1,DeviceTypeError
	sts	DeviceType,Reg1	

	call	CheckEmitterCRC		; If CRC= Ok, Emmitter is present
	tst	Reg0			;
	breq	EmitterTableOk		;

	lds	Reg0,M_HWVariant		; Get HWVariant
	tst	Reg0			;
	breq	End_DeviceType		; If zero, no Alternative from Flash is defined

	cpi	Reg0,1			; Variant1= WD3000
	breq	TableWD3000

;	cpi	Reg0,2			; Variant2
;	breq	Table_Variant2

;	cpi	Reg0,3			; Variant3
;	breq	Table_Variant3

;	cpi	Reg0,4			; Variant4
;	breq	Table_Variant4

;	cpi	Reg0,5			; Variant5
;	breq	Table_Variant5

;	cpi	Reg0,6			; Variant6
;	breq	Table_Variant6

;	cpi	Reg0,7			; Variant7
;	breq	Table_Variant7

	rjmp	End_DeviceType

TableWD3000:				; Variant1= WD3000
	ldi	zh,high(2*WD3000_EmitterTable)
	ldi	zl,low(2*WD3000_EmitterTable)
	call	ReadTableFromFlash
	rjmp	EmitterTableOk

Table_Variant2:				; Variant2= ???
;	ldi	zh,high(2*xxxx_EmitterTable)
;	ldi	zl,low(2*xxxx_EmitterTable)
	call	ReadTableFromFlash
	rjmp	EmitterTableOk

Table_Variant3:				; Variant3= ???
;	ldi	zh,high(2*xxxx_EmitterTable)
;	ldi	zl,low(2*xxxx_EmitterTable)
	call	ReadTableFromFlash
	rjmp	EmitterTableOk

Table_Variant4:				; Variant4= ???
;	ldi	zh,high(2*xxxx_EmitterTable)
;	ldi	zl,low(2*xxxx_EmitterTable)
	call	ReadTableFromFlash

Table_Variant5:				; Variant5= ???
;	ldi	zh,high(2*xxxx_EmitterTable)
;	ldi	zl,low(2*xxxx_EmitterTable)
	call	ReadTableFromFlash

Table_Variant6:				; Variant6= ???
;	ldi	zh,high(2*xxxx_EmitterTable)
;	ldi	zl,low(2*xxxx_EmitterTable)
	call	ReadTableFromFlash

Table_Variant7:				; Variant7= ???
;	ldi	zh,high(2*xxxx_EmitterTable)
;	ldi	zl,low(2*xxxx_EmitterTable)


EmitterTableOk:
	cbr	F_TableError,(1<<TableError)

	lds	Reg0,EmitterType		;
	tst	Reg0			;
	brne	SetDeviceType		;

	ldi	Reg0,MoodspotIIIwf		; EmmiterType 0= MoodspotIIIwf (0x1A)
#endif

SetDeviceType:
	sts	DeviceType,Reg0	
End_DeviceType:

;* ------------------------------------------------------------------------
;*  Get DeviceID:
;* ------------------------------------------------------------------------

	ldi	zh,high(EEPROM_ProductionData)	; Load start EEPROM Address
	ldi	zl,low(EEPROM_ProductionData)	;

	ld	Reg0,z+
	sts	DeviceID0,Reg0
	ld	Reg0,z+
	sts	DeviceID1,Reg0
	ld	Reg0,z+
	sts	DeviceID2,Reg0
	ld	Reg0,z
	ori	Reg0,0x80
	sts	DeviceID3,Reg0

;* ------------------------------------------------------------------------
;*  Get Device Settings from EEPROM:
;* ------------------------------------------------------------------------

	call	ReadSettings
	cpi	Reg0,Ok
	breq	Settings_Ok

	call	DefaultSettings
Settings_Ok:

;* ------------------------------------------------------------------------
;*  Check Logging in EEPROM:
;* ------------------------------------------------------------------------

	call	ReadLogging
	tst	Reg0
	breq	UpdateLogging

	call	ReadMaxTemp			; Check & Init MaxTemp data
	tst	Reg0
	brne	CheckLoggingDefault		;

	call	DefaultLogging_		;
	rjmp	End_CheckLogging

CheckLoggingDefault:
	call	DefaultLogging		;
	rjmp	End_CheckLogging

UpdateLogging:
	lds	Reg1,M_PowerUpCountH
	lds	Reg0,M_PowerUpCountL
	adiw	Reg1:Reg0,1
	sts	M_PowerUpCountH,Reg1
	sts	M_PowerUpCountL,Reg0

	lds	Reg0,RST_STATUS
	ldi	Reg1,0x3F
	sts	RST_STATUS,Reg1

	andi	Reg0,0x3E
	breq	WriteLogging_
	sts	M_LastReset,Reg0

WriteLogging_:
	call	WriteLogging		;
End_CheckLogging:

;* ------------------------------------------------------------------------
;*  Check Text String in EEPROM:
;* ------------------------------------------------------------------------

	call	Check_Text
	cpse	Reg0,Zero
	call	Clear_Text

#ifdef TESTING
	ldi	Reg0,0			; Just for testing!
	sts	DeviceMode,Reg0		;

	ldi	Reg0,FailStartOff|FailOperationhold	; Just for testing!
	sts	DataFailMode,Reg0		;

#endif

;* ------------------------------------------------------------------------
;*  Check Log in EEPROM:
;* ------------------------------------------------------------------------

	call	Check_LogIndex
	cpse	Reg0,Zero
	call	Init_LogPages

	lds	Reg0,EEPROM_LogIndex
	call	Read_LogPage
	tst	Reg0
	breq	End_LogPage

	lds	Reg0,LogFlags		; Set Error Flag
	sbr	Reg0,(1<<LoggingError)		;
	sts	LogFlags,Reg0		;
	lds	Reg0,EEPROM_LogIndex		;
	call	Write_LogIndex		;

	lds	Reg0,EEPROM_LogIndex
	tst	Reg0
	brne	GoPreviousPage

	call	Init_LogPages
	call	Read_LogPage
	rjmp	End_LogPage

GoPreviousPage:
	lds	Reg0,EEPROM_LogIndex
	dec	Reg0
	call	Read_LogPage
	tst	Reg0
	breq	CopyToNextPage

	call	Init_LogPages
	lds	Reg0,EEPROM_LogIndex
	call	Read_LogPage

	rjmp	End_LogPage

CopyToNextPage:
	lds	Reg0,EEPROM_LogIndex
	call	Write_LogIndex

	sts	WriteCountH,Zero
	sts	WriteCountL,Zero
	lds	Reg0,EEPROM_LogIndex
	call	Write_LogPage

End_LogPage:

;* ------------------------------------------------------------------------
;*  Set Buck Capacitor Constants:
;* ------------------------------------------------------------------------

	ldi	zh,high(BuckCapPinsb*2)
	ldi	zl,low(BuckCapPinsb*2)

	sbrs	F_PCB_V03,PCB_V03
	ldi	zh,high(BuckCapPinsa*2)
	sbrs	F_PCB_V03,PCB_V03
	ldi	zl,low(BuckCapPinsa*2)
		
	ldi	yh,high(PWM1_FreqCapsOnHF)
	ldi	yl,low(PWM1_FreqCapsOnHF)
	ldi	Reg1,24
	call	FlashCopy

;* ------------------------------------------------------------------------
;*  Miscellaneous Inits:
;* ------------------------------------------------------------------------

	call	SetDeviceModes
	call	CalculateMaxCurrent
	call	Init_Timers
	call	Init_DAC
	call	Init_ADC
	call	USARTD0_Set19k2
	call	Init_PLC

	sts	DataFailMax,FF

	clr	Reg2			; Init external DACs
	clr	Reg1			;
	call	Set_DAC1_			;
					;
	clr	Reg2			;
	clr	Reg1			;
	call	Set_DAC2_			;

	ldi	Reg0,0x01
	sts	IZIChannelsFail,Reg0

	sbr	F_DataFail,(1<<DataFail)	; Set flag: DataFail	
	ldi	Reg0,8			; Set 8 for 6 different protocols
	sts	FailCount,Reg0		;

	ldi	Reg0,12			; Reset SecondCount
	sts	SecondCount,Reg0		;

	ldi	Reg0,60			; Reset MinuteCount
	sts	MinuteCount,Reg0		;

	ldi	Reg0,15			; Reset QuarterCount
	sts	QuarterCount,Reg0		;

	sts	SequenceCount1,FF
	sts	ControlMode,FF
	sts	SwitchReset,Zero		; No mode switch pending (V3.21)
	sts	SwitchFilter0,Zero		; No Dynamic Mode Switch Filter running (V3.20)
	sts	SwitchFilter1,Zero		;
	sts	Filterspeed,Zero		;

	ldi	Reg0,250			; Start with 2.5sec Timeout (10ms ticks since V3.26)
	sts	ControlTimeout,Reg0		;

;	ldi	Reg0,PowerUpFail_Timeout
;	sts	PowerUpFailTimeout,Reg0

	ldi	Reg0,Data_Timeout
	sts	DataTimeout,Reg0

	ldi	zh,high(Random_Table*2)
	ldi	zl,low(Random_Table*2)
	ldi	yh,high(RandomTable)
	ldi	yl,low(RandomTable)
	sts	Tmp_yh,yh
	sts	Tmp_yl,yl

	ldi	Reg2,48
RandomTableLoop:
	lpm	Reg1,z+
	lpm	Reg0,z+

	lsr	Reg1
	ror	Reg0
	lsr	Reg1
	ror	Reg0
	lsr	Reg1
	ror	Reg0
	lsr	Reg1
	ror	Reg0

#ifdef RandomOff
	clr	Reg1
	clr	Reg0
#endif
	st	y+,Reg1
	st	y+,Reg0

	dec	Reg2
	brne	RandomTableLoop

	ldi	yh,high(Ch1_PWM_Table)
	ldi	yl,low(Ch1_PWM_Table)
	sts	Ch1_yh,yh
	sts	Ch1_yl,yl

	ldi	yh,high(Ch2_PWM_Table)
	ldi	yl,low(Ch2_PWM_Table)
	sts	Ch2_yh,yh
	sts	Ch2_yl,yl

	ldi	yh,high(Ch3_PWM_Table)
	ldi	yl,low(Ch3_PWM_Table)
	sts	Ch3_yh,yh
	sts	Ch3_yl,yl

	ldi	yh,high(Ch4_PWM_Table)
	ldi	yl,low(Ch4_PWM_Table)
	sts	Ch4_yh,yh
	sts	Ch4_yl,yl

	lds	Reg0,VfMinCh1		; Set Initial Vf Voltages
	sts	State_Vf1h,Reg0		;
	lds	Reg0,VfMinCh2		;
	sts	State_Vf2h,Reg0		;
	lds	Reg0,VfMinCh3		;
	sts	State_Vf3h,Reg0		;
	lds	Reg0,VfMinCh4		;
	sts	State_Vf4h,Reg0		;
	
	lds	Reg0,PMIC_CTRL		; Enable Low&Mid&high Level Interrupts
	ori	Reg0,PMIC_LOLVLEN_bm|PMIC_MEDLVLEN_bm|PMIC_HILVLEN_bm;
	sts	PMIC_CTRL,Reg0		;

	sei				; Enable all interrupts

	lds	Reg0,ADCA_CTRLA		; Start first AD conversion
	ori	Reg0,ADC_CH0START_bm		;
	sts	ADCA_CTRLA,Reg0		;
	
#ifdef TestPin
	ldi	Reg0,(1<<Pin_Switch)		; Set SWITCH as Output TEMP!!!
	sts	PORTR_DIR,Reg0		;
#endif

Reset_WDRCount:
	sts	WDRCount1,Zero
	sts	WDRCount2,Zero
	sts	WDRChecksum,FF

;* ------------------------------------------------------------------------
;*  Function  :MainLoop
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

MainLoop:	
	wdr

;* ------------------------------------------------------------------------
;*  Set DAC Ch3:
;* ------------------------------------------------------------------------

	lds	Reg0,DACprescaler		; Prescaler /4
	inc	Reg0			; DacUpdate +/- 130kHz max
	sts	DACprescaler,Reg0		;
	andi	Reg0,0x03			;
	brne	End_SetDacCh3		;

	sbrs	F_XmegaA4,XmegaA4		;
	rjmp	End_SetDacCh3		;

	lds	Reg0,Ch3_DACL		; Set DAC
	sts	DACB_CH1DATA,Reg0		;
	lds	Reg0,Ch3_DACH		;
	sts	DACB_CH1DATA+1,Reg0		;
End_SetDacCh3:

;* ------------------------------------------------------------------------
;*  Switch Handler:
;* ------------------------------------------------------------------------

	sbrs	F_SwitchPushed,SwitchPushed	; Read Switch flag
	rjmp	End_SwitchHandler

	lds	Reg0,StatusByte
	sbr	Reg0,(1<<6)
	sts	StatusByte,Reg0
	
	sbrc	F_PCcontrol,PCcontrol
	rjmp	End_SwitchHandler

	cbr	F_StartUp,(1<<StartUp)		; Clear flag: StartUp

	sts	DataFailMax,FF
	sts	DataFailMin,Zero

	call	WaitSwitchRelease

	lds	Reg0,SwitchMode
	tst	Reg0
	breq	Switch_GoTestMode

	cpi	Reg0,1
	breq	Switch_FactoryDefault

	rjmp	End_SwitchHandler

Switch_GoTestMode:
	lds	Reg0,TestChannel
	inc	Reg0

	sbrc	F_TestMode,TestMode
	rjmp	Switch_GoTestMode__
	
	sbr	F_TestMode,(1<<TestMode)	; Set Flag: TestMode
	cbr	F_TunableMode,(1<<TunableMode)	; Clear Flag: TunableMode

	sts	DIM_Ch1_Filt_H,Zero		; Clear all Filters
	sts	DIM_Ch1_Filt_L,Zero		;
	sts	DIM_Ch2_Filt_H,Zero		;
	sts	DIM_Ch2_Filt_L,Zero		;
	sts	DIM_Ch3_Filt_H,Zero		;
	sts	DIM_Ch3_Filt_L,Zero		;
	sts	DIM_Ch4_Filt_H,Zero		;
	sts	DIM_Ch4_Filt_L,Zero		;

	lds	Reg1,ModeFlagsL
	cbr	Reg1,(1<<ModeChangeOver)
	sts	ModeFlagsL,Reg1

;	call	CalculateMaxCurrent

	clr	Reg0			; Set TestChannel= 0
Switch_GoTestMode__:

	lds	Reg1,NrOutputs
	cp	Reg0,Reg1
	brcs	TestChannelOk_
	clr	Reg0
TestChannelOk_:
	sts	TestChannel,Reg0

SetTestModeTimeout:
	ldi	Reg0,high(TestMode_Timeout*50)
	sts	TestModeTimeout1,Reg0
	ldi	Reg0,low(TestMode_Timeout*50)
	sts	TestModeTimeout0,Reg0

	rjmp	End_SwitchHandler

Switch_FactoryDefault:
	call	DefaultSettings
	call	DefaultLogging
	call	SetDeviceModes
	call	CalculateMaxCurrent
	call	Init_PWMTimers
	call	Clear_Text
End_SwitchHandler:

;* ------------------------------------------------------------------------
;*  Copy IZI Data:
;* ------------------------------------------------------------------------

	sbrs	F_CopyIZIdata,CopyIZIdata
	rjmp	END_CopyIZIdata

	cbr	F_CopyIZIdata,(1<<CopyIZIdata)	; Clear Flag: CopyIZIdata

	sbrc	F_PCcontrol,PCcontrol
	rjmp	END_CopyIZIdata_

	ldi	zl,low(RXBuffer+1)		; Input pointer
	ldi	zh,high(RXBuffer+1)		; Skip SequenceID

	ld	Reg0,z			; Save Channels/Fail byte
	sts	IZIChannelsFail,Reg0		;

	andi	Reg0,0x03
	brne	END_CopyIZIdata_

	adiw	zh:zl,5

	lds	Reg0,DMXaddressH		; Add IZI start address
	lsr	Reg0			;
	andi	Reg0,0x3F			; 
	add	zl,Reg0			;
	adc	zh,Zero			;

	ldi	yl,low(DMX_Ch1)		; Output pointer
	ldi	yh,high(DMX_Ch1)		;
	lds	Reg1,NrChannels		; Copy IZI data channels
	call	BufferCopy

	sbr	F_LEDdata,(1<<LEDdata)		; Set Flag: LEDdata
	ldi	Reg0,Data_Timeout		; Reset Timeout Counter
	sts	LEDdataTimeout,Reg0		;

END_CopyIZIdata_:
	sbr	F_DataValid,(1<<DataValid)	; Set Flag: DataValid
END_CopyIZIdata:

;* ------------------------------------------------------------------------
;*  Decode IZI-DMXdata:
;* ------------------------------------------------------------------------

	sbrs	F_DecodeIZIDMXdata,DecodeIZIDMXdata
	rjmp	END_DecodeIZIDMXdata

	cbr	F_DecodeIZIDMXdata,(1<<DecodeIZIDMXdata); Clear Flag: DecodeIZIDMXdata

	ldi	zl,low(RXBuffer+1)		; Input pointer
	ldi	zh,high(RXBuffer+1)		; 

	ld	Reg3,z+			; Get framesize
	ldi	Reg2,1			; Init bytecounter, next is 1st byte

IZIDMX_SegmentLoop:
	ldi	yl,low(DMXBuffer)		; Output pointer
	ldi	yh,high(DMXBuffer)		;

	ld	Reg1,z+			; Get next Address HighByte
	ld	Reg0,z+			; Get next Address LowByte
	add	yl,Reg0			; Add to Output Pointer
	mov	Reg0,Reg1			;
	andi	Reg0,0x01			;
	adc	yh,Reg0			;

	subi	Reg2,(256-2)		; 2 bytes read

	lsr	Reg1			;
	andi	Reg1,0x7F			; Reg1 is next DMX/offset location

IZIDMX_DataLoop:
	cp	Reg2,Reg3			; Check for End of Frame
	breq	END_DecodeIZIDMXdata_		;

	cpi	yh,high(DMXBuffer+512)		; Check for DMX buffer overflow
	brne	Address_Ok			;
	cpi	yl,low(DMXBuffer+512)		;
	breq	END_DecodeIZIDMXdata_		;
Address_Ok:					;

	ld	Reg0,z+
	st	y+,Reg0

	inc	Reg2			; Increment bytecounter
	cp	Reg2,Reg1			; Check for DMX/Offset Data
	breq	IZIDMX_SegmentLoop		;

	rjmp	IZIDMX_DataLoop

END_DecodeIZIDMXdata_:
	call	SetPCcontrol
	call	SetPCcontrolTimeout

	sbr	F_CopyDMXchannels,(1<<CopyDMXchannels); Set Flag: CopyDMXchannels
END_DecodeIZIDMXdata:

;* ------------------------------------------------------------------------
;*  Copy DMX channels:
;* ------------------------------------------------------------------------

	sbrs	F_CopyDMXchannels,CopyDMXchannels
	rjmp	END_CopyDMXchannels

	cbr	F_CopyDMXchannels,(1<<CopyDMXchannels); Clear Flag: CopyDMXchannels

	ldi	zl,low(DMXBuffer)
	ldi	zh,high(DMXBuffer)

	lds	Reg1,DMXaddressH		; Add DMX start address
	andi	Reg1,0x01			;
	lds	Reg0,DMXaddressL		;
	add	zl,Reg0			;
	adc	zh,Reg1			;
	
	ldi	yl,low(DMX_Ch1)
	ldi	yh,high(DMX_Ch1)
	lds	Reg1,NrChannels		; Copy DMX data channels
	call	BufferCopy

	sbr	F_LEDdata,(1<<LEDdata)		; Set Flag: LEDdata
	ldi	Reg0,Data_Timeout		; Reset Timeout Counter
	sts	LEDdataTimeout,Reg0		;

	sbr	F_DataValid,(1<<DataValid)	; Set Flag: DataValid
END_CopyDMXchannels:

;* ------------------------------------------------------------------------
;*  Write to SIG60 Internal Registers?
;* ------------------------------------------------------------------------

	lds	Reg0,SIG60_Reg0_
	lds	Reg1,SIG60_Reg1_

	lds	Reg2,SIG60_Reg0
	lds	Reg3,SIG60_Reg1

	cp	Reg0,Reg2
	cpc	Reg1,Reg3
	brne	WriteSIG60
	
	rjmp	End_WriteSIG60

WriteSIG60:
	lds	Reg0,USARTD0_CTRLA		; Disable USARTD0 Interrupts
	push	Reg0			;
	sts	USARTD0_CTRLA,Zero		;

	cbr	F_PLCerror,(1<<PLCerror)	; Clear Flag: PLCerror

	sts	SIG60_Reg0_,Reg2
	sts	SIG60_Reg1_,Reg3

	lds	Reg0,IOExp_OutReg1		;
	push	Reg0

	andi	Reg0,~(1<<Pin_HDC)		; Clear HCD Pin
	ori	Reg0,(1<<Pin_PLC485)		; RXD from SIG60
	sts	IOExp_OutReg1,Reg0		;
	call	IOExpander_Write		;

	ldi	Reg0,1			; Wait 1us
	call	Wait1us			;

	ldi	Reg0,0x05
	sts	USARTD0_DATA,Reg0		; Send data to SIG60
	call	USARTD0_UDREIF		; Wait for USART Data Register Empty

	sts	USARTD0_DATA,Reg2		; Send Reg0 data to SIG60
	call	USARTD0_UDREIF		; Wait for USART Data Register Empty

	ldi	Reg0,0x15
	sts	USARTD0_DATA,Reg0		; Send data to SIG60
	call	USARTD0_UDREIF		; Wait for USART Data Register Empty

	ldi	Reg0,USART_TXCIF_bm		; Clear TXCIF
	sts	USARTD0_STATUS,Reg0		;

	sts	USARTD0_DATA,Reg3		; Send Reg1 data to SIG60
	call	USARTD0_TXCIF		; Wait for USART Transmit Complete

Write_Sig60_ReadByte:				
	lds	Reg0,USARTD0_DATA		; Empty read Buffers
					;
	clr	Reg1			;
Write_Sig60_ReadRegister:			;
	ldi	Reg0,4			;
	call	Wait1us			;
					;
	lds	Reg0,USARTD0_STATUS		;
	sbrc	Reg0,USART_RXCIF_bp		;
	rjmp	Write_Sig60_ReadByte		;
	dec	Reg1			;
	brne	Write_Sig60_ReadRegister	;


	ldi	Reg0,0x0D			; Read back Register0
	ldi	Reg1,USART_TXCIF_bm		;
	sts	USARTD0_STATUS,Reg1		; Clear TXCIF
	sts	USARTD0_DATA,Reg0		; Send data
	call	USARTD0_TXCIF		; Wait for USART Transmit Complete

	clr	Reg1
Write_SIG60Wait:
	ldi	Reg0,4
	call	Wait1us

	lds	Reg0,USARTD0_STATUS
	sbrc	Reg0,USART_RXCIF_bp
	rjmp	WriteSIG_ReadByte
	dec	Reg1
	brne	Write_SIG60Wait

	rjmp	WriteSIG_ReadByteError

WriteSIG_ReadByte:
	lds	Reg0,USARTD0_DATA
	lds	Reg1,SIG60_Reg0
	
	cpse	Reg0,Reg1
WriteSIG_ReadByteError:
	sbr	F_PLCerror,(1<<PLCerror)	; Set Flag: PLCerror

	ldi	Reg0,26
	call	Wait1us

	pop	Reg0			; Set HCD Pin
	ori	Reg0,(1<<Pin_HDC)		;
	sts	IOExp_OutReg1,Reg0		;

	pop	Reg0			; Enable USART Interrupts
	sts	USARTD0_CTRLA,Reg0		;
End_WriteSIG60:

;* ------------------------------------------------------------------------
;*  RS485 Transceiver Read/Write Signal Handler:
;* ------------------------------------------------------------------------

	sbrc	F_InputPLC,InputPLC
	rjmp	End_RWHandler
	
	sbrc	F_IZIReply,IZIReply
	rjmp	End_RWHandler

	lds	Reg0,IOExp_OutReg1
	sbrs	Reg0,Pin_DMX_DE
	rjmp	End_RWHandler

	lds	Reg1,USARTD0_STATUS		; Check USARTD0 TXCIF
	sbrs	Reg1,USART_TXCIF_bp		;
	rjmp	End_RWHandler		;

	andi	Reg0,~(1<<Pin_DMX_DE)
	sts	IOExp_OutReg1,Reg0
End_RWHandler:

;* ------------------------------------------------------------------------
;*  Update IO-Expander:
;* ------------------------------------------------------------------------

	lds	Reg1,IOExp_OutReg1
	lds	Reg0,IOExp_OutReg1_
	cpse	Reg0,Reg1
	call	IOExpander_Write

;* ------------------------------------------------------------------------
;*  Copy IZI Command:
;* ------------------------------------------------------------------------

	sbrs	F_IZICommand,IZICommand
	rjmp	End_CommandHandler

	ldi	zl,low(RXBuffer)		; Input pointer
	ldi	zh,high(RXBuffer)		;

	ldi	yl,low(CMDBuffer)		; Output pointer
	ldi	yh,high(CMDBuffer)		;
	
	lds	Reg1,FrameSize
	call	BufferCopy

	sbr	F_DataValid,(1<<DataValid)	; Set Flag: DataValid
	call	SetPCcontrol

	call	SetPCcontrolTimeout
END_CopyIZIcommand:

;* ------------------------------------------------------------------------
;*  Command from IZI-Link Handler:
;* ------------------------------------------------------------------------

	ldi	zh,high(CMDBuffer)
	ldi	zl,low(CMDBuffer)

	ld	Reg3,z+			; Get SequenceID
	ld	Reg0,z+			; Get Command code

	ld	Reg4,z+			; Get DeviceID
	ld	Reg5,z+			;
	ld	Reg6,z+			;
	ld	Reg7,z+			;

	ld	Reg1,z+			; Get Command
	sbr	F_SendReply,(1<<SendReply)	; Set flag: SendReply

CheckTypeID:
	cpi	Reg0,GroupcastLevel2		; Check if command is Level2 Groupcast
	breq	CheckGroupcastCommand		;

	lds	Reg2,DeviceType		; Check if command is Device Unicast
	cp	Reg0,Reg2			;
	breq	CheckUnicastCommand		;

	ori	Reg2,0x80			; Check if command is Device Groupcast
	cp	Reg0,Reg2			;
	breq	CheckGroupcastCommand		;

	cpi	Reg0,Broadcast		; Check if command is Broadcast
	breq	GetBroadcastCommand		;

	rjmp	CommandNotValid

CheckGroupcastCommand:
	cpi	Reg1,Command_Discover		; If command is Discover, ignore Driver ID
	breq	GetGroupcastCommand		;

	cp	Reg7,Zero			; Check for Groupcast
	cpc	Reg6,Zero			;
	cpc	Reg5,Zero			;
	cpc	Reg4,Zero			;
	breq	GetGroupcastCommand		;
	
	lds	Reg0,DriverID0		; Check for Associated Driver
	cp	Reg0,Reg7			;
	lds	Reg0,DriverID1		;
	cpc	Reg0,Reg6			;
	lds	Reg0,DriverID2		;
	cpc	Reg0,Reg5			;
	lds	Reg0,DriverID3		;
	cpc	Reg0,Reg4			;
	breq	GetGroupcastCommand		;

	rjmp	CommandNotValid

CheckUnicastCommand:
	lds	Reg0,DeviceID0		; Check DeviceID Number
	cp	Reg0,Reg7			;
	lds	Reg0,DeviceID1		;
	cpc	Reg0,Reg6			;
	lds	Reg0,DeviceID2		;
	cpc	Reg0,Reg5			;
	lds	Reg0,DeviceID3		;
	cpc	Reg0,Reg4			;
	breq	GetUnicastCommand		;

	rjmp	CommandNotValid

GetGroupcastCommand:
GetBroadcastCommand:
	cbr	F_SendReply,(1<<SendReply)	; Clear flag: SendReply

GetUnicastCommand:
	ldi	yh,high(ReplyBuffer)
	ldi	yl,low(ReplyBuffer)

	st	y,Reg3			; Copy SequenceID to ReplyBuffer

	adiw	yh:yl,6			; Move pointer to ReplyBuffer+6
	st	y+,Reg1			; Copy Command to ReplyBuffer

	ldi	Reg0,1			; 1 Argument bytes
	st	y+,Reg0			; Copy to ReplyBuffer

	ldi	Reg0,Ok
	st	y,Reg0			; Copy to ReplyBuffer

	sbiw	yh:yl,1			; Set pointer to Reply Nr of bytes
	adiw	zh:zl,1			; Set pointer to first Command Argument

	ld	Reg0,z+			; Get first Argument

;* ------------------------------------------------------------------------
;*  0x00 NULL Command:
;* ------------------------------------------------------------------------
Cmd00:
	cpi	Reg1,Command_NULL		; NULL Command
	brne	Cmd00End

	st	y,Zero			; 0 Argument bytes

;	sbrs	F_BlockLED,BlockLED		; No Traffic Indication for Moodspot
;	rcall	LEDGreenOn			;

	rjmp	ReplyCommandFinished
Cmd00End:

;* ------------------------------------------------------------------------
;* Traffic LED Handler:
;* ------------------------------------------------------------------------

;	sbrs	F_BlockLED,BlockLED		; No Traffic Indication for Moodspot
;	rcall	LEDGreenToggle		;

;* ------------------------------------------------------------------------
;*  0x01 VersionStateRequest Command:
;* ------------------------------------------------------------------------
Cmd01:
	cpi	Reg1,Command_VersionStateRequest	; Version & State Request
	brne	Cmd01End

	ldi	Reg0,9			; 9 Argument bytes
	st	y+,Reg0			;

	ldi	zl,low(0x40FF*2)		; Bootloader Version address
	ldi	zh,high(0x40FF*2)	 	;
	ldi	Reg1,2
	call	FlashCopy

	ldi	Reg0,FW_Major		; Application Version
	st	y+,Reg0			;
	ldi	Reg0,FW_Minor		;
	st	y+,Reg0			;

	lds	Reg0,EmitterRevision		; Emitter Version
	sbrc	F_TableError,TableError		;
	ser	Reg0			;
	st	y+,Reg0			;
	lds	Reg0,TableRevision		;
	sbrc	F_TableError,TableError		;
	ser	Reg0			;
	st	y+,Reg0			;

	ldi	Reg0,StateApplication		; 0x01 = Application
	st	y+,Reg0			;

	ldi	Reg0,Protocol_Major
	st	y+,Reg0
	ldi	Reg0,Protocol_Minor
	st	y+,Reg0

	rjmp	ReplyCommandFinished
Cmd01End:

;* ------------------------------------------------------------------------
;*  0x02 JumpToBootloader Command:
;* ------------------------------------------------------------------------
Cmd02:
	cpi	Reg1,Command_JumpToBootloader	; Jump to Bootloader
	breq	Do_Cmd02
	rjmp	Cmd02End

Do_Cmd02:
	ld	Reg1,z+			; Get Version Minor

	cp	Reg1,Zero			; Check Version
	cpc	Reg0,Zero			;
	breq	Do_FWUpdate			; Allways update to V0.0

Check_Version:
	ldi	Reg2,FW_Major		; Get current FW Version
	mov	Reg3,Reg2
	ldi	Reg2,FW_Minor		;

	cp	Reg1,Reg2			;
	cpc	Reg0,Reg3			;
	brcc	Do_FWUpdate			; Only update if equal or larger

	ldi	Reg0,nOk			; 0x01 = Bootload NotOK
	sts	ReplyBuffer+8,Reg0
	rjmp	ReplyCommandFinished

Do_FWUpdate:
	call	SendIZIReplyAndWait		; Send and wait for IZI-Reply to be transmitted

	ldi	Reg0,52			; Wait 1 BitTime @ 19k2
	call	Wait1us			;

	ldi	Reg0,(1<<PIN_PWM1_EN)		; Outputs Off
	sts	PortCLR_PWM1_EN,Reg0		;

	sbrs	F_PCB_V03,PCB_V03
	rjmp	OutputsOff

	ldi	Reg0,(1<<PIN_PWM2_ENb)		; Outputs Off PCB >= V03
	sts	PortCLR_PWM2_ENb,Reg0		;
	ldi	Reg0,(1<<PIN_PWM3_ENb)		;
	sts	PortCLR_PWM3_EN,Reg0		;
	ldi	Reg0,(1<<PIN_PWM4_ENb)		;
	sts	PortCLR_PWM4_ENb,Reg0		;

	rjmp	Do_FWUpdate_

OutputsOff:
	ldi	Reg0,(1<<PIN_PWM2_ENa)		; Outputs Off PCB < V03
	sts	PortCLR_PWM2_ENa,Reg0		;
	ldi	Reg0,(1<<PIN_PWM3_ENa)		;
	sts	PortCLR_PWM3_EN,Reg0		;
	ldi	Reg0,(1<<PIN_PWM4_ENa)		;
	sts	PortCLR_PWM4_ENa,Reg0		;

Do_FWUpdate_:
	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_LedGreen)		; LED Green Off
	ori	Reg0,(1<<Pin_LedRed)		; LED Red Off
	andi	Reg0,~(1<<Pin_DMX_DE)		; RS482 to Read
	andi	Reg0,~(1<<Pin_PLCrst)		; SIG60 Reset
	sts	IOExp_OutReg1,Reg0
	call	IOExpander_Write

	cli				; Disable all interrupts

	lds	Reg0,PMIC_CTRL		;
	andi	Reg0,~(PMIC_LOLVLEN_bm|PMIC_MEDLVLEN_bm|PMIC_HILVLEN_bm);
	sts	PMIC_CTRL,Reg0		;

	sts	TCC0_INTCTRLA,Zero		; Disable all Timer interrupts
	sts	TCC0_INTCTRLB,Zero		;
	sts	TCC1_INTCTRLA,Zero		;
	sts	TCC1_INTCTRLB,Zero		;
	sts	TCD0_INTCTRLA,Zero		;
	sts	TCD0_INTCTRLB,Zero		;
	sts	TCD1_INTCTRLA,Zero		;
	sts	TCD1_INTCTRLB,Zero		;
	sts	TCE0_INTCTRLA,Zero		;
	sts	TCE0_INTCTRLB,Zero		;

	sts	TCC0_CTRLA,Zero		; Stop TimerC0
	sts	TCC0_CTRLB,Zero		; Disable TimerC0 Output Compares
	sts	TCC1_CTRLA,Zero		; Stop TimerC1
	sts	TCC1_CTRLB,Zero		; Disable TimerC1 Output Compares
	sts	TCD0_CTRLA,Zero		; Stop TimerD0
	sts	TCD0_CTRLB,Zero		; Disable TimerD0 Output Compares
	sts	TCD1_CTRLA,Zero		; Stop TimerD1
	sts	TCD1_CTRLB,Zero		; Disable TimerD1 Output Compares
	sts	TCE0_CTRLA,Zero		; Stop TimerE0

	sts	USARTD0_CTRLA,Zero		; Disable USARTD0 interrupts

	sts	TWIE_MASTER_BAUD,Zero		; Stop TWI
	sts	TWIE_MASTER_CTRLA,Zero		;

	sts	ADCA_CH0_INTCTRL,Zero		; Reset ADC and ADC interrupt

	ldi	Reg0,(1<<PIN_PWM1)		; PWM1 high
	sts	PortCLR_PWM1,Reg0		;
	ldi	Reg0,(1<<PIN_PWM2)		; PWM2 high
	sts	PortCLR_PWM2,Reg0		;
	ldi	Reg0,(1<<PIN_PWM3)		; PWM3 high
	sts	PortCLR_PWM3,Reg0		;
	ldi	Reg0,(1<<PIN_PWM4)		; PWM4 high
	sts	PortCLR_PWM4,Reg0		;

	lds	zh,CMDBuffer+10		; Get Start address
	lds	zl,CMDBuffer+11		;
	lds	yh,CMDBuffer+12		; Get Stop address
	lds	yl,CMDBuffer+13		;

	jmp	0x4100			; Jump to Bootloader Start (0x4100)
Cmd02End:

;* ------------------------------------------------------------------------
;*  0x03 JumpToApplication (Reset) Command:
;* ------------------------------------------------------------------------
Cmd03:
	cpi	Reg1,Command_JumpToApplication	; Jump to Application
	brne	Cmd03End

	call	SendIZIReplyAndWait		; Send and wait for reply transmission te be finished

WaitForWatchdog:
	rjmp	WaitForWatchdog

Cmd03End:

;* ------------------------------------------------------------------------
;*  0x06 Spot On Command:
;* ------------------------------------------------------------------------
Cmd06:
	cpi	Reg1,Command_SpotOn		; SpotOn Command
	brne	Cmd06End

	cbr	F_SpotOnActive,(1<<SpotOnActive)	; Clear Flag: SpotOnActive

	cpse	Reg0,Zero			; Test Argument
	sbr	F_SpotOnActive,(1<<SpotOnActive)	; Set Flag: SpotOnActive

	mov	Reg3,Reg0
	ldi	Reg2,high(60*50)		; Multiply by 3000 for 1 minute
	ldi	Reg1,low(60*50)		;
	call	Mul_8x16

	sts	SpotOnTimeout2,Reg2
	sts	SpotOnTimeout1,Reg1
	sts	SpotOnTimeout0,Reg0

	lds	Reg0,CMDBuffer+7		; Get Nr. Aruments
	cpi	Reg0,2			; If Nr. Aruments >= 2 then Argument2= QualityMode
	brcs	Cmd06Stop			;

	lds	Reg0,CMDBuffer+9
	bst	Reg0,7
	bld	F_QualityMode,QualityMode
	
Cmd06Stop:
	cpse	Reg3,Zero
	rjmp	ReplyCommandFinished
	cbr	F_QualityMode,(1<<QualityMode)

	rjmp	ReplyCommandFinished
Cmd06End:

;* ------------------------------------------------------------------------
;*  0x07 LockBaudrate Command:
;* ------------------------------------------------------------------------
Cmd07:
	cpi	Reg1,Command_LockBaudrate	; LockBaudrate Command
	brne	Cmd07End

	call	SetLockbaudTimeout
	call	SetPCcontrolTimeout

	rjmp	ReplyCommandFinished
Cmd07End:

;* ------------------------------------------------------------------------
;*  0x08 Discover Command:
;* ------------------------------------------------------------------------
Cmd08:
	cpi	Reg1,Command_Discover		; Discover Command
	brne	Cmd08End

	lds	Reg5,WithdrawDiscover
	cpse	Reg5,Zero
	rjmp	CommandFinished		; No answer in Withdraw mode

	ld	Reg1,z+			; Get Arguments
	ld	Reg2,z+			;
	ld	Reg3,z			;

	lds	Reg4,DeviceID0		; Get DeviceID[7..0]
	cp	Reg3,Reg4
	lds	Reg4,DeviceID1		; Get DeviceID[15..8]
	cpc	Reg2,Reg4
	lds	Reg4,DeviceID2		; Get DeviceID[23..16]
	cpc	Reg1,Reg4
	lds	Reg4,DeviceID3		; Get DeviceID[31..24]
	cpc	Reg0,Reg4
	brcs	NoDiscoverReply

	lds	Reg2,Random
	cpse	Reg2,Zero			; Delay cannot be 0
	dec	Reg2			;
	inc	Reg2			;

	sts	TCE0_CNT,Zero		; Reset TimerE0 Counter  
	sts	TCE0_CNT+1,Zero		; 

	ldi	Reg1,high(17249)		; 17249= Counter value for 575us for IZIlink Mode
	ldi	Reg0,low(17249)		;

	sbrc	F_IZILink,IZILink
	rjmp	SetDelay

	ldi	Reg1,high(47250)		; 47250= Counter value for 1575us for RS485 Mode
	ldi	Reg0,low(47250)		;

SetDelay:
	sts	TCE0_PER,Reg0		; Write LowByte to PERL Register
	sts	TCE0_PER+1,Reg1		; Write HighByte to PERH Register
	
	sts	DiscoverReplyDelay,Reg2

NoDiscoverReply:
	rjmp	CommandFinished
Cmd08End:

;* ------------------------------------------------------------------------
;*  0x09 Withdraw Command:
;* ------------------------------------------------------------------------
Cmd09:
	cpi	Reg1,Command_Withdraw		; Withdraw Command
	brne	Cmd09End

	sts	WithdrawDiscover,Reg0

	ldi	Reg0,12			; 12 Argument bytes
	st	y+,Reg0			;

	ldi	zh,high(DriverID3)
	ldi	zl,low(DriverID3)
	ldi	Reg1,4
	call	BufferCopy

	lds	Reg0,DMXaddressH
	andi	Reg0,~0x80			; Clear DeviceProgrammed bit
	st	y+,Reg0
	lds	Reg0,DMXaddressL
	st	y+,Reg0

	lds	Reg0,DeviceMode
	st	y+,Reg0

	lds	Reg0,DataFailMode
	st	y+,Reg0

	ldi	Reg0,FW_Major		; Application Version
	st	y+,Reg0			;
	ldi	Reg0,FW_Minor		;
	st	y+,Reg0			;

	ldi	Reg0,Protocol_Major
	st	y+,Reg0
	ldi	Reg0,Protocol_Minor
	st	y+,Reg0

	rjmp	ReplyCommandFinished
Cmd09End:

;* ------------------------------------------------------------------------
;*  0x0A Identify Command:
;* ------------------------------------------------------------------------
Cmd0A:
	cpi	Reg1,Command_Identify		; Identify Command
	brne	Cmd0AEnd

	mov	Reg3,Reg0

	sts	BlinkTimer,Zero
	cbr	F_IdentifyActive,(1<<IdentifyActive); Clear Flag: IdentifyActive

	cpse	Reg0,Zero
	sbr	F_IdentifyActive,(1<<IdentifyActive); Set Flag: IdentifyActive

	ldi	Reg2,high(60*50)		; Multiply by 3000
	ldi	Reg1,low(60*50)		;
	call	Mul_8x16
	
	sbr	Reg2,(1<<7)
	cpse	Reg3,FF
	cbr	Reg2,(1<<7)

	sts	IdentifyTimeout2,Reg2
	sts	IdentifyTimeout1,Reg1
	sts	IdentifyTimeout0,Reg0

	rjmp	ReplyCommandFinished
Cmd0AEnd:

;* ------------------------------------------------------------------------
;*  0x0B SetAddressMode Command:
;* ------------------------------------------------------------------------
Cmd0B:
	cpi	Reg1,Command_SetAddressMode	; Set Address & Mode
	breq	Do_Cmd0B
	rjmp	Cmd0BEnd

Do_Cmd0B:
	lds	Reg1,CMDBuffer+14		; Get DeviceMode
	sts	DeviceMode,Reg1		;

	lds	Reg1,CMDBuffer+15		; Get DMXFail
	sts	DataFailMode,Reg1		;

	ld	Reg1,z+			; Get DriverID [23..16]
	ld	Reg2,z+			; Get DriverID [15..8]
	ld	Reg3,z			; Get DriverID [7..0]	

	cp	Reg3,FF			; If DriverID= 0xFFFFFFFF then do not write ID and DMX/IZI address
	cpc	Reg2,FF			;
	cpc	Reg1,FF			;
	cpc	Reg0,FF			;
	breq	Do_Cmd0B_			;

	sts	DriverID3,Reg0		;
	sts	DriverID2,Reg1		;
	sts	DriverID1,Reg2		;
	sts	DriverID0,Reg3		;

	lds	Reg0,CMDBuffer+12		; Get Address highbyte
	ori	Reg0,0x80			; Bit7 indicates Device is programmed
	sts	DMXaddressH,Reg0		;

	lds	Reg0,CMDBuffer+13		; Get Address lowbyte
	sts	DMXaddressL,Reg0		;

Do_Cmd0B_:
	lds	Reg0,Key
	cpi	Reg0,0xAB
	brne	Cmd0B_Old
	lds	Reg0,Key+1
	cpi	Reg0,0xBA
	brne	Cmd0B_Old

	lds	Reg2,CMDBuffer+7		; Get Nr. Aruments
	subi	Reg2,8			; 8 already read
	breq	Cmd0B_Reply
	brcs	Cmd0B_Reply


	ldi	yh,high(CMDBuffer+16)		; Pointer to first Config Byte
	ldi	yl,low(CMDBuffer+16)		;

	ldi	zh,high(ConfigDef)
	ldi	zl,low(ConfigDef)
Cmd0BLoop:
	ld	Reg3,z+			; Get RefID
	tst	Reg3
	breq	Cmd0B_Reply

	movw	Reg1:Reg0,zh:zl		; Save Pointer

	ldi	zh,high(ConfigArray)
	ldi	zl,low(ConfigArray)
	add	zl,Reg3
	adc	zh,Zero
	ld	Reg3,y+
	st	z,Reg3

	movw	zh:zl,Reg1:Reg0		; Restore Pointer
	dec	Reg2
	brne	Cmd0BLoop

	rjmp	Cmd0B_Reply
	
Cmd0B_Old:
	lds	Reg2,CMDBuffer+16		; Get Max Output
	sts	MaximumOutput,Reg2		;

	clr	Reg0

	lds	Reg2,CMDBuffer+17		; Get TTW CCT Range
	sts	TTWCCTColorRange,Reg2		;

	bst	Reg2,0
	bld	Reg0,0

	lds	Reg1,CMDBuffer+7		; Get Nr. Aruments
	cpi	Reg1,11
	brcs	Cmd0B_SetCCT

	lds	Reg2,CMDBuffer+18		; Get TWD CCT Range
	sts	TWDCCTColorRange,Reg2

	bst	Reg2,0
	bld	Reg0,1
	bst	Reg2,1
	bld	Reg0,2

Cmd0B_SetCCT:
	sts	CCTmode,Reg0

Cmd0B_Reply:
	rcall	SendIZIReplyAndWait		; Send and wait for IZI-Reply to be transmitted
	call	WriteSettings
	call	SetDeviceModes
	call	CalculateMaxCurrent
	call	Init_PWMtimers

	rjmp	CommandFinished
Cmd0BEnd:

;* ------------------------------------------------------------------------
;*  0x0C MonitorRequest Command:
;* ------------------------------------------------------------------------
Cmd0C:
	cpi	Reg1,Command_MonitorRequest	; Monitor Request
	breq	Cmd0C_
	rjmp	Cmd0CEnd

Cmd0C_:
	ldi	Reg2,100			; Calculate Output 
	lds	Reg1,TempDeratingH		;
	lds	Reg0,PowerDerating		;
	cp	Reg1,FF			;
	cpc	Reg0,FF			;
	breq	Cmd0COut100			;
	mul	Reg1,Reg0			;
	mov	Reg2,R1			;
	mov	Reg1,R0			;
	ldi	Reg0,100			;
	call	Mul_8x16			;
Cmd0COut100:				;
	sts	M_Output,Reg2		;

	ldi	Reg0,ST_Ok			; Status Ok
	lds	Reg1,StatusCount		;
	tst	Reg1			;
	breq	Cmd0CStatus			;

	ldi	zh,high(StatusBuffer)
	ldi	zl,low(StatusBuffer)
	lds	Reg2,StatusIndex
	add	zl,Reg2
	adc	zh,Zero
	ld	Reg0,z

	inc	Reg2
	sts	StatusIndex,Reg2
	cp	Reg2,Reg1
	brcs	Cmd0CStatus
	sts	StatusIndex,Zero

Cmd0CStatus:
	sts	M_Status,Reg0	

	lds	Reg0,M_IntTemp
	lds	Reg1,M_MaxIntTemp
	cp	Reg0,Reg1
	brcc	SendMaxIntTemp
	mov	Reg0,Reg1
SendMaxIntTemp:
	sts	M_MaxIntTemp,Reg0

	lds	Reg0,M_LedTemp
	lds	Reg1,M_MaxLedTemp
	cp	Reg0,Reg1
	brcc	SendMaxLedTemp
	mov	Reg0,Reg1
SendMaxLedTemp:
	sts	M_MaxLedTemp,Reg0

	lds	Reg0,Key
	cpi	Reg0,0xAB
	brne	Cmd0C_Old
	lds	Reg0,Key+1
	cpi	Reg0,0xBA
	brne	Cmd0C_Old

	push	yh			; Set Argument bytes later
	push	yl			;
	adiw	yh:yl,1			;

	clr	Reg3			; Clear Counter

	ldi	zh,high(MonitorDef)
	ldi	zl,low(MonitorDef)
Cmd0CLoop:
	ld	Reg2,z+			; Get RefID
	tst	Reg2
	breq	Cmd0CLoopEnd

	movw	Reg1:Reg0,zh:zl		; Save Pointer

	ldi	zh,high(MonitorArray)
	ldi	zl,low(MonitorArray)
	add	zl,Reg2
	adc	zh,Zero
	ld	Reg2,z
	st	y+,Reg2
	inc	Reg3

	movw	zh:zl,Reg1:Reg0		; Restore Pointer
	rjmp	Cmd0CLoop

Cmd0CLoopEnd:
	lds	Reg0,ProcessorType		; Append ProcessorType to Monitor Definitions
	st	y+,Reg0			;
	inc	Reg3

	lds	Reg0,M_PowerUpCountL
	st	y+,Reg0
	inc	Reg3

	lds	Reg0,M_PowerUpCountH
	st	y+,Reg0
	inc	Reg3

	lds	Reg0,M_LastReset
	st	y+,Reg0
	inc	Reg3

	lds	Reg0,StatusByte		; Append Phantom Byte
	st	y+,Reg0			;
	sts	StatusByte,Zero		;
	inc	Reg3

	pop	yl			; Set Argument bytes
	pop	yh			;
	st	y,Reg3			;

	rjmp	ReplyCommandFinished

Cmd0C_Old:
	ldi	Reg0,15			; 15 Argument bytes (14+Phantom byte)
	st	y+,Reg0			;

	lds	Reg0,M_Vin			;
	st	y+,Reg0			;

	lds	Reg0,M_Status		;
	st	y+,Reg0			;

	lds	Reg0,M_ComQuality100		; Communication Quality
	st	y+,Reg0			;

	lds	Reg0,M_PowerDiv6		; Power
	st	y+,Reg0			;

	lds	Reg0,M_Output		;
	st	y+,Reg0			;

	lds	Reg0,M_IntTemp		;
	st	y+,Reg0			;

	lds	Reg0,M_LedTemp		;
	st	y+,Reg0			;

	lds	Reg0,M_MaxIntTemp
	st	y+,Reg0			;

	lds	Reg0,M_MaxLedTemp
	st	y+,Reg0			;

	lds	Reg0,M_PCBRevision		; Send PCB Revision
	st	y+,Reg0			;

	lds	Reg0,ProcessorType
	st	y+,Reg0			;

	lds	Reg0,M_PowerUpCountL
	st	y+,Reg0

	lds	Reg0,M_PowerUpCountH
	st	y+,Reg0

	lds	Reg0,M_LastReset
	st	y+,Reg0

	lds	Reg0,StatusByte		;
	st	y+,Reg0			;
	sts	StatusByte,Zero		;

	rjmp	ReplyCommandFinished
Cmd0CEnd:

;* ------------------------------------------------------------------------
;*  0x0F BaseAddressMode Request Command:
;* ------------------------------------------------------------------------
Cmd0F:
	cpi	Reg1,Command_RequestAddressMode	; Address & Mode Request
	breq	Cmd0F_
	rjmp	Cmd0FEnd

Cmd0F_:
	push	yh			; Set Argument bytes later
	push	yl			;
	adiw	yh:yl,1			;

	ldi	zh,high(DriverID3)
	ldi	zl,low(DriverID3)
	ldi	Reg1,4
	rcall	BufferCopy

	lds	Reg0,DMXaddressH
	andi	Reg0,~0x80			; Clear Device Programmed bit	
	st	y+,Reg0
	lds	Reg0,DMXaddressL
	st	y+,Reg0

	lds	Reg0,DeviceMode
	st	y+,Reg0

	lds	Reg0,DataFailMode
	st	y+,Reg0

	lds	Reg0,Key
	cpi	Reg0,0xAB
	brne	Cmd0F_Old
	lds	Reg0,Key+1
	cpi	Reg0,0xBA
	brne	Cmd0F_Old

	ldi	Reg2,8			; Init Counter

	ldi	zh,high(ConfigDef)
	ldi	zl,low(ConfigDef)
Cmd0FLoop:
	ld	Reg3,z+			; Get RefID
	tst	Reg3
	breq	Cmd0FLoopEnd

	movw	Reg1:Reg0,zh:zl		; Save Pointer

	ldi	zh,high(ConfigArray)
	ldi	zl,low(ConfigArray)
	add	zl,Reg3
	adc	zh,Zero
	ld	Reg3,z
	st	y+,Reg3
	inc	Reg2

	movw	zh:zl,Reg1:Reg0		; Restore Pointer
	rjmp	Cmd0FLoop

Cmd0FLoopEnd:
	pop	yl
	pop	yh
	st	y,Reg2			; Set Argument bytes

	rjmp	ReplyCommandFinished

Cmd0F_Old:
	lds	Reg0,MaximumOutput
	st	y+,Reg0

	lds	Reg0,CCTmode
	andi	Reg0,0x01
	st	y+,Reg0

	lds	Reg0,CCTmode
	lsr	Reg0
	andi	Reg0,0x03
	st	y+,Reg0

	pop	yl
	pop	yh

	ldi	Reg0,11			; 10 Argument bytes
	st	y,Reg0			;

	rjmp	ReplyCommandFinished
Cmd0FEnd:

;* ------------------------------------------------------------------------
;*  0x12 Factory Default Command:
;* ------------------------------------------------------------------------
Cmd12:
	cpi	Reg1,Command_FactoryDefault	; Factory Default
	brne	Cmd12End

	rcall	SendIZIReplyAndWait		; Send and wait for IZI-Reply to be transmitted
	call	DefaultSettings
	call	DefaultLogging
	call	SetDeviceModes
	call	CalculateMaxCurrent
	call	Init_PWMTimers
	call	Clear_Text

	rjmp	CommandFinished
Cmd12End:

;* ------------------------------------------------------------------------
;*  0x13 WriteText Command:
;* ------------------------------------------------------------------------
Cmd13:
	cpi	Reg1,Command_WriteText		; Write Text
	brne	Cmd13End

	rcall	SendIZIReplyAndWait		; Send and wait for IZI-Reply to be transmitted
	call	Write_Text

	rjmp	CommandFinished
Cmd13End:

;* ------------------------------------------------------------------------
;*  0x14 Request Text Command:
;* ------------------------------------------------------------------------
Cmd14:
	cpi	Reg1,Command_RequestText	; Request Text
	brne	Cmd14End

	ldi	Reg1,16			; 16 argument bytes
	st	y+,Reg1			;

	ser	Reg2			; Init Checksum

	ldi	zh,high(EEPROM_Text)		; Load start EEPROM Address
	ldi	zl,low(EEPROM_Text)		;

ReadTextLoop:
	ld	Reg0,z+			; Get data
	st	y+,Reg0			; Store data
	sub	Reg2,Reg0			; Subtract from Checksum
	dec	Reg1
	brne	ReadTextLoop

	ld	Reg0,z+			; Read Checksum
	cp	Reg2,Reg0			; Compare checksum
	breq	Cmd14Reply

	ldi	Reg0,1
	sts	ReplyBuffer+7,Reg0
	ldi	Reg0,nOk
	sts	ReplyBuffer+8,Reg0
Cmd14Reply:
	rjmp	ReplyCommandFinished
Cmd14End:

;* ------------------------------------------------------------------------
;*  0x83 Read Production Data Command:
;* ------------------------------------------------------------------------
Cmd83:
	cpi	Reg1,Command_ReadProductionData	; Read Production Data
	brne	Cmd83End

	ldi	zh,high(EEPROM_ProductionData)	; Load start EEPROM Address
	ldi	zl,low(EEPROM_ProductionData)	;

	ldi	Reg1,16			; Get 16 Bytes
	st	y+,Reg1			; Store data

ReadPDataLoop:
	ld	Reg0,z+			; Get data
	st	y+,Reg0			; Store data
	dec	Reg1
	brne	ReadPDataLoop

	rjmp	ReplyCommandFinished
Cmd83End:

;* ------------------------------------------------------------------------
;*  0x85 Read Extern Production Data Command:
;* ------------------------------------------------------------------------
Cmd85:
	cpi	Reg1,Command_ReadExternProductionData; Read Extern Production Data
	brne	Cmd85End

	ldi	zh,high(ExternProdData)		; Load start Address
	ldi	zl,low(ExternProdData)		;

	ldi	Reg1,16			; Get 16 Bytes
	st	y+,Reg1			; Store data

ReadEPDataLoop:
	ld	Reg0,z+			; Get data
	st	y+,Reg0			; Store data
	dec	Reg1
	brne	ReadEPDataLoop

	rjmp	ReplyCommandFinished
Cmd85End:

;* ------------------------------------------------------------------------
;*  0x86 Update Emitter Command:
;* ------------------------------------------------------------------------
Cmd86:
	cpi	Reg1,Command_UpdateEmitter	; Update Emitter
	brne	Cmd86End

	ldi	Reg0,UpdateEmitter_Timeout
	sts	UpdateEmitterTimeout,Reg0

	rjmp	ReplyCommandFinished
Cmd86End:

;* ------------------------------------------------------------------------
;*  0x87 Send Emitter Data Command:
;* ------------------------------------------------------------------------
Cmd87:
	cpi	Reg1,Command_SendEmitterData	; Send Emitter Data
	brne	Cmd87End

	lds	Reg1,UpdateEmitterTimeout
	tst	Reg1
	breq	Cmd87Error

	ldi	Reg1,UpdateEmitter_Timeout
	sts	UpdateEmitterTimeout,Reg1

	ldi	yl,low(EmitterType)		; Pointer to Data
	ldi	yh,high(EmitterType)		;
	ld	Reg1,z+
	add	yl,Reg1
	adc	yh,Reg0

	cp	Reg1,Zero
	cpc	Reg0,Zero
	brne	Cmd87_

	lds	Reg0,CMDBuffer+10
	lds	Reg1,EmitterType
	cp	Reg0,Reg1
	lds	Reg0,CMDBuffer+11
	lds	Reg1,EmitterRevision
	cpc	Reg0,Reg1
	breq	Cmd87_

	ldi	Reg0,WrongType		;
	sts	ReplyBuffer+8,Reg0

	sts	UpdateEmitterTimeout,Zero

	rjmp	ReplyCommandFinished

Cmd87_:
	lds	Reg1,CMDBuffer+7		; Get Number of Bytes
	subi	Reg1,2			; Address Bytes already read
Cmd87loop:
	ld	Reg0,z+
	st	y+,Reg0
	dec	Reg1
	brne	Cmd87loop

	rjmp	ReplyCommandFinished

Cmd87Error:
	ldi	Reg0,nOk
	sts	ReplyBuffer+8,Reg0
	rjmp	ReplyCommandFinished

Cmd87End:

;* ------------------------------------------------------------------------
;*  0x88 Write Emitter Table Command:
;* ------------------------------------------------------------------------
Cmd88:
	cpi	Reg1,Command_WriteEmitterTable	; Write Emitter Table
	breq	Cmd88_
	rjmp	Cmd88End

Cmd88_:
	lds	Reg1,UpdateEmitterTimeout
	tst	Reg1
	breq	Cmd88Error

	sts	UpdateEmitterTimeout,Zero

	sts	UNIOnrBytesH,Reg0		; Store Nr. Bytes incl. CRC
	mov	Reg1,Reg0			;
	ld	Reg0,z+			;
	sts	UNIOnrBytesL,Reg0		;
	sbiw	Reg1:Reg0,2			; Subtract CRC Bytes

	ldi	Reg2,high(EmitterEEPROM_Parameters)
	mov	Reg3,Reg2
	ldi	Reg2,low(EmitterEEPROM_Parameters)
	add	Reg2,Reg0
	adc	Reg3,Reg1

	call	EmitterTableCRC
	tst	Reg0
	breq	Cmd88__

Cmd88Error:
	ldi	Reg0,nOk
	sts	ReplyBuffer+8,Reg0
	rjmp	ReplyCommandFinished

Cmd88__:
	rcall	SendIZIReplyAndWait		; Send and wait for IZI-Reply to be transmitted

	cli				; Clear Global Interrupt

	lds	Reg0,USARTD0_CTRLA		; Stop All Low-Level Interrupts
	sts	USARTD0_CTRLA,Zero		;
	push	Reg0			;
	lds	Reg0,ADCA_CH0_INTCTRL		;
	sts	ADCA_CH0_INTCTRL,Zero		;
	push	Reg0			;

	lds	Reg0,TCE0_PER		; Save TimerE0 PER
	lds	Reg1,TCE0_PER+1		;
	push	Reg0			;
	push	Reg1			;

	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortCLR_EE_IO,Reg1		;
	sts	PortDIRSET_EE_IO,Reg1		;

	ldi	Reg0,10			; Pre Standby Pulse 10us
	call	Wait1us			;

	call	InitUNIO

	ldi	Reg1,high(EmitterEEPROM_Parameters)	; Set UNIO Start Address
	ldi	Reg0,low(EmitterEEPROM_Parameters)	; 
	sts	UNIOaddressH,Reg1		;
	sts	UNIOaddressL,Reg0		;

	ldi	zh,high(EmitterType)		; Set Source Pointer (RAM)
	ldi	zl,low(EmitterType)		;

	sei
	call	UNIO_Write
	cli				; Clear Global Interrupt

	sts	TCE0_CNT,Zero		; Reset TimerE0 Counter  
	sts	TCE0_CNT+1,Zero		; 	

	pop	Reg1			; Restore TimerE0 PER
	pop	Reg0			;	
	sts	TCE0_PER,Reg0		;	
	sts	TCE0_PER+1,Reg1		;

	pop	Reg0			; Restore Interrupts
	sts	ADCA_CH0_INTCTRL,Reg0		;
	pop	Reg0			;
	sts	USARTD0_CTRLA,Reg0		;

	lds	Reg0,PMIC_CTRL		; Enable Low&Mid&high Level Interrupts
	ori	Reg0,PMIC_LOLVLEN_bm|PMIC_MEDLVLEN_bm|PMIC_HILVLEN_bm;
	sts	PMIC_CTRL,Reg0		;

	sei				; Enable Interrupts
Cmd88End:

;* ------------------------------------------------------------------------
;*  End of IZI-Command Switch:
;* ------------------------------------------------------------------------
	ldi	Reg0,UnknownCommand
	sts	ReplyBuffer+8,Reg0

ReplyCommandFinished:
	rcall	SendIZIReply

CommandNotValid:
CommandFinished:
	cbr	F_IZICommand,(1<<IZICommand)	; Clear flag: IZICommand

End_CommandHandler:

;* ------------------------------------------------------------------------
;*  Timer IRQ Handler:
;* ------------------------------------------------------------------------
	sbrs	F_TimerIRQ,TimerIRQ
	rjmp	END_TimerIRQ

	cbr	F_TimerIRQ,(1<<TimerIRQ)
Do_TimerIRQ:

;* ------------------------------------------------------------------------
;*  240 MiliSecond Counter:
;* ------------------------------------------------------------------------

	lds	Reg0,SecondCount
	dec	Reg0
	sts	SecondCount,Reg0
	breq	ResetSecondCount
	rjmp	End_SecondCount

ResetSecondCount:
	ldi	Reg0,24
	sts	SecondCount,Reg0

;* ------------------------------------------------------------------------
;* Power Calculator:
;* ------------------------------------------------------------------------

CalcPowerCh1:
	clr	Reg8			; Set Reg8 to 1
	inc	Reg8			;

	ldi	Reg2,high(DFactor)
	ldi	Reg1,low(DFactor)
	lds	Reg0,Ch1_DACH
	call	Mul_8x16

	ldi	yh,high(EfactorLF)
	ldi	yl,low(EfactorLF)

	sbrc	F_EnableLF1,EnableLF1
	rjmp	CalcPowerCh1_

	ldi	yh,high(EfactorMF)
	ldi	yl,low(EfactorMF)

	sbrc	F_EnableMF1,EnableMF1
	rjmp	CalcPowerCh1_

	ldi	yh,high(EfactorHF)
	ldi	yl,low(EfactorHF)

CalcPowerCh1_:
	sub	Reg0,yl
	sbc	Reg1,yh
	sbc	Reg2,Zero
	sbrs	Reg0,7			; Round up
	rjmp	CalcPowerCh1__		;
	add	Reg1,Reg8			;
	adc	Reg2,Zero			;
CalcPowerCh1__:				;

	lds	Reg5,ADC_Vch1H
	lds	Reg4,ADC_Vch1L
	mov	Reg3,Reg2
	mov	Reg2,Reg1
	call	Mul_16x16			; Reg2:1= Calculated Power *6 *256

	ldi	zh,high(Efficiency_Table*2)
	ldi	zl,low(Efficiency_Table*2)
	call	Interpolate

	mov	Reg6,Reg1
	mov	Reg7,Reg2

CalcPowerCh2:
	ldi	Reg2,high(DFactor)
	ldi	Reg1,low(DFactor)
	lds	Reg0,Ch2_DACH
	call	Mul_8x16

	ldi	yh,high(EfactorLF)
	ldi	yl,low(EfactorLF)

	sbrc	F_EnableLF2,EnableLF2
	rjmp	CalcPowerCh2_

	ldi	yh,high(EfactorMF)
	ldi	yl,low(EfactorMF)

	sbrc	F_EnableMF2,EnableMF2
	rjmp	CalcPowerCh2_

	ldi	yh,high(EfactorHF)
	ldi	yl,low(EfactorHF)

CalcPowerCh2_:
	sub	Reg0,yl
	sbc	Reg1,yh
	sbc	Reg2,Zero
	sbrs	Reg0,7			; Round up
	rjmp	CalcPowerCh2__		;
	add	Reg1,Reg8			;
	adc	Reg2,Zero			;
CalcPowerCh2__:				;

	lds	Reg5,ADC_Vch2H
	lds	Reg4,ADC_Vch2L
	mov	Reg3,Reg2
	mov	Reg2,Reg1
	call	Mul_16x16			; Reg2:1= Calculated Power *6 *256

	ldi	zh,high(Efficiency_Table*2)
	ldi	zl,low(Efficiency_Table*2)
	call	Interpolate

	add	Reg6,Reg1
	adc	Reg7,Reg2
	brcc	CalcPowerCh3
	rjmp	CalcPowerOver

CalcPowerCh3:
	ldi	Reg2,high(DFactor)
	ldi	Reg1,low(DFactor)
	lds	Reg0,Ch3_DACH
	call	Mul_8x16

	ldi	yh,high(EfactorLF)
	ldi	yl,low(EfactorLF)

	sbrc	F_EnableLF3,EnableLF3
	rjmp	CalcPowerCh3_

	ldi	yh,high(EfactorMF)
	ldi	yl,low(EfactorMF)

	sbrc	F_EnableMF3,EnableMF3
	rjmp	CalcPowerCh3_

	ldi	yh,high(EfactorHF)
	ldi	yl,low(EfactorHF)

CalcPowerCh3_:
	sub	Reg0,yl
	sbc	Reg1,yh
	sbc	Reg2,Zero
	sbrs	Reg0,7			; Round up
	rjmp	CalcPowerCh3__		;
	add	Reg1,Reg8			;
	adc	Reg2,Zero			;
CalcPowerCh3__:				;

	lds	Reg5,ADC_Vch3H
	lds	Reg4,ADC_Vch3L
	mov	Reg3,Reg2
	mov	Reg2,Reg1
	call	Mul_16x16			; Reg2:1= Calculated Power *6 *256

	ldi	zh,high(Efficiency_Table*2)
	ldi	zl,low(Efficiency_Table*2)
	call	Interpolate

	add	Reg6,Reg1
	adc	Reg7,Reg2
	brcs	CalcPowerOver

CalcPowerCh4:
	ldi	Reg2,high(DFactor)
	ldi	Reg1,low(DFactor)
	lds	Reg0,Ch4_DACH
	call	Mul_8x16

	ldi	yh,high(EfactorLF)
	ldi	yl,low(EfactorLF)

	sbrc	F_EnableLF4,EnableLF4
	rjmp	CalcPowerCh4_

	ldi	yh,high(EfactorMF)
	ldi	yl,low(EfactorMF)

	sbrc	F_EnableMF4,EnableMF4
	rjmp	CalcPowerCh4_

	ldi	yh,high(EfactorHF)
	ldi	yl,low(EfactorHF)

CalcPowerCh4_:
	sub	Reg0,yl
	sbc	Reg1,yh
	sbc	Reg2,Zero
	sbrs	Reg0,7			; Round up
	rjmp	CalcPowerCh4__		;
	add	Reg1,Reg8			;
	adc	Reg2,Zero			;
CalcPowerCh4__:				;

	lds	Reg5,ADC_Vch4H
	lds	Reg4,ADC_Vch4L
	mov	Reg3,Reg2
	mov	Reg2,Reg1
	call	Mul_16x16			; Reg2:1= Calculated Power *6 *256

	ldi	zh,high(Efficiency_Table*2)
	ldi	zl,low(Efficiency_Table*2)
	call	Interpolate

	add	Reg6,Reg1
	adc	Reg7,Reg2
	brcs	CalcPowerOver

	ldi	Reg0,low(IdlePower)		; Add IdlePower
	ldi	Reg1,high(IdlePower)		;
	add	Reg0,Reg6
	adc	Reg1,Reg7
	brcs	CalcPowerOver

	sbrc	Reg0,7			; Round
	inc	Reg1			;
	
	sts	M_PowerDiv6,Reg1		; Total power x6
	rjmp	End_PowerCalc

CalcPowerOver:
	sts	M_PowerDiv6,FF	
End_PowerCalc:
	
;* ------------------------------------------------------------------------
;*  One Minute Counter:
;* ------------------------------------------------------------------------

	lds	Reg0,MinuteCount
	dec	Reg0
	sts	MinuteCount,Reg0
	breq	ResetMinuteCount
	rjmp	End_SecondCount

ResetMinuteCount:
	ldi	Reg0,60
	sts	MinuteCount,Reg0

;* ------------------------------------------------------------------------

	lds	Reg0,M_MaxIntTemp
	lds	Reg1,M_IntTemp
	lds	Reg2,M_MaxLedTemp
	lds	Reg3,M_LedTemp

	cp	Reg0,Reg1
	brcs	WriteMaxTemps
	cp	Reg2,Reg3
	brcs	WriteMaxTemps	
			
	rjmp	End_WriteMaxTemps

WriteMaxTemps:
	cp	Reg0,Reg1
	brcc	NoIntMax
	sts	M_MaxIntTemp,Reg1
NoIntMax:

	cp	Reg2,Reg3
	brcc	NoLedMax
	sts	M_MaxLedTemp,Reg3
NoLedMax:

	call	WriteLogging
End_WriteMaxTemps:

;* ------------------------------------------------------------------------
;*  15 Minute Counter:
;* ------------------------------------------------------------------------

	lds	Reg0,QuarterCount
	dec	Reg0
	sts	QuarterCount,Reg0
	breq	ResetQuarterCount
	rjmp	End_SecondCount

ResetQuarterCount:
	ldi	Reg0,15
	sts	QuarterCount,Reg0
	
	lds	Reg2,PowerUp2		; Increment Power-Up Timer
	lds	Reg1,PowerUp1		;
	lds	Reg0,PowerUp0		;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	PowerUp2,Reg2		;
	sts	PowerUp1,Reg1		;
	sts	PowerUp0,Reg0		;

	lds	Reg0,M_PowerDiv6
	tst	Reg0
	breq	OutputOff

	lds	Reg2,LedOn2			; Increment LED-On Timer
	lds	Reg1,LedOn1			;
	lds	Reg0,LedOn0			;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	LedOn2,Reg2			;
	sts	LedOn1,Reg1			;
	sts	LedOn0,Reg0			;
OutputOff:

	lds	Reg0,M_LedTemp		;
	cpi	Reg0,90
	brcc	Led90degC
	cpi	Reg0,80
	brcc	Led80degC	
	cpi	Reg0,70
	brcs	End_LedTemp	

Led70degC:
	lds	Reg2,LedTemp702		; Increment 70degC Timer
	lds	Reg1,LedTemp701		;
	lds	Reg0,LedTemp700		;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	LedTemp702,Reg2		;
	sts	LedTemp701,Reg1		;
	sts	LedTemp700,Reg0		;

	rjmp	End_LedTemp	

Led80degC:
	lds	Reg2,LedTemp802		; Increment 80degC Timer
	lds	Reg1,LedTemp801		;
	lds	Reg0,LedTemp800		;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	LedTemp802,Reg2		;
	sts	LedTemp801,Reg1		;
	sts	LedTemp800,Reg0		;

	rjmp	End_LedTemp	

Led90degC:
	lds	Reg2,LedTemp902		; Increment 90degC Timer
	lds	Reg1,LedTemp901		;
	lds	Reg0,LedTemp900		;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	LedTemp902,Reg2		;
	sts	LedTemp901,Reg1		;
	sts	LedTemp900,Reg0		;

End_LedTemp:

	lds	Reg0,M_IntTemp		;
	cpi	Reg0,100
	brcc	Pcb100degC
	cpi	Reg0,90
	brcc	Pcb90degC
	cpi	Reg0,80
	brcc	Pcb80degC	
	cpi	Reg0,70
	brcs	End_PcbTemp	

Pcb70degC:
	lds	Reg2,PcbTemp702		; Increment 70degC Timer
	lds	Reg1,PcbTemp701		;
	lds	Reg0,PcbTemp700		;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	PcbTemp702,Reg2		;
	sts	PcbTemp701,Reg1		;
	sts	PcbTemp700,Reg0		;

	rjmp	End_PcbTemp	

Pcb80degC:
	lds	Reg2,PcbTemp802		; Increment 80degC Timer
	lds	Reg1,PcbTemp801		;
	lds	Reg0,PcbTemp800		;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	PcbTemp802,Reg2		;
	sts	PcbTemp801,Reg1		;
	sts	PcbTemp800,Reg0		;

	rjmp	End_PcbTemp	

Pcb90degC:
	lds	Reg2,PcbTemp902		; Increment 90degC Timer
	lds	Reg1,PcbTemp901		;
	lds	Reg0,PcbTemp900		;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	PcbTemp902,Reg2		;
	sts	PcbTemp901,Reg1		;
	sts	PcbTemp900,Reg0		;

	rjmp	End_PcbTemp	

Pcb100degC:
	lds	Reg2,PcbTemp1002		; Increment 100degC Timer
	lds	Reg1,PcbTemp1001		;
	lds	Reg0,PcbTemp1000		;
	adiw	Reg1:Reg0,1			;
	adc	Reg2,Zero			;
	sts	PcbTemp1002,Reg2		;
	sts	PcbTemp1001,Reg1		;
	sts	PcbTemp1000,Reg0		;
End_PcbTemp:

	lds	Reg1,WriteCountH		; Write Log
	lds	Reg0,WriteCountL		;
	adiw	Reg1:Reg0,1			;
	sts	WriteCountH,Reg1		;
	sts	WriteCountL,Reg0		;
	brne	WriteLogPage		;	
					;
	lds	Reg0,EEPROM_LogIndex		;
	inc	Reg0			;
	cpi	Reg0,24			; Max 24 pages
	brne	WriteLogIndex		;
	clr	Reg0			;
WriteLogIndex:				;
	call	Write_LogIndex		;
					;
WriteLogPage:				;
	lds	Reg0,EEPROM_LogIndex		;
	call	Write_LogPage		;

End_SecondCount:

;* ------------------------------------------------------------------------
;*  Channel Output Handling @100Hz:
;* ------------------------------------------------------------------------


#ifdef TestPin
	ldi	Reg0,(1<<Pin_Switch)		; TEMP!!!
	sts	PortTGL_Switch,Reg0		;
#endif

;	rcall	CalculateModes		; After the Control Timeout below (V3.20)

	clr	Reg0

	lds	Reg1,Ch1_DmxH
	cpse	Reg1,Zero
	sbr	Reg0,(1<<0)

	lds	Reg2,NrOutputs
	cpi	Reg2,1
	breq	CheckSource_

	lds	Reg1,Ch2_DmxH
	cpse	Reg1,Zero
	sbr	Reg0,(1<<1)

	lds	Reg2,NrOutputs
	cpi	Reg2,2
	breq	CheckSource_

	lds	Reg1,Ch3_DmxH
	cpse	Reg1,Zero
	sbr	Reg0,(1<<2)

	lds	Reg2,NrOutputs
	cpi	Reg2,3
	breq	CheckSource_

	lds	Reg1,Ch4_DmxH
	cpse	Reg1,Zero
	sbr	Reg0,(1<<3)

CheckSource_:
	ldi	Reg1,0x30				; Source TestMode
	sbrc	F_TestMode,TestMode			;
	rjmp	CheckSource				;

	clr	Reg1				; Source DataFail
	sbrc	F_DataFail,DataFail			;
	rjmp	CheckSource				;

	ldi	Reg1,0x20				; Source IZIlink

CheckSource:
	lds	Reg2,StatusByte			;

	mov	Reg4,Reg2				; Compare Source
	andi	Reg2,0x30				;
	cp	Reg1,Reg2				;
	mov	Reg2,Reg4
	breq	SetStatus				;

	andi	Reg2,~0x3F				; Clear channel bits
	or	Reg2,Reg1				; And set new Source

SetStatus:
	or	Reg2,Reg0				; Add Channel bits
	sts	StatusByte,Reg2			;

;* ------------------------------------------------------------------------
;*  Control Timeout (every 10ms since V3.20):
;* ------------------------------------------------------------------------

	lds	Reg0,ControlTimeout
	tst	Reg0
	brne	Do_ControlTimeout
	rjmp	End_ControlTimeout

Do_ControlTimeout:
	lds	Reg1,ControlMode
	cp	Reg1,FF
	brne	DoControlTimeout

	lds	Reg2,ControlChannel
	lds	Reg1,ControlChannel_

	sub	Reg1,Reg2
	brcs	ControlTimeout_

	cpi	Reg1,2
	brcs	DoControlTimeout

	sts	ControlChannel_,Reg2
	ldi	Reg0,Control_Timeout
	sts	ControlTimeout,Reg0

	rjmp	End_ControlTimeout

ControlTimeout_:
	com	Reg1
	cpi	Reg1,1
	brcs	DoControlTimeout

	sts	ControlChannel_,Reg2
	ldi	Reg0,Control_Timeout
	sts	ControlTimeout,Reg0

	rjmp	End_ControlTimeout

DoControlTimeout:
	dec	Reg0
	sts	ControlTimeout,Reg0
	brne	End_ControlTimeout

	lds	Reg0,ControlMode_
	lds	Reg1,ControlMode
	sts	ControlMode,Reg0

	cp	Reg0,Reg1
	breq	End_ControlTimeout

	sts	SwitchReset,FF		; Reset the input filters after CalculateModes,
					; when ChX_Dmx hold the NEW mode's inputs (V3.21)

	ldi	Reg1,10			; Increase Filterspeed every 100ms
	ldi	Reg0,40			; Count 40 -> 0
	sts	SwitchFilter1,Reg1
	sts	SwitchFilter0,Reg0

End_ControlTimeout:

;* ------------------------------------------------------------------------
;*  Dynamic Mode Switch Filter (V3.20):
;* ------------------------------------------------------------------------

	clr	Reg2

	lds	Reg0,SwitchFilter0
	tst	Reg0
	breq	Set_Filterspeed

	lds	Reg1,SwitchFilter1
	dec	Reg1
	sts	SwitchFilter1,Reg1
	brne	Calculate_Filterspeed

	ldi	Reg1,10
	sts	SwitchFilter1,Reg1

	dec	Reg0
	sts	SwitchFilter0,Reg0
	brne	Calculate_Filterspeed

	sts	SwitchFilter1,Zero

Calculate_Filterspeed:
	ldi	Reg2,5			; Filter speed
	cpi	Reg0,16
	brcc	Set_Filterspeed

	mov	Reg2,Reg0
	lsr	Reg2
	lsr	Reg2
	inc	Reg2

Set_Filterspeed:
	sts	Filterspeed,Reg2

End_SwitchTimeout:
	rcall	CalculateModes
	call	SwitchResetFilters		; First tick of a mode switch: input filters to the new inputs (V3.21)
	call	CalculateDIM
	call	ApplySensBeforeFade		; DAC targets, then the sensitivity before the crossfade (V3.25, V3.26)
	call	CalculateFade		; Light crossfade at a Dynamic mode switch, DAC sources (V3.20, V3.27)
	call	CalculateAdjustments
	call	CalculatePWM

;* ------------------------------------------------------------------------
;*  50Hz:
;* ------------------------------------------------------------------------

	lds	Reg0,Count50Hz
	inc	Reg0
	sts	Count50Hz,Reg0

	sbrs	Reg0,0
	rjmp	END_TimerIRQ

;* ------------------------------------------------------------------------
;*  Timer Synchronisation:
;* ------------------------------------------------------------------------

	sbrs	F_Parallel,Parallel
	rjmp	End_TimerSynchronisation

	lds	Reg2,TCD0_CNT
	lds	Reg3,TCD0_CNT+1
	lds	Reg0,TCC1_CNT
	lds	Reg1,TCC1_CNT+1

	sub	Reg0,Reg2
	sbc	Reg1,Reg3

	sbrs	Reg1,7			;
	rjmp	Sync1			;

	com	Reg0
	com	Reg1
	adiw	Reg1:Reg0,1
	
Sync1:
	cpi	Reg0,30+(4*4)		; Adjust for >250ns + Difference due to counter read= 4 Cycles
	cpc	Reg1,Zero			;
	brcs	Sync1_Ok			;

	sts	TCD0_CTRLA,Zero		; Stop Timers
	sts	TCC1_CTRLA,Zero		;

	ldi	Reg0,2*4			; Reset Timer Counter Registers 
	sts	TCD0_CNT,Zero		;
	sts	TCD0_CNT+1,Zero		; 
	sts	TCC1_CNT,Reg0		;
	sts	TCC1_CNT+1,Zero		; 

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Restart Timers
	sts	TCD0_CTRLA,Reg0		;
	sts	TCC1_CTRLA,Reg0		;
Sync1_Ok:

	lds	Reg2,NrOutputs
	cpi	Reg2,2
	brcs	End_TimerSynchronisation

	lds	Reg0,TCD1_CNT
	lds	Reg1,TCD1_CNT+1
	lds	Reg2,TCC0_CNT
	lds	Reg3,TCC0_CNT+1

	sub	Reg0,Reg2
	sbc	Reg1,Reg3

	sbrs	Reg1,7			;
	rjmp	Sync2			;

	com	Reg0
	com	Reg1
	adiw	Reg1:Reg0,1	

Sync2:
	cpi	Reg0,30+(4*4)		; Adjust for >250ns + Difference due to counter read= 4 Cycles
	cpc	Reg1,Zero			;
	brcs	Sync2_Ok			;

	sts	TCD1_CTRLA,Zero		; Stop Timers
	sts	TCC0_CTRLA,Zero		;

	ldi	Reg0,2*4			; Reset Timer Counter Registers 
	sts	TCD1_CNT,Zero		;
	sts	TCD1_CNT+1,Zero		; 
	sts	TCC0_CNT,Reg0		;
	sts	TCC0_CNT+1,Zero		; 

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Restart Timers
	sts	TCD1_CTRLA,Reg0		;
	sts	TCC0_CTRLA,Reg0		;
Sync2_Ok:

End_TimerSynchronisation:

;* ------------------------------------------------------------------------
;*  Vin Calculator:
;* ------------------------------------------------------------------------

	lds	Reg2,ADC_VinH
	lds	Reg1,ADC_VinL
	ldi	Reg0,Ffactor
	call	Mul_8x16
	lsr	Reg2
	ror	Reg1
	lsr	Reg2
	ror	Reg1
	sts	VinH,Reg2
	sts	VinL,Reg1

	sts	M_Vin,Reg2

;* ------------------------------------------------------------------------
;*  Brownout/OverVoltage handler:
;* ------------------------------------------------------------------------

	sbrs	F_ADCok,ADCok
	rjmp	End_BrownOut

	lds	Reg0,VinH

	ldi	Reg1,VBrownOut
	sbrc	F_BrownOut,BrownOut
	subi	Reg1,(256-VBrownOutHyst)

	cp	Reg0,Reg1
	in	Reg1,CPU_SREG		;
	bst	Reg1,CPU_C_bp		;
	bld	F_BrownOut,BrownOut		;

	ldi	Reg1,VOverVoltage-1
	sbrc	F_OverVoltage,OverVoltage
	subi	Reg1,VOverVoltageHyst

	cp	Reg1,Reg0
	in	Reg1,CPU_SREG		;
	bst	Reg1,CPU_C_bp		;
	bld	F_OverVoltage,OverVoltage	;
End_BrownOut:

;* ------------------------------------------------------------------------
;*  Measure Forward Voltages:
;* ------------------------------------------------------------------------

	lds	Reg0,ADC_Vch1RawH
	cpi	Reg0,4
	brcs	VfCh1low

	ldi	zh,high(Ch1_PWM_Table)
	ldi	zl,low(Ch1_PWM_Table)

	ld	Reg1,z+			; Get PER
	ld	Reg2,z+			;
	ldi	Reg0,Ffactor
	call	Mul_8x16

	adiw	zh:zl,2			; Pointer to LF PWM
	sbrs	F_EnableLF1,EnableLF1
	adiw	zh:zl,2			; Pointer to MF PWM
	sbrs	F_EnableMF1,EnableMF1
	adiw	zh:zl,2			; Pointer to HF PWM

	ld	Reg3,z+			; Get PWM
	ld	Reg4,z+			;
	clr	Reg5
	call	Div_24_24

	lds	Reg3,ADC_Vch1RawH
	lds	Reg2,ADC_Vch1RawL
	mov	Reg5,Reg1
	mov	Reg4,Reg0
	call	Mul_16x16

	lsr	Reg2
	ror	Reg1
	lsr	Reg2
	ror	Reg1
	mov	zh,Reg2
	mov	zl,Reg1
	lds	Reg1,State_Vf1h
	lds	Reg0,State_Vf1l
	ldi	Reg2,6
	call	Filter_LP
	sts	State_Vf1h,Reg1		; Reg1:0= Vf_Ch1 * 2^16
	sts	State_Vf1l,Reg0		;
VfCh1low:

	lds	Reg0,ADC_Vch2RawH
	cpi	Reg0,4
	brcs	VfCh2low

	ldi	zh,high(Ch2_PWM_Table)
	ldi	zl,low(Ch2_PWM_Table)

	ld	Reg1,z+
	ld	Reg2,z+
	ldi	Reg0,Ffactor
	call	Mul_8x16

	adiw	zh:zl,2
	sbrs	F_EnableLF2,EnableLF2
	adiw	zh:zl,2
	sbrs	F_EnableMF2,EnableMF2
	adiw	zh:zl,2

	ld	Reg3,z+
	ld	Reg4,z+
	clr	Reg5
	call	Div_24_24

	mov	Reg5,Reg1
	mov	Reg4,Reg0
	lds	Reg3,ADC_Vch2RawH
	lds	Reg2,ADC_Vch2RawL
	call	Mul_16x16

	lsr	Reg2
	ror	Reg1
	lsr	Reg2
	ror	Reg1
	mov	zh,Reg2
	mov	zl,Reg1
	lds	Reg1,State_Vf2h
	lds	Reg0,State_Vf2l
	ldi	Reg2,6
	call	Filter_LP
	sts	State_Vf2h,Reg1
	sts	State_Vf2l,Reg0
VfCh2low:

	lds	Reg0,ADC_Vch3RawH
	cpi	Reg0,4
	brcs	VfCh3low

	ldi	zh,high(Ch3_PWM_Table)
	ldi	zl,low(Ch3_PWM_Table)

	ld	Reg1,z+
	ld	Reg2,z+
	ldi	Reg0,Ffactor
	call	Mul_8x16

	adiw	zh:zl,2
	sbrs	F_EnableLF3,EnableLF3
	adiw	zh:zl,2
	sbrs	F_EnableMF3,EnableMF3
	adiw	zh:zl,2

	ld	Reg3,z+
	ld	Reg4,z+
	clr	Reg5
	call	Div_24_24

	mov	Reg5,Reg1
	mov	Reg4,Reg0
	lds	Reg3,ADC_Vch3RawH
	lds	Reg2,ADC_Vch3RawL
	call	Mul_16x16

	lsr	Reg2
	ror	Reg1
	lsr	Reg2
	ror	Reg1
	mov	zh,Reg2
	mov	zl,Reg1
	lds	Reg1,State_Vf3h
	lds	Reg0,State_Vf3l
	ldi	Reg2,6
	call	Filter_LP
	sts	State_Vf3h,Reg1
	sts	State_Vf3l,Reg0
VfCh3low:

	lds	Reg0,ADC_Vch4RawH
	cpi	Reg0,5
	brcs	VfCh4low

	ldi	zh,high(Ch4_PWM_Table)
	ldi	zl,low(Ch4_PWM_Table)

	ld	Reg1,z+
	ld	Reg2,z+
	ldi	Reg0,Ffactor
	call	Mul_8x16

	adiw	zh:zl,2
	sbrs	F_EnableLF4,EnableLF4
	adiw	zh:zl,2
	sbrs	F_EnableMF4,EnableMF4
	adiw	zh:zl,2

	ld	Reg3,z+
	ld	Reg4,z+
	clr	Reg5
	call	Div_24_24

	mov	Reg5,Reg1
	mov	Reg4,Reg0
	lds	Reg3,ADC_Vch4RawH
	lds	Reg2,ADC_Vch4RawL
	call	Mul_16x16

	lsr	Reg2
	ror	Reg1
	lsr	Reg2
	ror	Reg1
	mov	zh,Reg2
	mov	zl,Reg1
	lds	Reg1,State_Vf4h
	lds	Reg0,State_Vf4l
	ldi	Reg2,6
	call	Filter_LP
	sts	State_Vf4h,Reg1
	sts	State_Vf4l,Reg0
VfCh4low:

;* ------------------------------------------------------------------------
;*  Master Off Counter:
;* ------------------------------------------------------------------------

	lds	Reg0,MasterChannel
	tst	Reg0
	brne	MasterZero

	lds	Reg0,MasterCounter
	inc	Reg0
	breq	End_MasterCounter
	sts	MasterCounter,Reg0

	rjmp	End_MasterCounter

MasterZero:
	sts	MasterCounter,Zero
End_MasterCounter:

;* ------------------------------------------------------------------------
;*  PC Control Timeout:
;* ------------------------------------------------------------------------

	lds	Reg1,PCcontrolTimeout1
	lds	Reg0,PCcontrolTimeout0

	cp	Reg0,Zero
	cpc	Reg1,Zero
	breq	END_PCcontrolTimeout

	sbiw	Reg1:Reg0,1
	sts	PCcontrolTimeout1,Reg1
	sts	PCcontrolTimeout0,Reg0

	cp	Reg0,Zero
	cpc	Reg1,Zero
	brne	END_PCcontrolTimeout

	cbr	F_PCcontrol,(1<<PCcontrol)	; Clear flag: PCcontrol
END_PCcontrolTimeout:

;* ------------------------------------------------------------------------
;*  Identify Timeout:
;* ------------------------------------------------------------------------

	lds	Reg2,IdentifyTimeout2
	lds	Reg1,IdentifyTimeout1
	lds	Reg0,IdentifyTimeout0

	bst	Reg2,7
	cbr	Reg2,(1<<7)

	cp	Reg0,Zero
	cpc	Reg1,Zero
	cpc	Reg2,Zero
	breq	End_IDTimeout

DecIDtimer:
	subi	Reg0,1
	sbci	Reg1,0
	sbci	Reg2,0

	bld	Reg2,7

	sts	IdentifyTimeout2,Reg2
	sts	IdentifyTimeout1,Reg1
	sts	IdentifyTimeout0,Reg0

	cbr	Reg2,(1<<7)

	cp	Reg0,Zero
	cpc	Reg1,Zero
	cpc	Reg2,Zero
	brne	End_IDTimeout

	cbr	F_IdentifyActive,(1<<IdentifyActive); Clear Flag: IdentifyActive
End_IDTimeout:

;* ------------------------------------------------------------------------
;*  SpotOn Timeout:
;* ------------------------------------------------------------------------

	lds	Reg2,SpotOnTimeout2
	lds	Reg1,SpotOnTimeout1
	lds	Reg0,SpotOnTimeout0

	cp	Reg0,Zero
	cpc	Reg1,Zero
	cpc	Reg2,Zero
	breq	End_SOTimeout

DecSOtimer:
	subi	Reg0,1
	sbci	Reg1,0
	sbci	Reg2,0

	sts	SpotOnTimeout2,Reg2
	sts	SpotOnTimeout1,Reg1
	sts	SpotOnTimeout0,Reg0

	cp	Reg0,Zero
	cpc	Reg1,Zero
	cpc	Reg2,Zero
	brne	End_SOTimeout

	cbr	F_SpotOnActive,(1<<SpotOnActive)	; Clear Flag: SpotOnActive
	cbr	F_QualityMode,(1<<QualityMode)	; Clear Flag: QualityMode
End_SOTimeout:

;* ------------------------------------------------------------------------
;*  TestMode Timeout:
;* ------------------------------------------------------------------------

	lds	Reg1,TestModeTimeout1
	lds	Reg0,TestModeTimeout0

	cp	Reg0,Zero
	cpc	Reg1,Zero
	breq	End_TestModeTimeout

	sbiw	Reg1:Reg0,1
	sts	TestModeTimeout1,Reg1
	sts	TestModeTimeout0,Reg0

	cp	Reg0,Zero
	cpc	Reg1,Zero
	brne	End_TestModeTimeout

	cbr	F_TestMode,(1<<TestMode)	; Clear Flag: TestMode
	call	SetDeviceModes
	call	CalculateMaxCurrent

	sts	Ch1_DmxH,Zero		; All Channels Off
	sts	Ch1_DmxL,Zero		;
	sts	Ch2_DmxH,Zero		;
	sts	Ch2_DmxL,Zero		;
	sts	Ch3_DmxH,Zero		;
	sts	Ch3_DmxL,Zero		;
	sts	Ch4_DmxH,Zero		;
	sts	Ch4_DmxL,Zero		;

	sts	DIM_Ch1_Filt_H,Zero		; Clear all Filter outputs
	sts	DIM_Ch1_Filt_L,Zero		;
	sts	DIM_Ch2_Filt_H,Zero		;
	sts	DIM_Ch2_Filt_L,Zero		;
	sts	DIM_Ch3_Filt_H,Zero		;
	sts	DIM_Ch3_Filt_L,Zero		;
	sts	DIM_Ch4_Filt_H,Zero		;
	sts	DIM_Ch4_Filt_L,Zero		;

End_TestModeTimeout:

;* ------------------------------------------------------------------------
;*  UpdateEmitter Timeout:
;* ------------------------------------------------------------------------

	lds	Reg0,UpdateEmitterTimeout
	dec	Reg0
	cpse	Reg0,FF
	sts	UpdateEmitterTimeout,Reg0

;* ------------------------------------------------------------------------
;*  Overtemp handler:
;* ------------------------------------------------------------------------

	cbr	F_OverTempInt,(1<<OverTempInt)	; Clear Flags: OverTemp
	cbr	F_OverTempLed,(1<<OverTempLed)	;

	sbrs	F_ADCok,ADCok
	rjmp	End_OverTemp

;* ------------------------------------------------------------------------

Internal_NTC1Overtemp:
	lds	Reg0,ADC_IntNTC1TempH		; Get Temperature ADC value
	lds	Reg1,ADC_IntNTC1TempL		;

	lsl	Reg1			; Convert to 9 bits RA
	rol	Reg0			;
	rol	Reg1			;
	andi	Reg1,0x01			;

	ldi	zh,high(2*Temp_Table)		; Start of TempTable
	ldi	zl,low(2*Temp_Table)		;

	add	zl,Reg0			;
	adc	zh,Reg1			;
	lpm	Reg0,z			;
IntTempLow1:
	sts	IntTemp1,Reg0		; Reg0 is internal NTC1 temperature (degC)

Internal_NTC2Overtemp:
	lds	Reg0,ADC_IntNTC2TempH		; Get Temperature ADC value
	lds	Reg1,ADC_IntNTC2TempL		;

	lsl	Reg1			; Convert to 9 bits RA
	rol	Reg0			;
	rol	Reg1			;
	andi	Reg1,0x01			;

	ldi	zh,high(2*Temp_Table)		; Start of TempTable
	ldi	zl,low(2*Temp_Table)		;

	add	zl,Reg0			;
	adc	zh,Reg1			;
	lpm	Reg0,z			;

	sts	IntTemp2,Reg0		; Reg0 is internal NTC2 temperature (degC)

	lds	Reg1,IntTemp1		; Get highest
	cp	Reg0,Reg1			;
	brcc	HighIntTemp			;
	mov	Reg0,Reg1			;
HighIntTemp:				;
	sts	M_IntTemp,Reg0		;

	lds	Reg1,ADC_IntNTC1TempH		; Get Temperature ADC value
	lds	Reg0,ADC_IntNTC1TempL		;

	lds	Reg5,ADC_IntNTC2TempH		; Get Temperature ADC value
	lds	Reg4,ADC_IntNTC2TempL		;

	cp	Reg0,Reg4
	cpc	Reg1,Reg5
	brcc	IntTemp_
	mov	Reg5,Reg1
	mov	Reg4,Reg0

IntTemp_:
	ldi	Reg1,high(Int_ADCNTCThresholdTemp)	; Get ADC Threshold value
	ldi	Reg0,low(Int_ADCNTCThresholdTemp)	;

	sub	Reg0,Reg4
	sbc	Reg1,Reg5
	brcc	IntOvertempOk2
	clr	Reg0
	clr	Reg1
IntOvertempOk2:

	mov	Reg5,Reg1
	mov	Reg4,Reg0

	cpse	Reg5,Zero
	sbr	F_OverTempInt,(1<<OverTempInt)	; Set Flag: OverTempInt
	cpse	Reg4,Zero
	sbr	F_OverTempInt,(1<<OverTempInt)	; Set Flag: OverTempInt

	ldi	Reg0,high(INT(65535/(Int_ADCNTCThresholdTemp-Int_ADCNTCOffTemp)))
	mov	Reg3,Reg0
	ldi	Reg2,low(INT(65535/(Int_ADCNTCThresholdTemp-Int_ADCNTCOffTemp)))

	call	Mul_16x16
	movw	yh:yl,Reg1:Reg0
	com	yh
	com	yl

	cp	Reg2,Zero
	cpc	Reg3,Zero
	breq	End_InternalOvertemp
	clr	yh			; yh:yl= gain derating due to Internal Overtemp
	clr	yl			;
End_InternalOvertemp:

;* ------------------------------------------------------------------------

LEDOvertemp:
	lds	Reg0,ADC_LedTempH		; Get Temperature ADC value
	lds	Reg1,ADC_LedTempL		;

	lsl	Reg1			; Convert to 9 bits RA
	rol	Reg0			;
	rol	Reg1			;
	andi	Reg1,0x01			;

	ldi	zh,high(2*Temp_Table)		; Start of TempTable
	ldi	zl,low(2*Temp_Table)		;

	add	zl,Reg0			;
	adc	zh,Reg1			;
	lpm	Reg0,z			;

	sts	M_LedTemp,Reg0		; Reg0 is Led NTC temperature (degC)

	lds	Reg1,ADC_LedTempH		; Get Temperature ADC value
	lds	Reg0,ADC_LedTempL		;

	lds	Reg5,ADCLedThresholdTempH	; Get ADC Threshold value
	lds	Reg4,ADCLedThresholdTempL	;

	sub	Reg4,Reg0
	sbc	Reg5,Reg1
	brcc	LedOvertempOk
	clr	Reg4
	clr	Reg5
LedOvertempOk:

	cpse	Reg5,Zero
	sbr	F_OverTempLed,(1<<OverTempLed)	; Set Flag: OverTempLed
	cpse	Reg4,Zero
	sbr	F_OverTempLed,(1<<OverTempLed)	; Set Flag: OverTempLed

	lds	Reg3,ADCLedTempHysteresisH
	lds	Reg2,ADCLedTempHysteresisL

	call	Mul_16x16
	movw	zh:zl,Reg1:Reg0
	com	zh
	com	zl

	cp	Reg2,Zero
	cpc	Reg3,Zero
	breq	End_LedOvertemp
	clr	zh
	clr	zl			; zh:zl= gain derating due to Led NTC Overtemp
End_LedOvertemp:

;* ------------------------------------------------------------------------

	cp	zl,yl			; Compare Internal with Led Overtemp GainDerating
	cpc	zh,yh			;
	brcs	GetLowest4
	movw	zh:zl,yh:yl
GetLowest4:

	lds	Reg1,TempDeratingH
	lds	Reg0,TempDeratingL

	ldi	Reg2,PowerDerate_Speed		; Get Filter TimeConstant
	call	Filter_LP

	sts	TempDeratingH,Reg1
	sts	TempDeratingL,Reg0

;* ------------------------------------------------------------------------

End_OverTemp:

;* ------------------------------------------------------------------------
;*  LED Data Timeout:
;* ------------------------------------------------------------------------
	
	lds	Reg0,LEDdataTimeout
	tst	Reg0
	breq	End_LEDdataTimeout

	dec	Reg0
	sts	LEDdataTimeout,Reg0
	brne	End_LEDdataTimeout

	cbr	F_LEDdata,(1<<LEDdata)		; Clear Flag: LEDdata
End_LEDdataTimeout:

;* ------------------------------------------------------------------------
;*  Data fail Timeout:
;* ------------------------------------------------------------------------
 
	sbrc	F_DataValid,DataValid
	rjmp	DataOK

	lds	Reg0,LockbaudTimeout
	cpse	Reg0,Zero
END_DataTest_:
	rjmp	END_DataTest

	lds	Reg0,DataTimeoutCounter
	tst	Reg0
	breq	DoDataFail	
	
	dec	Reg0
	sts	DataTimeoutCounter,Reg0
	brne	END_DataTest_

DoDataFail:
	sbrc	F_DataFail,DataFail
	rjmp	DoDataFail_

	sbr	F_DataFail,(1<<DataFail)	; Set Flag: DataFail

	ldi	Reg0,8			; Set 8 for 6 different protocols
	sts	FailCount,Reg0		;

DoDataFail_:
	lds	Reg0,FailCount
	cpse	Reg0,Zero
	dec	Reg0
	sts	FailCount,Reg0

	ldi	Reg0,Data_Timeout
	sts	DataTimeout,Reg0

	lds	Reg0,IOExp_OutReg1
	andi	Reg0,~(1<<Pin_DMX_DE)
	sts	IOExp_OutReg1,Reg0

	cbr	F_PCcontrol,(1<<PCcontrol)	; Clear Flag: PCcontrol
	cbr	F_ValidStart,(1<<ValidStart)	; Clear Flag: ValidStart

	sts	USARTD0_CTRLA,Zero		; Disable USARTD0 Interrupts
	lds	Reg0,USARTD0_BAUDCTRLA		; Get USARTD0 bitrate lowbyte

	sbrs	F_InputPLC,InputPLC		; Determine input channel
	rjmp	RS485fail			;

PLCfail:
	cpi	Reg0,low(1555)
	breq	PLC_9k6

	cpi	Reg0,low(1547)
	breq	PLC_19k2

	cpi	Reg0,low(2531)
	breq	PLC_38k4

PLC_57k6:
Set_DMX250k:
	cbr	F_InputPLC,(1<<InputPLC)	; Clear Flag: InputPLC
	cbr	F_IZILink,(1<<IZILink)		; Clear Flag: IZILink
	call	USARTD0_SetDMX		; Switch USART to DMX

	ldi	Reg0,USART_RXCINTLVL1_bm	; Enable USART Receive Complete MidLevel interrupt
	sts	USARTD0_CTRLA,Reg0		;

	cbr	F_DMX_BreakMark,(1<<DMX_BreakMark)	; Clear flags for DMX Interpreter
	cbr	F_ValidStart,(1<<ValidStart)	;
	rjmp	SetRXDswitch

PLC_38k4:
Set_PLC57k6:
	sbr	F_InputPLC,(1<<InputPLC)	; Set Flag: InputPLC
	sbr	F_IZILink,(1<<IZILink)		; Set Flag: IZILink
	call	USARTD0_Set57k6		; Switch USART to 57k6

	ldi	Reg0,USART_RXCINTLVL1_bm	; Enable USART Receive Complete MidLevel interrupt
	sts	USARTD0_CTRLA,Reg0		;

	ldi	Reg0,0xDF			; Data for SIG60 Register1
	sts	SIG60_Reg1,Reg0
	rjmp	SetRXDswitch

PLC_19k2:
Set_PLC38k4:
	sbr	F_InputPLC,(1<<InputPLC)	; Set Flag: InputPLC
	sbr	F_IZILink,(1<<IZILink)		; Set Flag: IZILink
	call	USARTD0_Set38k4		; Switch USART to 38k4

	ldi	Reg0,USART_RXCINTLVL1_bm	; Enable USART Receive Complete MidLevel interrupt
	sts	USARTD0_CTRLA,Reg0		;

	ldi	Reg0,0xCF			; Data for SIG60 Register1
	sts	SIG60_Reg1,Reg0
	rjmp	SetRXDswitch

PLC_9k6:
Set_PLC19k2:
	sbr	F_InputPLC,(1<<InputPLC)	; Set Flag: InputPLC
	sbr	F_IZILink,(1<<IZILink)		; Set Flag: IZILink
	call	USARTD0_Set19k2		; Switch USART to 19k2

	ldi	Reg0,USART_RXCINTLVL1_bm	; Enable USART Receive Complete MidLevel interrupt
	sts	USARTD0_CTRLA,Reg0		;

	ldi	Reg0,0xFF			; Data for SIG60 Register1
	sts	SIG60_Reg1,Reg0
	rjmp	SetRXDswitch

RS485fail:
	cpi	Reg0,low(1547)
	breq	RS485_19k2

RS485_250k:
Set_RS48519k2:
	cbr	F_InputPLC,(1<<InputPLC)	; Clear Flag: InputPLC
	sbr	F_IZILink,(1<<IZILink)		; Set Flag: IZILink
	call	USARTD0_Set19k2		; Switch USARTD0 to 19k2

	ldi	Reg0,USART_RXCINTLVL1_bm	; Enable USART Receive Complete MidLevel interrupt
	sts	USARTD0_CTRLA,Reg0		;

	rjmp	SetRXDswitch

RS485_19k2:
Set_PLC9k6:
	sbr	F_InputPLC,(1<<InputPLC)	; Set Flag: InputPLC
	sbr	F_IZILink,(1<<IZILink)		; Set Flag: IZILink
	call	USARTD0_Set9k6		; Switch USART to 9k6

	ldi	Reg0,USART_RXCINTLVL1_bm	; Enable USART Receive Complete MidLevel interrupt
	sts	USARTD0_CTRLA,Reg0		;

	ldi	Reg0,0xEF			; Data for SIG60 Register1
	sts	SIG60_Reg1,Reg0

SetRXDswitch:
	lds	Reg0,IOExp_OutReg1
	andi	Reg0,~(1<<Pin_PLC485)
	sbrc	F_InputPLC,InputPLC
	ori	Reg0,(1<<Pin_PLC485)
	sts	IOExp_OutReg1,Reg0

	rjmp	ResetTimeout

DataOK:
	sbrs	F_DataFail,DataFail
	rjmp	DataOK_

	cbr	F_DataFail,(1<<DataFail)	; Clear flag: DataFail
	sts	SequenceCount1,FF

	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	DataOK_

	ldi	Reg0,Control_Timeout		; Start with Timeout
	sts	ControlTimeout,Reg0		;
DataOK_:

	sts	FailCount,Zero
	cbr	F_DataValid,(1<<DataValid)	; Clear flag: DataValid 

	sbrs	F_IZILink,IZILink
	cbr	F_StartUp,(1<<StartUp)		; Clear flag: StartUp

	sbrs	F_IZILink,IZILink
	rjmp	No_IZILink3

	lds	Reg0,IZIChannelsFail
	andi	Reg0,0x03
	brne	No_IZILink3
	cbr	F_StartUp,(1<<StartUp)		; Clear flag: StartUp
No_IZILink3:

ResetLockbaud:
	lds	Reg0,LockbaudTimeout		; Reset Lockbaud Timeout Counter
	rcall	SetLockbaudTimeout		;

ResetTimeout:
	lds	Reg0,DataTimeout		; Reset Timeout Counter
	sts	DataTimeoutCounter,Reg0		;
END_DataTest:

;* ------------------------------------------------------------------------
;*  Set DataFail Limits:
;* ------------------------------------------------------------------------

FailLimits:
	lds	Reg0,FailCount
	tst	Reg0
	brne	ReleaseFailLimits

	sbrc	F_DataFail,DataFail
	rjmp	SetFailLimits

	sbrc	F_PCcontrol,PCcontrol
	rjmp	ReleaseFailLimits

	sbrs	F_IZILink,IZILink
	rjmp	ReleaseFailLimits

	lds	Reg0,IZIChannelsFail
	andi	Reg0,0x03
	breq	ReleaseFailLimits

SetFailLimits:
	lds	Reg0,DataFailMin
	cpse	Reg0,FF
	inc	Reg0
	sts	DataFailMin,Reg0

	lds	Reg0,DataFailMax
	cpse	Reg0,Zero
	dec	Reg0
	sts	DataFailMax,Reg0
	
	rjmp	End_FailLimits

ReleaseFailLimits:
	sts	DataFailMin,Zero
	sts	DataFailMax,FF
End_FailLimits:

;* ------------------------------------------------------------------------
;*  Lock Baudrate Timeout:
;* ------------------------------------------------------------------------

	lds	Reg0,LockbaudTimeoutL
	lds	Reg1,LockbaudTimeoutH

	cp	Reg0,Zero
	cpc	Reg1,Zero
	breq	END_LockbaudTimeout

	sbiw	Reg1:Reg0,1
	sts	LockbaudTimeoutL,Reg0
	sts	LockbaudTimeoutH,Reg1

	cp	Reg0,Zero
	cpc	Reg1,Zero
	brne	END_LockbaudTimeout

	sts	LockbaudTimeout,Zero
END_LockbaudTimeout:

;* ------------------------------------------------------------------------
;*  Traffic LED Timeout:
;* ------------------------------------------------------------------------

	lds	Reg0,LEDTimeout
	tst	Reg0
	breq	End_LEDTimeout

	dec	Reg0
	sts	LEDTimeout,Reg0
	brne	End_LEDTimeout

	rcall	LEDGreenOff
End_LEDTimeout:

;* ------------------------------------------------------------------------
;*  Status LED Handling:
;* ------------------------------------------------------------------------

	cbr	F_BlockLED,(1<<BlockLED)	; Clear Flag: BlockLED

	sbrc	F_BrownOut,BrownOut
	sbr	F_BlockLED,(1<<BlockLED)	; Set Flag: BlockLED
	sbrc	F_OverTempInt,OverTempInt
	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_OverTempLed,OverTempLed
	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_SpotOnActive,SpotOnActive
	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_TestMode,TestMode
	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_IdentifyActive,IdentifyActive
	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_OverPower,OverPower
	sbr	F_BlockLED,(1<<BlockLED)
;	sbrc	F_OutputShort,OutputShort
;	sbr	F_BlockLED,(1<<BlockLED)
;	sbrc	F_OutputOpen,OutputOpen	
;	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_OverVoltage,OverVoltage
	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_PLCerror,PLCerror
	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_DataFail,DataFail
	sbr	F_BlockLED,(1<<BlockLED)
	sbrc	F_TableError,TableError
	sbr	F_BlockLED,(1<<BlockLED)
	sbrs	F_DacError,DacError
	sbr	F_BlockLED,(1<<BlockLED)

	sbrs	F_IdentifyActive,IdentifyActive
	rjmp	No_Identify

	rcall	Do_Identify
	rjmp	End_StatusLEDHandling
No_Identify:

	ldi	Reg0,1			; Blink once for PLC Error
	sbrc	F_PLCerror,PLCerror		;
	rjmp	Status_Alert		;

	inc	Reg0			; Blink twice for TableError
	sbrc	F_TableError,TableError		;
	rjmp	Status_Alert		;

	inc	Reg0			; etc...
	sbrc	F_OverVoltage,OverVoltage	;
	rjmp	Status_Alert		;

	inc	Reg0
	sbrc	F_Brownout,Brownout
	rjmp	Status_Alert

	inc	Reg0
	sbrc	F_OverTempInt,OverTempInt
	rjmp	Status_Alert

	inc	Reg0
	sbrc	F_OverTempLed,OverTempLed
	rjmp	Status_Alert

	inc	Reg0
	sbrc	F_OverPower,OverPower
	rjmp	Status_Alert

	inc	Reg0
	sbrc	F_DacError,DacError
	rjmp	Status_Alert

	inc	Reg0
;	sbrc	F_OutputShort,OutputShort
;	rjmp	Status_Alert

	inc	Reg0
;	sbrc	F_OutputOpen,OutputOpen	
;	rjmp	Status_Alert

	rjmp	NoAlert

Status_Alert:
	sts	BlinkSequence,Reg0
	rcall	LEDGreenOff
	rcall	Blink_Red
	rjmp	End_StatusLEDHandling
NoAlert:

	sbrc	F_SpotOnActive,SpotOnActive
	rjmp	Status_GreenOn

	sbrs	F_TestMode,TestMode
	rjmp	No_ChannelTest

Status_GreenOn:
	rcall	LEDGreenOn
	rcall	LEDRedOff
	rjmp	End_StatusLEDHandling
No_ChannelTest:

	sbrs	F_DataFail,DataFail
	rjmp	Status_NoDataFail

Status_DataFail:
	rcall	Blink_GreenDatafail
	rcall	LEDRedOn
	rjmp	End_StatusLEDHandling

Status_NoDataFail:
	sbrc	F_PCcontrol,PCcontrol
	rjmp	Status_NoDataFail_

;	sbrs	F_LEDdata,LEDdata			; No green blinking for Moodspot
;	rcall	Blink_GreenDatafail			;
;	sbrc	F_LEDdata,LEDdata			;
;	rcall	Blink_GreenSlow			;

Status_NoDataFail_:
	rcall	LEDRedOff	
End_StatusLEDHandling:

;* ------------------------------------------------------------------------
;*  Communication Quality:
;* ------------------------------------------------------------------------

	mov	R1,FF
	ser	Reg1
	lds	Reg0,SequenceCount1
	cpi	Reg0,0xFE
	brcc	SetComQuality

	lds	Reg1,SequenceCount0
	ldi	Reg0,100
	mov	R1,Reg0
	cpse	Reg1,FF
	mul	Reg0,Reg1

SetComQuality:
	sts	M_ComQuality100,R1
	sts	ComQuality255,Reg1

;* ------------------------------------------------------------------------
;*  Set Status Table:
;* ------------------------------------------------------------------------

	ldi	yh,high(StatusBuffer)
	ldi	yl,low(StatusBuffer)
	clr	Reg1

	ldi	Reg0,ST_OutputOpen		; Status OutputOpen
	sbrc	F_OutputOpen,OutputOpen		;
	st	y+,Reg0			;
	sbrc	F_OutputOpen,OutputOpen		;
	inc	Reg1			;

	ldi	Reg0,ST_OutputShort		; Status OutputShort
	sbrc	F_OutputShort,OutputShort	;
	st	y+,Reg0			;
	sbrc	F_OutputShort,OutputShort	;
	inc	Reg1			;

	ldi	Reg0,ST_OverLoad		; Status OverPower
	sbrc	F_OverPower,OverPower		;
	st	y+,Reg0			;
	sbrc	F_OverPower,OverPower		;
	inc	Reg1			;

	ldi	Reg0,ST_LedOverTemp		; Status OverTempLed
	sbrc	F_OverTempLed,OverTempLed	;
	st	y+,Reg0			;
	sbrc	F_OverTempLed,OverTempLed	;
	inc	Reg1			;

	ldi	Reg0,ST_OverTemp		; Status OverTempInt
	sbrc	F_OverTempInt,OverTempInt	;
	st	y+,Reg0			;
	sbrc	F_OverTempInt,OverTempInt	;
	inc	Reg1			;

	ldi	Reg0,ST_UnderVoltage		; Status BrownOut
	sbrc	F_BrownOut,BrownOut		;
	st	y+,Reg0			;
	sbrc	F_BrownOut,BrownOut		;
	inc	Reg1			;

	ldi	Reg0,ST_OverVoltage		; Status OverVoltage
	sbrc	F_OverVoltage,OverVoltage	;
	st	y+,Reg0			;
	sbrc	F_OverVoltage,OverVoltage	;
	inc	Reg1			;

	ldi	Reg0,ST_PLCerror		; Status PLCerror
	sbrc	F_PLCerror,PLCerror		;
	st	y+,Reg0			;
	sbrc	F_PLCerror,PLCerror		;
	inc	Reg1			;

	ldi	Reg0,ST_TableError		; Status TableError
	sbrc	F_TableError,TableError		;
	st	y+,Reg0			;
	sbrc	F_TableError,TableError		;
	inc	Reg1			;

	ldi	Reg0,ST_DacError		; Status DacError
	sbrc	F_DacError,DacError		;
	st	y+,Reg0			;
	sbrc	F_DacError,DacError		;
	inc	Reg1			;

	ldi	Reg0,ST_ELFError		; Status ELF Error
	lds	Reg1,ELFerror		;
	cpse	Reg1,Zero			;
	st	y+,Reg0			;
	cpse	Reg1,Zero			;
	inc	Reg1			;

	sts	StatusCount,Reg1

;* ------------------------------------------------------------------------

END_TimerIRQ:
	lds	Reg0,Random
	lds	Reg1,DeviceID0
	add	Reg0,Reg1
	sts	Random,Reg0

	jmp	MainLoop

;* ------------------------------------------------------------------------
;*  Function  :SetLockbaudTimeout
;*  Purpose   :-
;*  Arguments :Reg0= Timeout (sec)
;*  Uses      :Reg1, R1:R0
;*  Returns   :LockbaudTimeoutH:LockbaudTimeoutL
;* ------------------------------------------------------------------------

SetLockbaudTimeout:
	sts	LockbaudTimeout,Reg0		;

	ldi	Reg1,50			; Reset Lockbaud Timeout Counters
	mul	Reg0,Reg1			;
	sts	LockbaudTimeoutL,R0		;
	sts	LockbaudTimeoutH,R1		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :SetPCcontrolTimeout
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0, Reg1, R1:R0
;*  Returns   :PCcontrolTimeout1:PCcontrolTimeout0
;* ------------------------------------------------------------------------

SetPCcontrolTimeout:
	clr	R1
	ldi	Reg0,Data_Timeout
	mov	R0,Reg0

	lds	Reg0,LockbaudTimeout
	tst	Reg0
	breq	SetPCcontrolTimeout_

	ldi	Reg1,50
	mul	Reg0,Reg1
SetPCcontrolTimeout_:
	sts	PCcontrolTimeout1,R1
	sts	PCcontrolTimeout0,R0

	ret

;* ------------------------------------------------------------------------
;*  Function  :BufferCopy
;*  Purpose   :-
;*  Arguments :zh:zl= pointer to source buffer, yh:yl= pointer to destination buffer, Reg1= bytes to be copied
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

BufferCopy:
	tst	Reg1
	breq	End_BufferCopy

BufferCopy_:
	ld	Reg0,z+			;
	st	y+,Reg0			;
	dec	Reg1			;
	brne	BufferCopy_			;

End_BufferCopy:
	ret

;* ------------------------------------------------------------------------
;*  Function  :FlashCopy
;*  Purpose   :-
;*  Arguments :zh:zl= pointer to source buffer in Flash, yh:yl= pointer to destination buffer, Reg1= bytes to be copied
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

FlashCopy:
	tst	Reg1
	breq	End_FlashCopy

FlashCopy_:
	lpm	Reg0,z+			;
	st	y+,Reg0			;
	dec	Reg1			;
	brne	FlashCopy_			;

End_FlashCopy:
	ret

;* ------------------------------------------------------------------------
;*  Function  :SetPCcontrol
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

SetPCcontrol:
	sbrc	F_PCcontrol,PCcontrol
	ret

	sbr	F_PCcontrol,(1<<PCcontrol)	; Set flag: PCcontrol
	sts	DMX_Ch1,Zero
	sts	DMX_Ch2,Zero
	sts	DMX_Ch3,Zero
	sts	DMX_Ch4,Zero
	sts	DMX_Ch5,Zero
	sts	DMX_Ch6,Zero
	sts	DMX_Ch7,Zero
	
	ret

;* ------------------------------------------------------------------------
;*  Function  :SendIZIReply
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

SendIZIReply:
	sbrs	F_SendReply,SendReply		; Broadcast Command received?
	ret				; No answer for Broadcast Command

SendIZIReply_:
	sbr	F_IZIReply,(1<<IZIReply)	; Set flag: IZIReply

	sts	TCE0_CNT,Zero		; Reset Timer Counter
	sts	TCE0_CNT+1,Zero		;

	ldi	Reg0,Reply_TimeoutPLC		; Set ReplyTimeout
	sbrs	F_InputPLC,InputPLC		;
	ldi	Reg0,Reply_Timeout485		;
	sts	ReplyTimeout,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :SendIZIReplyAndWait
;*  Purpose   :Wait for reply transmission te be finished
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

SendIZIReplyAndWait:
	sbrs	F_SendReply,SendReply		; Broadcast Command received?
	ret

	rcall	SendIZIReply_

WaitIZIReply_:
	lds	Reg1,IOExp_OutReg1
	lds	Reg0,IOExp_OutReg1_
	cpse	Reg0,Reg1
	call	IOExpander_Write

	sbrc	F_IZIReply,IZIReply
	rjmp	WaitIZIReply_

WaitIZIReplyD0:
	lds	Reg0,USARTD0_STATUS		; Check USARTD0 TXCIF
	sbrs	Reg0,USART_TXCIF_bp		;
	rjmp	WaitIZIReplyD0		;	

	ldi	Reg0,52			; Wait 1 BitTime @ 19k2
	rcall	Wait1us			;

	sbrc	F_InputPLC,InputPLC
	ret

	lds	Reg0,IOExp_OutReg1		; Set RS485 Transceiver for reading
	andi	Reg0,~(1<<Pin_DMX_DE)		;
	sts	IOExp_OutReg1,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :USARTD0_UDREIF
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

USARTD0_UDREIF:
	push	Reg0

USARTD0_UDREIF_:
	lds	Reg0,USARTD0_STATUS		; Wait for USART Data Register Empty
	sbrs	Reg0,USART_DREIF_bp		;
	rjmp	USARTD0_UDREIF_		;

	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :USARTD0_TXCIF
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

USARTD0_TXCIF:
	push	Reg0

USARTD0_TXCIF_:
	lds	Reg0,USARTD0_STATUS		; Wait for USART Transmit Complete
	sbrs	Reg0,USART_TXCIF_bp		;
	rjmp	USARTD0_TXCIF_		;

	ldi	Reg0,52			; Wait 1 BitTime @ 19k2
	sbrs	F_InputPLC,InputPLC		;
	rcall	Wait1us			;

	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :Wait1ms
;*  Purpose   :Wait Reg0 milliseconds
;*  Arguments :Reg0
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

Wait1ms:	
	push	Reg1
	push	Reg2
Wait1ms_:
	ldi	Reg2,238
Wait1ms__:	
	ldi	Reg1,41
Wait1ms___:	
	dec	Reg1
	brne	Wait1ms___
	dec	Reg2
	brne	Wait1ms__
	dec	Reg0
	brne	Wait1ms_

	pop	Reg2
	pop	Reg1

	ret

;* ------------------------------------------------------------------------
;*  Function  :Wait1us
;*  Purpose   :Wait Reg0 microseconds
;*  Arguments :Reg0
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

Wait1us:	
	push	Reg1

Wait1us_:
	ldi	Reg1,10
Wait1us__:
	dec	Reg1
	brne	Wait1us__
	dec	Reg0
	brne	Wait1us_

	pop	Reg1

	ret

;* ------------------------------------------------------------------------
;*  Function  :LEDsOff
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

LEDsOff:
	push	Reg0

	lds	Reg0,IOExp_OutReg1
#ifndef NoLEDGreen
	ori	Reg0,(1<<Pin_LedGreen)
#endif
#ifndef NoLEDRed
	ori	Reg0,(1<<Pin_LedRed)
#endif
	sts	IOExp_OutReg1,Reg0

	pop	Reg0

	ret

;* ------------------------------------------------------------------------
;*  Function  :LEDRedOn
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

LEDRedOn:
#ifndef NoLEDRed
	push	Reg0

	lds	Reg0,IOExp_OutReg1
	andi	Reg0,~(1<<Pin_LedRed)
	sts	IOExp_OutReg1,Reg0

	pop	Reg0
#endif
	ret

;* ------------------------------------------------------------------------
;*  Function  :LEDRedOff
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

LEDRedOff:
#ifndef NoLEDRed
	push	Reg0

	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_LedRed)
	sts	IOExp_OutReg1,Reg0

	pop	Reg0
#endif
	ret

;* ------------------------------------------------------------------------
;*  Function  :LEDGreenOn
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

LEDGreenOn:
#ifndef NoLEDGreen
	push	Reg0

	lds	Reg0,IOExp_OutReg1
	andi	Reg0,~(1<<Pin_LedGreen)
	sts	IOExp_OutReg1,Reg0

	ldi	Reg0,LED_Timeout
	sts	LEDTimeout,Reg0

	pop	Reg0
#endif
	ret

;* ------------------------------------------------------------------------
;*  Function  :LEDGreenOff
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

LEDGreenOff:
#ifndef NoLEDGreen
	push	Reg0

	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_LedGreen)
	sts	IOExp_OutReg1,Reg0

	pop	Reg0
#endif
	ret

;* ------------------------------------------------------------------------
;*  Function  :LEDGreenToggle
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

LEDGreenToggle:
#ifndef NoLEDGreen
	push	Reg0
	push	Reg1

	lds	Reg0,IOExp_OutReg1
	ldi	Reg1,(1<<Pin_LedGreen)
	eor	Reg0,Reg1
	sts	IOExp_OutReg1,Reg0

	ldi	Reg0,LED_Timeout
	sts	LEDTimeout,Reg0

	pop	Reg1
	pop	Reg0
#endif
	ret

;* ------------------------------------------------------------------------
;*  Function  :Blink_GreenSlow
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg1
;*  Returns   :-
;* ------------------------------------------------------------------------

Blink_GreenSlow:
	lds	Reg1,BlinkTimer

	sbrc	Reg1,5
	rcall	LEDGreenOn
	sbrs	Reg1,5
	rcall	LEDGreenOff
	
	ret

;* ------------------------------------------------------------------------
;*  Function  :Blink_GreenDatafail
;*  Purpose   :Show Heartbeat Signal when in Datafail
;*  Arguments :-
;*  Uses      :Reg0, Reg1
;*  Returns   :-
;* ------------------------------------------------------------------------

Blink_GreenDatafail:
	lds	Reg1,Blinktimer
	cpi	Reg0,245
	brcs	Blink_DatafailOff

Blink_DatafailOn:
	rcall	LEDRedOff
	rcall	LEDGreenOn
	ret

Blink_DatafailOff:
	rcall	LEDRedOn
	rcall	LEDGreenOff
	ret

;* ------------------------------------------------------------------------
;*  Function  :Do_Identify
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg1
;*  Returns   :-
;* ------------------------------------------------------------------------

Do_Identify:
	lds	Reg1,Blinktimer

	sbrc	Reg1,3
	rcall	LEDGreenOn
	sbrs	Reg1,3
	rcall	LEDGreenOff

	sbrs	Reg1,3
	rcall	LEDRedOn
	sbrc	Reg1,3
	rcall	LEDRedOff

	ret

;* ------------------------------------------------------------------------
;*  Function  :Blink_Red
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg1,Reg2,Reg3
;*  Returns   :-
;* ------------------------------------------------------------------------

Blink_Red:
#ifndef NoLEDRed
	lds	Reg1,Blinktimer

	lds	Reg2,BlinkSequence
	subi	Reg2,(256-4)
	lds	Reg0,BlinkCount

	andi	Reg1,0x1F
	breq	Blink_RedOff
	cpi	Reg1,20
	breq	Blink_RedOn
	ret

Blink_RedOn:
	cpi	Reg0,4
	brcs	Blink_RedOn_

	rcall	LEDRedOn

Blink_RedOn_:
	inc	Reg0
	sts	BlinkCount,Reg0
	cpse	Reg2,Reg0
	ret

	sts	BlinkCount,Zero
	ret

Blink_RedOff:
	rcall	LEDRedOff
#endif
	ret

;* ------------------------------------------------------------------------
;*  Function  :CalculateModes
;*  Purpose   :Calculate DIM_Ch1/2/3/4 according to DeviceMode
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

CalculateModes:
;* ------------------------------------------------------------------------
;* Brownout / Overvoltage / Table Error:
;* ------------------------------------------------------------------------

	sbrc	F_TableError,TableError
	rjmp	Modes_AllOff

	sbrc	F_DacError,DacError
	rjmp	Modes_AllOff

	sbrc	F_Brownout,Brownout
	rjmp	Modes_AllOff

	sbrs	F_OverVoltage,OverVoltage
	rjmp	Modes_NoAllOff

Modes_AllOff:
	sts	Ch1_DmxH,Zero		; All Channels Off
	sts	Ch1_DmxL,Zero		;
	sts	Ch2_DmxH,Zero		;
	sts	Ch2_DmxL,Zero		;
	sts	Ch3_DmxH,Zero		;
	sts	Ch3_DmxL,Zero		;
	sts	Ch4_DmxH,Zero		;
	sts	Ch4_DmxL,Zero		;

	ret
Modes_NoAllOff:

;* ------------------------------------------------------------------------
;* Test Mode:
;* ------------------------------------------------------------------------

	sbrs	F_TestMode,TestMode
	rjmp	Modes_NoTestMode

	sts	Ch1_DmxH,Zero		; All Channels Off
	sts	Ch1_DmxL,Zero		;
	sts	Ch2_DmxH,Zero		;
	sts	Ch2_DmxL,Zero		;
	sts	Ch3_DmxH,Zero		;
	sts	Ch3_DmxL,Zero		;
	sts	Ch4_DmxH,Zero		;
	sts	Ch4_DmxL,Zero		;

	lds	Reg0,TestChannel
	tst	Reg0
	breq	Modes_TestCh1
	cpi	Reg0,1
	breq	Modes_TestCh2
	cpi	Reg0,2
	breq	Modes_TestCh3
	cpi	Reg0,3
	breq	Modes_TestCh4

	ret

Modes_TestCh1:
	lds	Reg2,TestCh1H
	lds	Reg1,TestCh1L
	sts	Ch1_DmxH,Reg2
	sts	Ch1_DmxL,Reg1
	ret

Modes_TestCh2:
	lds	Reg2,TestCh2H
	lds	Reg1,TestCh2L
	sts	Ch2_DmxH,Reg2
	sts	Ch2_DmxL,Reg1
	ret

Modes_TestCh3:
	lds	Reg2,TestCh3H
	lds	Reg1,TestCh3L
	sts	Ch3_DmxH,Reg2
	sts	Ch3_DmxL,Reg1
	ret

Modes_TestCh4:
	lds	Reg2,TestCh4H
	lds	Reg1,TestCh4L
	sts	Ch4_DmxH,Reg2
	sts	Ch4_DmxL,Reg1
	ret

Modes_NoTestMode:

;* ------------------------------------------------------------------------
;* Data Fail:
;* ------------------------------------------------------------------------

Modes_DataFail:
	lds	Reg2,DataFailMin
	lds	Reg3,DataFailMax

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Modes_NoDataFail

	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	cpi	Reg0,0x01			; DataFail Hold?
	brne	Modes_NoDataFail		;

Modes_DataFailHold:
	ret
	
Modes_NoDataFail:
	lds	Reg4,DMX_Ch1		; Get all Input Channels
	lds	Reg5,DMX_Ch2		;
	lds	Reg6,DMX_Ch3		;
	lds	Reg7,DMX_Ch4		;
	lds	Reg8,DMX_Ch5		;
	lds	Reg9,DMX_Ch6		;
Modes_EndDataFail:

;* ------------------------------------------------------------------------
;* Spot On / Com Quality:
;* ------------------------------------------------------------------------

	sbrs	F_SpotOnActive,SpotOnActive
	rjmp	Modes_NoSpotOn

	ser	Reg0
	sbrc	F_QualityMode,QualityMode
	lds	Reg0,ComQuality255

	sbrc	F_TunableMode,TunableMode
	rjmp	SpotOnTunable

	lds	Reg1,IdentifyChannel
	tst	Reg1
	breq	SpotOn_Ch4
	cpi	Reg1,4
	breq	SpotOn_Ch4
	cpi	Reg1,3
	breq	SpotOn_Ch3
	cpi	Reg1,2
	breq	SpotOn_Ch2

SpotOn_Ch1:
	sts	Ch1_DmxH,Reg0
	sts	Ch1_DmxL,Reg0
	ret

SpotOn_Ch2:
	sts	Ch2_DmxH,Reg0
	sts	Ch2_DmxL,Reg0
	ret

SpotOn_Ch3:
	sts	Ch3_DmxH,Reg0
	sts	Ch3_DmxL,Reg0
	ret

SpotOn_Ch4:
	sts	Ch4_DmxH,Reg0
	sts	Ch4_DmxL,Reg0
	ret

SpotOnTunable:
	sts	Ch1_DmxH,Reg0
	sts	Ch1_DmxL,Reg0

	ser	Reg1
	lds	Reg0,CCTmode
	sbrs	Reg0,0
	lds	Reg1,EmitterCCT3000
	
	sts	Ch2_DmxH,Reg1
	sts	Ch2_DmxL,Reg1

	ret

Modes_NoSpotOn:

;* ------------------------------------------------------------------------

CalculateModes_:
	lds	Reg0,Blinktimer
	clr	Reg1
	sbrc	Reg0,4
	ser	Reg1
	
CheckDeviceTypes:
	lds	Reg0,Key				; Extended Table?
	cpi	Reg0,0xAB				;
	brne	Modes_MoodSpotWRGB			;
	lds	Reg0,Key+1				;
	cpi	Reg0,0xBA				;
	brne	Modes_MoodSpotWRGB			;

	lds	Reg0,ModeType
	rjmp	ModeTypes

Modes_MoodSpotWRGB:
	lds	Reg0,DeviceMode
	andi	Reg0,0x0F

ModeTypes:

;* ------------------------------------------------------------------------
;*  Mode M1: Master RGBW Mode (Master + 1:1):
;*   DMX1= Master
;*   DMX2= Red
;*   DMX3= Green
;*   DMX4= Blue
;*   DMX5= White
;*   Ch1= Red
;*   Ch2= Green
;*   Ch3= Blue
;*   Ch4= White
;* ------------------------------------------------------------------------

Mode_M1:
#ifndef MeasureTWTable
	cpse	Reg0,Zero
	rjmp	No_Mode_M1
#else
	cbr	F_TunableMode,(1<<TunableMode)	; Clear Flag: TunableMode
#endif
	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M1_Identify

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M1_

Mode_M1_Fail:
	clr	Reg1			; If Reg1= 0, FailMode= Off

	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M1_FailOff

Mode_M1_FailMax:
	lds	Reg1,IdentifyChannel
	tst	Reg1
	brne	Mode_M1_Fail_
	ldi	Reg1,4			; If not defined set to Ch4
Mode_M1_Fail_:				; If Reg1!= 0, FailMode= Max, Reg1= Channel

Mode_M1_FailOff:
	cpi	Reg1,1
	breq	Mode_M1_Ok1

	cp	Reg3,Reg5			; DMX2 to min
	brcc	Mode_M1_Ok2			;
	mov	Reg5,Reg3			;
Mode_M1_Ok1:				;
	cpi	Reg1,2
	breq	Mode_M1_Ok2

	cp	Reg3,Reg6			; DMX3 to min
	brcc	Mode_M1_Ok2			;
	mov	Reg6,Reg3			;
Mode_M1_Ok2:				;
	cpi	Reg1,3
	breq	Mode_M1_Ok3

	cp	Reg3,Reg7			; DMX4 to min
	brcc	Mode_M1_Ok3			;
	mov	Reg7,Reg3			;
Mode_M1_Ok3:				;
	cpi	Reg1,4
	breq	Mode_M1_Ok4

	cp	Reg3,Reg8			; DMX5 to min
	brcc	Mode_M1_Ok4			;
	mov	Reg8,Reg3			;
Mode_M1_Ok4:				;

	tst	Reg1			; If Reg1= 0, FailMode= Off
	breq	Mode_M1_			;

Mode_M1_FailMax_:
	cp	Reg4,Reg2			; DMX1 (Master) to max
	brcc	Mode_M1_Ok5			;
	mov	Reg4,Reg2			;
Mode_M1_Ok5:				;

	cpi	Reg1,2
	breq	Mode_M1_FailMaxCh2
	cpi	Reg1,3
	breq	Mode_M1_FailMaxCh3
	cpi	Reg1,4
	breq	Mode_M1_FailMaxCh4

Mode_M1_FailMaxCh1:
	cp	Reg5,Reg2			; DMX2 to max
	brcc	Mode_M1_Ok6			;
	mov	Reg5,Reg2			;
Mode_M1_Ok6:				;
	rjmp	Mode_M1_			;

Mode_M1_FailMaxCh2:
	cp	Reg6,Reg2			; DMX3 to max
	brcc	Mode_M1_Ok7			;
	mov	Reg6,Reg2			;
Mode_M1_Ok7:				;
	rjmp	Mode_M1_			;

Mode_M1_FailMaxCh3:
	cp	Reg7,Reg2			; DMX4 to max
	brcc	Mode_M1_Ok8			;
	mov	Reg7,Reg2			;
Mode_M1_Ok8:				;
	rjmp	Mode_M1_			;

Mode_M1_FailMaxCh4:
	cp	Reg8,Reg2			; DMX5 to max
	brcc	Mode_M1_Ok9			;
	mov	Reg8,Reg2			;
Mode_M1_Ok9:				;


Mode_M1_:
	mov	R1,Reg5
	mov	R0,Reg5
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch1_DmxH,R1
	sts	Ch1_DmxL,R0

	mov	R1,Reg6
	mov	R0,Reg6
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0

	mov	R1,Reg7
	mov	R0,Reg7
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch3_DmxH,R1
	sts	Ch3_DmxL,R0

	mov	R1,Reg8
	mov	R0,Reg8
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch4_DmxH,R1
	sts	Ch4_DmxL,R0

	ret

Mode_M1_Identify:
	lds	Reg0,IdentifyChannel
	tst	Reg0
	breq	Mode_M1_Identify4

	cpi	Reg0,4
	breq	Mode_M1_Identify4
	cpi	Reg0,3
	breq	Mode_M1_Identify3
	cpi	Reg0,2
	breq	Mode_M1_Identify2

Mode_M1_Identify1:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1
	ret

Mode_M1_Identify2:
	sts	Ch2_DmxH,Reg1
	sts	Ch2_DmxL,Reg1
	ret

Mode_M1_Identify3:
	sts	Ch3_DmxH,Reg1
	sts	Ch3_DmxL,Reg1
	ret

Mode_M1_Identify4:
	sts	Ch4_DmxH,Reg1
	sts	Ch4_DmxL,Reg1
	ret

No_Mode_M1:

;* ------------------------------------------------------------------------
;*  Mode M2: RGBW Mode (1:1):
;*   DMX1= Red
;*   DMX2= Green
;*   DMX3= Blue
;*   DMX4= White
;*   Ch1= Red
;*   Ch2= Green
;*   Ch3= Blue
;*   Ch4= White
;* ------------------------------------------------------------------------

Mode_M2:
	cpi	Reg0,1
	breq	Mode_M2_
	rjmp	No_Mode_M2

Mode_M2_:
	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M2_Identify

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M2__

Mode_M2_Fail:
	clr	Reg1			; If Reg1= 0, FailMode= Off

	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M2_FailOff

Mode_M2_FailMax:
	lds	Reg1,IdentifyChannel
	tst	Reg1
	brne	Mode_M2_Fail_
	ldi	Reg1,4			; If not defined set to Ch4
Mode_M2_Fail_:				; If Reg1!= 0, FailMode= Max, Reg1= Channel

Mode_M2_FailOff:
	cpi	Reg1,1
	breq	Mode_M2_Ok1

	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M2_Ok1			;
	mov	Reg4,Reg3			;
Mode_M2_Ok1:				;
	cpi	Reg1,2
	breq	Mode_M2_Ok2

	cp	Reg3,Reg5			; DMX2 to min
	brcc	Mode_M2_Ok2			;
	mov	Reg5,Reg3			;
Mode_M2_Ok2:				;
	cpi	Reg1,3
	breq	Mode_M2_Ok3

	cp	Reg3,Reg6			; DMX3 to min
	brcc	Mode_M2_Ok3			;
	mov	Reg6,Reg3			;
Mode_M2_Ok3:
	cpi	Reg1,4
	breq	Mode_M2_Ok4

	cp	Reg3,Reg7			; DMX4 to min
	brcc	Mode_M2_Ok4			;
	mov	Reg7,Reg3			;
Mode_M2_Ok4:

	tst	Reg1			; If Reg1= 0, FailMode= Off
	breq	Mode_M2__			;

	cpi	Reg1,2
	breq	Mode_M2_FailMaxCh2
	cpi	Reg1,3
	breq	Mode_M2_FailMaxCh3
	cpi	Reg1,4
	breq	Mode_M2_FailMaxCh4

Mode_M2_FailMaxCh1:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M2_Ok5			;
	mov	Reg4,Reg2			;
Mode_M2_Ok5:				;
	rjmp	Mode_M2__			;

Mode_M2_FailMaxCh2:
	cp	Reg5,Reg2			; DMX2 to max
	brcc	Mode_M2_Ok6			;
	mov	Reg5,Reg2			;
Mode_M2_Ok6:				;
	rjmp	Mode_M2__			;

Mode_M2_FailMaxCh3:
	cp	Reg6,Reg2			; DMX3 to max
	brcc	Mode_M2_Ok7			;
	mov	Reg6,Reg2			;
Mode_M2_Ok7:				;
	rjmp	Mode_M2__			;

Mode_M2_FailMaxCh4:
	cp	Reg7,Reg2			; DMX4 to max
	brcc	Mode_M2_Ok8			;
	mov	Reg7,Reg2			;
Mode_M2_Ok8:				;


Mode_M2__:
	sts	Ch1_DmxH,Reg4
	sts	Ch1_DmxL,Reg4

	sts	Ch2_DmxH,Reg5
	sts	Ch2_DmxL,Reg5

	sts	Ch3_DmxH,Reg6
	sts	Ch3_DmxL,Reg6

	sts	Ch4_DmxH,Reg7
	sts	Ch4_DmxL,Reg7

	ret

Mode_M2_Identify:
	lds	Reg0,IdentifyChannel
	tst	Reg0
	breq	Mode_M2_Identify4

	cpi	Reg0,4
	breq	Mode_M2_Identify4
	cpi	Reg0,3
	breq	Mode_M2_Identify3
	cpi	Reg0,2
	breq	Mode_M2_Identify2

Mode_M2_Identify1:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1
	ret

Mode_M2_Identify2:
	sts	Ch2_DmxH,Reg1
	sts	Ch2_DmxL,Reg1
	ret

Mode_M2_Identify3:
	sts	Ch3_DmxH,Reg1
	sts	Ch3_DmxL,Reg1
	ret

Mode_M2_Identify4:
	sts	Ch4_DmxH,Reg1
	sts	Ch4_DmxL,Reg1
	ret

	ret

No_Mode_M2:

;* ------------------------------------------------------------------------
;*  Mode M3: TrueTW Mode:
;*   DMX1= Level
;*   DMX2= CCT
;*   Ch1= Red
;*   Ch2= Green
;*   Ch3= Blue
;*   Ch4= White
;* ------------------------------------------------------------------------

Mode_M3:
	cpi	Reg0,2
	brne	No_Mode_M3

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M3_Identify

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M3_

Mode_M3_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M3_FailOff

Mode_M3_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M3_Ok1			;
	mov	Reg4,Reg2			;
Mode_M3_Ok1:				;

	cp	Reg5,Reg2			; DMX2 to max
	brcc	Mode_M3_Ok2			;
	mov	Reg5,Reg2			;
Mode_M3_Ok2:				;
	rjmp	Mode_M3_

Mode_M3_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M3_Ok3			;
	mov	Reg4,Reg3			;
Mode_M3_Ok3:				;

Mode_M3_:
	sts	Ch1_DmxH,Reg4
	sts	Ch1_DmxL,Reg4

	mov	R1,Reg5
	mov	R0,Reg5
	lds	Reg0,EmitterCCT4000
	lds	Reg1,CCTmode
	sbrs	Reg1,0
	mul	R1,Reg0
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0
	
	ret

Mode_M3_Identify:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1

	ser	Reg0
	lds	Reg1,CCTmode
	sbrs	Reg1,0
	lds	Reg0,EmitterCCT4000
	sts	Ch2_DmxH,Reg0
	sts	Ch2_DmxL,Reg0
	
	ret
No_Mode_M3:

;* ------------------------------------------------------------------------
;*  Mode M4: TrueWD Mode:
;*   DMX1= Level
;*   Ch1= Red
;*   Ch2= Green
;*   Ch3= Blue
;*   Ch4= White
;* ------------------------------------------------------------------------

Mode_M4:
	cpi	Reg0,3
	brne	No_Mode_M4

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M4_Identify

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M4_

Mode_M4_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M4_FailOff

Mode_M4_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M4_Ok1			;
	mov	Reg4,Reg2			;
Mode_M4_Ok1:				;

	cp	Reg5,Reg2			; DMX2 to max
	brcc	Mode_M4_Ok2			;
	mov	Reg5,Reg2			;
Mode_M4_Ok2:				;

	rjmp	Mode_M4_

Mode_M4_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M4_Ok3			;
	mov	Reg4,Reg3			;
Mode_M4_Ok3:				;

Mode_M4_:
	sts	Ch1_DmxH,Reg4
	sts	Ch1_DmxL,Reg4

	clr	Reg2
	lds	Reg1,CCTmode
	sbrc	Reg1,1
	ldi	Reg2,40
	sbrc	Reg1,2
	ldi	Reg2,80

	lds	Reg0,EmitterCCT3000
	sub	Reg0,Reg2
	mul	Reg0,Reg4
	add	R1,Reg2
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0
		
	ret

Mode_M4_Identify:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1

	lds	Reg0,EmitterCCT3000
	sts	Ch2_DmxH,Reg0
	sts	Ch2_DmxL,Reg0
	
	ret
No_Mode_M4:

;* ------------------------------------------------------------------------
;*  Mode M5: Dynamic Auto 6 Channel:
;*   DMX1= Master
;*   DMX2= CCT
;*   DMX3= Red
;*   DMX4= Green
;*   DMX5= Blue
;*   DMX6= White
;*   Ch1= Red
;*   Ch2= Green
;*   Ch3= Blue
;*   Ch4= White
;* ------------------------------------------------------------------------

Mode_M5:
	cpi	Reg0,4
	breq	Mode_M5_
	rjmp	No_Mode_M5

Mode_M5_:
	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M5__

	sbrc	F_TunableMode,TunableMode
	rjmp	Mode_M5_TrueTW
	rjmp	Mode_M5_MRGBW

Mode_M5__:
	cp	Reg6,Zero
	cpc	Reg7,Zero
	cpc	Reg8,Zero
	cpc	Reg9,Zero
	breq	Mode_M5_TrueTW

	rjmp	Mode_M5_MRGBW

;* ------------------------------------------------------------------------

Mode_M5_TrueTW:
	sbrc	F_TunableMode,TunableMode
	rjmp	Mode_M5_TrueTW_

	lds	Reg0,PrevCCT
	sts	PrevCCT,Reg5

	cp	Reg0,Reg5
	breq	Mode_M5_MRGBW

	sbrc	F_TunableMode,TunableMode	; Set TunableMode
	rjmp	Mode_M5_TWok		;

	sbr	F_TunableMode,(1<<TunableMode)	;
	call	CalculateMaxCurrent		;
Mode_M5_TWok:

Mode_M5_TrueTW_:
	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M5_TrueTW_Identify

	sbrc	F_PCControl,PCControl
	rjmp	Mode_M5_TrueTW__

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M5_TrueTW__

Mode_M5_TrueTW_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M5_TrueTW_FailOff

Mode_M5_TrueTW_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M5_TrueTW_Ok1		;
	mov	Reg4,Reg2			;
Mode_M5_TrueTW_Ok1:				;

	cp	Reg5,Reg2			; DMX2 to max
	brcc	Mode_M5_TrueTW_Ok2		;
	mov	Reg5,Reg2			;
Mode_M5_TrueTW_Ok2:				;
	rjmp	Mode_M5_TrueTW__

Mode_M5_TrueTW_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M5_TrueTW_Ok3		;
	mov	Reg4,Reg3			;
Mode_M5_TrueTW_Ok3:				;

Mode_M5_TrueTW__:
	sts	Ch1_DmxH,Reg4
	sts	Ch1_DmxL,Reg4

	mov	R1,Reg5
	mov	R0,Reg5
	lds	Reg0,EmitterCCT4000
	lds	Reg1,CCTmode
	sbrs	Reg1,0
	mul	R1,Reg0
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0
	
	ret

Mode_M5_TrueTW_Identify:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1

	ser	Reg0
	lds	Reg1,CCTmode
	sbrs	Reg1,0
	lds	Reg0,EmitterCCT4000
	sts	Ch2_DmxH,Reg0
	sts	Ch2_DmxL,Reg0
	
	ret

;* ------------------------------------------------------------------------

Mode_M5_MRGBW:
	sts	PrevCCT,Reg5

	sbrs	F_TunableMode,TunableMode	; Clear TunableMode
	rjmp	Mode_M5_RGBWok		;

	cbr	F_TunableMode,(1<<TunableMode)	;
	call	CalculateMaxCurrent		;
Mode_M5_RGBWok:

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M5_MRGBW_Identify

	sbrc	F_PCControl,PCControl
	rjmp	Mode_M5_MRGBW_

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M5_MRGBW_

Mode_M5_MRGBW_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M5_MRGBW_FailOff

Mode_M5_MRGBW_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M5_MRGBW_Ok1		;
	mov	Reg4,Reg2			;
Mode_M5_MRGBW_Ok1:				;

	cp	Reg3,Reg5			; DMX2 to min
	brcc	Mode_M5_MRGBW_Ok2		;
	mov	Reg5,Reg3			;
Mode_M5_MRGBW_Ok2:				;

	cp	Reg3,Reg6			; DMX3 to min
	brcc	Mode_M5_MRGBW_Ok3		;
	mov	Reg6,Reg3			;
Mode_M5_MRGBW_Ok3:				;

	cp	Reg3,Reg7			; DMX4 to min
	brcc	Mode_M5_MRGBW_Ok4		;
	mov	Reg7,Reg3			;
Mode_M5_MRGBW_Ok4:				;

	cp	Reg3,Reg8			; DMX5 to min
	brcc	Mode_M5_MRGBW_Ok5		;
	mov	Reg8,Reg3			;
Mode_M5_MRGBW_Ok5:				;

	cp	Reg9,Reg2			; DMX6 to max
	brcc	Mode_M5_MRGBW_Ok6		;
	mov	Reg9,Reg2			;
Mode_M5_MRGBW_Ok6:				;

	rjmp	Mode_M5_MRGBW_

Mode_M5_MRGBW_FailOff:
	cp	Reg3,Reg4
	brcc	Mode_M5_MRGBW_
	mov	Reg4,Reg3

Mode_M5_MRGBW_:
	mov	R1,Reg6
	mov	R0,Reg6
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch1_DmxH,R1
	sts	Ch1_DmxL,R0

	mov	R1,Reg7
	mov	R0,Reg7
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0

	mov	R1,Reg8
	mov	R0,Reg8
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch3_DmxH,R1
	sts	Ch3_DmxL,R0

	mov	R1,Reg9
	mov	R0,Reg9
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch4_DmxH,R1
	sts	Ch4_DmxL,R0

	ret

Mode_M5_MRGBW_Identify:
	sts	Ch4_DmxH,Reg1
	sts	Ch4_DmxL,Reg1

	ret

No_Mode_M5:

;* ------------------------------------------------------------------------
;*  Mode M6: Dynamic Select 6 Channel:
;*   DMX1= Master
;*   DMX2= Red
;*   DMX3= Green
;*   DMX4= Blue
;*   DMX5= CCT/White
;*   DMX6= Control
;*   Ch1= Red
;*   Ch2= Green
;*   Ch3= Blue
;*   Ch4= White
;* ------------------------------------------------------------------------

Mode_M6:
	cpi	Reg0,5
	breq	Mode_M6_
	rjmp	No_Mode_M6

Mode_M6_:
	sts	MasterChannel,Reg4

	mov	Reg0,Reg9
	sts	ControlChannel,Reg0

	cpi	Reg0,81
	brcs	Mode_M6_TrueWD

	cpi	Reg0,90
	brcs	Mode_M6_NoSel

	cpi	Reg0,161
	brcs	Mode_M6_TTW

	cpi	Reg0,170
	brcs	Mode_M6_NoSel

	rjmp	Mode_M6_MRGBW

Mode_M6_TTW:
	rjmp	Mode_M6_TrueTW

Mode_M6_NoSel:
	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	Mode_M6_NoSel_
	ret

Mode_M6_NoSel_:
	sts	ControlTimeout,Zero

	tst	Reg0
	breq	Mode_M6_TrueWD_

	cpi	Reg0,1
	breq	Mode_M6_TTW_

	rjmp	Mode_M6_MRGBW_

Mode_M6_TTW_:
	rjmp	Mode_M6_TrueTW_

;* ------------------------------------------------------------------------

Mode_M6_TrueWD:
	sts	ControlMode_,Zero

	lds	zl,MasterCounter
	cpi	zl,50
	brcs	Mode_M6_TrueWD____

	sts	ControlTimeout,Zero
	sts	ControlMode,Zero		; Master 0: switch to WD at once (V3.20; was Reg0)

Mode_M6_TrueWD____:
	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	Mode_M6_TrueWD_____
	rjmp	End_Mode_M6_TrueWD

Mode_M6_TrueWD_____:
	tst	Reg0
	breq	Mode_M6_TrueWD_

	lds	zl,ControlTimeout
	tst	zl
	brne	Mode_M6_TrueWDwait

	ldi	zl,Control_Timeout
	sts	ControlTimeout,zl

Mode_M6_TrueWDwait:
	ldi	zl,1
	cpse	Reg0,zl
	rjmp	Mode_M6_MRGBW_
	rjmp	Mode_M6_TrueTW_
		
Mode_M6_TrueWD_:
	sbrc	F_TunableMode,TunableMode	; Set TunableMode
	rjmp	Mode_M6_TWok		;

	sbr	F_TunableMode,(1<<TunableMode)	;
	call	CalculateMaxCurrent		;
Mode_M6_TWok:

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M6_TrueWD_Identify

	sbrc	F_PCControl,PCControl
	rjmp	Mode_M6_TrueWD__

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M6_TrueWD__

Mode_M6_TrueWD_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M6_TrueWD_FailOff

Mode_M6_TrueWD_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M6_Ok1			;
	mov	Reg4,Reg2			;
Mode_M6_Ok1:				;
	rjmp	Mode_M6_TrueWD__

Mode_M6_TrueWD_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M6_Ok2			;
	mov	Reg4,Reg3			;
Mode_M6_Ok2:

Mode_M6_TrueWD__:
	sts	Ch1_DmxH,Reg4
	sts	Ch1_DmxL,Reg4

	clr	Reg2
	lds	Reg1,CCTmode
	sbrc	Reg1,1
	ldi	Reg2,40
	sbrc	Reg1,2
	ldi	Reg2,80

	lds	Reg0,EmitterCCT3000
	sub	Reg0,Reg2
	mul	Reg0,Reg4
	add	R1,Reg2
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0

	ret

Mode_M6_TrueWD_Identify:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1

	lds	Reg0,EmitterCCT3000
	sts	Ch2_DmxH,Reg0
	sts	Ch2_DmxL,Reg0

End_Mode_M6_TrueWD:	
	ret

;* ------------------------------------------------------------------------

Mode_M6_TrueTW:
	ldi	Reg0,1
	sts	ControlMode_,Reg0

	lds	zl,MasterCounter
	cpi	zl,50
	brcs	Mode_M6_TrueTW____

	sts	ControlTimeout,Zero
	sts	ControlMode,Reg0

Mode_M6_TrueTW____:
	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	Mode_M6_TrueTW___
	rjmp	End_Mode_M6_TrueTW	

Mode_M6_TrueTW___:		
	cpi	Reg0,1
	breq	Mode_M6_TrueTW_

	lds	zl,ControlTimeout
	tst	zl
	brne	Mode_M6_TrueTWwait

	ldi	zl,Control_Timeout
	sts	ControlTimeout,zl
Mode_M6_TrueTWwait:

	cpse	Reg0,Zero
	rjmp	Mode_M6_MRGBW_
	rjmp	Mode_M6_TrueWD_

Mode_M6_TrueTW_:
	sbrc	F_TunableMode,TunableMode	; Set TunableMode
	rjmp	Mode_M6_TWok2		;

	sbr	F_TunableMode,(1<<TunableMode)	;
	call	CalculateMaxCurrent		;
Mode_M6_TWok2:

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M6_TrueTW_Identify

	sbrc	F_PCControl,PCControl
	rjmp	Mode_M6_TrueTW__

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M6_TrueTW__

Mode_M6_TrueTW_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M6_TrueTW_FailOff

Mode_M6_TrueTW_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M6_Ok3			;
	mov	Reg4,Reg2			;
Mode_M6_Ok3:				;

	cp	Reg8,Reg2			; DMX5 to max
	brcc	Mode_M6_Ok4			;
	mov	Reg8,Reg2			;
Mode_M6_Ok4:				;
	rjmp	Mode_M6_TrueTW__

Mode_M6_TrueTW_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M6_Ok5			;
	mov	Reg4,Reg3			;
Mode_M6_Ok5:

Mode_M6_TrueTW__:
	sts	Ch1_DmxH,Reg4
	sts	Ch1_DmxL,Reg4

	mov	R1,Reg8
	mov	R0,Reg8
	lds	Reg0,EmitterCCT4000
	lds	Reg1,CCTmode
	sbrs	Reg1,0
	mul	R1,Reg0
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0

	ret

Mode_M6_TrueTW_Identify:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1

	ser	Reg0
	lds	Reg1,CCTmode
	sbrs	Reg1,0
	lds	Reg0,EmitterCCT4000
	sts	Ch2_DmxH,Reg0
	sts	Ch2_DmxL,Reg0

End_Mode_M6_TrueTW:
	ret
	
;* ------------------------------------------------------------------------

Mode_M6_MRGBW:
	ldi	Reg0,2
	sts	ControlMode_,Reg0

	lds	zl,MasterCounter
	cpi	zl,50
	brcs	Mode_M6_MRGBW____

	sts	ControlTimeout,Zero
	sts	ControlMode,Reg0

Mode_M6_MRGBW____:
	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	Mode_M6_MRGBW_	
	rjmp	End_Mode_M6_MRGBW

Mode_M6_MRGBW_:
	cpi	Reg0,2
	breq	Mode_M6_MRGBW__

	lds	zl,ControlTimeout
	tst	zl
	brne	Mode_M6_MRGBWwait

	ldi	zl,Control_Timeout
	sts	ControlTimeout,zl
Mode_M6_MRGBWwait:

	ldi	zl,1
	cpse	Reg0,zl
	rjmp	Mode_M6_TrueWD_
	rjmp	Mode_M6_TrueTW_		; Was Mode_M6_TrueTW__ (V3.20)

Mode_M6_MRGBW__:
	sbrs	F_TunableMode,TunableMode	; Clear TunableMode
	rjmp	Mode_M6_RGBWok		;

	cbr	F_TunableMode,(1<<TunableMode)	;
	call	CalculateMaxCurrent		;
Mode_M6_RGBWok:

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M6_MRGBW_Identify

	sbrc	F_PCControl,PCControl
	rjmp	Mode_M6_MRGBW___

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M6_MRGBW___

Mode_M6_MRGBW_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M6_MRGBW_FailOff

Mode_M6_MRGBW_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M6_Ok6			;
	mov	Reg4,Reg2			;
Mode_M6_Ok6:				;

	cp	Reg3,Reg5			; DMX2 to min
	brcc	Mode_M6_Ok7			;
	mov	Reg5,Reg3			;
Mode_M6_Ok7:				;

	cp	Reg3,Reg6			; DMX3 to min
	brcc	Mode_M6_Ok8			;
	mov	Reg6,Reg3			;
Mode_M6_Ok8:				;

	cp	Reg3,Reg7			; DMX4 to min
	brcc	Mode_M6_Ok9			;
	mov	Reg7,Reg3			;
Mode_M6_Ok9:				;

	cp	Reg8,Reg2			; DMX5 to max
	brcc	Mode_M6_Ok10		;
	mov	Reg8,Reg2			;
Mode_M6_Ok10:				;
	rjmp	Mode_M6_MRGBW___

Mode_M6_MRGBW_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M6_Ok11		;
	mov	Reg4,Reg3			;
Mode_M6_Ok11:				;

Mode_M6_MRGBW___:
	mov	R1,Reg5
	mov	R0,Reg5
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch1_DmxH,R1
	sts	Ch1_DmxL,R0

	mov	R1,Reg6
	mov	R0,Reg6
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0

	mov	R1,Reg7
	mov	R0,Reg7
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch3_DmxH,R1
	sts	Ch3_DmxL,R0

	mov	R1,Reg8
	mov	R0,Reg8
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch4_DmxH,R1
	sts	Ch4_DmxL,R0

	ret

Mode_M6_MRGBW_Identify:
	sts	Ch4_DmxH,Reg1
	sts	Ch4_DmxL,Reg1

End_Mode_M6_MRGBW:	
	ret
No_Mode_M6:

;* ------------------------------------------------------------------------
;*  Mode M7: Dynamic Select 7 Channel:
;*   DMX1= Master
;*   DMX2= CCT
;*   DMX3= Red
;*   DMX4= Green
;*   DMX5= Blue
;*   DMX6= White
;*   DMX7= Control
;*   Ch1= Red
;*   Ch2= Green
;*   Ch3= Blue
;*   Ch4= White
;* ------------------------------------------------------------------------

Mode_M7:
	cpi	Reg0,6
	breq	Mode_M7_
	rjmp	No_Mode_M7

Mode_M7_:
	sts	MasterChannel,Reg4

	lds	Reg0,DMX_Ch7
	sts	ControlChannel,Reg0

	cpi	Reg0,81
	brcs	Mode_M7_TrueWD

	cpi	Reg0,90
	brcs	Mode_M7_NoSel

	cpi	Reg0,161
	brcs	Mode_M7_TTW

	cpi	Reg0,170
	brcs	Mode_M7_NoSel

	rjmp	Mode_M7_MRGBW

Mode_M7_TTW:
	rjmp	Mode_M7_TrueTW

Mode_M7_NoSel:
	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	Mode_M7_NoSel_
	ret

Mode_M7_NoSel_:
	sts	ControlTimeout,Zero

	tst	Reg0
	breq	Mode_M7_TrueWD_

	cpi	Reg0,1
	breq	Mode_M7_TTW_

	rjmp	Mode_M7_MRGBW_

Mode_M7_TTW_:
	rjmp	Mode_M7_TrueTW_

;* ------------------------------------------------------------------------

Mode_M7_TrueWD:
	sts	ControlMode_,Zero

	lds	zl,MasterCounter
	cpi	zl,50
	brcs	Mode_M7_TrueWD___

	sts	ControlTimeout,Zero
	sts	ControlMode,Zero		; Master 0: switch to WD at once (V3.20; was Reg0)

Mode_M7_TrueWD___:
	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	Mode_M7_TrueWD____
	rjmp	End_Mode_M7_TrueWD

Mode_M7_TrueWD____:
	tst	Reg0
	breq	Mode_M7_TrueWD_

	lds	zl,ControlTimeout
	tst	zl
	brne	Mode_M7_TrueWDwait

	ldi	zl,Control_Timeout
	sts	ControlTimeout,zl

Mode_M7_TrueWDwait:
	cpi	Reg0,1
	brne	Mode_M7_TrueWDwait_
	rjmp	Mode_M7_TrueTW_

Mode_M7_TrueWDwait_:
	rjmp	Mode_M7_MRGBW_
		
Mode_M7_TrueWD_:
	sbrc	F_TunableMode,TunableMode	; Set TunableMode
	rjmp	Mode_M7_TWok		;

	sbr	F_TunableMode,(1<<TunableMode)	;
	call	CalculateMaxCurrent		;
Mode_M7_TWok:

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M7_TrueWD_Identify

	sbrc	F_PCControl,PCControl
	rjmp	Mode_M7_TrueWD__

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M7_TrueWD__

Mode_M7_TrueWD_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M7_TrueWD_FailOff

Mode_M7_TrueWD_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M7_Ok1			;
	mov	Reg4,Reg2			;
Mode_M7_Ok1:				;
	rjmp	Mode_M7_TrueWD__

Mode_M7_TrueWD_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M7_Ok2			;
	mov	Reg4,Reg3			;
Mode_M7_Ok2:

Mode_M7_TrueWD__:
	sts	Ch1_DmxH,Reg4
	sts	Ch1_DmxL,Reg4

	clr	Reg2
	lds	Reg1,CCTmode
	sbrc	Reg1,1
	ldi	Reg2,40
	sbrc	Reg1,2
	ldi	Reg2,80

	lds	Reg0,EmitterCCT3000
	sub	Reg0,Reg2
	mul	Reg0,Reg4
	add	R1,Reg2
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0
	
	ret

Mode_M7_TrueWD_Identify:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1

	lds	Reg0,EmitterCCT3000
	sts	Ch2_DmxH,Reg0
	sts	Ch2_DmxL,Reg0
	
End_Mode_M7_TrueWD:
	ret

;* ------------------------------------------------------------------------

Mode_M7_TrueTW:
	ldi	Reg0,1
	sts	ControlMode_,Reg0

	lds	zl,MasterCounter
	cpi	zl,50
	brcs	Mode_M7_TrueTW____

	sts	ControlTimeout,Zero
	sts	ControlMode,Reg0

Mode_M7_TrueTW____:
	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	Mode_M7_TrueTW___
	rjmp	End_Mode_M7_TrueTW	

Mode_M7_TrueTW___:		
	cpi	Reg0,1
	breq	Mode_M7_TrueTW_

	lds	zl,ControlTimeout
	tst	zl
	brne	Mode_M7_TrueTWwait

	ldi	zl,Control_Timeout
	sts	ControlTimeout,zl
Mode_M7_TrueTWwait:

	cpse	Reg0,Zero
	rjmp	Mode_M7_MRGBW_
	rjmp	Mode_M7_TrueWD_

Mode_M7_TrueTW_:
	sbrc	F_TunableMode,TunableMode	; Set TunableMode
	rjmp	Mode_M7_TWok2		;

	sbr	F_TunableMode,(1<<TunableMode)	;
	call	CalculateMaxCurrent		;
Mode_M7_TWok2:

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M7_TrueTW_Identify

	sbrc	F_PCControl,PCControl
	rjmp	Mode_M7_TrueTW__

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M7_TrueTW__

Mode_M7_TrueTW_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M7_TrueTW_FailOff

Mode_M7_TrueTW_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M7_Ok3			;
	mov	Reg4,Reg2			;
Mode_M7_Ok3:				;

	cp	Reg8,Reg2			; DMX5 to max
	brcc	Mode_M7_Ok4			;
	mov	Reg8,Reg2			;
Mode_M7_Ok4:				;
	rjmp	Mode_M7_TrueTW__

Mode_M7_TrueTW_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M7_Ok5			;
	mov	Reg4,Reg3			;
Mode_M7_Ok5:

Mode_M7_TrueTW__:
	sts	Ch1_DmxH,Reg4
	sts	Ch1_DmxL,Reg4

	mov	R1,Reg5
	mov	R0,Reg5
	lds	Reg0,EmitterCCT4000
	lds	Reg1,CCTmode
	sbrs	Reg1,0
	mul	R1,Reg0
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0

	ret

Mode_M7_TrueTW_Identify:
	sts	Ch1_DmxH,Reg1
	sts	Ch1_DmxL,Reg1

	sts	Ch2_DmxH,FF
	sts	Ch2_DmxL,FF

End_Mode_M7_TrueTW:
	ret
	
;* ------------------------------------------------------------------------

Mode_M7_MRGBW:
	ldi	Reg0,2
	sts	ControlMode_,Reg0

	lds	zl,MasterCounter
	cpi	zl,50
	brcs	Mode_M7_MRGBW____

	sts	ControlTimeout,Zero
	sts	ControlMode,Reg0

Mode_M7_MRGBW____:
	lds	Reg0,ControlMode
	cp	Reg0,FF
	brne	Mode_M7_MRGBW_	
	rjmp	End_Mode_M7_MRGBW

Mode_M7_MRGBW_:
	cpi	Reg0,2
	breq	Mode_M7_MRGBW__

	lds	zl,ControlTimeout
	tst	zl
	brne	Mode_M7_MRGBWwait

	ldi	zl,Control_Timeout
	sts	ControlTimeout,zl
Mode_M7_MRGBWwait:

	ldi	zl,1
	cpse	Reg0,zl
	rjmp	Mode_M7_TrueWD_
	rjmp	Mode_M7_TrueTW_

Mode_M7_MRGBW__:
	sbrs	F_TunableMode,TunableMode	; Clear TunableMode
	rjmp	Mode_M7_RGBWok		;

	cbr	F_TunableMode,(1<<TunableMode)	;
	call	CalculateMaxCurrent		;
Mode_M7_RGBWok:

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	Mode_M7_MRGBW_Identify

	sbrc	F_PCControl,PCControl
	rjmp	Mode_M7_MRGBW___

	cp	Reg2,Zero
	cpc	Reg3,FF
	breq	Mode_M7_MRGBW___

Mode_M7_MRGBW_Fail:
	lds	Reg0,DataFailMode
	sbrs	F_StartUp,StartUp		; Operation failmode in high nibble
	swap	Reg0			;
	andi	Reg0,0x0F			; Mask high nibble
	breq	Mode_M7_MRGBW_FailOff

Mode_M7_MRGBW_FailMax:
	cp	Reg4,Reg2			; DMX1 to max
	brcc	Mode_M7_Ok6			;
	mov	Reg4,Reg2			;
Mode_M7_Ok6:				;

	cp	Reg3,Reg6			; DMX3 to min
	brcc	Mode_M7_Ok7			;
	mov	Reg6,Reg3			;
Mode_M7_Ok7:				;

	cp	Reg3,Reg7			; DMX4 to min
	brcc	Mode_M7_Ok8			;
	mov	Reg7,Reg3			;
Mode_M7_Ok8:				;

	cp	Reg3,Reg8			; DMX5 to min
	brcc	Mode_M7_Ok9			;
	mov	Reg8,Reg3			;
Mode_M7_Ok9:				;

	cp	Reg9,Reg2			; DMX6 to max
	brcc	Mode_M7_Ok10		;
	mov	Reg9,Reg2			;
Mode_M7_Ok10:				;
	rjmp	Mode_M7_MRGBW___

Mode_M7_MRGBW_FailOff:
	cp	Reg3,Reg4			; DMX1 to min
	brcc	Mode_M7_Ok11		;
	mov	Reg4,Reg3			;
Mode_M7_Ok11:				;

Mode_M7_MRGBW___:
	mov	R1,Reg6
	mov	R0,Reg6
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch1_DmxH,R1
	sts	Ch1_DmxL,R0

	mov	R1,Reg7
	mov	R0,Reg7
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch2_DmxH,R1
	sts	Ch2_DmxL,R0

	mov	R1,Reg8
	mov	R0,Reg8
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch3_DmxH,R1
	sts	Ch3_DmxL,R0

	mov	R1,Reg9
	mov	R0,Reg9
	cpse	Reg4,FF
	mul	R1,Reg4
	sts	Ch4_DmxH,R1
	sts	Ch4_DmxL,R0

	ret

Mode_M7_MRGBW_Identify:
	sts	Ch4_DmxH,Reg1
	sts	Ch4_DmxL,Reg1

End_Mode_M7_MRGBW:	
	ret

No_Mode_M7:

;* ------------------------------------------------------------------------

	ret
	
;* ------------------------------------------------------------------------
;*  End of Modes
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  Function  :CalculateDIM
;*  Purpose   :Calculate DIM values
;*  Arguments :DIM_Ch1, DIM_Ch2, DIM_Ch3, DIM_Ch4
;*  Uses      :-
;*  Returns   :Channel1_HML, Channel2_HML, Channel3_HML, Channel4_HML
;* ------------------------------------------------------------------------
CalculateDIM:

;* ------------------------------------------------------------------------
;*  LowPass Filter DIM Channel1 Value:
;* ------------------------------------------------------------------------

	lds	zh,Ch1_DmxH			; Get latest DMX Dimming value
	lds	zl,Ch1_DmxL			;

	lds	Reg1,DIM_Ch1_Filt_H		; Get current filter output
	lds	Reg0,DIM_Ch1_Filt_L		;

	ldi	Reg2,DMX_DimSpeed		; Get Filter TimeConstant
	sbrc	F_TunableMode,TunableMode	; Dim faster in RGBW or TestMode
	sbrc	F_IdentifyActive,IdentifyActive	; Dim faster in Identify
	dec	Reg2			;
	call	Filter_LP			;

	sts	DIM_Ch1_Filt_H,Reg1		; Store 16bit Filter output
	sts	DIM_Ch1_Filt_L,Reg0		;

	ldi	zh,high(2*DimCurve)		; Start of DimmingTable
	ldi	zl,low(2*DimCurve)		;

	sbrs	F_TestMode,TestMode
	call	Interpolate16
	
	sts	Ch1_DimH,Reg1
	sts	Ch1_DimL,Reg0

	sts	Master_DimH,Reg1
	sts	Master_DimL,Reg0

;* ------------------------------------------------------------------------
;*  LowPass Filter DIM Channel2 Value:
;* ------------------------------------------------------------------------

	lds	zh,Ch2_DmxH			; Get latest DMX Dimming value
	lds	zl,Ch2_DmxL			;

	lds	Reg1,DIM_Ch2_Filt_H		; Get current filter output
	lds	Reg0,DIM_Ch2_Filt_L		;

	ldi	Reg2,DMX_DimSpeed		; Get Filter TimeConstant
	sbrc	F_TunableMode,TunableMode	; Dim faster in RGBW or TestMode
	sbrc	F_IdentifyActive,IdentifyActive	; Dim faster in Identify
	dec	Reg2			;
	call	Filter_LP			;

	sts	DIM_Ch2_Filt_H,Reg1		; Store 16bit Filter output
	sts	DIM_Ch2_Filt_L,Reg0		;

	ldi	zh,high(2*DimCurve)		; Start of DimmingTable
	ldi	zl,low(2*DimCurve)		;

	sbrs	F_TestMode,TestMode
	call	Interpolate16
	
	sts	Ch2_DimH,Reg1
	sts	Ch2_DimL,Reg0

;* ------------------------------------------------------------------------
;*  LowPass Filter DIM Channel3 Value:
;* ------------------------------------------------------------------------

	lds	zh,Ch3_DmxH			; Get latest DMX Dimming value
	lds	zl,Ch3_DmxL			;

	lds	Reg1,DIM_Ch3_Filt_H		; Get current filter output
	lds	Reg0,DIM_Ch3_Filt_L		;

	ldi	Reg2,DMX_DimSpeed		; Get Filter TimeConstant
	sbrc	F_TunableMode,TunableMode	; Dim faster in RGBW or TestMode
	sbrc	F_IdentifyActive,IdentifyActive	; Dim faster in Identify
	dec	Reg2			;
	call	Filter_LP			;

	sts	DIM_Ch3_Filt_H,Reg1		; Store 16bit Filter output
	sts	DIM_Ch3_Filt_L,Reg0		;

	ldi	zh,high(2*DimCurve)		; Start of DimmingTable
	ldi	zl,low(2*DimCurve)		;

	sbrs	F_TestMode,TestMode
	call	Interpolate16
	
	sts	Ch3_DimH,Reg1
	sts	Ch3_DimL,Reg0

;* ------------------------------------------------------------------------
;*  LowPass Filter DIM Channel4 Value:
;* ------------------------------------------------------------------------

	lds	zh,Ch4_DmxH			; Get latest DMX Dimming value
	lds	zl,Ch4_DmxL			;

	lds	Reg1,DIM_Ch4_Filt_H		; Get current filter output
	lds	Reg0,DIM_Ch4_Filt_L		;

	ldi	Reg2,DMX_DimSpeed		; Get Filter TimeConstant
	sbrc	F_TunableMode,TunableMode	; Dim faster in RGBW or TestMode
	sbrc	F_IdentifyActive,IdentifyActive	; Dim faster in Identify
	dec	Reg2			;
	call	Filter_LP			;

	sts	DIM_Ch4_Filt_H,Reg1		; Store 16bit Filter output
	sts	DIM_Ch4_Filt_L,Reg0		;

	ldi	zh,high(2*DimCurve)		; Start of DimmingTable
	ldi	zl,low(2*DimCurve)		;

	sbrs	F_TestMode,TestMode
	call	Interpolate16
	
	sts	Ch4_DimH,Reg1
	sts	Ch4_DimL,Reg0

;* ------------------------------------------------------------------------
;*  Calculate changeover Mode:
;* ------------------------------------------------------------------------

	sbrc	F_IdentifyActive,IdentifyActive
	rjmp	END_TWChangeOver

	lds	Reg0,ModeFlagsL
	sbrs	Reg0,ModeChangeOver
	rjmp	END_TWChangeOver
		
	lds	Reg3,Ch1_DimH		; Get Filtered Intensity
	lds	Reg2,Ch1_DimL		;

	sts	XO_DacH,Reg3
	sts	XO_DacL,Reg2

	lds	Reg5,Ch2_DimH		; Get Filtered Color
	lds	Reg4,Ch2_DimL		;

	call	Mul_16x16			; Calculate CoolWhite value
	sts	Ch3_DimH,Reg3		; Store 16bit CoolWhite value
	sts	Ch3_DimL,Reg2		;
	sts	Ch4_DimH,Reg3		; Store 16bit CoolWhite value
	sts	Ch4_DimL,Reg2		;

	lds	Reg5,Ch1_DimH		; Get filtered Intensity
	lds	Reg4,Ch1_DimL		;

	com	Reg3			; Complement for WarmWhite
	com	Reg2			;

	call	Mul_16x16			; Calculate 16bit WarmWhite value
	sts	Ch1_DimH,Reg3		;
	sts	Ch1_DimL,Reg2		;
	sts	Ch2_DimH,Reg3		;
	sts	Ch2_DimL,Reg2		;
END_TWChangeOver:

;* ------------------------------------------------------------------------

	sbrs	F_TunableMode,TunableMode
	ret

;* ------------------------------------------------------------------------
;*  Tunable Mode:
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  Calculate Red DIM value:
;* ------------------------------------------------------------------------

	ldi	zh,high(TableCh1)		; Start of Red ColorTable
	ldi	zl,low(TableCh1)		;

	lds	Reg1,DIM_Ch2_Filt_H		; Get filtered DMX color value
	lds	Reg0,DIM_Ch2_Filt_L
	add	zl,Reg1			; Add DMX color value for 8 bit table index
	adc	zh,Zero			;

	call	InterpolateColor		; Reg3:Reg2= Interpolated Output
	
	lds	Reg5,Master_DimH		; Get filtered DMX Level
	lds	Reg4,Master_DimL		;

	call	Mul_16x16
	sts	Ch1_DimH,Reg3
	sts	Ch1_DimL,Reg2

;* ------------------------------------------------------------------------
;*  Calculate Green DIM value:
;* ------------------------------------------------------------------------

	inc	zh			; Increment to Green Table

	lds	Reg1,DIM_Ch2_Filt_H		; Get filtered DMX color value
	lds	Reg0,DIM_Ch2_Filt_L
	call	InterpolateColor
	
	call	Mul_16x16
	sts	Ch2_DimH,Reg3
	sts	Ch2_DimL,Reg2

;* ------------------------------------------------------------------------
;*  Calculate Blue DIM value:
;* ------------------------------------------------------------------------

	inc	zh			; Increment to Blue Table

	lds	Reg1,DIM_Ch2_Filt_H		; Get filtered DMX color value
	lds	Reg0,DIM_Ch2_Filt_L
	call	InterpolateColor

	call	Mul_16x16
	sts	Ch3_DimH,Reg3
	sts	Ch3_DimL,Reg2

;* ------------------------------------------------------------------------
;*  Calculate White DIM value:
;* ------------------------------------------------------------------------

	inc	zh			; Increment to White Table

	lds	Reg1,DIM_Ch2_Filt_H		; Get filtered DMX color value
	lds	Reg0,DIM_Ch2_Filt_L
	call	InterpolateColor


	
	call	Mul_16x16
	sts	Ch4_DimH,Reg3
	sts	Ch4_DimL,Reg2

	ret

;* ------------------------------------------------------------------------
;*  Function  :Interpolate16
;*  Purpose   :Interpolate 16 bit value in 8 bit input table and get 16bit result
;*  Arguments :Reg1:Reg0= Input
;*  Uses      :Reg2, Reg3, Reg4, R1:R0, zh:zl
;*  Returns   :Reg1:0= Output
;* ------------------------------------------------------------------------

Interpolate16:
	add	zl,Reg1			; Add 2 x DMX HighByte for 16 bit table index
	adc	zh,Zero			;
	add	zl,Reg1			;
	adc	zh,Zero			;

	lpm	Reg4,z+			; Get 1st point HighByte
	lpm	Reg3,z+			; Get 1st point LowByte

	lpm	Reg2,z+			; Get 2nd point HighByte
	lpm	Reg1,z			; Get 2nd point LowByte

	sub	Reg1,Reg3			; Linear interpolation:
	sbc	Reg2,Reg4			;

	call	Mul_8x16

	add	Reg1,Reg3			; Add 1st point to result
	adc	Reg2,Reg4			;

	mov	Reg0,Reg1
	mov	Reg1,Reg2

	ret

;* ------------------------------------------------------------------------
;*  Function  :Interpolate
;*  Purpose   :Interpolate 16 bit value in 8 bit input table and get 16bit result
;*  Arguments :Reg2:1= Input
;*  Uses      :Reg4, Reg3, R1:R0, zh:zl
;*  Returns   :Reg2:1= Output
;* ------------------------------------------------------------------------

Interpolate:
	add	zl,Reg2			; Add HighByte
	adc	zh,Zero			;

	lpm	Reg4,z+			; Get 1st point
	lpm	Reg3,z			; Get 2nd point

	sub	Reg3,Reg4			; Linear interpolation:
	mul	Reg3,Reg1
	add	Reg1,R0			; Add result to 1st point 
	adc	Reg2,R1			;

	ret

;* ------------------------------------------------------------------------
;*  Function  :InterpolateColor
;*  Purpose   :-
;*  Arguments :Reg1:0= InputH:L zh:zl= Pointer to first Point in LookupTable
;*  Uses      :R1:R0
;*  Returns   :Reg3:Reg2= Interpolated Output
;* ------------------------------------------------------------------------

InterpolateColor:
	ld	Reg3,z+			; Get first Point from Table
	ld	Reg2,z			; Get next Point
	sbiw	zh:zl,1			; Restore Pointer

	cpse	Reg1,FF			; Last Table Byte
	rjmp	Interpolate_		;
					;
	clr	Reg2			;
	ret				;

Interpolate_:
	sub	Reg2,Reg3
	brcc	PositiveSlope

NegativeSlope:
	com	Reg2
	inc	Reg2

	mul	Reg2,Reg0
	clr	Reg2
	sub	Reg2,R0
	sbc	Reg3,R1

	ret

PositiveSlope:
	mul	Reg2,Reg0
	mov	Reg2,R0
	add	Reg3,R1

	ret

;* ------------------------------------------------------------------------
;*  Function  :CalculateFade
;*  Purpose   :Outputs of the Dynamic Mode Switch Filter (V3.20) and the DAC
;*             source of every channel, read by Channel1..4SetDAC (V3.26).
;*             Steady (no switch, Filterspeed = 0, and always in Parallel):
;*               PWM level ChX_Dim_ = ChX_DimH (after the sensitivity) and DAC
;*               source = own level before the sensitivity (TW: Master),
;*               derated, as V3.17 (DacSrc_Target)
;*             During a switch the DAC source of a channel holds the highest of
;*             its value before the switch and its steady value since (DacHold,
;*             V3.28; V3.27 filtered it, V3.26 too), and the filter runs on its
;*             LIGHT = PWM level x DAC value (FadeLight, V3.27); the PWM level
;*             is then that filtered light / the held DAC value (FadePwm).
;*             A leaving channel keeps its current and an arriving one has its
;*             new current from the start (its PWM is still 0), so their light
;*             fades exactly, as on the MoodSpot+ (one high current during its
;*             crossfade); V3.27's fading DAC crossed the LF/MF/HF bands, where
;*             the current is not proportional to the DAC value. V3.26 filtered the PWM level instead, so a
;*             channel's light (PWM x current, both fading) followed the square
;*             of the fade: red left TW 1400K -> RGBW Green early (almost
;*             linear instead of fast-then-slow as the MoodSpot+) and an
;*             arriving channel came in late (a dip at RGBW Red <-> TW 1400K).
;*             A channel lit at both ends keeps its current if it is the same
;*             at both ends (TW Master = RGBW red at Master 100%); if it differs,
;*             the light / DAC model (current proportional to the DAC value) is
;*             used for it, and it steps a little where that model is off: at
;*             the start if the new current is higher, at the end if it is
;*             lower. The PWM level never exceeds 1.0 (the held DAC is never
;*             lower than any value the filtered light came from).
;*             Master: filtered as V3.20 (Tunable PWM period).
;*             Parallel: Ch3 DAC source follows Ch2, as the Parallel copy in
;*             CalculatePWM. Called after ApplySensBeforeFade, before
;*             CalculateAdjustments (which derates the PWM level, as V3.17)
;*  Arguments :Ch1..4_DimH/L, Ch1..4_DacTgtH/L, Master_DimH/L, Filterspeed,
;*             MaxCurrent, TempDeratingH/L
;*  Uses      :Reg0..Reg8, R0, R1, zh, zl
;*  Returns   :Ch1..4_Dim_H/L, Master_Dim_H/L, Ch1..4_DacSrcH/L,
;*             DynFilt_Ch1..4_H/L (light), DynFilt_Master_H/L
;* ------------------------------------------------------------------------

CalculateFade:
	lds	zh,Master_DimH		; Master (Tunable PWM period), as V3.20
	lds	zl,Master_DimL		;
	lds	Reg1,DynFilt_Master_H		; Get current filter output
	lds	Reg0,DynFilt_Master_L		;
	lds	Reg2,Filterspeed		; Get Filter TimeConstant
	call	Filter_LP			;
	sts	DynFilt_Master_H,Reg1		; Store 16bit Filter output
	sts	DynFilt_Master_L,Reg0		;
	sts	Master_Dim_H,Reg1		;
	sts	Master_Dim_L,Reg0		;

	lds	Reg0,Filterspeed		; Switch running? (0 = no)
	sbrc	F_Parallel,Parallel		; Parallel: never (no Dynamic modes)
	clr	Reg0			;
	sts	FadeActive,Reg0		;

	lds	Reg1,Ch1_DacTgtH		; Ch1: steady DAC source, as V3.17
	lds	Reg0,Ch1_DacTgtL		;
	rcall	DacSrc_Target		;
	sts	Ch1_DacTgtH,zh		;
	sts	Ch1_DacTgtL,zl		;
	lds	Reg1,Ch1_DacHoldH		; Held DAC source (V3.28)
	lds	Reg0,Ch1_DacHoldL		;
	lds	Reg2,FadeActive		;
	tst	Reg2			;
	breq	Fade1_Hold		; Steady: hold = the steady value
	cp	Reg0,zl			; Switch: the highest of it and the
	cpc	Reg1,zh			; steady value, so the current of a
	brcc	Fade1_Held		; channel does not move during a switch
Fade1_Hold:
	movw	Reg1:Reg0,zh:zl		;
Fade1_Held:
	sts	Ch1_DacHoldH,Reg1		;
	sts	Ch1_DacHoldL,Reg0		;
	sts	Ch1_DacSrcH,Reg1		; DAC source = held value
	sts	Ch1_DacSrcL,Reg0		;
	mov	Reg2,Reg1			; Its DAC value: the divisor during a switch
	mov	Reg1,Reg0			;
	rcall	DacOf			;
	sts	FadeDivH,Reg2		;
	sts	FadeDivL,Reg1		;
	lds	Reg5,Ch1_DimH		; Steady light = level x DAC value
	lds	Reg4,Ch1_DimL		;
	lds	Reg2,Ch1_DacTgtH		;
	lds	Reg1,Ch1_DacTgtL		;
	rcall	FadeLight			; zh:zl = steady light
	lds	Reg1,DynFilt_Ch1_H		; Filter the light
	lds	Reg0,DynFilt_Ch1_L		;
	lds	Reg2,Filterspeed		;
	call	Filter_LP			;
	sts	DynFilt_Ch1_H,Reg1		;
	sts	DynFilt_Ch1_L,Reg0		;
	lds	Reg2,FadeActive		;
	tst	Reg2			;
	brne	Fade1_Switch		;
	lds	Reg1,Ch1_DimH		; Steady: the level, as V3.17
	lds	Reg0,Ch1_DimL		;
	rjmp	Fade1_Store			;
Fade1_Switch:
	rcall	FadePwm			; Switch: light / present DAC value
Fade1_Store:
	sts	Ch1_Dim_H,Reg1		;
	sts	Ch1_Dim_L,Reg0		;

	lds	Reg1,Ch2_DacTgtH		; Ch2
	lds	Reg0,Ch2_DacTgtL		;
	rcall	DacSrc_Target		;
	sts	Ch2_DacTgtH,zh		;
	sts	Ch2_DacTgtL,zl		;
	lds	Reg1,Ch2_DacHoldH		; Held DAC source (V3.28)
	lds	Reg0,Ch2_DacHoldL		;
	lds	Reg2,FadeActive		;
	tst	Reg2			;
	breq	Fade2_Hold		; Steady: hold = the steady value
	cp	Reg0,zl			; Switch: the highest of it and the
	cpc	Reg1,zh			; steady value, so the current of a
	brcc	Fade2_Held		; channel does not move during a switch
Fade2_Hold:
	movw	Reg1:Reg0,zh:zl		;
Fade2_Held:
	sts	Ch2_DacHoldH,Reg1		;
	sts	Ch2_DacHoldL,Reg0		;
	sts	Ch2_DacSrcH,Reg1		; DAC source = held value
	sts	Ch2_DacSrcL,Reg0		;
	mov	Reg2,Reg1			;
	mov	Reg1,Reg0			;
	rcall	DacOf			;
	sts	FadeDivH,Reg2		;
	sts	FadeDivL,Reg1		;
	lds	Reg5,Ch2_DimH		;
	lds	Reg4,Ch2_DimL		;
	lds	Reg2,Ch2_DacTgtH		;
	lds	Reg1,Ch2_DacTgtL		;
	rcall	FadeLight			;
	lds	Reg1,DynFilt_Ch2_H		;
	lds	Reg0,DynFilt_Ch2_L		;
	lds	Reg2,Filterspeed		;
	call	Filter_LP			;
	sts	DynFilt_Ch2_H,Reg1		;
	sts	DynFilt_Ch2_L,Reg0		;
	lds	Reg2,FadeActive		;
	tst	Reg2			;
	brne	Fade2_Switch		;
	lds	Reg1,Ch2_DimH		;
	lds	Reg0,Ch2_DimL		;
	rjmp	Fade2_Store			;
Fade2_Switch:
	rcall	FadePwm			;
Fade2_Store:
	sts	Ch2_Dim_H,Reg1		;
	sts	Ch2_Dim_L,Reg0		;

	lds	Reg1,Ch3_DacTgtH		; Ch3
	lds	Reg0,Ch3_DacTgtL		;
	rcall	DacSrc_Target		;
	sts	Ch3_DacTgtH,zh		;
	sts	Ch3_DacTgtL,zl		;
	lds	Reg1,Ch3_DacHoldH		; Held DAC source (V3.28)
	lds	Reg0,Ch3_DacHoldL		;
	lds	Reg2,FadeActive		;
	tst	Reg2			;
	breq	Fade3_Hold		; Steady: hold = the steady value
	cp	Reg0,zl			; Switch: the highest of it and the
	cpc	Reg1,zh			; steady value, so the current of a
	brcc	Fade3_Held		; channel does not move during a switch
Fade3_Hold:
	movw	Reg1:Reg0,zh:zl		;
Fade3_Held:
	sts	Ch3_DacHoldH,Reg1		;
	sts	Ch3_DacHoldL,Reg0		;
	sts	Ch3_DacSrcH,Reg1		; DAC source = held value
	sts	Ch3_DacSrcL,Reg0		;
	mov	Reg2,Reg1			;
	mov	Reg1,Reg0			;
	rcall	DacOf			;
	sts	FadeDivH,Reg2		;
	sts	FadeDivL,Reg1		;
	lds	Reg5,Ch3_DimH		;
	lds	Reg4,Ch3_DimL		;
	lds	Reg2,Ch3_DacTgtH		;
	lds	Reg1,Ch3_DacTgtL		;
	rcall	FadeLight			;
	lds	Reg1,DynFilt_Ch3_H		;
	lds	Reg0,DynFilt_Ch3_L		;
	lds	Reg2,Filterspeed		;
	call	Filter_LP			;
	sts	DynFilt_Ch3_H,Reg1		;
	sts	DynFilt_Ch3_L,Reg0		;
	lds	Reg2,FadeActive		;
	tst	Reg2			;
	brne	Fade3_Switch		;
	lds	Reg1,Ch3_DimH		;
	lds	Reg0,Ch3_DimL		;
	rjmp	Fade3_Store			;
Fade3_Switch:
	rcall	FadePwm			;
Fade3_Store:
	sts	Ch3_Dim_H,Reg1		;
	sts	Ch3_Dim_L,Reg0		;

	lds	Reg1,Ch4_DacTgtH		; Ch4
	lds	Reg0,Ch4_DacTgtL		;
	rcall	DacSrc_Target		;
	sts	Ch4_DacTgtH,zh		;
	sts	Ch4_DacTgtL,zl		;
	lds	Reg1,Ch4_DacHoldH		; Held DAC source (V3.28)
	lds	Reg0,Ch4_DacHoldL		;
	lds	Reg2,FadeActive		;
	tst	Reg2			;
	breq	Fade4_Hold		; Steady: hold = the steady value
	cp	Reg0,zl			; Switch: the highest of it and the
	cpc	Reg1,zh			; steady value, so the current of a
	brcc	Fade4_Held		; channel does not move during a switch
Fade4_Hold:
	movw	Reg1:Reg0,zh:zl		;
Fade4_Held:
	sts	Ch4_DacHoldH,Reg1		;
	sts	Ch4_DacHoldL,Reg0		;
	sts	Ch4_DacSrcH,Reg1		; DAC source = held value
	sts	Ch4_DacSrcL,Reg0		;
	mov	Reg2,Reg1			;
	mov	Reg1,Reg0			;
	rcall	DacOf			;
	sts	FadeDivH,Reg2		;
	sts	FadeDivL,Reg1		;
	lds	Reg5,Ch4_DimH		;
	lds	Reg4,Ch4_DimL		;
	lds	Reg2,Ch4_DacTgtH		;
	lds	Reg1,Ch4_DacTgtL		;
	rcall	FadeLight			;
	lds	Reg1,DynFilt_Ch4_H		;
	lds	Reg0,DynFilt_Ch4_L		;
	lds	Reg2,Filterspeed		;
	call	Filter_LP			;
	sts	DynFilt_Ch4_H,Reg1		;
	sts	DynFilt_Ch4_L,Reg0		;
	lds	Reg2,FadeActive		;
	tst	Reg2			;
	brne	Fade4_Switch		;
	lds	Reg1,Ch4_DimH		;
	lds	Reg0,Ch4_DimL		;
	rjmp	Fade4_Store			;
Fade4_Switch:
	rcall	FadePwm			;
Fade4_Store:
	sts	Ch4_Dim_H,Reg1		;
	sts	Ch4_Dim_L,Reg0		;

	sbrs	F_Parallel,Parallel		; Parallel: Ch3 DAC source follows Ch2
	ret				;
	lds	Reg1,Ch2_DacSrcH		;
	lds	Reg0,Ch2_DacSrcL		;
	sts	Ch3_DacSrcH,Reg1		;
	sts	Ch3_DacSrcL,Reg0		;
	ret

;* ------------------------------------------------------------------------
;*  Function  :SwitchResetFilters
;*  Purpose   :First tick of a Dynamic mode switch: start the input
;*             (DMX) LowPass filters at the NEW mode's inputs, so only the
;*             Dynamic Mode Switch Filter does the fade (as the MoodSpot+).
;*             Must run after CalculateModes: before it, ChX_Dmx still hold
;*             the old mode's inputs (V3.21)
;*  Arguments :SwitchReset (set by the Control Timeout), Ch1..4_DmxH/L
;*  Uses      :Reg0, Reg1
;*  Returns   :DIM_Ch1..4_Filt_H/L
;* ------------------------------------------------------------------------

SwitchResetFilters:
	lds	Reg0,SwitchReset
	tst	Reg0
	breq	End_SwitchResetFilters

	sts	SwitchReset,Zero

	lds	Reg1,Ch1_DmxH		; Get latest DMX Dimming value
	lds	Reg0,Ch1_DmxL		;
	sts	DIM_Ch1_Filt_H,Reg1		; Set filter output
	sts	DIM_Ch1_Filt_L,Reg0		;

	lds	Reg1,Ch2_DmxH		; Get latest DMX Dimming value
	lds	Reg0,Ch2_DmxL		;
	sts	DIM_Ch2_Filt_H,Reg1		; Set filter output
	sts	DIM_Ch2_Filt_L,Reg0		;

	lds	Reg1,Ch3_DmxH		; Get latest DMX Dimming value
	lds	Reg0,Ch3_DmxL		;
	sts	DIM_Ch3_Filt_H,Reg1		; Set filter output
	sts	DIM_Ch3_Filt_L,Reg0		;

	lds	Reg1,Ch4_DmxH		; Get latest DMX Dimming value
	lds	Reg0,Ch4_DmxL		;
	sts	DIM_Ch4_Filt_H,Reg1		; Set filter output
	sts	DIM_Ch4_Filt_L,Reg0		;

End_SwitchResetFilters:
	ret

;* ------------------------------------------------------------------------
;*  Function  :ApplySensBeforeFade
;*  Purpose   :First stores every channel's level BEFORE the sensitivity as
;*             its own DAC target (ChX_DacTgt, read by CalculateFade):
;*             the DAC current of a channel follows its own level, as V3.17
;*             (V3.26; V3.22..V3.25 took one shared level from the highest).
;*             Then applies the sensitivity (TWSens in Tunable, SensCh1..4 in
;*             RGBW) to Ch1..4_DimH BEFORE the Dynamic Mode Switch Filter, so
;*             each channel fades in a straight line from its old to its new
;*             light (V3.25). Applying it after the filter made the light jump
;*             at the switch, where the sensitivity changes between TWSens and
;*             SensCh. CalculateAdjustments then skips the sensitivity, except
;*             in Parallel modes, where it stays there as in V3.17.
;*             Outside a switch the PWM is the same as V3.17, only multiplied
;*             earlier.
;*  Arguments :Ch1..4_DimH/L (CalculateDIM), TWSens, SensCh1..4
;*  Uses      :Reg0, Reg1, Reg2, R0, R1
;*  Returns   :Ch1..4_DimH/L, Ch1..4_DacTgtH/L
;* ------------------------------------------------------------------------

ApplySensBeforeFade:
	lds	Reg1,Ch1_DimH		; DAC targets: own levels before the sensitivity
	lds	Reg0,Ch1_DimL		;
	sts	Ch1_DacTgtH,Reg1		;
	sts	Ch1_DacTgtL,Reg0		;
	lds	Reg1,Ch2_DimH		;
	lds	Reg0,Ch2_DimL		;
	sts	Ch2_DacTgtH,Reg1		;
	sts	Ch2_DacTgtL,Reg0		;
	lds	Reg1,Ch3_DimH		;
	lds	Reg0,Ch3_DimL		;
	sts	Ch3_DacTgtH,Reg1		;
	sts	Ch3_DacTgtL,Reg0		;
	lds	Reg1,Ch4_DimH		;
	lds	Reg0,Ch4_DimL		;
	sts	Ch4_DacTgtH,Reg1		;
	sts	Ch4_DacTgtL,Reg0		;

#ifndef MeasureTWTable
	sbrc	F_Parallel,Parallel		; Parallel: sensitivity stays in CalculateAdjustments
	ret				;

	lds	Reg2,Ch1_DimH		; Ch1 * sensitivity
	lds	Reg1,Ch1_DimL		;
	lds	Reg0,SensCh1			; RGBW Sensitivity
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg0,TWSens			; Or TW Sensitivity
	cpse	Reg0,FF			; 0xFF = 1.0
	call	Mul_8x16			; Reg2:Reg1 = level * sensitivity / 256
	sts	Ch1_DimH,Reg2		;
	sts	Ch1_DimL,Reg1		;

	lds	Reg2,Ch2_DimH		; Ch2 * sensitivity
	lds	Reg1,Ch2_DimL		;
	lds	Reg0,SensCh2			;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg0,TWSens			;
	cpse	Reg0,FF			;
	call	Mul_8x16			;
	sts	Ch2_DimH,Reg2		;
	sts	Ch2_DimL,Reg1		;

	lds	Reg2,Ch3_DimH		; Ch3 * sensitivity
	lds	Reg1,Ch3_DimL		;
	lds	Reg0,SensCh3			;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg0,TWSens			;
	cpse	Reg0,FF			;
	call	Mul_8x16			;
	sts	Ch3_DimH,Reg2		;
	sts	Ch3_DimL,Reg1		;

	lds	Reg2,Ch4_DimH		; Ch4 * sensitivity
	lds	Reg1,Ch4_DimL		;
	lds	Reg0,SensCh4			;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg0,TWSens			;
	cpse	Reg0,FF			;
	call	Mul_8x16			;
	sts	Ch4_DimH,Reg2		;
	sts	Ch4_DimL,Reg1		;
#endif
	ret

;* ------------------------------------------------------------------------
;*  Functions :CalculateFade helpers (V3.26, V3.27)
;* ------------------------------------------------------------------------

DacOf:					; Reg2:Reg1 = DAC source -> Reg2:Reg1 = DAC value,
	lds	Reg0,MaxCurrent		; as Channel1..4SetDAC (not WD, not ChangeOver)
	subi	Reg0,DacMinimumHF		; Uses Reg0, R0, R1
	call	Mul_8x16			;
	subi	Reg2,(256-DacMinimumHF)	;
	ret

FadeLight:				; Reg5:Reg4 = PWM level, Reg2:Reg1 = DAC source
	rcall	DacOf			; -> zh:zl = light = level x DAC value / 65536
	mov	Reg3,Reg2			; Uses Reg0..Reg3, R0, R1
	mov	Reg2,Reg1			;
	call	Mul_16x16			; Reg3:Reg2:Reg1:Reg0 = level x DAC value
	mov	zh,Reg3			;
	mov	zl,Reg2			;
	ret

FadePwm:					; Reg1:Reg0 = light -> Reg1:Reg0 = PWM level =
	mov	Reg2,Reg1			; light x 65536 / FadeDiv (max 0xFFFF)
	mov	Reg1,Reg0			; Uses Reg0..Reg8
	clr	Reg0			; Dividend = light << 8
	clr	Reg5			;
	lds	Reg4,FadeDivH		; Divisor = the channel's present DAC value
	lds	Reg3,FadeDivL		; (>= 25*256, never 0)
	call	Div_24_24			; Reg2:Reg1:Reg0 = high byte, Reg8:Reg7:Reg6 = rest
	cp	Reg1,Zero			;
	cpc	Reg2,Zero			;
	brne	FadePwm_Full		; >= 1.0
	push	Reg0			; High byte of the PWM level
	mov	Reg2,Reg7			; Dividend = rest << 8 (rest < divisor)
	mov	Reg1,Reg6			;
	clr	Reg0			;
	call	Div_24_24			; Reg0 = low byte (divisor unchanged)
	pop	Reg1			;
	ret				;
FadePwm_Full:
	ser	Reg1			;
	ser	Reg0			;
	ret

DacSrc_Target:				; Reg1:Reg0 = own level -> zh:zl = target
	sbrs	F_TunableMode,TunableMode	;
	rjmp	DacSrc_Own			;
	lds	zh,Master_DimH		; Tunable: Master, not derated (as V3.17)
	lds	zl,Master_DimL		;
	ret				;

DacSrc_Own:
	movw	zh:zl,Reg1:Reg0		; Own level
	sbrc	F_TestMode,TestMode		; No derating in TestMode
	ret				;
	lds	Reg5,TempDeratingH		; No derating at 0xFFFF
	lds	Reg4,TempDeratingL		;
	cpse	Reg5,FF			;
	rjmp	DacSrc_Derate		;
	cpse	Reg4,FF			;
	rjmp	DacSrc_Derate		;
	ret				;

DacSrc_Derate:
	mov	Reg3,Reg1			;
	mov	Reg2,Reg0			;
	call	Mul_16x16			; Reg3:Reg2 = level * derating
	mov	zh,Reg3			;
	mov	zl,Reg2			;
	ret

;* ------------------------------------------------------------------------
;*  Function  :CalculateAdjustments
;*  Purpose   :
;*  Arguments :-
;*  Uses      :Reg0, Reg1, Reg2, Reg3, R0, R1
;*  Returns   :-
;* ------------------------------------------------------------------------

CalculateAdjustments:

;* ------------------------------------------------------------------------
;*  Temperature Derating:
;* ------------------------------------------------------------------------

	sbrc	F_TestMode,TestMode
	rjmp	End_TemperatureDerating

	lds	Reg5,TempDeratingH
	lds	Reg4,TempDeratingL

	lds	Reg3,Ch1_Dim_H		; Get Ch1 Filter Output
	lds	Reg2,Ch1_Dim_L		;
	cpse	Reg5,FF
	rjmp	Ch1_TempDerating
	cpse	Reg4,FF
Ch1_TempDerating:
	call	Mul_16x16
	sts	Ch1_Dim_H,Reg3
	sts	Ch1_Dim_L,Reg2

	lds	Reg3,Ch2_Dim_H		; Get Ch2 Filter Output
	lds	Reg2,Ch2_Dim_L		;
	cpse	Reg5,FF
	rjmp	Ch2_TempDerating
	cpse	Reg4,FF
Ch2_TempDerating:
	call	Mul_16x16
	sts	Ch2_Dim_H,Reg3
	sts	Ch2_Dim_L,Reg2

	lds	Reg3,Ch3_Dim_H		; Get Ch3 Filter Output
	lds	Reg2,Ch3_Dim_L		;
	cpse	Reg5,FF
	rjmp	Ch3_TempDerating
	cpse	Reg4,FF
Ch3_TempDerating:
	call	Mul_16x16
	sts	Ch3_Dim_H,Reg3
	sts	Ch3_Dim_L,Reg2

	lds	Reg3,Ch4_Dim_H		; Get Ch4 Filter Output
	lds	Reg2,Ch4_Dim_L		;
	cpse	Reg5,FF
	rjmp	Ch4_TempDerating
	cpse	Reg4,FF
Ch4_TempDerating:
	call	Mul_16x16
	sts	Ch4_Dim_H,Reg3
	sts	Ch4_Dim_L,Reg2
End_TemperatureDerating:

;* ------------------------------------------------------------------------
;*  Temperature Color Correction:
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  Calculate Heatsink Temperature Rise:
;* ------------------------------------------------------------------------

	lds	Reg0,ModeFlagsL
	sbrs	Reg0,ModeNoTempComp
	rjmp	TempCorrection

	lds	Reg1,Ch1_Dim_H
	lds	Reg0,Ch1_Dim_L
	sts	Ch1_PwmH,Reg1
	sts	Ch1_PwmL,Reg0

	lds	Reg1,Ch2_Dim_H
	lds	Reg0,Ch2_Dim_L
	sts	Ch2_PwmH,Reg1
	sts	Ch2_PwmL,Reg0

	lds	Reg1,Ch3_Dim_H
	lds	Reg0,Ch3_Dim_L
	sts	Ch3_PwmH,Reg1
	sts	Ch3_PwmL,Reg0

	lds	Reg1,Ch4_Dim_H
	lds	Reg0,Ch4_Dim_L
	sts	Ch4_PwmH,Reg1
	sts	Ch4_PwmL,Reg0

	rjmp	End_TempCorrection

TempCorrection:
	lds	Reg0,M_LedTemp		; Reg0= Tntc (degC)
	subi	Reg0,25			; Calculate Tntc-25deg
	brcc	TempOk			; Ignore if under 25deg
	clr	Reg0			;
TempOk:					; Reg0= Temperature rise above 25degC
	sbrc	Reg0,7			; Check for Temperature rise >127 degC
	ldi	Reg0,0x7F			; Max Temperature rise is 127 degC			
	sts	Trise,Reg0			;
	
;* ------------------------------------------------------------------------
;*  Ch1/Red Temperature Correction & Sensitivity:
;* ------------------------------------------------------------------------
	
	clr	Reg2
	lds	Reg0,Ch1_CorrTjc		; Ch1 Vf=2.6V, Rtjc=3.5degC/W
	tst	Reg0			; = 2.6*3.5*2^4=146
	breq	Ch1_NoTjSimulation		;

	lds	Reg1,Ch1_DACH		; Calculate Tj rise
	ldi	Reg2,MaxCurrentLF		; Get max Current (A*256)
	mul	Reg1,Reg2			;
	mov	Reg2,R1			;
	mov	Reg1,R0			;
	call	Mul_8x16			;
	lds	Reg0,Ch1_PwmH		;
	call	Mul_8x16			;
	lsr	Reg2			; Divide by 2^20
	lsr	Reg2			;
	lsr	Reg2			;
	lsr	Reg2			;
Ch1_NoTjSimulation:
	push	Reg2			; Reg2= Ch1 Tj rise (degC)

	lds	Reg2,Ch1_Dim_H		; Get Ch1 DIM value
	lds	Reg1,Ch1_Dim_L		;

#ifndef MeasureTWTable
	lds	Reg0,MaximumOutput_		; Apply MaximumOutput
	sbrc	F_IdentifyActive,IdentifyActive	; Not if Identify Active
	ser	Reg0			;
	sbrc	F_TestMode,TestMode		; not if TestMode Active
	ser	Reg0			;
	cpse	Reg0,FF			;
	call	Mul_8x16			;

	lds	Reg0,SensCh1		; Apply RGBW Sensitivity
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg0,TWSens			; Or TW Sensitivity
	sbrs	F_Parallel,Parallel		; Not Parallel: applied before the
	ser	Reg0			; crossfade (ApplySensBeforeFade, V3.25)
	cpse	Reg0,FF			;
	call	Mul_8x16			;
#endif

	mov	Reg5,Reg2			;
	mov	Reg4,Reg1			; 

	pop	zh			; Retrieve Ch1 Tjunction rise
	lds	Reg0,Trise			; Get heatsink Temperature rise
	add	zh,Reg0			;
	clr	zl			; zh:zl= Estimated LED Junction Temperature Rise*256 (degC)

	lds	Reg1,Ch1_TempFiltH		; Get Temperature Filter State
	lds	Reg0,Ch1_TempFiltL		;
	ldi	Reg2,4			; Get Filter TimeConstant
	rcall	Filter_LP			; Apply filter
	sts	Ch1_TempFiltH,Reg1		; Store Filter output
	sts	Ch1_TempFiltL,Reg0		;

	mov	Reg2,Reg1
	mov	Reg1,Reg0
	lds	Reg0,Ch1_CorrTemp		; ((White@120C/Red@120C)-1)/Trisemax*2^14
	call	Mul_8x16			; =((0.88/0.41)-1)/95*2^14=198

	mov	Reg3,Reg2			; Apply Temperature Correction
	mov	Reg2,Reg1			;
	call	Mul_16x16			;
	clr	Reg6			; Divide by 2^14
	lsl	Reg1			;
	rol	Reg2			;
	rol	Reg3			;
	rol	Reg6			;
	lsl	Reg1			;
	rol	Reg2			;
	rol	Reg3			;
	rol	Reg6			;
	clr	Reg7

	lds	Reg0,Ch1_CorrTemp		;
	sbrc	Reg0,0			; Bit0 is sign bit
	rjmp	Ch1_SubTempCorr

Ch1_AddTempCorr:
	add	Reg4,Reg2			; Add to input
	adc	Reg5,Reg3			;
	adc	Reg7,Reg6			;
	rjmp	Ch1_StoreTempCorr

Ch1_SubTempCorr:
	tst	Reg6
	brne	Ch1_Off

	sub	Reg4,Reg2			; Subtract from input
	sbc	Reg5,Reg3			;
	brcc	Ch1_StoreTempCorr

Ch1_Off:
	clr	Reg5
	clr	Reg4

Ch1_StoreTempCorr:
	sts	Ch1_PwmE,Reg7
	sts	Ch1_PwmH,Reg5
	sts	Ch1_PwmL,Reg4

;* ------------------------------------------------------------------------
;*  Ch2/Green Temperature Correction & Sensitivity:
;* ------------------------------------------------------------------------

	clr	Reg2			;
	lds	Reg0,Ch2_CorrTjc		;
	tst	Reg0			;
	breq	Ch2_NoTjSimulation		;

	lds	Reg1,Ch2_DACH		; Calculate Tj rise
	ldi	Reg2,MaxCurrentLF		; Get max Current (A*256)
	mul	Reg1,Reg2			;
	mov	Reg2,R1			;
	mov	Reg1,R0			;
	rcall	Mul_8x16			;
	lds	Reg0,Ch2_PwmH		;
	rcall	Mul_8x16			;
	lsr	Reg2			; Divide by 2^20
	lsr	Reg2			;
	lsr	Reg2			;
	lsr	Reg2			;
Ch2_NoTjSimulation:
	push	Reg2			; Reg2= Ch2 Tj rise (degC)

	lds	Reg2,Ch2_Dim_H		; Get Ch2 DIM value
	lds	Reg1,Ch2_Dim_L		;

#ifndef MeasureTWTable
	lds	Reg0,MaximumOutput_		; Apply MaximumOutput
	sbrc	F_IdentifyActive,IdentifyActive	; Not if Identify Active
	ser	Reg0			;
	sbrc	F_TestMode,TestMode		; not if TestMode Active
	ser	Reg0			;
	cpse	Reg0,FF			;
	rcall	Mul_8x16			;

	lds	Reg0,SensCh2		; Apply RGBW Sensitivity
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg0,TWSens			; Or TW Sensitivity
	sbrs	F_Parallel,Parallel		; Not Parallel: applied before the
	ser	Reg0			; crossfade (ApplySensBeforeFade, V3.25)
	cpse	Reg0,FF			;
	rcall	Mul_8x16			;
#endif

	mov	Reg5,Reg2			;
	mov	Reg4,Reg1			; 

	pop	zh			; Retrieve Ch2 Tj rise
	lds	Reg0,Trise			;
	add	zh,Reg0			; zh= Estimated LED Junction Temperature Rise (degC)
	clr	zl			;

	lds	Reg1,Ch2_TempFiltH		; Get Temperature Filter State
	lds	Reg0,Ch2_TempFiltL		;
	ldi	Reg2,4			; Get Filter TimeConstant
	rcall	Filter_LP			; Apply filter
	sts	Ch2_TempFiltH,Reg1		; Store Filter output
	sts	Ch2_TempFiltL,Reg0		;

	mov	Reg2,Reg1
	mov	Reg1,Reg0
	lds	Reg0,Ch2_CorrTemp		; ((White@120C/Green@120C)-1)/Trisemax*2^14
	rcall	Mul_8x16			; =((0.88/0.73)-1)/95*2^14=36

	mov	Reg3,Reg2			; Apply Temperature Correction
	mov	Reg2,Reg1			;
	rcall	Mul_16x16
	clr	Reg6			; Divide by 2^14
	lsl	Reg1			;
	rol	Reg2			;
	rol	Reg3			;
	rol	Reg6			;
	lsl	Reg1			;
	rol	Reg2			;
	rol	Reg3			;
	rol	Reg6			;
	clr	Reg7

	lds	Reg0,Ch2_CorrTemp		;
	sbrc	Reg0,0			; Bit0 is sign bit
	rjmp	Ch2_SubTempCorr

Ch2_AddTempCorr:
	add	Reg4,Reg2			; Add to input
	adc	Reg5,Reg3			;
	adc	Reg7,Reg6			;
	rjmp	Ch2_StoreTempCorr

Ch2_SubTempCorr:
	tst	Reg6
	brne	Ch2_Off

	sub	Reg4,Reg2			; Subtract from input
	sbc	Reg5,Reg3			;
	brcc	Ch2_StoreTempCorr

Ch2_Off:
	clr	Reg5
	clr	Reg4

Ch2_StoreTempCorr:
	sts	Ch2_PwmE,Reg7
	sts	Ch2_PwmH,Reg5
	sts	Ch2_PwmL,Reg4

;* ------------------------------------------------------------------------
;*  Ch3/Blue Temperature Correction & Sensitivity:
;* ------------------------------------------------------------------------

	clr	Reg2			;
	lds	Reg0,Ch3_CorrTjc		;
	tst	Reg0			;
	breq	Ch3_NoTjSimulation		;

	lds	Reg1,Ch3_DACH		; Calculate Tj rise
	ldi	Reg2,MaxCurrentLF		; Get max Current (A*256)
	mul	Reg1,Reg2			;
	mov	Reg2,R1			;
	mov	Reg1,R0			;
	rcall	Mul_8x16			;
	lds	Reg0,Ch3_PwmH		;
	rcall	Mul_8x16			;
	lsr	Reg2			; Divide by 2^20
	lsr	Reg2			;
	lsr	Reg2			;
	lsr	Reg2			;
Ch3_NoTjSimulation:
	push	Reg2			; Reg2= Ch3 Tj rise (degC)

	lds	Reg2,Ch3_Dim_H		; Get Ch3 DIM value
	lds	Reg1,Ch3_Dim_L		;

#ifndef MeasureTWTable
	lds	Reg0,MaximumOutput_		; Apply MaximumOutput
	sbrc	F_IdentifyActive,IdentifyActive	; Not if Identify Active
	ser	Reg0			;
	sbrc	F_TestMode,TestMode		; not if TestMode Active
	ser	Reg0			;
	cpse	Reg0,FF			;
	rcall	Mul_8x16			;
		
	lds	Reg0,SensCh3		; Apply RGBW Sensitivity
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg0,TWSens			; Or TW Sensitivity
	sbrs	F_Parallel,Parallel		; Not Parallel: applied before the
	ser	Reg0			; crossfade (ApplySensBeforeFade, V3.25)
	cpse	Reg0,FF			;
	rcall	Mul_8x16			;
#endif

	mov	Reg5,Reg2			;
	mov	Reg4,Reg1			; 

	pop	zh			; Retrieve Red Tj rise
	lds	Reg0,Trise			;
	add	zh,Reg0			; zh= Estimated LED Junction Temperature Rise (degC)
	clr	zl			;

	lds	Reg1,Ch3_TempFiltH		; Get Temperature Filter State
	lds	Reg0,Ch3_TempFiltL		;
	ldi	Reg2,4			; Get Filter TimeConstant
	rcall	Filter_LP			; Apply filter
	sts	Ch3_TempFiltH,Reg1		; Store Filter output
	sts	Ch3_TempFiltL,Reg0		;

	mov	Reg2,Reg1
	mov	Reg1,Reg0
	lds	Reg0,Ch3_CorrTemp		; -((White@120C/Blue@120C)-1)/Trisemax*2^14
	rcall	Mul_8x16			; =-((0.88/1.05)-1)/95*2^14=28

	mov	Reg3,Reg2			; Apply Temperature Correction
	mov	Reg2,Reg1			;
	rcall	Mul_16x16			;
	clr	Reg6			; Divide by 2^14
	lsl	Reg1			;
	rol	Reg2			;
	rol	Reg3			;
	rol	Reg6			;
	lsl	Reg1			;
	rol	Reg2			;
	rol	Reg3			;
	rol	Reg6			;
	clr	Reg7

	lds	Reg0,Ch3_CorrTemp		;
	sbrc	Reg0,0			; Bit0 is sign bit
	rjmp	Ch3_SubTempCorr

Ch3_AddTempCorr:
	add	Reg4,Reg2			; Add to input
	adc	Reg5,Reg3			;
	adc	Reg7,Reg6			;
	rjmp	Ch3_StoreTempCorr

Ch3_SubTempCorr:
	tst	Reg6
	brne	Ch3_Off

	sub	Reg4,Reg2			; Subtract from input
	sbc	Reg5,Reg3			;
	brcc	Ch3_StoreTempCorr

Ch3_Off:
	clr	Reg5
	clr	Reg4

Ch3_StoreTempCorr:
	sts	Ch3_PwmE,Reg7
	sts	Ch3_PwmH,Reg5
	sts	Ch3_PwmL,Reg4

;* ------------------------------------------------------------------------
;*  Ch4/White Sensitivity Correction:
;* ------------------------------------------------------------------------

	lds	Reg2,Ch4_Dim_H		; Get Ch4 DIM value
	lds	Reg1,Ch4_Dim_L		;

#ifndef MeasureTWTable
	lds	Reg0,MaximumOutput_		; Apply MaximumOutput
	sbrc	F_IdentifyActive,IdentifyActive	; Not if Identify Active
	ser	Reg0			;
	sbrc	F_TestMode,TestMode		; not if TestMode Active
	ser	Reg0			;
	cpse	Reg0,FF			;
	rcall	Mul_8x16			;

	lds	Reg0,SensCh4		; Apply RGBW Sensitivity
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg0,TWSens			; Or TW Sensitivity
	sbrs	F_Parallel,Parallel		; Not Parallel: applied before the
	ser	Reg0			; crossfade (ApplySensBeforeFade, V3.25)
	cpse	Reg0,FF			;
	rcall	Mul_8x16			;
#endif

	sts	Ch4_PwmH,Reg2
	sts	Ch4_PwmL,Reg1

;* ------------------------------------------------------------------------
;*  Check Clipping:
;* ------------------------------------------------------------------------

	lds	Reg2,Ch1_PwmE		; Get Ch1 PWM
	lds	Reg1,Ch1_PwmH
	lds	Reg0,Ch1_PwmL

	lds	Reg5,Ch2_PwmE		; Get Ch2 PWM
	lds	Reg4,Ch2_PwmH
	lds	Reg3,Ch2_PwmL

	lds	Reg8,Ch3_PwmE		; Get Ch3 PWM
	lds	Reg7,Ch3_PwmH
	lds	Reg6,Ch3_PwmL

	cp	Reg2,Zero
	cpc	Reg5,Zero
	cpc	Reg8,Zero
	brne	ClipCompensate
	rjmp	End_Clipping

ClipCompensate:
	cp	Reg0,Reg3			; Compare Ch1 with Ch2
	cpc	Reg1,Reg4			;
	cpc	Reg2,Reg5			;
	brcc	Ch1HigherThanCh2		;

Ch2HigherThanCh1:
	cp	Reg3,Reg6			; Compare Ch2 with Ch3
	cpc	Reg4,Reg7			;
	cpc	Reg5,Reg8			;
	brcc	Ch2Highest			;
	rjmp	Ch3Highest			;

Ch1HigherThanCh2:
	cp	Reg0,Reg6			; Compare Ch1 with Ch3
	cpc	Reg1,Reg7			;
	cpc	Reg2,Reg8			;
	brcc	Ch1Highest			;

Ch3Highest:
	mov	Reg5,Reg8
	mov	Reg4,Reg7			
	mov	Reg3,Reg6			
	rjmp	CalculateGain		

Ch1Highest:
	mov	Reg5,Reg2
	mov	Reg4,Reg1
	mov	Reg3,Reg0

Ch2Highest:
CalculateGain:
	ser	Reg2
	ser	Reg1
	ser	Reg0
	lsr	Reg5
	ror	Reg4
	ror	Reg3
	rcall	Div_24_24
	mov	Reg5,Reg1
	mov	Reg4,Reg0

	lds	Reg0,Ch1_PwmE		; Correct Ch1 PWM
	lds	Reg3,Ch1_PwmH		;
	lds	Reg2,Ch1_PwmL		;
	lsr	Reg0			;
	ror	Reg3			;
	ror	Reg2			;
	rcall	Mul_16x16			;
	cpse	Reg3,Zero			;
	ser	Reg2			;
	sts	Ch1_PwmH,Reg2		;
	sts	Ch1_PwmL,Reg1		;

	lds	Reg0,Ch2_PwmE		; Correct Ch2 PWM
	lds	Reg3,Ch2_PwmH		;
	lds	Reg2,Ch2_PwmL		;
	lsr	Reg0			;
	ror	Reg3			;
	ror	Reg2			;
	rcall	Mul_16x16			;
	cpse	Reg3,Zero			;
	ser	Reg2			;
	sts	Ch2_PwmH,Reg2		;
	sts	Ch2_PwmL,Reg1		;

	lds	Reg0,Ch3_PwmE		; Correct Ch3 PWM
	lds	Reg3,Ch3_PwmH		;
	lds	Reg2,Ch3_PwmL		;
	lsr	Reg0			;
	ror	Reg3			;
	ror	Reg2			;
	rcall	Mul_16x16			;
	cpse	Reg3,Zero			;
	ser	Reg2			;
	sts	Ch3_PwmH,Reg2		;
	sts	Ch3_PwmL,Reg1		;

	lds	Reg3,Ch4_PwmH		; Correct Ch4 PWM
	lds	Reg2,Ch4_PwmL		;
	lsr	Reg3			;
	ror	Reg2			;
	rcall	Mul_16x16			;
	cpse	Reg3,Zero			;
	ser	Reg2			;
	sts	Ch4_PwmH,Reg2		;
	sts	Ch4_PwmL,Reg1		;

End_Clipping:
End_TempCorrection:
	ret

;* ------------------------------------------------------------------------
;*  Function  :Calculate_PWM
;*  Purpose   :Set DACs & Calculate PWM Compare Values
;*  Arguments :Master_Dim_H/L, Ch1_Dim_H/L, Ch2_Dim_H/L, Ch3_Dim_H/L, Ch4_Dim_H/L
;*  Uses      :Reg0, Reg1, Reg2, Reg3, R0, R1
;*  Returns   :-
;* ------------------------------------------------------------------------

CalculatePWM:
;* ------------------------------------------------------------------------
;*  Parallel Mode:
;* ------------------------------------------------------------------------

	sbrs	F_Parallel,Parallel		; Input Channel1 controls Output Channels 1&2
	rjmp	End_Parallel1		; Input Channel2 controls Output Channels 3&4

	lds	Reg1,Ch2_Dim_H		;
	lds	Reg0,Ch2_Dim_L		; 
	sts	Ch3_Dim_H,Reg1		;
	sts	Ch3_Dim_L,Reg0		;

	lds	Reg1,Ch2_PwmH		;
	lds	Reg0,Ch2_PwmL		;
	sts	Ch3_PwmH,Reg1		;
	sts	Ch3_PwmL,Reg0		;
	sts	Ch4_PwmH,Reg1		;
	sts	Ch4_PwmL,Reg0		;

	lds	Reg1,Ch1_PwmH		;
	lds	Reg0,Ch1_PwmL		;
	sts	Ch2_PwmH,Reg1		;
	sts	Ch2_PwmL,Reg0		;
End_Parallel1:

;* ------------------------------------------------------------------------
;*  Power Limiter:
;* ------------------------------------------------------------------------

PowerLimCh1:
	lds	Reg2,Ch1_DACH
	lds	Reg1,Ch1_DACL
	ldi	Reg0,Gfactor
	call	Mul_8x16

	mov	Reg3,Reg2
	mov	Reg2,Reg1

	ldi	Reg1,high(HfactorLF)
	ldi	Reg0,low(HfactorLF)

	sbrc	F_EnableLF1,EnableLF1
	rjmp	PowerLimCh1_

	ldi	Reg1,high(HfactorMF)
	ldi	Reg0,low(HfactorMF)

	sbrc	F_EnableMF1,EnableMF1
	rjmp	PowerLimCh1_

	ldi	Reg1,high(HfactorHF)
	ldi	Reg0,low(HfactorHF)

PowerLimCh1_:
	sub	Reg2,Reg0
	sbc	Reg3,Reg1

	lds	Reg5,State_Vf1h
	lds	Reg4,State_Vf1l
	call	Mul_16x16

	lds	Reg5,Ch1_PwmH		;
	lds	Reg4,Ch1_PwmL		;
	call	Mul_16x16			; Reg3:2 = Ch1 Power* 256

	ldi	Reg0,6			; *6
	mul	Reg2,Reg0			;
	mov	Reg1,R0			;
	mov	Reg2,R1			;
	ldi	Reg0,6			;
	mul	Reg3,Reg0			;
	add	Reg2,R0			;
	cpse	R1,Zero
	ser	Reg2

	ldi	zh,high(Efficiency_Table*2)
	ldi	zl,low(Efficiency_Table*2)
	call	Interpolate
	
	mov	yl,Reg1
	mov	yh,Reg2
	clr	Reg9

PowerLimCh2:
	lds	Reg2,Ch2_DACH
	lds	Reg1,Ch2_DACL
	ldi	Reg0,Gfactor
	call	Mul_8x16

	mov	Reg3,Reg2
	mov	Reg2,Reg1

	ldi	Reg1,high(HfactorLF)
	ldi	Reg0,low(HfactorLF)

	sbrc	F_EnableLF2,EnableLF2
	rjmp	PowerLimCh2_

	ldi	Reg1,high(HfactorMF)
	ldi	Reg0,low(HfactorMF)

	sbrc	F_EnableMF2,EnableMF2
	rjmp	PowerLimCh2_

	ldi	Reg1,high(HfactorHF)
	ldi	Reg0,low(HfactorHF)

PowerLimCh2_:
	sub	Reg2,Reg0
	sbc	Reg3,Reg1

	lds	Reg5,State_Vf2h
	lds	Reg4,State_Vf2l
	call	Mul_16x16

	lds	Reg5,Ch2_PwmH		;
	lds	Reg4,Ch2_PwmL		;
	call	Mul_16x16			; Reg3:2 = Ch2 Power* 256

	ldi	Reg0,6			; *6
	mul	Reg2,Reg0			;
	mov	Reg1,R0			;
	mov	Reg2,R1			;
	ldi	Reg0,6			;
	mul	Reg3,Reg0			;
	add	Reg2,R0			;
	cpse	R1,Zero
	ser	Reg2

	ldi	zh,high(Efficiency_Table*2)
	ldi	zl,low(Efficiency_Table*2)
	call	Interpolate
		
	add	yl,Reg1
	adc	yh,Reg2
	adc	Reg9,Zero

PowerLimCh3:
	lds	Reg2,Ch3_DACH
	lds	Reg1,Ch3_DACL
	ldi	Reg0,Gfactor
	call	Mul_8x16

	mov	Reg3,Reg2
	mov	Reg2,Reg1

	ldi	Reg1,high(HfactorLF)
	ldi	Reg0,low(HfactorLF)

	sbrc	F_EnableLF3,EnableLF3
	rjmp	PowerLimCh3_

	ldi	Reg1,high(HfactorMF)
	ldi	Reg0,low(HfactorMF)

	sbrc	F_EnableMF3,EnableMF3
	rjmp	PowerLimCh3_

	ldi	Reg1,high(HfactorHF)
	ldi	Reg0,low(HfactorHF)

PowerLimCh3_:
	sub	Reg2,Reg0
	sbc	Reg3,Reg1

	lds	Reg5,State_Vf3h
	lds	Reg4,State_Vf3l
	call	Mul_16x16

	lds	Reg5,Ch3_PwmH		;
	lds	Reg4,Ch3_PwmL		;
	call	Mul_16x16			; Reg3:2 = Ch3 Power* 256
	
	ldi	Reg0,6			; *6
	mul	Reg2,Reg0			;
	mov	Reg1,R0			;
	mov	Reg2,R1			;
	ldi	Reg0,6			;
	mul	Reg3,Reg0			;
	add	Reg2,R0			;
	cpse	R1,Zero
	ser	Reg2

	ldi	zh,high(Efficiency_Table*2)
	ldi	zl,low(Efficiency_Table*2)
	call	Interpolate
		
	add	yl,Reg1
	adc	yh,Reg2
	adc	Reg9,Zero

PowerLimCh4:
	lds	Reg2,Ch4_DACH
	lds	Reg1,Ch4_DACL
	ldi	Reg0,Gfactor
	call	Mul_8x16

	mov	Reg3,Reg2
	mov	Reg2,Reg1

	ldi	Reg1,high(HfactorLF)
	ldi	Reg0,low(HfactorLF)

	sbrc	F_EnableLF4,EnableLF4
	rjmp	PowerLimCh4_

	ldi	Reg1,high(HfactorMF)
	ldi	Reg0,low(HfactorMF)

	sbrc	F_EnableMF4,EnableMF4
	rjmp	PowerLimCh4_

	ldi	Reg1,high(HfactorHF)
	ldi	Reg0,low(HfactorHF)

PowerLimCh4_:
	sub	Reg2,Reg0
	sbc	Reg3,Reg1

	lds	Reg5,State_Vf4h
	lds	Reg4,State_Vf4l
	call	Mul_16x16

	lds	Reg5,Ch4_PwmH		;
	lds	Reg4,Ch4_PwmL		;
	call	Mul_16x16			; Reg3:2 = Ch4 Power* 256
	
	ldi	Reg0,6			; *6
	mul	Reg2,Reg0			;
	mov	Reg1,R0			;
	mov	Reg2,R1			;
	ldi	Reg0,6			;
	mul	Reg3,Reg0			;
	add	Reg2,R0			;
	cpse	R1,Zero
	ser	Reg2

	ldi	zh,high(Efficiency_Table*2)
	ldi	zl,low(Efficiency_Table*2)
	call	Interpolate
		
	add	yl,Reg1
	adc	yh,Reg2
	adc	Reg9,Zero

	ldi	Reg0,low(IdlePower)		; Add IdlePower
	ldi	Reg1,high(IdlePower)		;
	add	yl,Reg0			;
	adc	yh,Reg1			;
	adc	Reg9,Zero

	mov	Reg5,Reg9
	mov	Reg4,yh
	mov	Reg3,yl
	lds	Reg1,EmitterMaxP
	ldi	Reg0,Maximum_Power
	cp	Reg0,Reg1
	brcc	MaxPowerOk1
	mov	Reg1,Reg0
MaxPowerOk1:
	ldi	Reg0,6
	mul	Reg1,Reg0
	mov	Reg2,R0
	clr	Reg1
	clr	Reg0
	rcall	Div_24_24

	cpse	Reg2,Zero
	ser	Reg0
	cpse	Reg1,Zero
	ser	Reg0
	sts	PowerDerating,Reg0

	cbr	F_OverPower,(1<<OverPower)
	cpse	Reg0,FF
	sbr	F_OverPower,(1<<OverPower)

	lds	Reg2,Ch1_PwmH
	lds	Reg1,Ch1_PwmL
	cpse	Reg0,FF
	rcall	Mul_8x16	
	sts	Ch1_PwmH,Reg2
	sts	Ch1_PwmL,Reg1

	lds	Reg0,PowerDerating
	lds	Reg2,Ch2_PwmH
	lds	Reg1,Ch2_PwmL
	cpse	Reg0,FF
	rcall	Mul_8x16	
	sts	Ch2_PwmH,Reg2
	sts	Ch2_PwmL,Reg1

	lds	Reg0,PowerDerating
	lds	Reg2,Ch3_PwmH
	lds	Reg1,Ch3_PwmL
	cpse	Reg0,FF
	rcall	Mul_8x16	
	sts	Ch3_PwmH,Reg2
	sts	Ch3_PwmL,Reg1

	lds	Reg0,PowerDerating
	lds	Reg2,Ch4_PwmH
	lds	Reg1,Ch4_PwmL
	cpse	Reg0,FF
	rcall	Mul_8x16	
	sts	Ch4_PwmH,Reg2
	sts	Ch4_PwmL,Reg1

;* ------------------------------------------------------------------------
;*  Calculate Ch1:
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  Channel1 Set DAC:
;* ------------------------------------------------------------------------

Channel1SetDAC:
	lds	Reg2,Ch1_DacSrcH		; DAC source: own level before the sensitivity, TW: Master, crossfaded (V3.26)
	lds	Reg1,Ch1_DacSrcL		;

	sbrc	F_TunableMode,TunableMode	; Get filtered DMX Level
	lds	Reg2,Ch1_DacSrcH		;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg1,Ch1_DacSrcL		;

	lds	Reg0,ModeFlagsL
	sbrs	F_IdentifyActive,IdentifyActive
	sbrs	Reg0,ModeChangeOver
	rjmp	Ch1_SetDAC

	lds	Reg2,XO_DacH
	lds	Reg1,XO_DacL

Ch1_SetDAC:
	lds	Reg0,MaxCurrent
	subi	Reg0,DacMinimumHF
	rcall	Mul_8x16
	subi	Reg2,(256-DacMinimumHF)

Ch1_SetDAC_:
#ifdef MeasureTWTable
	ser	Reg2
	ser	Reg1
#endif
	sts	Ch1_DACH,Reg2
	sts	Ch1_DACL,Reg1
	rcall	Set_DAC1			; Write data to DAC1
	
;* ------------------------------------------------------------------------
;*  Channel1 Set EnableMF/EnableLF Flags:
;* ------------------------------------------------------------------------

	sbr	F_PWMLock,(1<<PWMLock)		; Set Flag: PWMLock

	cpi	Reg2,DACimmediate		; DAC HighByte already in Reg2
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableHFim1,EnableHFim1	;

	sbrc	F_BlockMF,BlockMF
	rjmp	End_Ch1_SetFreqFlags

	ldi	Reg0,DacMinimumMF		;
	cp	Reg0,Reg2			; DAC HighByte already in Reg2
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableMF1,EnableMF1		;

	sbrc	F_BlockLF,BlockLF
	rjmp	End_Ch1_SetFreqFlags

	ldi	Reg0,DacMinimumLF		;
	cp	Reg0,Reg2			; 
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableLF1,EnableLF1		;
End_Ch1_SetFreqFlags:

;* ------------------------------------------------------------------------
;*  Channel1 Set LFMF/MFHF Compensation:
;* ------------------------------------------------------------------------

	ldi	zh,high(2*LFMFHF_Table)		; Get LFMF/MFHF Factors from Table
	ldi	zl,low(2*LFMFHF_Table)		;
		
	subi	Reg2,50			; Table starts at DAC=50
	brcs	Ch1_DacLow			; DAC HighByte already in Reg2

	add	zl,Reg2			; 2 values per DAC setting
	adc	zh,Zero			;
	add	zl,Reg2			;
	adc	zh,Zero			;

	lpm	Reg4,z+
	lpm	Reg6,z+
	lpm	Reg3,z+
	lpm	Reg5,z

	rcall	InterpolateLFMF		;  DAC already in Reg2:Reg1
	sts	Ch1_LFMFCompFactorH,Reg4
	sts	Ch1_LFMFCompFactorL,Reg3

	mov	Reg4,Reg6
	mov	Reg3,Reg5

	rcall	InterpolateLFMF		;  DAC already in Reg2:Reg1
	sts	Ch1_MFHFCompFactorH,Reg4
	sts	Ch1_MFHFCompFactorL,Reg3

	rjmp	Ch1_EndSetComp

Ch1_DacLow:
	lpm	Reg5,z+
	lpm	Reg4,z
	sts	Ch1_LFMFCompFactorH,Reg5
	sts	Ch1_LFMFCompFactorL,Zero

	sts	Ch1_MFHFCompFactorH,Reg4
	sts	Ch1_MFHFCompFactorL,Zero
Ch1_EndSetComp:

;* ------------------------------------------------------------------------
;*  Calculate Ch1 PWM Period:
;* ------------------------------------------------------------------------

Ch1_CalculatePWM:
	lds	Reg3,Ch1_PwmH
	lds	Reg2,Ch1_PwmL

	sbrc	F_TunableMode,TunableMode	; Get filtered DMX Level
	lds	Reg3,Master_Dim_H		;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg2,Master_Dim_L		;

	ldi	Reg1,0x1F			; Calculate Slope
	ldi	Reg0,0xFF			;
	sub	Reg0,Reg2			;
	sbc	Reg1,Reg3			;
	brcc	Ch1_PeriodOk1		;
	clr	Reg1			;
	clr	Reg0			;
Ch1_PeriodOk1:				;
	lsl	Reg0			;
	rol	Reg1			;
	lsl	Reg0			;
	rol	Reg1			;
	lsl	Reg0			;
	rol	Reg1			;

	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_LowFrequency)); Get PWM Period for Low Frequency
	cpi	Reg0,low(INT(PWM_ClockHiRes/PWM_LowFrequency))
	cpc	Reg1,Reg2
	brcs	Ch1_PeriodOk2

	ldi	Reg1,high(INT(PWM_ClockHiRes/PWM_LowFrequency))
	ldi	Reg0,low(INT(PWM_ClockHiRes/PWM_LowFrequency))
	rjmp	Ch1_SetPeriod

Ch1_PeriodOk2:
	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_HighFrequency)); Get PWM Period for High Frequency
	cpi	Reg0,low(INT(PWM_ClockHiRes/PWM_HighFrequency))
	cpc	Reg1,Reg2
	brcc	Ch1_SetPeriod

	ldi	Reg1,high(INT(PWM_ClockHiRes/PWM_HighFrequency))
	ldi	Reg0,low(INT(PWM_ClockHiRes/PWM_HighFrequency))

Ch1_SetPeriod:
	sts	Ch1_PerH,Reg1		;
	sts	Ch1_PerL,Reg0		;
	
;* ------------------------------------------------------------------------
;*  Channel1 Calculate PWM Compare Values:
;* ------------------------------------------------------------------------

	ldi	zh,high(Ch1_PWM_Table)
	ldi	zl,low(Ch1_PWM_Table)

	lds	yh,Tmp_yh
	lds	yl,Tmp_yl

	lds	Reg3,Ch1_PwmH
	lds	Reg2,Ch1_PwmL

	lds	Reg0,Ch1_CC			; Get CompareChannel Register

	cp	Reg2,Zero
	cpc	Reg3,Zero
	brne	Ch1_PWMOn

Ch1_PWMOff:
	cbr	Reg0,(1<<Ch1_CC_bp)		; Disable PWM Output Compare

	sts	PIN_PWM1En_SET,Zero		; For Fast Interrupt
	ldi	Reg1,(1<<PIN_PWM1_EN)		;
	sts	PIN_PWM1En_Clr,Reg1		;

	ldi	Reg1,(1<<PIN_PWM1)		; Pin PWM high
	sts	PortCLR_PWM1,Reg1		; (inverted)

	rjmp	Ch1_SetPWM
	
Ch1_PWMOn:
	sbr	Reg0,(1<<Ch1_CC_bp)		; Enable PWM Output Compare

	ldi	Reg1,(1<<PIN_PWM1_EN)		; For Fast Interrupt
	sts	PIN_PWM1En_SET,Reg1		;
	mov	Reg4,Reg1			;

	ldi	Reg1,0xC0
	cp	Reg1,Reg3
	brcc	Ch1_PWMOn_

	clr	Reg4

Ch1_PWMOn_:
	sts	PIN_PWM1En_Clr,Reg4		;

	cp	Reg2,FF
	cpc	Reg3,FF
	brne	Ch1_SetPWM

Ch1_PWMMax:
	cbr	Reg0,(1<<Ch1_CC_bp)		; Disable PWM Output Compare

	ldi	Reg1,(1<<PIN_PWM1)		; Pin PWM low
	sts	PortSET_PWM1,Reg1		; (inverted)

Ch1_SetPWM:
	sts	Ch1_CC,Reg0			; Save CompareChannel Register

	sts	Ch1_CCH,Reg3		; Save PWM
	sts	Ch1_CCL,Reg2		;

	ldi	Reg0,16			; Calculate 16 random values
	mov	Reg9,Reg0

Ch1_RandomLoop:
	lds	Reg0,Ch1_DACH
	lsl	Reg0
	brcc	Ch1_RandomOk
	ser	Reg0
Ch1_RandomOk:
	com	Reg0
	push	Reg2
	ld	Reg2,y+			; Subtract Random from Period
	ld	Reg1,y+			;
	call	Mul_8x16

	lds	Reg5,Ch1_PerH		; Get PWM Period
	lds	Reg4,Ch1_PerL		;
	sub	Reg4,Reg1			;
	sbc	Reg5,Reg2			;

	pop	Reg2
	ldi	Reg0,~0x03			;
	and	Reg4,Reg0			;
	st	z+,Reg4			; Save randomised PWM Period
	st	z+,Reg5			;

	ser	Reg1			; Enable 1250ns sooner
	ldi	Reg0,(256-160)		; 
	add	Reg0,Reg4			;
	adc	Reg1,Reg5			;
	st	z+,Reg0			; Save EN_PWM
	st	z+,Reg1			;

	rcall	Mul_16x16			; Adjust PWM to Period

	sbrs	F_BlockLF,BlockLF
	rjmp	Ch1_SetPWMLF

	st	z+,Reg2			; Set PWM LowFreq
	st	z+,Reg3			;

	sbrs	F_BlockMF,BlockMF
	rjmp	Ch1_SetPWMMF

	st	z+,Reg2			; Set PWM MidFreq
	st	z+,Reg3			;

	rjmp	Ch1_SetPWMHF

Ch1_SetPWMLF:
	st	z+,Reg2			; Set PWM LowFreq
	st	z+,Reg3			;

	lds	Reg5,Ch1_LFMFCompFactorH
	lds	Reg4,Ch1_LFMFCompFactorL
	cpse	Reg5,FF
	rcall	Mul_16x16

Ch1_SetPWMMF:
	st	z+,Reg2			; Set PWM MidFreq
	st	z+,Reg3			;

	lds	Reg5,Ch1_MFHFCompFactorH
	lds	Reg4,Ch1_MFHFCompFactorL
	cpse	Reg5,FF
	rcall	Mul_16x16

Ch1_SetPWMHF:
	lds	Reg0,Ch1_DACH		; Compensate Risetime
	lds	Reg1,RiseTimeCh1		; Get Risetime in ns
	com	Reg0			;
	mul	Reg1,Reg0			;
	lsr	R1			; 1Cycle=8ns (1/(32Mhz*4)=7.8ns)
	lsr	R1			;
	lsr	R1			;
	add	Reg2,R1			;
	adc	Reg3,Zero			;

	st	z+,Reg2			; Set PWM HighFreq
	st	z+,Reg3			;

	dec	Reg9
	breq	End_Ch1_CalculatePWM_

	lds	Reg3,Ch1_CCH		; Retrieve PWM
	lds	Reg2,Ch1_CCL		;
	rjmp	Ch1_RandomLoop
End_Ch1_CalculatePWM_:

	cpi	yl,low(RandomTable+48*2)
	ldi	Reg0,high(RandomTable+48*2)
	cpc	yh,Reg0
	brcs	End_Ch1_CalculatePWM

	ldi	yh,high(RandomTable)
	ldi	yl,low(RandomTable)
End_Ch1_CalculatePWM:
	sts	Tmp_yh,yh
	sts	Tmp_yl,yl

;* ------------------------------------------------------------------------
;*  Calculate Ch3:
;* ------------------------------------------------------------------------
	
	ldi	Reg1,3
	sbrc	F_Parallel,Parallel
	ldi	Reg1,2

	lds	Reg0,NrOutputs
	cp	Reg0,Reg1
	brcc	Ch3_CalculatePWM
	rjmp	End_Ch3_CalculatePWM
Ch3_CalculatePWM:

;* ------------------------------------------------------------------------
;*  Channel3 Set DAC:
;* ------------------------------------------------------------------------

Channel3SetDAC:
	lds	Reg2,Ch3_DacSrcH		; DAC source: own level before the sensitivity, TW: Master, crossfaded (V3.26)
	lds	Reg1,Ch3_DacSrcL		;

	sbrc	F_TunableMode,TunableMode	; Get filtered DMX Level
	lds	Reg2,Ch3_DacSrcH		;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg1,Ch3_DacSrcL		;

	lds	Reg0,ModeFlagsL
	sbrs	F_IdentifyActive,IdentifyActive
	sbrs	Reg0,ModeChangeOver
	rjmp	Ch3_SetDAC

	lds	Reg2,XO_DacH
	lds	Reg1,XO_DacL

Ch3_SetDAC:
	lds	Reg0,MaxCurrent
	subi	Reg0,DacMinimumHF
	rcall	Mul_8x16
	subi	Reg2,(256-DacMinimumHF)

Ch3_SetDAC_:
#ifdef MeasureTWTable
	ser	Reg2
	ser	Reg1
#endif
	sts	DACB_CH1DATA,Reg1		; Write data to DAC
	sts	DACB_CH1DATA+1,Reg2		;
	sts	Ch3_DACH,Reg2
	sts	Ch3_DACL,Reg1

;* ------------------------------------------------------------------------
;*  Channel3 Set EnableMF/EnableLF Flags:
;* ------------------------------------------------------------------------

	cpi	Reg2,DACimmediate		; DAC HighByte already in Reg2
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableHFim3,EnableHFim3	;

	sbrc	F_BlockMF,BlockMF
	rjmp	End_Ch3_SetFreqFlags

	ldi	Reg0,DacMinimumMF		;
	cp	Reg0,Reg2			; DAC HighByte already in Reg2
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableMF3,EnableMF3		;

	sbrc	F_BlockLF,BlockLF
	rjmp	End_Ch3_SetFreqFlags

	ldi	Reg0,DacMinimumLF		;
	cp	Reg0,Reg2			; 
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableLF3,EnableLF3		;
End_Ch3_SetFreqFlags:

;* ------------------------------------------------------------------------
;*  Channel3 Set LFMF/MFHF Compensation:
;* ------------------------------------------------------------------------

	ldi	zh,high(2*LFMFHF_Table)		; Get LFMF/MFHF Factors from Table
	ldi	zl,low(2*LFMFHF_Table)		;
		
	subi	Reg2,50			; Table starts at DAC=50
	brcs	Ch3_DacLow			; DAC HighByte already in Reg2

	add	zl,Reg2			; 2 values per DAC setting
	adc	zh,Zero			;
	add	zl,Reg2			;
	adc	zh,Zero			;

	lpm	Reg4,z+
	lpm	Reg6,z+
	lpm	Reg3,z+
	lpm	Reg5,z

	rcall	InterpolateLFMF		;  DAC already in Reg2:Reg1
	sts	Ch3_LFMFCompFactorH,Reg4
	sts	Ch3_LFMFCompFactorL,Reg3

	mov	Reg4,Reg6
	mov	Reg3,Reg5

	rcall	InterpolateLFMF		;  DAC already in Reg2:Reg1
	sts	Ch3_MFHFCompFactorH,Reg4
	sts	Ch3_MFHFCompFactorL,Reg3

	rjmp	Ch3_EndSetComp

Ch3_DacLow:
	lpm	Reg5,z+
	lpm	Reg4,z
	sts	Ch3_LFMFCompFactorH,Reg5
	sts	Ch3_LFMFCompFactorL,Zero

	sts	Ch3_MFHFCompFactorH,Reg4
	sts	Ch3_MFHFCompFactorL,Zero
Ch3_EndSetComp:

;* ------------------------------------------------------------------------
;*  Calculate Ch3 PWM Period:
;* ------------------------------------------------------------------------

	lds	Reg3,Ch3_PwmH
	lds	Reg2,Ch3_PwmL

	sbrc	F_TunableMode,TunableMode	; Get filtered DMX Level
	lds	Reg3,Master_Dim_H		;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg2,Master_Dim_L		;

	ldi	Reg1,0x1F			; Calculate Slope
	ldi	Reg0,0xFF			;
	sub	Reg0,Reg2			;
	sbc	Reg1,Reg3			;
	brcc	Ch3_PeriodOk1		;
	clr	Reg1			;
	clr	Reg0			;
Ch3_PeriodOk1:				;
	lsl	Reg0			;
	rol	Reg1			;
	lsl	Reg0			;
	rol	Reg1			;
	lsl	Reg0			;
	rol	Reg1			;

	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_LowFrequency)); Get PWM Period for Low Frequency
	cpi	Reg0,low(INT(PWM_ClockHiRes/PWM_LowFrequency))
	cpc	Reg1,Reg2
	brcs	Ch3_PeriodOk2

	ldi	Reg1,high(INT(PWM_ClockHiRes/PWM_LowFrequency))
	ldi	Reg0,low(INT(PWM_ClockHiRes/PWM_LowFrequency))
	rjmp	Ch3_SetPeriod

Ch3_PeriodOk2:
	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_HighFrequency)); Get PWM Period for High Frequency
	cpi	Reg0,low(INT(PWM_ClockHiRes/PWM_HighFrequency))
	cpc	Reg1,Reg2
	brcc	Ch3_SetPeriod

	ldi	Reg1,high(INT(PWM_ClockHiRes/PWM_HighFrequency))
	ldi	Reg0,low(INT(PWM_ClockHiRes/PWM_HighFrequency))

Ch3_SetPeriod:
	sts	Ch3_PerH,Reg1		;
	sts	Ch3_PerL,Reg0		;
	
;* ------------------------------------------------------------------------
;*  Channel3 Calculate PWM Compare Values:
;* ------------------------------------------------------------------------

	ldi	zh,high(Ch3_PWM_Table)
	ldi	zl,low(Ch3_PWM_Table)

	lds	yh,Tmp_yh
	lds	yl,Tmp_yl

	lds	Reg3,Ch3_PwmH
	lds	Reg2,Ch3_PwmL

	lds	Reg0,Ch3_CC			; Get CompareChannel Register

	cp	Reg2,Zero
	cpc	Reg3,Zero
	brne	Ch3_PWMOn

Ch3_PWMOff:
	cbr	Reg0,(1<<Ch3_CC_bp)		; Disable PWM Output Compare

	sts	PIN_PWM3En_SET,Zero		; For Fast Interrupt
	ldi	Reg1,(1<<PIN_PWM3_ENa)		;
	sbrc	F_PCB_V03,PCB_V03		;
	ldi	Reg1,(1<<PIN_PWM3_ENb)		;
	sts	PIN_PWM3En_Clr,Reg1		;

	ldi	Reg1,(1<<PIN_PWM3)		; Pin PWM high
	sts	PortCLR_PWM3,Reg1		; (inverted)

	rjmp	Ch3_SetPWM
	
Ch3_PWMOn:
	sbr	Reg0,(1<<Ch3_CC_bp)		; Enable PWM Output Compare

	ldi	Reg1,(1<<PIN_PWM3_ENa)		; For Fast Interrupt
	sbrc	F_PCB_V03,PCB_V03		;
	ldi	Reg1,(1<<PIN_PWM3_ENb)		;
	sts	PIN_PWM3En_Set,Reg1		;
	mov	Reg4,Reg1			;

	ldi	Reg1,0xC0
	cp	Reg1,Reg3
	brcc	Ch3_PWMOn_

	clr	Reg4

Ch3_PWMOn_:
	sts	PIN_PWM3En_Clr,Reg4		;

	cp	Reg2,FF
	cpc	Reg3,FF
	brne	Ch3_SetPWM

Ch3_PWMMax:
	cbr	Reg0,(1<<Ch3_CC_bp)		; Disable PWM Output Compare

	ldi	Reg1,(1<<PIN_PWM3)		; Pin PWM low
	sts	PortSET_PWM3,Reg1		; (inverted)

Ch3_SetPWM:
	sts	Ch3_CC,Reg0			; Save CompareChannel Register

	sts	Ch3_CCH,Reg3		; Save PWM
	sts	Ch3_CCL,Reg2		;

	ldi	Reg0,16			; Calculate 16 random values
	mov	Reg9,Reg0

Ch3_RandomLoop:
	lds	Reg0,Ch3_DACH
	lsl	Reg0
	brcc	Ch3_RandomOk
	ser	Reg0
Ch3_RandomOk:
	com	Reg0
	push	Reg2
	ld	Reg2,y+			; Subtract Random from Period
	ld	Reg1,y+			;
	call	Mul_8x16

	lds	Reg5,Ch3_PerH		; Get PWM Period
	lds	Reg4,Ch3_PerL		;
	sub	Reg4,Reg1			;
	sbc	Reg5,Reg2			;

	pop	Reg2
	ldi	Reg0,~0x03			;
	and	Reg4,Reg0			;
	st	z+,Reg4			; Save randomised PWM Period
	st	z+,Reg5			;

	ser	Reg1			; Enable 1250ns sooner
	ldi	Reg0,(256-160)		;
	add	Reg0,Reg4			;
	adc	Reg1,Reg5			;
	st	z+,Reg0			; Save EN_PWM
	st	z+,Reg1			;

	rcall	Mul_16x16			; Adjust PWM to Period

	sbrs	F_BlockLF,BlockLF
	rjmp	Ch3_SetPWMLF

	st	z+,Reg2			; Set PWM LowFreq
	st	z+,Reg3			;

	sbrs	F_BlockMF,BlockMF
	rjmp	Ch3_SetPWMMF

	st	z+,Reg2			; Set PWM MidFreq
	st	z+,Reg3			;

	rjmp	Ch3_SetPWMHF

Ch3_SetPWMLF:
	st	z+,Reg2			; Set PWM LowFreq
	st	z+,Reg3			;

	lds	Reg5,Ch3_LFMFCompFactorH
	lds	Reg4,Ch3_LFMFCompFactorL
	cpse	Reg5,FF
	rcall	Mul_16x16

Ch3_SetPWMMF:
	st	z+,Reg2			; Set PWM MidFreq
	st	z+,Reg3			;

	lds	Reg5,Ch3_MFHFCompFactorH
	lds	Reg4,Ch3_MFHFCompFactorL
	cpse	Reg5,FF
	rcall	Mul_16x16

Ch3_SetPWMHF:
	lds	Reg0,Ch3_DACH		; Compensate Risetime
	lds	Reg1,RiseTimeCh3		; Get Risetime in ns
	com	Reg0			;
	mul	Reg1,Reg0			;
	lsr	R1			; 1Cycle=8ns (1/(32Mhz*4)=7.8ns)
	lsr	R1			;
	lsr	R1			;
	add	Reg2,R1			;
	adc	Reg3,Zero			;

	st	z+,Reg2			; Set PWM HighFreq
	st	z+,Reg3			;

	dec	Reg9
	breq	End_Ch3_CalculatePWM_

	lds	Reg3,Ch3_CCH		; Retrieve PWM
	lds	Reg2,Ch3_CCL		;
	rjmp	Ch3_RandomLoop
End_Ch3_CalculatePWM_:

	cpi	yl,low(RandomTable+48*2)
	ldi	Reg0,high(RandomTable+48*2)
	cpc	yh,Reg0
	brcs	End_Ch3_CalculatePWM

	ldi	yh,high(RandomTable)
	ldi	yl,low(RandomTable)

End_Ch3_CalculatePWM:
	sts	Tmp_yh,yh
	sts	Tmp_yl,yl
	
;* ------------------------------------------------------------------------
;*  Parallel Mode:
;* ------------------------------------------------------------------------

	sbrs	F_Parallel,Parallel
	rjmp	End_Parallel2

Parallel2:
	lds	Reg2,Ch1_DACH		; Copy DAC Ch1 -> Ch2
	lds	Reg1,Ch1_DACL		;
	sts	Ch2_DACH,Reg2		;
	sts	Ch2_DACL,Reg1		;
	rcall	Set_DAC2			;

	bst	F_EnableMF1,EnableMF1		; Copy Flags Ch1 -> Ch2
	bld	F_EnableMF2,EnableMF2		;
	bst	F_EnableLF1,EnableLF1		;
	bld	F_EnableLF2,EnableLF2		;
	bst	F_EnableHFim1,EnableHFim1	;
	bld	F_EnableHFim2,EnableHFim2	;

	clr	Reg0			; Copy Pin EN_PWM Ch1 -> Ch2
	lds	Reg1,PIN_PWM1En_SET		;
	sbrc	Reg1,PIN_PWM1_EN		;
	ldi	Reg0,(1<<PIN_PWM2_ENa)		;
	sbrc	F_PCB_V03,PCB_V03		;
	ldi	Reg0,(1<<PIN_PWM2_ENb)		;
	sts	PIN_PWM2En_SET,Reg0		;

	clr	Reg0			; Copy Pin EN_PWM Ch1 -> Ch2
	lds	Reg1,PIN_PWM1En_CLR		;
	sbrc	Reg1,PIN_PWM1_EN		;
	ldi	Reg0,(1<<PIN_PWM2_ENa)		;
	sbrc	F_PCB_V03,PCB_V03		;
	ldi	Reg0,(1<<PIN_PWM2_ENb)		;
	sts	PIN_PWM2En_CLR,Reg0		;

	clr	Reg0			; Copy Pin PWM Ch1 -> Ch2
	lds	Reg1,PortIN_PWM1		;
	sbrc	Reg1,PIN_PWM1		;
	ldi	Reg0,(1<<PIN_PWM2)		;
	sbrs	F_PCB_V03,PCB_V03		;
	sts	PortSET_PWM2_ENa,Reg0		;
	sbrc	F_PCB_V03,PCB_V03		;
	sts	PortSET_PWM2_ENb,Reg0		;

	lds	Reg0,Ch1_CC			; Copy TimerCompares Ch1 -> Ch2
	lds	Reg1,Ch2_CC			;
	bst	Reg0,Ch1_CC_bp		;
	bld	Reg1,Ch2_CC_bp		;	
	sts	Ch2_CC,Reg1			;

	ldi	zh,high(Ch1_PWM_Table)		; Copy PWM Ch1 -> Ch2
	ldi	zl,low(Ch1_PWM_Table)		;
	ldi	yh,high(Ch2_PWM_Table)		;
	ldi	yl,low(Ch2_PWM_Table)		;
	ldi	Reg1,high(16*10)		;
	ldi	Reg0,low(16*10)		;
	call	BufferCopy			;

	lds	Reg0,NrOutputs
	cpi	Reg0,2
	brcc	Parallel2_
	rjmp	End_Parallel2_

Parallel2_:
	lds	Reg2,Ch3_DACH		; Copy DAC Ch3 -> Ch4
	lds	Reg1,Ch3_DACL		;
	sts	Ch4_DACH,Reg2		;
	sts	Ch4_DACL,Reg1		;
	sts	DACB_CH0DATA,Reg1		;
	sts	DACB_CH0DATA+1,Reg2		;

	bst	F_EnableMF3,EnableMF3		; Copy Flags Ch3 -> Ch4
	bld	F_EnableMF4,EnableMF4		;
	bst	F_EnableLF3,EnableLF3		;
	bld	F_EnableLF4,EnableLF4		;
	bst	F_EnableHFim3,EnableHFim3	;
	bld	F_EnableHFim4,EnableHFim4	;

	clr	Reg0			; Copy Pin EN_PWM Ch3-> Ch4
	lds	Reg1,PIN_PWM3En_SET		;
	sbrc	Reg1,PIN_PWM3_ENa		;
	ldi	Reg0,(1<<PIN_PWM4_ENa)		;
	sts	PIN_PWM4En_SET,Reg0		;
	clr	Reg0			;
	sbrc	Reg1,PIN_PWM3_ENb		;
	ldi	Reg0,(1<<PIN_PWM4_ENb)		;
	sbrc	F_PCB_V03,PCB_V03		;
	sts	PIN_PWM4En_SET,Reg0		;

	clr	Reg0			; Copy Pin EN_PWM Ch3 -> Ch4
	lds	Reg1,PIN_PWM3En_CLR		;
	sbrc	Reg1,PIN_PWM3_ENa		;
	ldi	Reg0,(1<<PIN_PWM4_ENa)		;
	sts	PIN_PWM4En_CLR,Reg0		;
	clr	Reg0			;
	sbrc	Reg1,PIN_PWM3_ENb		;
	ldi	Reg0,(1<<PIN_PWM4_ENb)		;
	sbrc	F_PCB_V03,PCB_V03		;
	sts	PIN_PWM4En_CLR,Reg0		;

	clr	Reg0			; Copy Pin PWM Ch3 -> Ch4
	lds	Reg1,PortIN_PWM3		;
	sbrc	Reg1,PIN_PWM3		;
	ldi	Reg0,(1<<PIN_PWM4)		;
	sbrs	F_PCB_V03,PCB_V03		;
	sts	PortSET_PWM4_ENa,Reg0		;
	sbrc	F_PCB_V03,PCB_V03		;
	sts	PortSET_PWM4_ENb,Reg0		;

	lds	Reg0,Ch3_CC			; Copy TimerCompares Ch3 -> Ch4
	lds	Reg1,Ch4_CC			;
	bst	Reg0,Ch3_CC_bp		;
	bld	Reg1,Ch4_CC_bp		;	
	sts	Ch4_CC,Reg1			;

	ldi	zh,high(Ch3_PWM_Table)		; Copy PWM Ch3 -> Ch4
	ldi	zl,low(Ch3_PWM_Table)		;
	ldi	yh,high(Ch4_PWM_Table)		;
	ldi	yl,low(Ch4_PWM_Table)		;
	ldi	Reg1,high(16*10)		;
	ldi	Reg0,low(16*10)		;
	call	BufferCopy			;

End_Parallel2_:
	cbr	F_PWMLock,(1<<PWMLock)		; Clear Flag: PWMLock	
	ret
End_Parallel2:

;* ------------------------------------------------------------------------
;*  Calculate Ch2:
;* ------------------------------------------------------------------------
	
	lds	Reg0,NrOutputs
	cpi	Reg0,2
	brcc	Ch2_CalculatePWM
	rjmp	End_Ch2_CalculatePWM
Ch2_CalculatePWM:

;* ------------------------------------------------------------------------
;*  Channel2 Set DAC:
;* ------------------------------------------------------------------------

Channel2SetDAC:
	lds	Reg2,Ch2_DacSrcH		; DAC source: own level before the sensitivity, TW: Master, crossfaded (V3.26)
	lds	Reg1,Ch2_DacSrcL		;

	sbrc	F_TunableMode,TunableMode	; Get filtered DMX Level
	lds	Reg2,Ch2_DacSrcH		;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg1,Ch2_DacSrcL		;

	lds	Reg0,ModeFlagsL
	sbrs	F_IdentifyActive,IdentifyActive
	sbrs	Reg0,ModeChangeOver
	rjmp	Ch2_SetDAC

	lds	Reg2,XO_DacH
	lds	Reg1,XO_DacL

Ch2_SetDAC:
	lds	Reg0,MaxCurrent
	subi	Reg0,DacMinimumHF
	rcall	Mul_8x16
	subi	Reg2,(256-DacMinimumHF)

Ch2_SetDAC_:
#ifdef MeasureTWTable
	ser	Reg2
	ser	Reg1
#endif

	sts	Ch2_DACH,Reg2		; Write data to DAC2
	sts	Ch2_DACL,Reg1		;
	rcall	Set_DAC2			;

;* ------------------------------------------------------------------------
;*  Channel2 Set EnableMF/EnableLF Flags:
;* ------------------------------------------------------------------------

	cpi	Reg2,DACimmediate		; DAC HighByte already in Reg2
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableHFim2,EnableHFim2	;

	sbrc	F_BlockMF,BlockMF
	rjmp	End_Ch2_SetFreqFlags

	ldi	Reg0,DacMinimumMF		;
	cp	Reg0,Reg2			; DAC HighByte already in Reg2
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableMF2,EnableMF2		;

	sbrc	F_BlockLF,BlockLF
	rjmp	End_Ch2_SetFreqFlags

	ldi	Reg0,DacMinimumLF		;
	cp	Reg0,Reg2			; 
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableLF2,EnableLF2		;
End_Ch2_SetFreqFlags:

;* ------------------------------------------------------------------------
;*  Channel2 Set LFMF/MFHF Compensation:
;* ------------------------------------------------------------------------

	ldi	zh,high(2*LFMFHF_Table)		; Get LFMF/MFHF Factors from Table
	ldi	zl,low(2*LFMFHF_Table)		;
		
	subi	Reg2,50			; Table starts at DAC=50
	brcs	Ch2_DacLow			; DAC HighByte already in Reg2

	add	zl,Reg2			; 2 values per DAC setting
	adc	zh,Zero			;
	add	zl,Reg2			;
	adc	zh,Zero			;

	lpm	Reg4,z+
	lpm	Reg6,z+
	lpm	Reg3,z+
	lpm	Reg5,z

	rcall	InterpolateLFMF		;  DAC already in Reg2:Reg1
	sts	Ch2_LFMFCompFactorH,Reg4
	sts	Ch2_LFMFCompFactorL,Reg3

	mov	Reg4,Reg6
	mov	Reg3,Reg5

	rcall	InterpolateLFMF		;  DAC already in Reg2:Reg1
	sts	Ch2_MFHFCompFactorH,Reg4
	sts	Ch2_MFHFCompFactorL,Reg3

	rjmp	Ch2_EndSetComp

Ch2_DacLow:
	lpm	Reg5,z+
	lpm	Reg4,z
	sts	Ch2_LFMFCompFactorH,Reg5
	sts	Ch2_LFMFCompFactorL,Zero

	sts	Ch2_MFHFCompFactorH,Reg4
	sts	Ch2_MFHFCompFactorL,Zero
Ch2_EndSetComp:

;* ------------------------------------------------------------------------
;*  Calculate Ch2 PWM Period:
;* ------------------------------------------------------------------------

	lds	Reg3,Ch2_PwmH
	lds	Reg2,Ch2_PwmL

	sbrc	F_TunableMode,TunableMode	; Get filtered DMX Level
	lds	Reg3,Master_Dim_H		;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg2,Master_Dim_L		;

	ldi	Reg1,0x1F			; Calculate Slope
	ldi	Reg0,0xFF			;
	sub	Reg0,Reg2			;
	sbc	Reg1,Reg3			;
	brcc	Ch2_PeriodOk1		;
	clr	Reg1			;
	clr	Reg0			;
Ch2_PeriodOk1:				;
	lsl	Reg0			;
	rol	Reg1			;
	lsl	Reg0			;
	rol	Reg1			;
	lsl	Reg0			;
	rol	Reg1			;

	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_LowFrequency)); Get PWM Period for Low Frequency
	cpi	Reg0,low(INT(PWM_ClockHiRes/PWM_LowFrequency))
	cpc	Reg1,Reg2
	brcs	Ch2_PeriodOk2

	ldi	Reg1,high(INT(PWM_ClockHiRes/PWM_LowFrequency))
	ldi	Reg0,low(INT(PWM_ClockHiRes/PWM_LowFrequency))
	rjmp	Ch2_SetPeriod

Ch2_PeriodOk2:
	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_HighFrequency)); Get PWM Period for High Frequency
	cpi	Reg0,low(INT(PWM_ClockHiRes/PWM_HighFrequency))
	cpc	Reg1,Reg2
	brcc	Ch2_SetPeriod

	ldi	Reg1,high(INT(PWM_ClockHiRes/PWM_HighFrequency))
	ldi	Reg0,low(INT(PWM_ClockHiRes/PWM_HighFrequency))

Ch2_SetPeriod:
	sts	Ch2_PerH,Reg1		;
	sts	Ch2_PerL,Reg0		;
Ch2_End_SetPeriod:

;* ------------------------------------------------------------------------
;*  Channel2 Calculate PWM Compare Values:
;* ------------------------------------------------------------------------

	ldi	zh,high(Ch2_PWM_Table)
	ldi	zl,low(Ch2_PWM_Table)

	lds	yh,Tmp_yh
	lds	yl,Tmp_yl

	lds	Reg3,Ch2_PwmH
	lds	Reg2,Ch2_PwmL

	lds	Reg0,Ch2_CC			; Get CompareChannel Register

	cp	Reg2,Zero
	cpc	Reg3,Zero
	brne	Ch2_PWMOn

Ch2_PWMOff:
	cbr	Reg0,(1<<Ch2_CC_bp)		; Disable PWM Output Compare

	sts	PIN_PWM2En_SET,Zero		; For Fast Interrupt
	ldi	Reg1,(1<<PIN_PWM2_ENa)		;
	sbrc	F_PCB_V03,PCB_V03		;
	ldi	Reg1,(1<<PIN_PWM2_ENb)		;
	sts	PIN_PWM2En_Clr,Reg1		;

	ldi	Reg1,(1<<PIN_PWM2)		; Pin PWM high
	sts	PortCLR_PWM2,Reg1		; (inverted)

	rjmp	Ch2_SetPWM
	
Ch2_PWMOn:
	sbr	Reg0,(1<<Ch2_CC_bp)		; Enable PWM Output Compare

	ldi	Reg1,(1<<PIN_PWM2_ENa)		; For Fast Interrupt
	sbrc	F_PCB_V03,PCB_V03		;
	ldi	Reg1,(1<<PIN_PWM2_ENb)		;
	sts	PIN_PWM2En_Set,Reg1		;
	mov	Reg4,Reg1			;

	ldi	Reg1,0xC0
	cp	Reg1,Reg3
	brcc	Ch2_PWMOn_

	clr	Reg4

Ch2_PWMOn_:
	sts	PIN_PWM2En_Clr,Reg4		;

	cp	Reg2,FF
	cpc	Reg3,FF
	brne	Ch2_SetPWM

Ch2_PWMMax:
	cbr	Reg0,(1<<Ch2_CC_bp)		; Disable PWM Output Compare

	ldi	Reg1,(1<<PIN_PWM2)		; Pin PWM low
	sts	PortSET_PWM2,Reg1		; (inverted)

Ch2_SetPWM:
	sts	Ch2_CC,Reg0			; Save CompareChannel Register

	sts	Ch2_CCH,Reg3		; Save PWM
	sts	Ch2_CCL,Reg2		;

	ldi	Reg0,16			; Calculate 16 random values
	mov	Reg9,Reg0

Ch2_RandomLoop:
	lds	Reg0,Ch2_DACH
	lsl	Reg0
	brcc	Ch2_RandomOk
	ser	Reg0
Ch2_RandomOk:
	com	Reg0
	push	Reg2
	ld	Reg2,y+			; Subtract Random from Period
	ld	Reg1,y+			;
	call	Mul_8x16

	lds	Reg5,Ch2_PerH		; Get PWM Period
	lds	Reg4,Ch2_PerL		;
	sub	Reg4,Reg1			;
	sbc	Reg5,Reg2			;

	pop	Reg2
	ldi	Reg0,~0x03			;
	and	Reg4,Reg0			;
	st	z+,Reg4			; Save randomised PWM Period
	st	z+,Reg5			;

	ser	Reg1			; Enable 1250ns sooner
	ldi	Reg0,(256-160)		;
	add	Reg0,Reg4			;
	adc	Reg1,Reg5			;
	st	z+,Reg0			; Save EN_PWM
	st	z+,Reg1			;

	rcall	Mul_16x16			; Adjust PWM to Period

	sbrs	F_BlockLF,BlockLF
	rjmp	Ch2_SetPWMLF

	st	z+,Reg2			; Set PWM LowFreq
	st	z+,Reg3			;

	sbrs	F_BlockMF,BlockMF
	rjmp	Ch2_SetPWMMF

	st	z+,Reg2			; Set PWM MidFreq
	st	z+,Reg3			;

	rjmp	Ch2_SetPWMHF

Ch2_SetPWMLF:
	st	z+,Reg2			; Set PWM LowFreq
	st	z+,Reg3			;

	lds	Reg5,Ch2_LFMFCompFactorH
	lds	Reg4,Ch2_LFMFCompFactorL
	cpse	Reg5,FF
	rcall	Mul_16x16

Ch2_SetPWMMF:
	st	z+,Reg2			; Set PWM MidFreq
	st	z+,Reg3			;

	lds	Reg5,Ch2_MFHFCompFactorH
	lds	Reg4,Ch2_MFHFCompFactorL
	cpse	Reg5,FF
	rcall	Mul_16x16

Ch2_SetPWMHF:
	lds	Reg0,Ch2_DACH		; Compensate Risetime
	lds	Reg1,RiseTimeCh2		; Get Risetime in ns
	com	Reg0			;
	mul	Reg1,Reg0			;
	lsr	R1			; 1Cycle=8ns (1/(32Mhz*4)=7.8ns)
	lsr	R1			;
	lsr	R1			;
	add	Reg2,R1			;
	adc	Reg3,Zero			;

	st	z+,Reg2			; Set PWM HighFreq
	st	z+,Reg3			;

	dec	Reg9
	breq	End_Ch2_CalculatePWM_

	lds	Reg3,Ch2_CCH		; Retrieve PWM
	lds	Reg2,Ch2_CCL		;
	rjmp	Ch2_RandomLoop
End_Ch2_CalculatePWM_:

	cpi	yl,low(RandomTable+48*2)
	ldi	Reg0,high(RandomTable+48*2)
	cpc	yh,Reg0
	brcs	End_Ch2_CalculatePWM

	ldi	yh,high(RandomTable)
	ldi	yl,low(RandomTable)

End_Ch2_CalculatePWM:
	sts	Tmp_yh,yh
	sts	Tmp_yl,yl	

;* ------------------------------------------------------------------------
;*  Calculate Ch4:
;* ------------------------------------------------------------------------
	
	lds	Reg0,NrOutputs
	cpi	Reg0,4
	brcc	Ch4_CalculatePWM
	rjmp	End_Ch4_CalculatePWM
Ch4_CalculatePWM:

;* ------------------------------------------------------------------------
;*  Channel4 Set DAC:
;* ------------------------------------------------------------------------

Channel4SetDAC:
	lds	Reg2,Ch4_DacSrcH		; DAC source: own level before the sensitivity, TW: Master, crossfaded (V3.26)
	lds	Reg1,Ch4_DacSrcL		;

	sbrc	F_TunableMode,TunableMode	; Get filtered DMX Level
	lds	Reg2,Ch4_DacSrcH		;
	sbrc	F_TunableMode,TunableMode	;
	lds	Reg1,Ch4_DacSrcL		;

	lds	Reg0,ModeFlagsL
	sbrs	F_IdentifyActive,IdentifyActive
	sbrs	Reg0,ModeChangeOver
	rjmp	Ch4_SetDAC

	lds	Reg2,XO_DacH
	lds	Reg1,XO_DacL

Ch4_SetDAC:
	lds	Reg0,MaxCurrent
	subi	Reg0,DacMinimumHF
	rcall	Mul_8x16
	subi	Reg2,(256-DacMinimumHF)

Ch4_SetDAC_:
#ifdef MeasureTWTable
	ser	Reg2
	ser	Reg1
#endif
	sts	DACB_CH0DATA,Reg1		; Write data to DAC
	sts	DACB_CH0DATA+1,Reg2		;
	sts	Ch4_DACH,Reg2
	sts	Ch4_DACL,Reg1

;* ------------------------------------------------------------------------
;*  Channel4 Set EnableMF/EnableLF Flags:
;* ------------------------------------------------------------------------

	cpi	Reg2,DACimmediate		; DAC HighByte already in Reg2
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableHFim4,EnableHFim4	;

	sbrc	F_BlockMF,BlockMF
	rjmp	End_Ch4_SetFreqFlags

	ldi	Reg0,DacMinimumMF		;
	cp	Reg0,Reg2			; DAC HighByte already in Reg2
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableMF4,EnableMF4		;

	sbrc	F_BlockLF,BlockLF
	rjmp	End_Ch4_SetFreqFlags

	ldi	Reg0,DacMinimumLF		;
	cp	Reg0,Reg2			; 
	in	Reg0,CPU_SREG		;
	bst	Reg0,CPU_C_bp		;
	bld	F_EnableLF4,EnableLF4		;
End_Ch4_SetFreqFlags:

;* ------------------------------------------------------------------------
;*  Channel4 Set LFMF/MFHF Compensation:
;* ------------------------------------------------------------------------

	ldi	zh,high(2*LFMFHF_Table)		; Get LFMF/MFHF Factors from Table
	ldi	zl,low(2*LFMFHF_Table)		;
		
	subi	Reg2,50			; Table starts at DAC=50
	brcs	Ch4_DacLow			; DAC HighByte already in Reg2

	add	zl,Reg2			; 2 values per DAC setting
	adc	zh,Zero			;
	add	zl,Reg2			;
	adc	zh,Zero			;

	lpm	Reg4,z+
	lpm	Reg6,z+
	lpm	Reg3,z+
	lpm	Reg5,z

	rcall	InterpolateLFMF		;  DAC already in Reg2:Reg1
	sts	Ch4_LFMFCompFactorH,Reg4
	sts	Ch4_LFMFCompFactorL,Reg3

	mov	Reg4,Reg6
	mov	Reg3,Reg5

	rcall	InterpolateLFMF		;  DAC already in Reg2:Reg1
	sts	Ch4_MFHFCompFactorH,Reg4
	sts	Ch4_MFHFCompFactorL,Reg3

	rjmp	Ch4_EndSetComp

Ch4_DacLow:
	lpm	Reg5,z+
	lpm	Reg4,z
	sts	Ch4_LFMFCompFactorH,Reg5
	sts	Ch4_LFMFCompFactorL,Zero

	sts	Ch4_MFHFCompFactorH,Reg4
	sts	Ch4_MFHFCompFactorL,Zero
Ch4_EndSetComp:

;* ------------------------------------------------------------------------
;*  Calculate Ch4 PWM Period:
;* ------------------------------------------------------------------------

	sbrs	F_TunableMode,TunableMode
	rjmp	Ch4_Period_RGBW

Ch4_Period_TW:
	lds	Reg3,Master_Dim_H		;
	lds	Reg2,Master_Dim_L		;

	ldi	Reg1,27			; Calculate Slope
	ldi	Reg0,0			;
	sub	Reg0,Reg2			;
	sbc	Reg1,Reg3			;
	brcc	Ch4_PeriodOk1		;
	clr	Reg1			;
	clr	Reg0			;
Ch4_PeriodOk1:				;
	lsl	Reg0			;
	rol	Reg1			;
	lsl	Reg0			;
	rol	Reg1			;
	lsl	Reg0			;
	rol	Reg1			;

	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_LowFrequency)); Get PWM Period for Low Frequency
	cpi	Reg0,low(INT(PWM_ClockHiRes/PWM_LowFrequency))
	cpc	Reg1,Reg2
	brcs	Ch4_PeriodOk2

	ldi	Reg1,high(INT(PWM_ClockHiRes/PWM_LowFrequency))
	ldi	Reg0,low(INT(PWM_ClockHiRes/PWM_LowFrequency))
	rjmp	Ch4_SetPeriod

Ch4_PeriodOk2:
	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_HighFrequency)); Get PWM Period for High Frequency
	cpi	Reg0,low(INT(PWM_ClockHiRes/PWM_HighFrequency))
	cpc	Reg1,Reg2
	brcc	Ch4_SetPeriod

	ldi	Reg1,high(INT(PWM_ClockHiRes/PWM_HighFrequency))
	ldi	Reg0,low(INT(PWM_ClockHiRes/PWM_HighFrequency))
	rjmp	Ch4_SetPeriod


Ch4_Period_RGBW:
	lds	Reg2,Ch4_PwmH
	lds	Reg1,Ch4_PwmL

	ldi	Reg0,INT((PWM_LowFrequency+499)/500)
	cp	Reg2,Reg0
	brcs	Ch4_DIMlevel1

Ch4_DIMlevel2:
	mov	Reg4,Reg2
	mov	Reg3,Reg1

	clr	Reg5
	lsr	Reg4
	ror	Reg3
	lsr	Reg4
	ror	Reg3

	ldi	Reg2,0xFA
	clr	Reg1
	clr	Reg0
	rcall	Div_24_24			; Reg1:Reg0= PWM Period

	ldi	Reg2,high(INT(PWM_ClockHiRes/PWM_HighFrequency)); Set PWM Period for High Frequency

	cp	Reg0,Zero
	cpc	Reg1,Reg2
	brcc	Ch4_SetPeriod

	mov	Reg1,Reg2
	clr	Reg0

	rjmp	Ch4_SetPeriod

Ch4_DIMlevel1:
	ldi	Reg1,high(INT((PWM_ClockHiRes)/PWM_LowFrequency)); Set PWM Period for Low Frequency
	ldi	Reg0,low(INT((PWM_ClockHiRes)/PWM_LowFrequency));

Ch4_SetPeriod:
	sts	Ch4_PerH,Reg1		;
	sts	Ch4_PerL,Reg0		;
Ch4_End_SetPeriod:
	
;* ------------------------------------------------------------------------
;*  Channel4 Calculate PWM Compare Values:
;* ------------------------------------------------------------------------

	ldi	zh,high(Ch4_PWM_Table)
	ldi	zl,low(Ch4_PWM_Table)

	lds	yh,Tmp_yh
	lds	yl,Tmp_yl

	lds	Reg3,Ch4_PwmH
	lds	Reg2,Ch4_PwmL

	lds	Reg0,Ch4_CC			; Get CompareChannel Register

	cp	Reg2,Zero
	cpc	Reg3,Zero
	brne	Ch4_PWMOn

Ch4_PWMOff:
	cbr	Reg0,(1<<Ch4_CC_bp)		; Disable PWM Output Compare

	sts	PIN_PWM4En_SET,Zero		; For Fast Interrupt
	ldi	Reg1,(1<<PIN_PWM4_ENa)		;
	sbrc	F_PCB_V03,PCB_V03		;
	ldi	Reg1,(1<<PIN_PWM4_ENb)		;
	sts	PIN_PWM4En_Clr,Reg1		;

	ldi	Reg1,(1<<PIN_PWM4)		; Pin PWM high
	sts	PortCLR_PWM4,Reg1		; (inverted)

	rjmp	Ch4_SetPWM
	
Ch4_PWMOn:
	sbr	Reg0,(1<<Ch4_CC_bp)		; Enable PWM Output Compare

	ldi	Reg1,(1<<PIN_PWM4_ENa)		; For Fast Interrupt
	sbrc	F_PCB_V03,PCB_V03		;
	ldi	Reg1,(1<<PIN_PWM4_ENb)		;
	sts	PIN_PWM4En_Set,Reg1		;
	mov	Reg4,Reg1			;

	ldi	Reg1,0xC0
	cp	Reg1,Reg3
	brcc	Ch4_PWMOn_

	clr	Reg4			;

Ch4_PWMOn_:
	sts	PIN_PWM4En_Clr,Reg4

	cp	Reg2,FF
	cpc	Reg3,FF
	brne	Ch4_SetPWM

Ch4_PWMMax:
	cbr	Reg0,(1<<Ch4_CC_bp)		; Disable PWM Output Compare

	ldi	Reg1,(1<<PIN_PWM4)		; Pin PWM low
	sts	PortSET_PWM4,Reg1		; (inverted)

Ch4_SetPWM:
	sts	Ch4_CC,Reg0			; Save CompareChannel Register

	sts	Ch4_CCH,Reg3		; Save PWM
	sts	Ch4_CCL,Reg2		;

	ldi	Reg0,16			; Calculate 16 random values
	mov	Reg9,Reg0

Ch4_RandomLoop:
	lds	Reg0,Ch4_DACH
	lsl	Reg0
	brcc	Ch4_RandomOk
	ser	Reg0
Ch4_RandomOk:
	com	Reg0
	push	Reg2
	ld	Reg2,y+			; Subtract Random from Period
	ld	Reg1,y+			;
	call	Mul_8x16

	lds	Reg5,Ch4_PerH		; Get PWM Period
	lds	Reg4,Ch4_PerL		;
	sub	Reg4,Reg1			;
	sbc	Reg5,Reg2			;

	pop	Reg2
	ldi	Reg0,~0x03			;
	and	Reg4,Reg0			;
	st	z+,Reg4			; Save randomised PWM Period
	st	z+,Reg5			;

	ser	Reg1			; Enable 1250ns sooner
	ldi	Reg0,(256-160)		;
	add	Reg0,Reg4			;
	adc	Reg1,Reg5			;
	st	z+,Reg0			; Save EN_PWM
	st	z+,Reg1			;

	rcall	Mul_16x16			; Adjust PWM to Period

	sbrs	F_BlockLF,BlockLF
	rjmp	Ch4_SetPWMLF

	st	z+,Reg2			; Set PWM LowFreq
	st	z+,Reg3			;

	sbrs	F_BlockMF,BlockMF
	rjmp	Ch4_SetPWMMF

	st	z+,Reg2			; Set PWM MidFreq
	st	z+,Reg3			;

	rjmp	Ch4_SetPWMHF

Ch4_SetPWMLF:
	andi	Reg2,~0x03
	st	z+,Reg2			; Set PWM LowFreq
	st	z+,Reg3			;

	lds	Reg5,Ch4_LFMFCompFactorH
	lds	Reg4,Ch4_LFMFCompFactorL
	cpse	Reg5,FF
	rcall	Mul_16x16

Ch4_SetPWMMF:
	st	z+,Reg2			; Set PWM MidFreq
	st	z+,Reg3			;

	lds	Reg5,Ch4_MFHFCompFactorH
	lds	Reg4,Ch4_MFHFCompFactorL
	cpse	Reg5,FF
	rcall	Mul_16x16

Ch4_SetPWMHF:
	lds	Reg0,Ch4_DACH		; Compensate Risetime
	lds	Reg1,RiseTimeCh4		; Get Risetime in ns
	com	Reg0			;
	mul	Reg1,Reg0			;
	lsr	R1			; 1Cycle=8ns (1/(32Mhz*4)=7.8ns)
	lsr	R1			;
	lsr	R1			;
	add	Reg2,R1			;
	adc	Reg3,Zero			;

	st	z+,Reg2			; Set PWM HighFreq
	st	z+,Reg3			;

	dec	Reg9
	breq	End_Ch4_CalculatePWM_

	lds	Reg3,Ch4_CCH		; Retrieve PWM
	lds	Reg2,Ch4_CCL		;
	rjmp	Ch4_RandomLoop
End_Ch4_CalculatePWM_:

	cpi	yl,low(RandomTable+48*2)
	ldi	Reg0,high(RandomTable+48*2)
	cpc	yh,Reg0
	brcs	End_Ch4_CalculatePWM

	ldi	yh,high(RandomTable)
	ldi	yl,low(RandomTable)

End_Ch4_CalculatePWM:
	sts	Tmp_yh,yh
	sts	Tmp_yl,yl

	cbr	F_PWMLock,(1<<PWMLock)		; Clear Flag: PWMLock	
	ret

;* ------------------------------------------------------------------------
;*  Function  :InterpolateLFMF
;*  Purpose   :
;*  Arguments :Reg2:Reg1= DAC data 12bit LeftAligned, Reg4= Table Value, Reg3= Next Table Value
;*  Uses      :-
;*  Returns   :Reg4:Reg3= Compensation value
;* ------------------------------------------------------------------------

InterpolateLFMF:
	sub	Reg3,Reg4
	brcc	LFMFOk
	com	Reg3
	inc	Reg3
	mul	Reg3,Reg1	
	clr	Reg3
	sub	Reg3,R0
	sbc	Reg4,R1

	ret

LFMFOk:
	mul	Reg3,Reg1
	add	Reg4,R1
	mov	Reg3,R0

	ret

;* ------------------------------------------------------------------------
;*  Function  :Search_I2S
;*  Purpose   :
;*  Arguments :-
;*  Uses      :-
;*  Returns   :Slave addresses: Slave_MCP4725_Ch1/Ch2
;* ------------------------------------------------------------------------

Search_I2S:
	ldi	Reg0,1			;
	sts	TWIWrite,Reg0		;
	sts	TWIRead,Zero		;

Search_DAC_Ch1:
	ldi	Reg0,Slave_MCP4725A0_Ch1	; Get Slave Base Address
Search_DAC_Ch1_:
	sts	TWISlave,Reg0
	rcall	TWI_Exe			; Execute TWI routine

	lds	Reg0,TWISlave
	lds	Reg1,TWIE_MASTER_STATUS
	sbrs	Reg1,TWI_MASTER_RXACK_bp
	rjmp	Set_DAC_Ch1

	cpi	Reg0,Slave_MCP4725A3_Ch1	; Compare to highest address
	breq	Search_I2S_Error

	ldi	Reg1,0x04
	add	Reg0,Reg1
	rjmp	Search_DAC_Ch1_	

Set_DAC_Ch1:
	sts	Slave_MCP4725_Ch1,Reg0

Search_DAC_Ch2:
	ldi	Reg0,Slave_MCP4725A0_Ch2	; Get Slave Base Address
Search_DAC_Ch2_:
	sts	TWISlave,Reg0
	rcall	TWI_Exe			; Execute TWI routine

	lds	Reg0,TWISlave
	lds	Reg1,TWIE_MASTER_STATUS
	sbrs	Reg1,TWI_MASTER_RXACK_bp
	rjmp	Set_DAC_Ch2

	cpi	Reg0,Slave_MCP4725A3_Ch2	; Compare to highest address
	breq	Search_I2S_Error

	ldi	Reg1,0x04
	add	Reg0,Reg1
	rjmp	Search_DAC_Ch2_	

Set_DAC_Ch2:
	sts	Slave_MCP4725_Ch2,Reg0
	ret

Search_I2S_Error:
	sbr	F_DacError,(1<<DacError)
	ret

;* ------------------------------------------------------------------------
;*  Function  :Set_DAC1/Set_DAC2
;*  Purpose   :
;*  Arguments :Reg2:Reg1= DAC data 12bit LeftAligned
;*  Uses      :Reg6,Reg3,Reg0, zh:zl
;*  Returns   :Reg2= DAC HighByte
;* ------------------------------------------------------------------------

Set_DAC1:
	lds	Reg6,DAC1_H
	lds	Reg3,DAC1_L

	cp	Reg3,Reg1
	cpc	Reg6,Reg2
	breq	END_Set_DAC

Set_DAC1_:
	sts	DAC1_H,Reg2
	sts	DAC1_L,Reg1
	lds	Reg0,Slave_MCP4725_Ch1		; Get Slave Address
	rjmp	Set_DAC

Set_DAC2:
	lds	Reg6,DAC2_H
	lds	Reg3,DAC2_L

	cp	Reg3,Reg1
	cpc	Reg6,Reg2
	breq	END_Set_DAC

Set_DAC2_:
	sts	DAC2_H,Reg2
	sts	DAC2_L,Reg1
	lds	Reg0,Slave_MCP4725_Ch2		; Get Slave Address

Set_DAC:
	push	Reg2			; Save DAC
	push	Reg1			;

	sts	TWISlave,Reg0

	ldi	zh,high(TWI_WriteBuffer)
	ldi	zl,low(TWI_WriteBuffer)

	lsr	Reg2			; Make RightAligned
	ror	Reg1			;
	lsr	Reg2			;
	ror	Reg1			;
	lsr	Reg2			;
	ror	Reg1			;
	lsr	Reg2			;
	ror	Reg1			;

	st	z+,Reg2			; Set DAC Data, 12bit RightAligned. HighByte
	st	z,Reg1			; LowByte
	sbiw	zh:zl,1

	ldi	Reg0,3			; Bytes to transmit incl Slave Address
	sts	TWIWrite,Reg0		;
	sts	TWIRead,Zero		; Bytes to receive
	rcall	TWI_Exe			; Execute TWI routine

	pop	Reg1			; Retrieve DAC
	pop	Reg2			;

END_Set_DAC:
	ret

;* ------------------------------------------------------------------------
;*  Function  :Filter_LP
;*  Purpose   :Lowpass filter
;*  Arguments :Reg1:Reg0= Filter state, zh:zl= Filter input, Reg2= DimSpeed
;*  Uses      :-
;*  Returns   :Reg1:Reg0= New Filter state
;* ------------------------------------------------------------------------
Filter_LP:
	cpse	Reg2,Zero			; DimSpeed 0: state = input (V3.20, the
	rjmp	Filter_LP_			; Dynamic Mode Switch Filter outside a switch)

	movw	Reg1:Reg0,zh:zl
	ret

Filter_LP_:
	sub	zl,Reg0			; Compare them
	sbc	zh,Reg1			;
	breq	END_Filter_LP		; Stop if filter output stable
	brcs	Filter_Down			; Jump if DMX < Filter output

Filter_Up:
DimSpeed1:
	lsr	zh			;
	ror	zl			;
	dec	Reg2
	brne	DimSpeed1

	cp	zl,Zero
	cpc	zh,Zero
	brne	AddFraction

	adiw	Reg1:Reg0,1			;
	ret				; Done dimming up

AddFraction:
	add	Reg0,zl			;
	adc	Reg1,zh			;
	ret				; Done dimming up

Filter_Down:
	com	zl			; Negate
	com	zh			;
	adiw	zh:zl,1			;

DimSpeed2:
	lsr	zh			;
	ror	zl			;
	dec	Reg2
	brne	DimSpeed2

	cp	zl,Zero
	cpc	zh,Zero
	brne	SubtractFraction

	sbiw	Reg1:Reg0,1			;
	ret				; Done dimming down

SubtractFraction:
	sub	Reg0,zl			;
	sbc	Reg1,zh			;

END_Filter_LP:
	ret				; Done dimming down
	
;* ------------------------------------------------------------------------
;*  Function  :Div_24_24
;*  Purpose   :-
;*  Arguments :Reg2:Reg1:Reg0 / Reg5:Reg4:Reg3
;*  Uses      :-
;*  Returns   :Reg2:Reg1:Reg0= Quotient, Reg8:Reg7:Reg6= Remainder
;* ------------------------------------------------------------------------

Div_24_24:
	push	yh

	cp	Reg3,Zero		; Test for divide by 0
	cpc	Reg4,Zero		;
	cpc	Reg5,Zero		;
	brne	Div24u		;
	inc	Reg3		; Make Divide by 1

Div24u:	
	clr	Reg6		; Clear remainder Low byte 
	clr	Reg7		; Clear remainder mid byte 
	clr	Reg8		; Clear remainder High byte
	clc			; Clear carry 
	ldi	yh,25		; Init loop counter 
                                    
D16u_1:
	rol	Reg0		; Shift left dividend 
	rol	Reg1 
	rol	Reg2
	dec	yh		; Decrement counter 
	breq	END_Div_24_24	;

D16u_2:
	rol	Reg6		; Shift Dividend into Remainder 
	rol	Reg7 
	rol	Reg8 
	sub	Reg6,Reg3		; Remainder = Remainder - Divisor 
	sbc	Reg7,Reg4		; 
	sbc	Reg8,Reg5 
	brcc	D16u_3		; If result negative 

	add	Reg6,Reg3		; Restore Remainder 
	adc	Reg7,Reg4 
	adc	Reg8,Reg5 
	clc			; Clear carry to be shifted into result 
	rjmp	D16u_1		; else 

D16u_3: 	
	sec			; Set carry to be shifted into result 
	rjmp	D16u_1 
         
END_Div_24_24:     
	pop	yh   
	ret

;* ------------------------------------------------------------------------
;*  Function  :Mul_8x16
;*  Purpose   :-
;*  Arguments :Reg2:Reg1 * Reg0
;*  Uses      :R1:R0
;*  Returns   :Reg2:Reg1:Reg0
;* ------------------------------------------------------------------------

Mul_8x16:
	push	Reg0
	mul	Reg1,Reg0
	movw	Reg1:Reg0,R1:R0

	pop	R0
	mul	R0,Reg2
	clr	Reg2
	add	Reg1,R0
	adc	Reg2,R1
	
	ret

;* ------------------------------------------------------------------------
;*  Function  :Mul_8x24
;*  Purpose   :-
;*  Arguments :Reg3:Reg2:Reg1 * Reg0
;*  Uses      :R1:R0
;*  Returns   :Reg3:Reg2:Reg1:Reg0
;* ------------------------------------------------------------------------

Mul_8x24:
	push	Reg1			; Save 1L
	push	Reg2			; Save 1M

	mul	Reg3,Reg0			; Multiply 1H with 2
	mov	Reg2,R0			; copy to MSW Result
	mov	Reg3,R1			;

	pop	R0			; Retrieve 1M
	mul	R0,Reg0	 		; Multiply 1M with 2
	mov	Reg1,R0 			; Add to Result
	add	Reg2,R1			;
	adc	Reg3,Zero			;

	pop	R0			; Retrieve 1L
	mul	R0,Reg0	 		; Multiply 1L with 2
	mov	Reg0,R0 			; Add to Result
	add	Reg1,R1			;
	adc	Reg2,Zero			;
	adc	Reg3,Zero			;

	ret

;* ------------------------------------------------------------------------
;*  Function  :Mul_16x16
;*  Purpose   :-
;*  Arguments :Reg5:Reg4 x Reg3:Reg2
;*  Uses      :R1,R0,Reg7,Reg6
;*  Returns   :Reg3:Reg2:Reg1:Reg0
;* ------------------------------------------------------------------------

Mul_16x16:
	mul	Reg4,Reg2 			; Multiply LSBytes	
	movw	Reg1:Reg0,R1:R0		;

	mul	Reg5,Reg2 			; Multiply 1H with 2L
	add	Reg1,R0			; C== 0!
	mov	Reg2,R1

	mul	Reg4,Reg3 			; Multiply 1L with 2H
	add	Reg1,R0
	adc	Reg2,R1
	mov	R0,Reg3
	clr	Reg3
	adc	Reg3,Zero

	mul	Reg5,R0 			; Multiply MSBytes
	add	Reg2,R0
	adc	Reg3,R1

	ret

;* ------------------------------------------------------------------------
;*  Function  :TWI_Exe
;*  Purpose   :-
;*  Arguments :TWISlave,TWIWrite,TWIRead, zh:zl= Writebuffer yh:yl= Readbuffer
;*  Uses      :-
;*  Returns   :Readbuffer
;* ------------------------------------------------------------------------

TWI_Exe:
	push	Reg0
	push	Reg1

	ldi	Reg0,TWI_MASTER_BUSSTATE0_bm	; Force TWI to Idle
	sts	TWIE_MASTER_STATUS,Reg0		;

TWI_Wait_READY:				; Wait for STATUS= IDLE
	lds	Reg0,TWIE_MASTER_STATUS		;
	sbrc	Reg0,TWI_MASTER_BUSSTATE1_bp	;
	rjmp	TWI_Wait_READY		;
	sbrs	Reg0,TWI_MASTER_BUSSTATE0_bp	;
	rjmp	TWI_Wait_READY		;

	lds	Reg0,TWISlave		; Load Slave Address into Data Register
	sts	TWIE_MASTER_ADDR,Reg0		; Send START condition and Slave Address

TWI_Wait_START:
	lds	Reg0,TWIE_MASTER_STATUS		; Wait for START condition to be transmitted
	sbrs	Reg0,TWI_MASTER_WIF_bp		; 
	rjmp	TWI_Wait_START		;

	sbrc	Reg0,TWI_MASTER_ARBLOST_bp
	rjmp	TWI_ArbitrationLost

	sbrc	Reg0,TWI_MASTER_BUSERR_bp
	rjmp	TWI_BusError

	sbrc	Reg0,TWI_MASTER_RXACK_bp
	rjmp	TWI_Error

TWI_START_Ok:
	lds	Reg1,TWIWrite		; Get nr of bytes to be transmitted (incl Slave Address)
	dec	Reg1			; Slave Address was allready transmitted

TWI_WriteDataLoop:
	ld	Reg0,z+			; Load data into Data Register
	sts	TWIE_MASTER_DATA,Reg0		;

TWI_Wait_WrData:
	lds	Reg0,TWIE_MASTER_STATUS		; Wait for data to transmit and
	sbrs	Reg0,TWI_MASTER_WIF_bp		; ACK/NACK to receive
	rjmp	TWI_Wait_WrData		;

	sbrc	Reg0,TWI_MASTER_ARBLOST_bp
	rjmp	TWI_ArbitrationLost

	sbrc	Reg0,TWI_MASTER_BUSERR_bp
	rjmp	TWI_BusError

	sbrc	Reg0,TWI_MASTER_RXACK_bp
	rjmp	TWI_Error

	dec	Reg1			; All data transmitted?
	brne	TWI_WriteDataLoop		;

	lds	Reg1,TWIRead		; Get nr of bytes to be received
	tst	Reg1
	brne	TWI_RX
	
	rjmp	TWI_STOP

TWI_RX:
	lds	Reg0,TWISlave		; Load Slave Address into Data Register
	inc	Reg0			; Set Read bit
	sts	TWIE_MASTER_ADDR,Reg0		; Send Repeated START condition and Slave Address

TWI_ReadDataLoop:
TWI_Wait_RdData:
	lds	Reg0,TWIE_MASTER_STATUS		; Wait for data to be received
	sbrs	Reg0,TWI_MASTER_RIF_bp		; 
	rjmp	TWI_Wait_RdData		;

	lds	Reg0,TWIE_MASTER_DATA		; Read data from Data Register
	st	y+,Reg0			; Store data

	cpi	Reg1,1
	breq	TWI_Read_LastByte

	ldi	Reg0,TWI_MASTER_CMD1_bm		; Send ACK & receive next byte
	sts	TWIE_MASTER_CTRLC,Reg0		;

	dec	Reg1			; Decrement counter
	rjmp	TWI_ReadDataLoop		;

TWI_Read_LastByte:
	ldi	Reg0,TWI_MASTER_ACKACT_bm|TWI_MASTER_CMD1_bm|TWI_MASTER_CMD0_bm; Send NACK & STOP
	sts	TWIE_MASTER_CTRLC,Reg0

	rjmp	END_TWI

TWI_ArbitrationLost:
TWI_BusError:
	sts	TWIE_MASTER_STATUS,Reg0		; Clear Flags
TWI_Error:
TWI_STOP:
	ldi	Reg0,TWI_MASTER_CMD1_bm|TWI_MASTER_CMD0_bm; Send STOP condition
	sts	TWIE_MASTER_CTRLC,Reg0

END_TWI:
	pop	Reg1
	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :ClearSRAM
;*  Purpose   :Clear RAM
;*  Arguments :-
;*  Uses      :zh:zl
;*  Returns   :-
;* ------------------------------------------------------------------------

ClearSRAM:
	ldi	zh,high(WDRChecksum+1)		; Start at 0x0....
	ldi	zl,low(WDRChecksum+1)		;

ClearSRAM_Loop:	
	st	z+,Zero

	cpi	zh,high(SRAM_END)
	brne	ClearSRAM_Loop
	cpi	zl,low(SRAM_END)
	brne	ClearSRAM_Loop

	ret

;* ------------------------------------------------------------------------
;*  Function  :ClearRegisters
;*  Purpose   :Clear all Registers
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

ClearRegisters:
	clr	R0			; Clear all Registers
	clr	R1
	clr	R2
	clr	R3
	clr	R4
	clr	R5
	clr	R6
	clr	R7
	clr	R8
	clr	R9
	clr	R10
	clr	R11
	clr	R12
	clr	R13
	clr	R14
	clr	R15
	clr	R16
	clr	R17
	clr	R18
	clr	R19
	clr	R20
	clr	R21
	clr	R22
	clr	R23
	clr	R24
	clr	R25
	clr	R26
	clr	R27
	clr	R28
	clr	R29
	clr	R30
	clr	R31

	ret

;* ------------------------------------------------------------------------
;*  Function  :InitIO_I2C
;*  Purpose   :Init IO I2C Pins only
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

InitIO_I2C:
	sts	PORTE_PIN0CTRL,Zero		; Set pin-settings port E
	sts	PORTE_PIN1CTRL,Zero		;

	sts	PORTE_OUT,Zero		;
	sts	PORTE_DIR,Zero		;
			
	ret

;* ------------------------------------------------------------------------
;*  Function  :InitIO
;*  Purpose   :Init all IO Pins
;*  Arguments :-
;*  Uses      :Reg0, Reg1, Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

InitIO:
	ldi	Reg1,PORT_INVEN_bm		; PinCTRL for Invert Polarity
	ldi	Reg2,PORT_OPC1_bm|PORT_OPC0_bm	; PinCTRL for Pull-Up

Init_PortA:
	sts	PORTA_PIN0CTRL,Zero		;
	sts	PORTA_PIN1CTRL,Zero		;
	sts	PORTA_PIN2CTRL,Zero		;
	sts	PORTA_PIN3CTRL,Zero		;
	sts	PORTA_PIN4CTRL,Zero		;
	sts	PORTA_PIN5CTRL,Zero		;
	sts	PORTA_PIN6CTRL,Zero		;
	sts	PORTA_PIN7CTRL,Zero		;

	sts	PORTA_OUT,Zero		; Set pin-settings port A
	ldi	Reg0,0x03			;
	sts	PORTA_DIR,Reg0		;

Init_PortB:
	sts	PORTB_PIN0CTRL,Zero		; 
	sts	PORTB_PIN1CTRL,Zero		;
	sts	PORTB_PIN2CTRL,Zero		;
	sts	PORTB_PIN3CTRL,Zero		;

	sts	PORTB_OUT,Zero		; Set pin-settings port B
	ldi	Reg0,0x0C			;
	sts	PORTB_DIR,Reg0		;

Init_PortC:
	sts	PORTC_PIN0CTRL,Reg1		; Invert PWM4
	sts	PORTC_PIN1CTRL,Zero		;
	sts	PORTC_PIN2CTRL,Zero		;
	sts	PORTC_PIN3CTRL,Zero		;
	sts	PORTC_PIN4CTRL,Reg1		; Invert PWM2
	sts	PORTC_PIN5CTRL,Zero		;
	sts	PORTC_PIN6CTRL,Zero		;
	sts	PORTC_PIN7CTRL,Zero		;

	sts	PORTC_OUT,Zero		; Set pin-settings port C 
	ldi	Reg0,0xFF			;
	sts	PORTC_DIR,Reg0		;

Init_PortD:
	sts	PORTD_PIN0CTRL,Reg1		; Invert PWM1
	sts	PORTD_PIN1CTRL,Zero		;
	sts	PORTD_PIN2CTRL,Zero		;
	sts	PORTD_PIN3CTRL,Zero		;
	sts	PORTD_PIN4CTRL,Reg1		; Invert PWM3
	sts	PORTD_PIN5CTRL,Zero		;
	sts	PORTD_PIN6CTRL,Zero		;
	sts	PORTD_PIN7CTRL,Zero		;

	ldi	Reg0,0x08			; Set pin-settings port D
	sts	PORTD_OUT,Reg0		;
	ldi	Reg0,0xFB			;
	sts	PORTD_DIR,Reg0		;

Init_PortE:
	sts	PORTE_PIN0CTRL,Zero		;
	sts	PORTE_PIN1CTRL,Zero		;
	sts	PORTE_PIN2CTRL,Zero		;
	sts	PORTE_PIN3CTRL,Zero		;

	sts	PORTE_OUT,Zero		; Set pin-settings port E
	ldi	Reg0,0x08			;
	sts	PORTE_DIR,Reg0		;

Init_PortR:
	sts	PORTR_PIN0CTRL,Zero		;
	sts	PORTR_PIN1CTRL,Zero		;
	
	sts	PORTR_OUT,Zero		; Set pin-settings port R
	sts	PORTR_DIR,Zero		;
			
	ret
	
;* ------------------------------------------------------------------------
;*  Function  :Init_TWI
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

Init_TWI:
	ldi	Reg0,145			; Set I2C Clock frequency to 100kHz 
	sts	TWIE_MASTER_BAUD,Reg0		;

	ldi	Reg0,TWI_MASTER_ENABLE_bm	; Enable TWI Master mode
	sts	TWIE_MASTER_CTRLA,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :Init_IOExpander
;*  Purpose   :Initialise IO Expander
;*  Arguments :-
;*  Uses      :Reg0, Reg1, zh:zl
;*  Returns   :-
;* ------------------------------------------------------------------------

Init_IOExpander:	
	ldi	Reg0,Slave_TCA9555		; Write to IO Expander
	sts	TWISlave,Reg0		;

	ldi	Reg0,4			; All Writes are 4 bytes (Slave Address, Command, Data0, Data1)
	sts	TWIWrite,Reg0		;

	sts	TWIRead,Zero		; Read 0 Bytes

	ldi	Reg1,(1<<Pin_LedRed)|(1<<Pin_LedGreen)|(1<<Pin_HDC); Init Output Register1 for IO Expander
	sts	IOExp_OutReg1,Reg1		;
	sts	IOExp_OutReg1_,Reg1		;

	ldi	zh,high(TWI_WriteBuffer)
	ldi	zl,low(TWI_WriteBuffer)
	ldi	Reg0,IOExp_Out0		; Set Command Byte to write Output Register Pair
	st	z+,Reg0			;
	st	z+,Zero			; Port0 all Low
	st	z,Reg1			; Port1= Reg1
	
	sbiw	zh:zl,2
	rcall	TWI_EXE

	ldi	zh,high(TWI_WriteBuffer)
	ldi	zl,low(TWI_WriteBuffer)
	ldi	Reg0,IOExp_PolInv0		; Set Command Byte to write PolarityInversion Register Pair
	st	z+,Reg0			;
	st	z+,Zero			; Port0 no Inversions
	st	z,Zero			; Port1 no Inversions

	sbiw	zh:zl,2
	rcall	TWI_EXE

	ldi	zh,high(TWI_WriteBuffer)
	ldi	zl,low(TWI_WriteBuffer)
	ldi	Reg0,IOExp_Config0		; Set Command Byte to write Configuration Register Pair
	st	z+,Reg0			;
	st	z+,FF			; Port0 all Inputs
	st	z,Zero			; Port1 all Outputs

	sbiw	zh:zl,2
	rcall	TWI_EXE

	ret

;* ------------------------------------------------------------------------
;*  Function  :IOExpander_Read
;*  Purpose   :Read Input Register0 from IO Expander
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2,Reg3, zh:zl, yh:yl
;*  Returns   :PCB_Rev
;* ------------------------------------------------------------------------

IOExpander_Read:
	ldi	Reg0,Slave_TCA9555		; Read from IO Expander
	sts	TWISlave,Reg0		;

	ldi	Reg0,2			; Write 2 bytes (incl. Slave Address)
	sts	TWIWrite,Reg0		;

	ldi	Reg0,1			; Read 1 bytes
	sts	TWIRead,Reg0		;

	ldi	zh,high(TWI_WriteBuffer)	; Set Command Byte
	ldi	zl,low(TWI_WriteBuffer)		;
	ldi	Reg0,IOExp_In0		;
	st	z,Reg0			;

	ldi	yh,high(IOExp_InReg0)		; Set Read Pointer
	ldi	yl,low(IOExp_InReg0)		;

	rcall	TWI_EXE

	ret

;* ------------------------------------------------------------------------
;*  Function  :IOExpander_Write
;*  Purpose   :Write Output Register1 of IO Expander
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

IOExpander_Write:
	push	Reg0
	push	zh
	push	zl

	ldi	Reg0,Slave_TCA9555		; Write to IO Expander
	sts	TWISlave,Reg0		;

	ldi	zh,high(TWI_WriteBuffer)	; Set Command Byte
	ldi	zl,low(TWI_WriteBuffer)		;
	ldi	Reg0,IOExp_Out1		;
	st	z+,Reg0			;
	lds	Reg0,IOExp_OutReg1
	sts	IOExp_OutReg1_,Reg0		;
	st	z,Reg0			; Set Data
	sbiw	zh:zl,1			; Restore Write Pointer

	ldi	Reg0,3			; Write 3 bytes (incl. Slave Address)
	sts	TWIWrite,Reg0		;

	sts	TWIRead,Zero		; Read 0 bytes

	rcall	TWI_EXE

	pop	zl
	pop	zh
	pop	Reg0

	ret

;* ------------------------------------------------------------------------
;*  Function  :USARTD0_SetDMX
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

USARTD0_SetDMX:
	ldi	Reg0,high(13)		; Set USARTD0 baudrate at 250.000bps
	ori	Reg0,0xF0			; Bscale=-1
	sts	USARTD0_BAUDCTRLB,Reg0		;
	ldi	Reg0,low(13)		;
	sts	USARTD0_BAUDCTRLA,Reg0		;

	ldi	Reg0,USART_CHSIZE2_bm|USART_CHSIZE1_bm|USART_CHSIZE0_bm
	sts	USARTD0_CTRLC,Reg0		; Set USARTD0 9bit no parity

	ldi	Reg0,USART_RXEN_bm|USART_TXEN_bm	; Enable USARTD0 receiver
	sts	USARTD0_CTRLB,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :USARTD0_Set9k6/USARTD0_Set19k2/USARTD0_Set38k4/USARTD0_Set57k6
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg1,Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

USARTD0_Set9k6:
	ldi	Reg0,low(1555)		; Set baudrate at 9.600bps
	ldi	Reg1,high(1555)		;
	ori	Reg1,0xD0			; Bscale=-3
	rjmp	USARTD0_Set

USARTD0_Set19k2:
	ldi	Reg0,low(1547)		; Set baudrate at 19.200bps
	ldi	Reg1,high(1547)		;
	ori	Reg1,0xC0			; Bscale=-4
	rjmp	USARTD0_Set

USARTD0_Set38k4:
	ldi	Reg0,low(2531)		; Set baudrate at 38.400bps
	ldi	Reg1,high(2531)		;
	ori	Reg1,0xB0			; Bscale=-5
	rjmp	USARTD0_Set

USARTD0_Set57k6:
	ldi	Reg0,low(1010)		; Set baudrate at 57.600bps
	ldi	Reg1,high(1010)		;
	ori	Reg1,0xB0			; Bscale=-5

USARTD0_Set:
	sts	USARTD0_BAUDCTRLB,Reg1		; Set USARTD0 baudrate
	sts	USARTD0_BAUDCTRLA,Reg0		;

	ldi	Reg0,USART_CHSIZE1_bm|USART_CHSIZE0_bm
	sts	USARTD0_CTRLC,Reg0		; Set USARTD0 8bit no parity

	ldi	Reg0,USART_RXEN_bm|USART_TXEN_bm
	sts	USARTD0_CTRLB,Reg0		; Enable USARTD0 Transmitter & Receiver

	ret

;* ------------------------------------------------------------------------
;*  Function  :Init_Timers
;*  Purpose   :Initialise Timers
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

Init_Timers:

Init_TimerE0:				; Timer E0 is used for Reply Timing
	ldi	Reg0,low(29999)		; 29999= Counter value for 1ms
	sts	TCE0_PER,Reg0		; Write LowByte to PERL Register
	ldi	Reg0,high(29999)		;
	sts	TCE0_PER+1,Reg0		; Write HighByte to PERH Register
	
	sts	TCE0_CNT,Zero		; Reset Timer Counter  
	sts	TCE0_CNT+1,Zero		; 

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Load Timer/Counter Control RegisterA with CK/1 clock input
	sts	TCE0_CTRLA,Reg0		;

	ldi	Reg0,TC0_OVFINTLVL0_bm		; Enable Timer LowLevel Overflow Interrupt
	sts	TCE0_INTCTRLA,Reg0		;

	rcall	Init_PWMtimers_

	ret

;* ------------------------------------------------------------------------
;*  Function  :Init_PWMtimers
;*  Purpose   :Initialise Timers
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

Init_PWMtimers:
	cli
	rcall	Init_PWMtimers_
	sei
	ret

Init_PWMtimers_:
	sbr	F_PWMLock,(1<<PWMLock)		; Set Flag: PWMLock

	sts	HIRESC_CTRLA,Zero		; All Hires Off
	sts	HIRESD_CTRLA,Zero		;
	sts	HIRESE_CTRLA,Zero		;

;* ------------------------------------------------------------------------

Init_TimerD0:				; TimerD0 is used for PWM1
	ldi	yh,high(Ch1_PWM_Table)
	ldi	yl,low(Ch1_PWM_Table)

	sts	TCD0_INTCTRLA,Zero		; Disable all Interrupts
	sts	TCD0_INTCTRLB,Zero		;

	sts	TCD0_CTRLA,Zero		; Stop Timer
	sts	TCD0_CTRLB,Zero		;

	ldi	Reg0,3*4			; Reset Timer Counter Register 
	sts	TCD0_CNT,Reg0		;
	sts	TCD0_CNT+1,Zero		; 

	ldi	Reg1,high(INT((PWM_ClockHiRes)/PWM_LowFrequency)); Set PWM Period for Low Frequency
	ldi	Reg0,low(INT((PWM_ClockHiRes)/PWM_LowFrequency));
	sts	TCD0_PERBUF,Reg0		;
	sts	TCD0_PERBUF+1,Reg1		;
	sts	TCD0_PER,Reg0		;
	sts	TCD0_PER+1,Reg1		;
	st	y+,Reg0
	st	y+,Reg1

	sts	TCD0_CCA,Zero		; Reset Timer CompareA Register 
	sts	TCD0_CCA+1,Zero		;

	sts	TCD0_CCB,Zero		; Reset Timer CompareB Register 
	sts	TCD0_CCB+1,Zero		;

	sts	TCD0_CCC,Zero		; Set Timer CompareC Register
	sts	TCD0_CCC+1,Zero		;

	sts	TCD0_CCD,Zero		; Reset Timer CompareD Register 
	sts	TCD0_CCD+1,Zero		;

	ldi	Reg0,TC0_WGMODE1_bm|TC0_WGMODE0_bm	; Set Timer to SingleSlope PWM
	sts	TCD0_CTRLB,Reg0		;
	sts	Ch1_CC,Reg0			; Save CompareChannel Register

	sts	TCD0_CTRLD,Zero		; Clear Event Actions

	lds	Reg0,HIRESD_CTRLA		; Enable HiRes
	ori	Reg0,HIRES_HREN0_bm		;
	sts	HIRESD_CTRLA,Reg0		;

	ldi	Reg0,TC0_CCAINTLVL1_bm|TC0_CCBINTLVL1_bm|TC0_CCBINTLVL0_bm
	sts	TCD0_INTCTRLB,Reg0

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Load Timer/Counter Control RegisterA with CK/1 clock input
	sbrs	F_Parallel,Parallel
	sts	TCD0_CTRLA,Reg0		;

;* ------------------------------------------------------------------------

	sbrc	F_Parallel,Parallel
	rjmp	Init_TimerC1

	lds	Reg2,NrOutputs
	cpi	Reg2,2
	brcc	Init_TimerC1
	ret

Init_TimerC1:				; TimerC1 is used for PWM2
	ldi	yh,high(Ch2_PWM_Table)
	ldi	yl,low(Ch2_PWM_Table)

	sts	TCC1_INTCTRLA,Zero		; Disable all Interrupts
	sts	TCC1_INTCTRLB,Zero		;

	sts	TCC1_CTRLA,Zero		; Stop Timer
	sts	TCC1_CTRLB,Zero		;

	sts	TCC1_CNT,Zero		; Reset Timer Counter Register 
	sts	TCC1_CNT+1,Zero		; 

	ldi	Reg1,high(INT((PWM_ClockHiRes)/PWM_LowFrequency)); Set PWM Period for Low Frequency
	ldi	Reg0,low(INT((PWM_ClockHiRes)/PWM_LowFrequency));
	sts	TCC1_PERBUF,Reg0		;
	sts	TCC1_PERBUF+1,Reg1		;
	sts	TCC1_PER,Reg0		;
	sts	TCC1_PER+1,Reg1		;
	st	y+,Reg0
	st	y+,Reg1

	sts	TCC1_CCA,Zero		; Reset Timer CompareA Register 
	sts	TCC1_CCA+1,Zero		;

	sts	TCC1_CCB,Zero		; Reset Timer CompareB Register 
	sts	TCC1_CCB+1,Zero		;

	ldi	Reg0,TC1_WGMODE1_bm|TC1_WGMODE0_bm	; Set Timer to SingleSlope PWM
	sts	TCC1_CTRLB,Reg0		;
	sts	Ch2_CC,Reg0			; Save CompareChannel Register

	sts	TCC1_CTRLD,Zero		; Clear Event Actions

	lds	Reg0,HIRESC_CTRLA		; Enable HiRes
	ori	Reg0,HIRES_HREN1_bm		;
	sts	HIRESC_CTRLA,Reg0		;

	ldi	Reg0,TC1_CCAINTLVL1_bm|TC1_CCBINTLVL1_bm|TC1_CCBINTLVL0_bm
	sts	TCC1_INTCTRLB,Reg0

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Load Timer/Counter Control RegisterA with CK/1 clock input
	sts	TCC1_CTRLA,Reg0		;
	sbrc	F_Parallel,Parallel		; Start Ch1 Timer at the same Time
	sts	TCD0_CTRLA,Reg0		;
	
	ldi	Reg0,3
	sbrc	F_Parallel,Parallel
	ldi	Reg0,2

	cp	Reg2,Reg0
	brcc	Init_TimerD1
	ret

;* ------------------------------------------------------------------------

Init_TimerD1:				; TimerD1 is used for PWM3
	ldi	yh,high(Ch3_PWM_Table)
	ldi	yl,low(Ch3_PWM_Table)

	sts	TCD1_INTCTRLA,Zero		; Disable all Interrupts
	sts	TCD1_INTCTRLB,Zero		;

	sts	TCD1_CTRLA,Zero		; Stop Timer
	sts	TCD1_CTRLB,Zero		;

	ldi	Reg0,3*4			; Reset Timer Counter Register 
	sts	TCD1_CNT,Reg0		;
	sts	TCD1_CNT+1,Zero		; 

	ldi	Reg1,high(INT((PWM_ClockHiRes)/PWM_LowFrequency)); Set PWM Period for Low Frequency
	ldi	Reg0,low(INT((PWM_ClockHiRes)/PWM_LowFrequency));
	sts	TCD1_PERBUF,Reg0		;
	sts	TCD1_PERBUF+1,Reg1		;
	sts	TCD1_PER,Reg0		;
	sts	TCD1_PER+1,Reg1		;
	st	y+,Reg0
	st	y+,Reg1

	sts	TCD1_CCA,Zero		; Reset Timer CompareA Register 
	sts	TCD1_CCA+1,Zero		;

	sts	TCD1_CCB,Zero		; Reset Timer CompareB Register 
	sts	TCD1_CCB+1,Zero		;

	ldi	Reg0,TC1_WGMODE1_bm|TC1_WGMODE0_bm	; Set Timer to SingleSlope PWM
	sts	TCD1_CTRLB,Reg0		;
	sts	Ch3_CC,Reg0			; Save CompareChannel Register

	sts	TCD1_CTRLD,Zero		; Clear Event Actions

	lds	Reg0,HIRESD_CTRLA		; Enable HiRes
	ori	Reg0,HIRES_HREN1_bm		;
	sts	HIRESD_CTRLA,Reg0		;

	ldi	Reg0,TC1_CCAINTLVL1_bm|TC1_CCBINTLVL1_bm|TC1_CCBINTLVL0_bm
	sts	TCD1_INTCTRLB,Reg0

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Load Timer/Counter Control RegisterA with CK/1 clock input
	sbrs	F_Parallel,Parallel
	sts	TCD1_CTRLA,Reg0		;

	sbrc	F_Parallel,Parallel
	rjmp	Init_TimerC0

	cpi	Reg2,4
	brcc	Init_TimerC0
	ret
	
;* ------------------------------------------------------------------------

Init_TimerC0:				; TimerC0 is used for PWM4
	ldi	yh,high(Ch4_PWM_Table)
	ldi	yl,low(Ch4_PWM_Table)

	sts	TCC0_INTCTRLA,Zero		; Disable all Interrupts
	sts	TCC0_INTCTRLB,Zero		;

	sts	TCC0_CTRLA,Zero		; Stop Timer
	sts	TCC0_CTRLB,Zero		;

	sts	TCC0_CNT,Zero		; Reset Timer Counter Register 
	sts	TCC0_CNT+1,Zero		; 

	ldi	Reg1,high(INT((PWM_ClockHiRes)/PWM_LowFrequency)); Set PWM Period for Low Frequency
	ldi	Reg0,low(INT((PWM_ClockHiRes)/PWM_LowFrequency));
	sts	TCC0_PERBUF,Reg0		;
	sts	TCC0_PERBUF+1,Reg1		;
	sts	TCC0_PER,Reg0		;
	sts	TCC0_PER+1,Reg1		;
	st	y+,Reg0
	st	y+,Reg1

	sts	TCC0_CCA,Zero		; Reset Timer CompareA Register 
	sts	TCC0_CCA+1,Zero		;

	sts	TCC0_CCB,Zero		; Reset Timer CompareB Register 
	sts	TCC0_CCB+1,Zero		;

	sts	TCC0_CCC,Zero		; Set Timer CompareC Register 
	sts	TCC0_CCC+1,Zero		;

	sts	TCC0_CCD,Zero		; Reset Timer CompareD Register 
	sts	TCC0_CCD+1,Zero		;

	ldi	Reg0,TC0_WGMODE1_bm|TC0_WGMODE0_bm	; Set Timer to SingleSlope PWM
	sts	TCC0_CTRLB,Reg0		;
	sts	Ch4_CC,Reg0			; Save CompareChannel Register

	sts	TCC0_CTRLD,Zero		; Clear Event Actions

	lds	Reg0,HIRESC_CTRLA		; Enable HiRes
	ori	Reg0,HIRES_HREN0_bm		;
	sts	HIRESC_CTRLA,Reg0		;

	ldi	Reg0,TC0_CCAINTLVL1_bm|TC0_CCBINTLVL1_bm|TC0_CCBINTLVL0_bm
	sts	TCC0_INTCTRLB,Reg0

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Load Timer/Counter Control RegisterA with CK/1 clock input
	sts	TCC0_CTRLA,Reg0		;
	sbrc	F_Parallel,Parallel		; Start Ch3 Timer at the same Time
	sts	TCD1_CTRLA,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :Init_DAC
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

Init_DAC:
	sts	DACB_CH0DATA,Zero
	sts	DACB_CH0DATA+1,Zero
	sts	DACB_CH1DATA,Zero
	sts	DACB_CH1DATA+1,Zero

	ldi	Reg0,DAC_CH1EN_bm|DAC_CH0EN_bm|DAC_ENABLE_bm; Enable DAC's
	sts	DACB_CTRLA,Reg0		;

	ldi	Reg0,DAC_CHSEL1_bm		; Set DAC to Dual Channel
	sts	DACB_CTRLB,Reg0		;

	ldi	Reg0,DAC_LEFTADJ_bm|DAC_REFSEL0_bm	; Set Reference to AVCC & LeftAdjust
	sts	DACB_CTRLC,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :Init_ADC
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

Init_ADC:
	ldi	Reg0,ADC_BANDGAP_bm		; Set Ref to 1.00V
	sts	ADCA_REFCTRL,Reg0		;

	ldi	Reg0,ADC_PRESCALER_DIV512_gc	; Set prescaler to 512
	sts	ADCA_PRESCALER,Reg0

	ldi	Reg0,ADC_RESOLUTION1_bm|ADC_RESOLUTION0_bm; Set to 12bit Leftadjust, Unsigned mode
	sts	ADCA_CTRLB,Reg0		;

	ldi	Reg0,ADC_CH_INPUTMODE0_bm	; Set to Single Ended Conversion Mode
	sts	ADCA_CH0_CTRL,Reg0		;

	ldi	zh,high(PROD_SIGNATURES_START+NVM_PROD_SIGNATURES_ADCACAL0_offset)
	ldi	zl,low(PROD_SIGNATURES_START+NVM_PROD_SIGNATURES_ADCACAL0_offset)
	ldi	Reg0,NVM_CMD_READ_CALIB_ROW_gc
	sts	NVM_CMD,Reg0
	lpm	Reg0,z+
	sts	ADCA_CAL,Reg0		;
	lpm	Reg0,z
	sts	ADCA_CAL+1,Reg0		;

	ldi	Reg0,NVM_CMD_NO_OPERATION_gc	; Clear NVM Command
	sts	NVM_CMD,Reg0		;

	ldi	Reg0,(ADC_GND<<3)		; Set to ADC_GND
	sts	ADCA_CH0_MUXCTRL,Reg0		;

	ldi	Reg0,ADC_ENABLE_bm		; Enable ADC
	sts	ADCA_CTRLA,Reg0		;

	ldi	Reg0,ADC_CH0IF_bm		; Clear CH0 Interrupt Flag
	sts	ADCA_INTFLAGS,Reg0		;

	clr	Reg4			; Do 256 measurements

	clr	Reg1			; Clear initial value
	clr	Reg2			;
	clr	Reg3			;

ADC_OffsetLoop:
	ldi	Reg0,(1<<ADC_CH0IF_bp)		; Clear Interrupt Flag for Ch0
	sts	ADCA_INTFLAGS,Reg0		;

	lds	Reg0,ADCA_CTRLA		; Start AD conversion
	ori	Reg0,ADC_CH0START_bm		;
	sts	ADCA_CTRLA,Reg0		;

Wait_ADC:
	lds	Reg0,ADCA_INTFLAGS
	sbrs	Reg0,ADC_CH0IF_bp
	rjmp	Wait_ADC

	lds	Reg5,ADCA_CH0_RES		; Get Conversion Result LowByte
	lds	Reg6,ADCA_CH0_RES+1		; Get Conversion Result HighByte

	ldi	Reg0,0xF0
	and	Reg5,Reg0

	add	Reg1,Reg5
	adc	Reg2,Reg6
	adc	Reg3,Zero

	dec	Reg4
	brne	ADC_OffsetLoop

	sts	ADC_OffsetH,Reg3
	sts	ADC_OffsetL,Reg2

	ldi	Reg0,(ADC_Vin<<3)		; Set to ADC_Vin
	sts	ADCA_CH0_MUXCTRL,Reg0		;

	ldi	Reg0,ADC_CH0IF_bm		; Clear CH0 Interrupt Flag
	sts	ADCA_INTFLAGS,Reg0		;

	ldi	Reg0,ADC_CH_INTLVL0_bm		; Enable ADC CH0 LowLevel Interrupt
	sts	ADCA_CH0_INTCTRL,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :Init_PLC
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0, Reg1
;*  Returns   :-
;* ------------------------------------------------------------------------

Init_PLC:
	cli

	cbr	F_PLCerror,(1<<PLCerror)	; Clear Flag: PLCerror
	rcall	PLCreset

	lds	Reg0,IOExp_OutReg1		; Clear HDC Pin
	andi	Reg0,~(1<<Pin_HDC)		;
	ori	Reg0,(1<<Pin_PLC485)		; 
	sts	IOExp_OutReg1,Reg0		;
	rcall	IOExpander_Write		;

	ldi	Reg0,1			; Wait 1us
	call	Wait1us			;

	ldi	Reg0,0x05
	ldi	Reg1,USART_TXCIF_bm		;
	sts	USARTD0_STATUS,Reg1		; Clear TXCIF
	sts	USARTD0_DATA,Reg0		; Send data
	call	USARTD0_UDREIF		; Wait for USART Data Register Empty

	ldi	Reg0,(1<<nLOOPBACK)|(1<<nAUTOSLEEP)|(1<<LONGWUM); Data for SIG60 Register0
	sts	SIG60_Reg0,Reg0		;
	sts	SIG60_Reg0_,Reg0		;

	ldi	Reg1,USART_TXCIF_bm		;
	sts	USARTD0_STATUS,Reg1		; Clear TXCIF
	sts	USARTD0_DATA,Reg0		; Send data
	call	USARTD0_UDREIF		; Wait for USART Data Register Empty

	ldi	Reg0,0x15
	ldi	Reg1,USART_TXCIF_bm		;
	sts	USARTD0_STATUS,Reg1		; Clear TXCIF
	sts	USARTD0_DATA,Reg0		; Send data
	call	USARTD0_UDREIF		; Wait for USART Data Register Empty

	ser	Reg0			; Data for SIG60 Register1
	sts	SIG60_Reg1,Reg0		;
	sts	SIG60_Reg1_,Reg0		;

	ldi	Reg1,USART_TXCIF_bm		;
	sts	USARTD0_STATUS,Reg1		; Clear TXCIF
	sts	USARTD0_DATA,Reg0		; Send data
	call	USARTD0_TXCIF		; Wait for USART Transmit Complete

Init_PLC_ReadByte1:				
	lds	Reg0,USARTD0_DATA		; Empty read Buffers
					;
	clr	Reg1			;
Init_PLC_ReadRegister1:				;
	ldi	Reg0,4			;
	call	Wait1us			;
					;
	lds	Reg0,USARTD0_STATUS		;
	sbrc	Reg0,USART_RXCIF_bp		;
	rjmp	Init_PLC_ReadByte1		;
	dec	Reg1			;
	brne	Init_PLC_ReadRegister1		;

	ldi	Reg0,0x0D			; Read back Register0
	ldi	Reg1,USART_TXCIF_bm		;
	sts	USARTD0_STATUS,Reg1		; Clear TXCIF
	sts	USARTD0_DATA,Reg0		; Send data
	call	USARTD0_TXCIF		; Wait for USART Transmit Complete

	clr	Reg1
Init_PLCwait:
	ldi	Reg0,4
	call	Wait1us

	lds	Reg0,USARTD0_STATUS
	sbrc	Reg0,USART_RXCIF_bp
	rjmp	PLCreadByte
	dec	Reg1
	brne	Init_PLCwait

	rjmp	PLCreadByteError

PLCreadByte:
	lds	Reg0,USARTD0_DATA
	lds	Reg1,SIG60_Reg0
	
	cpse	Reg0,Reg1
PLCreadByteError:
	sbr	F_PLCerror,(1<<PLCerror)	; Set Flag: PLCerror

	lds	Reg0,IOExp_OutReg1		; Set HDC Pin
	ori	Reg0,(1<<Pin_HDC)		;
	sts	IOExp_OutReg1,Reg0		;
	rcall	IOExpander_Write		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :PLCreset
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0,Reg1 zh:zl
;*  Returns   :-
;* ------------------------------------------------------------------------

PLCreset:
	lds	Reg0,IOExp_OutReg1
	andi	Reg0,~(1<<Pin_PLCrst)
	sts	IOExp_OutReg1,Reg0
	call	IOExpander_Write

	ldi	Reg0,1			; Wait 1ms
	call	Wait1ms			;

	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_PLCrst)
	sts	IOExp_OutReg1,Reg0
	call	IOExpander_Write

	ldi	Reg0,8			; Wait 8ms
	call	Wait1ms			;

	ret

;* ------------------------------------------------------------------------
;*  Function  :SetDeviceModes
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0, Reg1, Reg2, Reg3, Reg4, Reg5, zh:zl
;*  Returns   :-
;* ------------------------------------------------------------------------

SetDeviceModes:

;* ------------------------------------------------------------------------
;* Set Maximum Output (Config Setting):
;* ------------------------------------------------------------------------

	ldi	Reg0,163			; Multiply with 163/64=2.55, to convert percentage to 8bit
	mov	R1,FF
	lds	Reg1,MaximumOutput
	cpi	Reg1,100
	brcc	OutputMax
	mul	Reg1,Reg0
	lsl	R0
	rol	R1
	lsl	R0
	rol	R1
OutputMax:
	sts	MaximumOutput_,R1

;* ------------------------------------------------------------------------
;* Set LED NTC Threshold & Hysteresis Values:
;* ------------------------------------------------------------------------

	lds	Reg0,EmitterMaxT

	subi	Reg0,55			; Table starts at 55degC,
	lsl	Reg0			; and has 16bit output

	ldi	zh,high(2*ADCTempTable)		; Start of ADC Temperature Table
	ldi	zl,low(2*ADCTempTable)		;
	add	zl,Reg0
	adc	zh,Zero

	lpm	Reg4,z+			; Get Threshold value
	lpm	Reg3,z+			;

	sts	ADCLedThresholdTempH,Reg4
	sts	ADCLedThresholdTempL,Reg3

	ldi	Reg0,LED_NTCTempHysteresis-1
	lsl	Reg0
	add	zl,Reg0			; Add to pointer for Off value
	adc	zh,Zero

	lpm	Reg2,z+			; Get Off value
	lpm	Reg1,z			;

	sub	Reg3,Reg1
	sbc	Reg4,Reg2

	clr	Reg2
	ser	Reg1
	ser	Reg0
	clr	Reg5
	rcall	Div_24_24

	sts	ADCLedTempHysteresisH,Reg1	
	sts	ADCLedTempHysteresisL,Reg0

;* ------------------------------------------------------------------------
;* Set Mode Flags, NrChannels, NrOutputs:
;* ------------------------------------------------------------------------
	
	cbr	F_TunableMode,(1<<TunableMode)	; Clear Flag: TunableMode

	lds	Reg0,DeviceMode
	andi	Reg0,0x0F

SetDeviceModesKey:
	lds	Reg1,Key			; If no Extended Table, goto old
	cpi	Reg1,0xAB			;
	brne	SetDeviceModesNoKey		;
	lds	Reg1,Key+1			;
	cpi	Reg1,0xBA			;
	breq	SetDeviceModes_		;

SetDeviceModesNoKey:
	rjmp	SetDeviceModes_Old

SetDeviceModes_:
	ldi	yl,low(ModeDefM1)
	ldi	yh,high(ModeDefM1)
	lsl	Reg0
	lsl	Reg0
	add	yl,Reg0
	adc	yh,Zero

	ld	Reg0,y+			; Get ModeType
	tst	Reg0
	brne	SetDeviceModes__
	
	ldi	yl,low(ModeDefM1)		; Mode does not exist, Set to M1
	ldi	yh,high(ModeDefM1)		;
	ld	Reg0,y+			; Get ModeH
	sts	DeviceMode,Zero

SetDeviceModes__:
	dec	Reg0			; Set ModeType
	sts	ModeType,Reg0		;

	ld	Reg0,y+			; Get Channels
	mov	Reg1,Reg0			;
	swap	Reg1			;
	andi	Reg1,0x07			;
	inc	Reg1			;
	sts	NrChannels,Reg1		;
	andi	Reg0,0x03			;
	inc	Reg0			;
	sts	NrOutputs,Reg0		;

	ld	Reg0,y+			; Get DeviceFlags, (HighByte not yet used)
	sts	ModeFlagsH,Reg0		;
	ld	Reg0,y			;
	sts	ModeFlagsL,Reg0		;

	bst	Reg0,ModeTunable
	bld	F_TunableMode,TunableMode

	bst	Reg0,ModeParallel
	bld	F_Parallel,Parallel

;* ------------------------------------------------------------------------
;* Parallel Mode:
;* ------------------------------------------------------------------------

	sbrs	F_Parallel,Parallel
	rjmp	SetModes_EndParallel

	lds	Reg0,SensCh2
	sts	SensCh3,Reg0
	sts	SensCh4,Reg0

	lds	Reg0,SensCh1
	sts	SensCh2,Reg0

	lds	Reg0,RiseTimeCh2
	sts	RiseTimeCh3,Reg0
	sts	RiseTimeCh4,Reg0

	lds	Reg0,RiseTimeCh1
	sts	RiseTimeCh2,Reg0

	lds	Reg0,VfMinCh2
	sts	VfMinCh3,Reg0
	sts	VfMinCh4,Reg0

	lds	Reg0,VfMinCh1
	sts	VfMinCh2,Reg0

	lds	Reg0,VfMaxCh2
	sts	VfMaxCh3,Reg0
	sts	VfMaxCh4,Reg0

	lds	Reg0,VfMaxCh1
	sts	VfMaxCh2,Reg0
SetModes_EndParallel:

;* ------------------------------------------------------------------------

SetDeviceModes_Old:				; Only for WRGB Types
	cpi	Reg0,MaxModes
	brcs	SetDeviceModes_Old_

	clr	Reg0
	sts	DeviceMode,Reg0

SetDeviceModes_Old_:
;	rjmp	End_SetModes

;* ------------------------------------------------------------------------
;* Mode M1, Master RGBW:
;* ------------------------------------------------------------------------

SetModeM1:
	tst	Reg0
	brne	End_SetModeM1

	ldi	Reg0,5			; 5 Input Channels
	sts	NrChannels,Reg0

	ldi	Reg0,4			; 4 Output Channels
	sts	NrOutputs,Reg0

	rjmp	End_SetModes

End_SetModeM1:

;* ------------------------------------------------------------------------
;* Mode M2, RGBW:
;* ------------------------------------------------------------------------

SetModeM2:
	cpi	Reg0,1
	brne	End_SetModeM2

	ldi	Reg0,4			; 4 Input Channels
	sts	NrChannels,Reg0

	ldi	Reg0,4			; 4 Output Channels
	sts	NrOutputs,Reg0

	rjmp	End_SetModes

End_SetModeM2:

;* ------------------------------------------------------------------------
;* Mode M3, TrueTW:
;* ------------------------------------------------------------------------

SetModeM3:
	cpi	Reg0,2
	brne	End_SetModeM3

	ldi	Reg0,2			; 2 Input Channels
	sts	NrChannels,Reg0

	ldi	Reg0,4			; 4 Output Channels
	sts	NrOutputs,Reg0

	sbr	F_TunableMode,(1<<TunableMode)	; Set Flag: TunableMode
	rjmp	End_SetModes

End_SetModeM3:

;* ------------------------------------------------------------------------
;* Mode M4, TrueWD:
;* ------------------------------------------------------------------------

SetModeM4:
	cpi	Reg0,3
	brne	End_SetModeM4

	ldi	Reg0,1			; 1 Input Channel
	sts	NrChannels,Reg0

	ldi	Reg0,4			; 4 Output Channels
	sts	NrOutputs,Reg0

	sbr	F_TunableMode,(1<<TunableMode)	; Set Flag: TunableMode
	rjmp	End_SetModes

End_SetModeM4:

;* ------------------------------------------------------------------------
;* Mode M5, Extended1:
;* ------------------------------------------------------------------------

SetModeM5:
	cpi	Reg0,4
	brne	End_SetModeM5

	ldi	Reg0,6			; 6 Input Channels
	sts	NrChannels,Reg0

	ldi	Reg0,4			; 4 Output Channels
	sts	NrOutputs,Reg0

	sbr	F_TunableMode,(1<<TunableMode)	; Set Flag: TunableMode
	rjmp	End_SetModes

End_SetModeM5:

;* ------------------------------------------------------------------------
;* Mode M6, Extended2:
;* ------------------------------------------------------------------------

SetModeM6:
	cpi	Reg0,5
	brne	End_SetModeM6

	ldi	Reg0,6			; 6 Input Channels
	sts	NrChannels,Reg0

	ldi	Reg0,4			; 4 Output Channels
	sts	NrOutputs,Reg0

	rjmp	End_SetModes

End_SetModeM6:

;* ------------------------------------------------------------------------
;* Mode M7, Extended3:
;* ------------------------------------------------------------------------

SetModeM7:
	cpi	Reg0,6
	brne	End_SetModeM7

	ldi	Reg0,7			; 7 Input Channels
	sts	NrChannels,Reg0

	ldi	Reg0,4			; 4 Output Channels
	sts	NrOutputs,Reg0

	rjmp	End_SetModes

End_SetModeM7:

;* ------------------------------------------------------------------------

	sts	DeviceMode,Zero
	rjmp	SetModeM1

End_SetModes:
	ret

;* ------------------------------------------------------------------------
;*  Function  :CalculateMaxCurrent
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg1, Reg2, Reg3, Reg6, Reg7
;*  Returns   :-
;* ------------------------------------------------------------------------

CalculateMaxCurrent:
	sbr	F_BlockMF,(1<<BlockMF)
	sbr	F_BlockLF,(1<<BlockLF)

	lds	Reg2,EmitterMaxItwH		; Maximum Current TW
	lds	Reg1,EmitterMaxItwL		;

	sbrc	F_TunableMode,TunableMode
	rjmp	CalculateMaxCurrent_

	lds	Reg2,EmitterMaxIrgbwH		; Maximum Current RGBW
	lds	Reg1,EmitterMaxIrgbwL		;

	sbrs	F_Parallel,Parallel
	rjmp	CalculateMaxCurrent_

	lsr	Reg2			; Current is devided over 2 Channels in 
	ror	Reg1			; Parallel Mode

CalculateMaxCurrent_:
	mov	Reg5,Reg2
	mov	Reg4,Reg1

	ldi	Reg0,MaxRipple		;
	rcall	mul_8x16			;
	cpse	Reg2,Zero
	ser	Reg1
	sts	MaxRippleCurrent,Reg1		; Reg1= max Ripplecurrent

	ldi	Reg0,AfactorHF		; (1000*Roff*Coff)/(2*L)
	rcall	CalculateCurrent		; Reg1= MaxCurrent

	lds	Reg0,MaxRippleCurrent		;
	cpi	Reg0,IrippleMF		; MF Ripplecurrent
	brcs	Set_MaxCurrent		;

	cpi	Reg1,DacMinimumMF		; Calculate again if MaxCurrent > DacMinimumMF
	brcs	Set_MaxCurrent		;		

	cbr	F_BlockMF,(1<<BlockMF)

	ldi	Reg0,AfactorMF		; (1000*Roff*Coff)/(2*L)
	rcall	CalculateCurrent		; Reg1= MaxCurrent

	lds	Reg0,MaxRippleCurrent		;
	cpi	Reg0,IrippleLF		; LF Ripplecurrent
	brcs	Set_MaxCurrent		;

	cpi	Reg1,DacMinimumLF		; Calculate again if MaxCurrent > DacMinimumLF
	brcs	Set_MaxCurrent		;

	cbr	F_BlockLF,(1<<BlockLF)

	ldi	Reg0,AfactorLF		; (1000*Roff*Coff)/(2*L)
	rcall	CalculateCurrent		; Reg1= MaxCurrent	

Set_MaxCurrent:
	sts	MaxCurrent,Reg1

	sbrs	F_BlockMF,BlockMF		; Clear the band flags only for a band that is
	rjmp	MaxCurrent_MFok		; blocked now (V3.24). Clearing them all reset the
					; band ramp in the PWM interrupts (PWMx_CompML = 0)
	cbr	F_EnableMF1,(1<<EnableMF1)	; at every TW <-> RGBW switch: a short dip.
	cbr	F_EnableMF2,(1<<EnableMF2)	; Allowed bands are set again by CalculatePWM
	cbr	F_EnableMF3,(1<<EnableMF3)	; from the DAC anyway
	cbr	F_EnableMF4,(1<<EnableMF4)	;
MaxCurrent_MFok:
	sbrs	F_BlockLF,BlockLF		;
	rjmp	MaxCurrent_LFok		;
	cbr	F_EnableLF1,(1<<EnableLF1)	;
	cbr	F_EnableLF2,(1<<EnableLF2)	;
	cbr	F_EnableLF3,(1<<EnableLF3)	;
	cbr	F_EnableLF4,(1<<EnableLF4)	;
MaxCurrent_LFok:
	ret

;* ------------------------------------------------------------------------
;*  Function  :CalculateCurrent
;*  Purpose   :calculate Maxcurrent
;*  Arguments :Reg5:Reg4= Current set, Reg0= Afactor
;*  Uses      :Reg1, Reg2, Reg3, Reg6, Reg7
;*  Returns   :Reg1= Maxcurrent
;* ------------------------------------------------------------------------

CalculateCurrent:
	push	Reg5
	push	Reg4

	add	Reg4,Reg0			; Add A
	adc	Reg5,Zero			;

	ldi	Reg0,high(Cfactor)		; Multiply with C= (1024/1000)*10*Rsns*(256/DACref)*Rdiv
	mov	Reg3,Reg0			;
	ldi	Reg2,low(Cfactor)		;
	rcall	Mul_16x16			;

	lsr	Reg2			; Divide by 1024
	ror	Reg1			;
	lsr	Reg2			;
	ror	Reg1			; Reg1= MaxCurrent

	cpse	Reg2,Zero
	ser	Reg1

	pop	Reg4
	pop	Reg5

	ret

;* ------------------------------------------------------------------------
;*  Function  :ReadSettings
;*  Purpose   :Read settings from EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2, Reg3, Reg4, zh:zl, yh:yl
;*  Returns   :-
;* ------------------------------------------------------------------------

ReadSettings:
	ldi	zh,high(EEPROM_Settings)
	ldi	zl,low(EEPROM_Settings)

	mov	Reg4,FF			; Init Checksum
	mov	Reg3,FF			;

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	SettingsMaj,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	SettingsMin,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	DriverID3,Reg2		; Store data	

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	DriverID2,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	DriverID1,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	DriverID0,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	DMXaddressH,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	DMXaddressL,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	DeviceMode,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	DataFailMode,Reg2		; Store data


	lds	Reg0,Key			; If no Extended Table, goto old
	cpi	Reg0,0xAB			;
	brne	ReadSettings_Old		;
	lds	Reg0,Key+1			;
	cpi	Reg0,0xBA			;
	brne	ReadSettings_Old		;

	ldi	yh,high(ConfigDef)
	ldi	yl,low(ConfigDef)

ReadSettingsLoop:
	ld	Reg2,y+
	tst	Reg2
	breq	ReadSettingsChecksum

	movw	Reg1:Reg0,yh:yl		; Save Pointer

	ldi	yh,high(ConfigArray)
	ldi	yl,low(ConfigArray)
	add	yl,Reg2
	adc	yh,Zero
	ld	Reg2,z+
	st	y,Reg2

	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;

	movw	yh:yl,Reg1:Reg0		; Restore Pointer
	rjmp	ReadSettingsLoop


ReadSettings_Old:
	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	MaximumOutput,Reg2		; Store data

	ld	Reg2,z+			; get data
	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;
	sts	CCTmode,Reg2		; Store data

ReadSettingsChecksum:
	ld	Reg2,z+			; get checksum_H
	cp	Reg4,Reg2			; Compare checksum
	ld	Reg2,z			; get checksum_L
	cpc	Reg3,Reg2
	breq	Settings_Ok2

	ldi	Reg0,nOk	
	ret

Settings_Ok2:
	lds	Reg0,DeviceMode		; M8 is removed
	cpi	Reg0,7
	brne	Settings_Ok2_

	ldi	Reg0,3			; Replace by M4
	sts	DeviceMode,Reg0
	
Settings_Ok2_:
	ldi	Reg0,Ok	
	ret

;* ------------------------------------------------------------------------
;*  Function  :Default_Settings/WriteSettings
;*  Purpose   :Write (default) settings to EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2,Reg3,Reg4
;*  Returns   :-
;* ------------------------------------------------------------------------

DefaultSettings:
	sts	DriverID3,Zero
	sts	DriverID2,Zero
	sts	DriverID1,Zero
	sts	DriverID0,Zero

	sts	DMXaddressH,Zero		; Default DMX Address= 1
	sts	DMXaddressL,Zero		;

	ldi	Reg1,(6-1)			; WRGB's default in M6
	lds	Reg0,DefaultMode		;
	dec	Reg0			;
	cpse	Reg0,FF			;
	mov	Reg1,Reg0			;
	sts	DeviceMode,Reg1		;

	ldi	Reg0,FailStartMax|FailOperationOff	; FailStart: Max, FailOperation: Off
	sts	DataFailMode,Reg0		;

	ldi	Reg0,100			; Max Output 100%
	sts	MaximumOutput,Reg0		;

	sts	CCTmode,Zero		; TTW CCT= 1400-4000K
					; TWD CCT= 1400-3000K

WriteSettings:
	rcall	WaitNVMbusy

	mov	Reg4,FF			; Init Checksum
	mov	Reg3,FF			;

	ldi	zh,high(EEPROM_Settings)
	ldi	zl,low(EEPROM_Settings)

	ldi	Reg0,FW_Major		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	ldi	Reg0,FW_Minor		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,DriverID3		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,DriverID2		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,DriverID1		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,DriverID0		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,DMXaddressH		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,DMXaddressL		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,DeviceMode		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,DataFailMode		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data


	lds	Reg0,Key			; If no Extended Table, goto old
	cpi	Reg0,0xAB			;
	brne	WriteSettings_Old		;
	lds	Reg0,Key+1			;
	cpi	Reg0,0xBA			;
	brne	WriteSettings_Old		;

	ldi	yh,high(ConfigDef)
	ldi	yl,low(ConfigDef)

WriteSettingsLoop:
	ld	Reg2,y+
	tst	Reg2
	breq	WriteSettingsChecksum

	movw	Reg1:Reg0,yh:yl		; Save Pointer

	ldi	yh,high(ConfigArray)
	ldi	yl,low(ConfigArray)
	add	yl,Reg2
	adc	yh,Zero
	ld	Reg2,y

	sub	Reg3,Reg2			; Subtract from Checksum 
	sbc	Reg4,Zero			;

	movw	yh:yl,Reg1:Reg0		; Restore Pointer
	mov	Reg0,Reg2
	rcall	WriteEEPROMByte		; Store data

	rjmp	WriteSettingsLoop

WriteSettings_Old:
	lds	Reg0,MaximumOutput		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,CCTmode		; Get data
	sub	Reg3,Reg0			; Subtract from Checksum
	sbc	Reg4,Zero			;
	rcall	WriteEEPROMByte		; Store data

WriteSettingsChecksum:	
	mov	Reg0,Reg4			; Store Checksum
	rcall	WriteEEPROMByte		;
	mov	Reg0,Reg3			;
	rcall	WriteEEPROMLastByte		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :Check_Text
;*  Purpose   :Check Checksum of text string in EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2 zh:zl
;*  Returns   :-
;* ------------------------------------------------------------------------

Check_Text:
	ldi	zh,high(EEPROM_Text)
	ldi	zl,low(EEPROM_Text)

	ser	Reg2			; Init Checksum	
	ldi	Reg1,16			; Check 16 characters
CheckTextLoop:
	ld	Reg0,z+			; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	dec	Reg1
	brne	CheckTextLoop

	ldi	Reg0,Ok

	ld	Reg1,z			; Get Checksum
	cpse	Reg1,Reg2
	ldi	Reg0,nOk

	ret

;* ------------------------------------------------------------------------
;*  Function  :Clear_Text
;*  Purpose   :Clear text string in EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2 zh:zl
;*  Returns   :-
;* ------------------------------------------------------------------------

Clear_Text:
	rcall	WaitNVMbusy

	ldi	zh,high(EEPROM_Text)
	ldi	zl,low(EEPROM_Text)

	ser	Reg2			; Init Checksum	
	ldi	Reg1,16			; Write 16 characters
ClearTextLoop:
	ldi	Reg0,' '			; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	rcall	WriteEEPROMByte		; Store data
	dec	Reg1
	brne	ClearTextLoop

	mov	Reg0,Reg2			; Store Checksum
	rcall	WriteEEPROMLastByte

	ret

;* ------------------------------------------------------------------------
;*  Function  :Write_Text
;*  Purpose   :Write text string to EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2 zh:zl yh:yl
;*  Returns   :-
;* ------------------------------------------------------------------------

Write_Text:
	rcall	WaitNVMbusy

	ser	Reg2			; Init Checksum
	
	ldi	yh,high(CMDBuffer+8)		; Pointer to first argument
	ldi	yl,low(CMDBuffer+8)		;

	ldi	zh,high(EEPROM_Text)
	ldi	zl,low(EEPROM_Text)
	
	ldi	Reg1,16			; Write 16 characters
WriteTextLoop:
	ld	Reg0,y+			; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	rcall	WriteEEPROMByte		; Store data
	dec	Reg1
	brne	WriteTextLoop

	mov	Reg0,Reg2			; Store Checksum
	rcall	WriteEEPROMLastByte

	ret

;* ------------------------------------------------------------------------
;*  Function  :ReadMaxTemp
;*  Purpose   :Read MaxTemps from EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

ReadMaxTemp:
	ldi	zh,high(EEPROM_Logging)
	ldi	zl,low(EEPROM_Logging)

	ldi	Reg0,Ok
	ser	Reg2			; Init Checksum

	ld	Reg1,z+			; get data
	sub	Reg2,Reg1			; Subtract from Checksum 
	sts	M_MaxIntTemp,Reg1		; Store data

	ld	Reg1,z+			; get data
	sub	Reg2,Reg1			; Subtract from Checksum 
	sts	M_MaxLedTemp,Reg1		; Store data

	ld	Reg1,z			; get data
	cpse	Reg2,Reg1			; Compare checksum
	ldi	Reg0,nOk	

	ret

;* ------------------------------------------------------------------------
;*  Function  :ReadLogging
;*  Purpose   :Read Logging from EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

ReadLogging:
	ldi	zh,high(EEPROM_Logging)
	ldi	zl,low(EEPROM_Logging)

	ldi	Reg0,Ok
	ser	Reg2			; Init Checksum

	ld	Reg1,z+			; get data
	sub	Reg2,Reg1			; Subtract from Checksum 
	sts	M_MaxIntTemp,Reg1		; Store data

	ld	Reg1,z+			; get data
	sub	Reg2,Reg1			; Subtract from Checksum 
	sts	M_MaxLedTemp,Reg1		; Store data

	ld	Reg1,z+			; get data
	sub	Reg2,Reg1			; Subtract from Checksum 
	sts	M_PowerUpCountH,Reg1		; Store data

	ld	Reg1,z+			; get data
	sub	Reg2,Reg1			; Subtract from Checksum 
	sts	M_PowerUpCountL,Reg1		; Store data

	ld	Reg1,z+			; get data
	sub	Reg2,Reg1			; Subtract from Checksum 
	sts	M_LastReset,Reg1		; Store data

	ld	Reg1,z			; get data
	cpse	Reg2,Reg1			; Compare checksum
	ldi	Reg0,nOk	

	ret

;* ------------------------------------------------------------------------
;*  Function  :DefaultLogging/WriteLogging
;*  Purpose   :Write Logging to EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

DefaultLogging:
	sts	M_MaxIntTemp,Zero
	sts	M_MaxLedTemp,Zero

DefaultLogging_:
	ldi	Reg0,1
	sts	M_PowerUpCountH,Zero
	sts	M_PowerUpCountL,reg0
	sts	M_LastReset,Zero

WriteLogging:
	rcall	WaitNVMbusy

	ser	Reg2			; Init Checksum

	ldi	zh,high(EEPROM_Logging)
	ldi	zl,low(EEPROM_Logging)

	lds	Reg0,M_MaxIntTemp		; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,M_MaxLedTemp		; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,M_PowerUpCountH		; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,M_PowerUpCountL		; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,M_LastReset		; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	rcall	WriteEEPROMByte		; Store data

	mov	Reg0,Reg2			; Store Checksum
	rcall	WriteEEPROMLastByte

	ret

;* ------------------------------------------------------------------------
;*  Function  :Check_LogIndex
;*  Purpose   :Check Checksum of Log Index in EEPROM
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2 zh:zl
;*  Returns   :-
;* ------------------------------------------------------------------------

Check_LogIndex:
	ldi	zh,high(EEPROM_LogIndex)
	ldi	zl,low(EEPROM_LogIndex)

	ser	Reg2			; Init Checksum	

	ld	Reg0,z+			; Get data
	sub	Reg2,Reg0			; Subtract from Checksum

	ld	Reg1,z+			; Get data
	sub	Reg2,Reg1			; Subtract from Checksum
	cpse	Reg0,Reg1
	rjmp	IndexError

	ld	Reg1,z+			; Get data
	sub	Reg2,Reg1			; Subtract from Checksum
	cpse	Reg0,Reg1
	rjmp	IndexError

	ld	Reg0,z+			; Get data
	sub	Reg2,Reg0			; Subtract from Checksum
	sts	LogFlags,Reg0		;

	ld	Reg0,z			; Get Checksum
	sub	Reg0,Reg2
	ret

IndexError:
	ldi	Reg0,nOk
	ret

;* ------------------------------------------------------------------------
;*  Function  :Init_LogPages
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

Init_LogPages:
	rcall	WaitNVMbusy

	ldi	zh,high(EEPROM_LogIndex)	; Init Index Page
	ldi	zl,low(EEPROM_LogIndex)	;

	clr	Reg0			; Set data
	rcall	WriteEEPROMByte		; Store data
	rcall	WriteEEPROMByte		; Store data
	rcall	WriteEEPROMByte		; Store data
	rcall	WriteEEPROMByte		; Store LogFlags

	ser	Reg0			; Set Checksum
	rcall	WriteEEPROMLastByte		; Store data


	ldi	zh,high(EEPROM_Log)		; Init first Page
	ldi	zl,low(EEPROM_Log)		;

	ldi	Reg1,29
	clr	Reg0			; Set data
Init_LogPages_:
	rcall	WriteEEPROMByte		; Store data
	dec	Reg1
	brne	Init_LogPages_

	ser	Reg0			; Set Checksum
	rcall	WriteEEPROMLastByte		; Store data

	ret

;* ------------------------------------------------------------------------
;*  Function  :Write_LogIndex
;*  Purpose   :-
;*  Arguments :Reg0= Index
;*  Uses      :Reg0,Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

Write_LogIndex:
	rcall	WaitNVMbusy

	ldi	zh,high(EEPROM_LogIndex)
	ldi	zl,low(EEPROM_LogIndex)

	ser	Reg2

	sub	Reg2,Reg0			;
	rcall	WriteEEPROMByte		; Store data

	sub	Reg2,Reg0			;
	rcall	WriteEEPROMByte		; Store data

	sub	Reg2,Reg0			;
	rcall	WriteEEPROMByte		; Store data

	lds	Reg0,LogFlags		;
	sub	Reg2,Reg0			;
	rcall	WriteEEPROMByte		; Store data

	mov	Reg0,Reg2			; Get Checksum
	rcall	WriteEEPROMLastByte		; Store data

	ret

;* ------------------------------------------------------------------------
;*  Function  :Read_LogPage
;*  Purpose   :-
;*  Arguments :Reg0= Index
;*  Uses      :Reg0,Reg1,Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

Read_LogPage:
	ldi	zh,high(EEPROM_Log)		; First Page
	ldi	zl,low(EEPROM_Log)		;

	ldi	yh,high(WriteCountH)		; 
	ldi	yl,low(WriteCountH)		;

	ldi	Reg1,32
	mul	Reg0,Reg1
	add	zl,R0
	adc	zh,R1
	
	ser	Reg2

	ldi	Reg1,29
Read_LogPage_:
	ld	Reg0,z+
	sub	Reg2,Reg0
	st	y+,Reg0
	dec	Reg1
	brne	Read_LogPage_

	ld	Reg0,z+
	sub	Reg0,Reg2
	ret

;* ------------------------------------------------------------------------
;*  Function  :Write_LogPage
;*  Purpose   :-
;*  Arguments :Reg0= Index
;*  Uses      :Reg0,Reg1,Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

Write_LogPage:
	ldi	zh,high(EEPROM_Log)		; First Page
	ldi	zl,low(EEPROM_Log)		;

	ldi	yh,high(WriteCountH)		; 
	ldi	yl,low(WriteCountH)		;

	ldi	Reg1,32
	mul	Reg0,Reg1
	add	zl,R0
	adc	zh,R1

	rcall	WaitNVMbusy
	
	ser	Reg2
	ldi	Reg1,29
Write_LogPage_:
	ld	Reg0,y+
	sub	Reg2,Reg0			;
	rcall	WriteEEPROMByte		; Store data
	dec	Reg1
	brne	Write_LogPage_

	mov	Reg0,Reg2			; Get Checksum
	rcall	WriteEEPROMLastByte		; Store data

	ret

;* ------------------------------------------------------------------------
;*  Function  :WriteEEPROMByte
;*  Purpose   :Write single byte to EEPROM
;*  Arguments :zh:zl EEPROM Address, Reg0=Data
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

WriteEEPROMByte:
	push	Reg0
	st	z+,Reg0			; Store Byte

	mov	Reg0,zl			; Page Full?
	andi	Reg0,0x1F			;
	cpse	Reg0,Zero			;
	rjmp	End_WriteEEPROMByte		;

	sbiw	zh:zl,0x20			; Move Pointer to Page Start
	rcall	EEPROM_WritePage		; 
	adiw	zh:zl,0x20			; Restore Pointer

End_WriteEEPROMByte:
	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :WriteEEPROMLastByte
;*  Purpose   :Write single byte to EEPROM and Write Page
;*  Arguments :zh:zl EEPROM Address, Reg0=Data
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

WriteEEPROMLastByte:
	st	z,Reg0			; Store Byte

	andi	zl,0xE0			; Write Page
	rcall	EEPROM_WritePage		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :EEPROM_WritePage/WaitNVMbusy
;*  Purpose   :-
;*  Arguments :zh:zl= EEPROM Page Start Address
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

EEPROM_WritePage:
	push	zh
	push	zl

	sts	NVM_ADDR2,Zero		; EEPROM start
	sts	NVM_ADDR1,zh		;
	sts	NVM_ADDR0,zl		;

	ldi	zl,NVM_CMD_ERASE_WRITE_EEPROM_PAGE_gc; Issue Erase/Write Command
	sts	NVM_CMD,zl			;

	cli

	ldi	zl,NVM_CMDEX_bm
	ldi	zh,CCP_IOREG_gc		; Write signature to CCP
	out	CPU_CCP,zh			;
	sts	NVM_CTRLA,zl

	sei

	ldi	zl,NVM_CMD_NO_OPERATION_gc	; Clear NVM Command
	sts	NVM_CMD,zl			;

	pop	zl
	rjmp	WaitNVMbusy_

;* ------------------------------------------------------------------------

WaitNVMbusy:
	push	zh

WaitNVMbusy_:
	lds	zh,NVM_STATUS		; Check for NVM Command complete
	sbrc	zh,NVM_NVMBUSY_bp		;
	rjmp	WaitNVMbusy_		;

	pop	zh

	ret

;* ------------------------------------------------------------------------
;*  Function  :WaitSwitchRelease
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :zh:zl, Reg0, Reg1, Reg2
;*  Returns   :SwitchMode. 0= NULL, 1= FactoryDefault
;* ------------------------------------------------------------------------

WaitSwitchRelease:
	call	LEDsOff
	call	IOExpander_Write
	sts	SwitchMode,Zero

WaitSwitchRelease_:
	ldi	Reg0,Switch_PushTimeOut
	sts 	SwitchTimeout,Reg0

WaitSwitchRelease__:
	wdr

	lds	Reg0,SwitchTimeout
	tst	Reg0
	breq	SwitchTimedOut

	sbrc	F_SwitchPushed,SwitchPushed
	rjmp	WaitSwitchRelease__

	call	LEDsOff
	call	IOExpander_Write

	ret

SwitchTimedOut:
	sbrc	F_TestMode,TestMode
	rjmp	WaitSwitchRelease_

	lds	Reg0,SwitchMode
	inc	Reg0
	sts	SwitchMode,Reg0
	
	cpi	Reg0,1
	breq	SwitchSLEDred

	sts	SwitchMode,Zero

SwitchSLEDOff:
	call	LEDsOff
	call	IOExpander_Write
	rjmp	WaitSwitchRelease_

SwitchLEDgreen:
	call	LEDRedOff
	call	LEDGreenOn
	call	IOExpander_Write
	rjmp	WaitSwitchRelease_

SwitchSLEDred:
	call	LEDGreenOff
	call	LEDRedOn
	call	IOExpander_Write
	rjmp	WaitSwitchRelease_

;* ------------------------------------------------------------------------
;*  Function  :ReadTableFromFlash
;*  Purpose   :-
;*  Arguments :zh:zl Address in Flash
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

ReadTableFromFlash:
	ldi	yh,high(EmitterType)
	ldi	yl,low(EmitterType)

	ldi	Reg1,high(64+(4*256)+2+32+32+64+2)		; 64 Settings, 4x256 ColorTable, 2CRC, 32 Monitor, 32 Config, 4*16 Modes, 2 ExtCRC
	ldi	Reg0,low(64+(4*256)+2+32+32+64+2)

CopyEmitter:
	lpm	Reg2,z+
	st	y+,Reg2
	sbiw	Reg1:Reg0,1
	brne	CopyEmitter

	ret

;* ------------------------------------------------------------------------
;*  Function  :ReadEmitter
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

ReadEmitter:
	rcall	InitUNIO
	
	ldi	Reg1,high(EmitterEEPROM_ProductionDataOld); Set UNIO Start Address
	ldi	Reg0,low(EmitterEEPROM_ProductionDataOld); 
	sts	UNIOaddressH,Reg1		;
	sts	UNIOaddressL,Reg0		;

	ldi	zh,high(ExternProdData)		; Set Destination Pointer
	ldi	zl,low(ExternProdData)		;

	ldi	Reg1,high(16+64+(4*256)+2+32+32+64+2); Set Read nr. of Bytes
	ldi	Reg0,low(16+64+(4*256)+2+32+32+64+2);
	sts	UNIOnrBytesH,Reg1		;
	sts	UNIOnrBytesL,Reg0		;

	sei
	rcall	UNIO_Read

	ldi	zl,low(0x40FF*2)		; Bootloader Version address
	ldi	zh,high(0x40FF*2)	 	;
	lpm	Reg1,z+	
	lpm	Reg0,z+

	cpi	Reg1,3
	cpc	Reg0,Zero	
	breq	End_ReadEmitter

	ldi	Reg1,high(EmitterEEPROM_ProductionData); Set UNIO Start Address
	ldi	Reg0,low(EmitterEEPROM_ProductionData); 
	sts	UNIOaddressH,Reg1		;
	sts	UNIOaddressL,Reg0		;

	ldi	zh,high(ExternProdData)		; Set Destination Pointer
	ldi	zl,low(ExternProdData)		;

	ldi	Reg1,high(16)		; Set Read nr. of Bytes
	ldi	Reg0,low(16)		;
	sts	UNIOnrBytesH,Reg1		;
	sts	UNIOnrBytesL,Reg0		;

	rcall	UNIO_Read

End_ReadEmitter:
	cli
	ret

;* ------------------------------------------------------------------------
;*  Function  :InitUNIO
;*  Purpose   :Init UNIO Communication
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

InitUNIO:
	ldi	Reg0,low(299)		; 299= Counter value for 10us
	sts	TCE0_PER,Reg0		; Write LowByte to PERL Register
	ldi	Reg0,high(299)		;
	sts	TCE0_PER+1,Reg0		; Write HighByte to PERH Register
	
	sts	TCE0_CNT,Zero		; Reset Timer Counter  
	sts	TCE0_CNT+1,Zero		; 

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Load Timer/Counter Control RegisterA with CK/1 clock input
	sts	TCE0_CTRLA,Reg0		;

	ldi	Reg0,TC0_OVFINTLVL0_bm		; Enable Timer LowLevel Overflow Interrupt
	sts	TCE0_INTCTRLA,Reg0		;
	
	lds	Reg0,PMIC_CTRL		; Enable only LowLevel Interrupts
	andi	Reg0,~(PMIC_MEDLVLEN_bm|PMIC_HILVLEN_bm);
	ori	Reg0,PMIC_LOLVLEN_bm		;
	sts	PMIC_CTRL,Reg0		;

	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE_IO High
	sts	PortDIRCLR_EE_IO,Reg0		;
	sts	PortCLR_EE_IO,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIO_SendCommand
;*  Purpose   :-
;*  Arguments :yh:yl= Writebuffer, Reg0= Nr Bytes
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

UNIO_SendCommand:
	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO High
	sts	PortDIRCLR_EE_IO,Reg1		;

	ldi	Reg1,100			; Start Header Setup 10us
UNIO_EXEStartHeaderSetup:			;
	dec	Reg1			;
	brne	UNIO_EXEStartHeaderSetup	;

	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortDIRSET_EE_IO,Reg1		;

	ldi	Reg1,50			; Start Header Low Pulse 5us
UNIO_EXEStartHeaderLow:				;
	dec	Reg1			;
	brne	UNIO_EXEStartHeaderLow		;

	clr	Reg2
UNIO_WriteDataLoop1:				; Send Reg0 Bytes
	ld	Reg3,y+			; Load data
	rcall	UNIO_SendByte		;
	inc	Reg2
	dec	Reg0
	breq	UNIO_WriteNoMAK1

UNIO_WriteMAK1:
	call	UNIOwrite1			; Send MAK
	call	UNIOwait1			; Wait 1 Cycle
	call	UNIOread			; Read SAK

	cpi	Reg2,5
	breq	UNIO_WriteDataLoop2
	rjmp	UNIO_WriteDataLoop1		; Loop until all bytes send

UNIO_WriteNoMAK1:
	call	UNIOwrite0			; Send NoMAK
	call	UNIOwait1			; Wait 1 Cycle
	call	UNIOread			; Read SAK

	lds	Reg1,UNIOwriteBuffer+2		; Status Write check
	cpi	Reg1,UNIO_C_WRSR		;
	brne	End_UNIO_SendCommand		;

	ldi	Reg0,6
	call	Wait1ms

End_UNIO_SendCommand:
	ret

UNIO_WriteDataLoop2:
	sbrc	F_WriteFromFlash,WriteFromFlash	; Load data from Flash
	lpm	Reg3,z+			;
	sbrs	F_WriteFromFlash,WriteFromFlash	; Load data from SRAM
	ld	Reg3,z+			;

	sub	Reg4,Reg3			; Subtract from Checksum
	sbc	Reg5,Zero			; 
	rcall	UNIO_SendByte		;
	dec	Reg0
	breq	UNIO_WriteNoMAK2

UNIO_WriteMAK2:
	call	UNIOwrite1			; Send MAK
	call	UNIOwait1			; Wait 1 Cycle
	call	UNIOread			; Read SAK
	rjmp	UNIO_WriteDataLoop2		; Loop until all bytes send

UNIO_WriteNoMAK2:
	call	UNIOwrite0			; Send NoMAK
	call	UNIOwait1			; Wait 1 Cycle
	call	UNIOread			; Read SAK

	ldi	Reg0,6
	call	Wait1ms

	ret

;* ------------------------------------------------------------------------

UNIO_SendByte:
	ldi	Reg1,8			; Send 8 bits
UNIO_SendByteLoop:
	sbrs	Reg3,7			; Send bit	
	rcall	UNIOwrite0			;
	sbrc	Reg3,7			;	
	rcall	UNIOwrite1			;

	rol	Reg3
	dec	Reg1
	brne	UNIO_SendByteLoop		; Loop until all bits send

	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIO_Write
;*  Purpose   :-
;*  Arguments :zh:zl= Pointer to Source Data
;*	   UNIOaddressH/L= UNIO Destination Address
;*	   UNIOnrWriteH/L= Nr Bytes to be written
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

UNIO_Write:
	cbr	F_WriteFromFlash,(1<<WriteFromFlash); Data from RAM

	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortCLR_EE_IO,Reg1		;
	sts	PortDIRSET_EE_IO,Reg1		;

	ldi	Reg0,10			; Pre Standby Pulse 10us
	call	Wait1us			;

	sts	PortDIRCLR_EE_IO,Reg1		; Set EE_IO High

	ldi	Reg0,1			; Standby Pulse min 600us
	call	Wait1ms			;

	ldi	yh,high(UNIOwriteBuffer)	;
	ldi	yl,low(UNIOwriteBuffer)		;

	ldi	Reg0,UNIO_Start		; Set Start Header
	st	y+,Reg0			;

	ldi	Reg0,UNIO_Slave		; Set Slave Address
	st	y+,Reg0			;

	ldi	Reg0,UNIO_C_WREN		; Command Set WriteEnable latch
	st	y+,Reg0			;

	sbiw	yh:yl,3

	ldi	Reg0,3			; Send 3 Bytes
	rcall	UNIO_SendCommand		;

	ldi	yh,high(UNIOwriteBuffer+2)	; Preserve Start & Slave
	ldi	yl,low(UNIOwriteBuffer+2)	;

	ldi	Reg0,UNIO_C_WRSR		; Command Status Write
	st	y+,Reg0			;

	ldi	Reg0,$04			; Set Status Register
	st	y+,Reg0			;

	sbiw	yh:yl,4

	ldi	Reg0,4			; Send 4 Bytes
	rcall	UNIO_SendCommand		;

UNIO_WriteLoop:
	wdr
	
	ldi	yh,high(UNIOwriteBuffer+2)	; Preserve Start & Slave
	ldi	yl,low(UNIOwriteBuffer+2)	;

	ldi	Reg0,UNIO_C_WREN		; Command Set WriteEnable latch
	st	y+,Reg0			;

	sbiw	yh:yl,3

	ldi	Reg0,3			; Send 3 Bytes
	rcall	UNIO_SendCommand		;

	ldi	yh,high(UNIOwriteBuffer+2)	; Preserve Start & Slave
	ldi	yl,low(UNIOwriteBuffer+2)	;

	ldi	Reg0,UNIO_C_WRITE		; Command Write
	st	y+,Reg0			;

	lds	Reg1,UNIOaddressH		; Set UNIO Address
	lds	Reg0,UNIOaddressL		;
	st	y+,Reg1			;
	st	y+,Reg0			;

	adiw	Reg1:Reg0,16		; Increment for next Cycle
	sts	UNIOaddressH,Reg1		;
	sts	UNIOaddressL,Reg0		;

	sbiw	yh:yl,5

	lds	Reg1,UNIOnrBytesH
	lds	Reg0,UNIOnrBytesL
	subi	Reg0,16
	sbci	Reg1,0
	breq	UNIO_WriteLast
	brcs	UNIO_WriteLast

	sts	UNIOnrBytesH,Reg1
	sts	UNIOnrBytesL,Reg0
	ldi	Reg0,(5+16)			; Send 5+16 Bytes
;	sbr	F_WriteFromFlash,(1<<WriteFromFlash);
	rcall	UNIO_SendCommand		;

	rjmp	UNIO_WriteLoop

UNIO_WriteLast:
	lds	Reg0,UNIOnrBytesL		; Send 5+Remaining Bytes
	subi	Reg0,(256-5)		;
;	sbr	F_WriteFromFlash,(1<<WriteFromFlash);
	rcall	UNIO_SendCommand		;

UNIO_WriteStop:
	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE Pin Input
	sts	PortDIRCLR_EE_IO,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIO_Read
;*  Purpose   :-
;*  Arguments :zh:zl= Pointer to Destination Data
;*	   UNIOaddressH/L= UNIO Source Address
;*	   UNIOnrReadH/L= Nr Bytes to be read
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

UNIO_Read:
	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortCLR_EE_IO,Reg1		;
	sts	PortDIRSET_EE_IO,Reg1		;

	ldi	Reg0,10			; Pre Standby Pulse 10us
	call	Wait1us			;

	sts	PortDIRCLR_EE_IO,Reg1		; Set EE_IO High

	ldi	Reg0,1			; Standby Pulse min 600us
	call	Wait1ms			;

	ldi	yh,high(UNIOwriteBuffer)
	ldi	yl,low(UNIOwriteBuffer)

	ldi	Reg0,UNIO_Start		; Set Start Header
	st	y+,Reg0			;

	ldi	Reg0,UNIO_Slave		; Set Device Address
	st	y+,Reg0			;

	ldi	Reg0,UNIO_C_READ		; Command Read
	st	y+,Reg0			;

	lds	Reg1,UNIOaddressH		; Set UNIO Address
	lds	Reg0,UNIOaddressL		;
	st	y+,Reg1			;
	st	y+,Reg0			;

	sbiw	yh:yl,5

	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortDIRSET_EE_IO,Reg0		;

	ldi	Reg1,50			; Start Header Low Pulse 5us
UNIO_ReadStartHeaderLow:			;
	dec	Reg1			;
	brne	UNIO_ReadStartHeaderLow		;

	ldi	Reg0,5			; Send 5 Bytes
UNIO_ReadDataLoop1:
	ld	Reg3,y+			; Load data
	rcall	UNIO_SendByte		;
	call	UNIOwrite1			; Send MAK
	call	UNIOwait1			; Wait 1 Cycle
	call	UNIOread			; Read (No)SAK
	dec	Reg0
	brne	UNIO_ReadDataLoop1

	lds	Reg1,UNIOnrBytesH
	lds	Reg0,UNIOnrBytesL
UNIO_ReadDataLoop2:
	rcall	UNIO_ReadByte
	st	z+,Reg3			; Store new data
	sbiw	Reg1:Reg0,1
	cp	Reg0,Zero
	cpc	Reg1,Zero
	breq	UNIO_ReadNoMAK2

UNIO_ReadMAK2:
	call	UNIOwrite1			; Send MAK
	call	UNIOwait1			; Wait 1 Cycle
	call	UNIOread			; Read (No)SAK
	rjmp	UNIO_ReadDataLoop2		; Loop until all bytes send

UNIO_ReadNoMAK2:
	call	UNIOwrite0			; Send NoMAK
	call	UNIOwait1			; Wait 1 Cycle
	call	UNIOread			; Read (No)SAK

	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE Pin Input for Switch Function
	sts	PortDIRCLR_EE_IO,Reg0		;

	ret

;* ------------------------------------------------------------------------

UNIO_ReadByte:
	push	Reg0
	push	Reg1
	ldi	Reg0,8			; Read 8 bits

UNIO_ReadByteLoop:
	call	UNIOread			; Read bit
	rol	Reg3
	lds	Reg1,UNIObitRead
	cpi	Reg1,0x0F
	in	Reg1,CPU_SREG
	bst	Reg1,CPU_Z_bp
	bld	Reg3,0

	dec	Reg0
	brne	UNIO_ReadByteLoop		; Loop until all bits read

	pop	Reg1
	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIOwrite1/UNIOwrite0
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

UNIOwrite1:
	push	Reg0
	ldi	Reg0,0x0F			; Send 1
	rjmp	UNIOwrite_

UNIOwrite0:
	push	Reg0
	ldi	Reg0,0xF0			; Send 0

UNIOwrite_:
	cbr	F_SecBit,(1<<SecBit)		;
	sts	UNIObitWrite,Reg0		;

UNIOwaitWrite:
	lds	Reg0,UNIObitWrite
	cpse	Reg0,Zero
	rjmp	UNIOwaitWrite

	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIOread
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

UNIOread:
	sts	UNIObitRead,Zero
	cbr	F_SecBit,(1<<SecBit)	
	sbr	F_UNIOReadbit,(1<<UNIOReadbit)

UNIOread_:
	sbrc	F_UNIOReadbit,UNIOReadbit
	rjmp	UNIOread_

	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIOwait1
;*  Purpose   :Wait one bittime when switching from Write to Read
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

UNIOwait1:
	sts	UNIOwait,FF
	ret

;* ------------------------------------------------------------------------
;*  Function  :CheckEmitterCRC/EmitterTableCRC
;*  Purpose   :-
;*  Arguments :Reg1:Reg0= NrBytes ex CRC (EmitterTableCRC)
;*  Uses      :-
;*  Returns   :Reg0=0 if CRC Ok
;* ------------------------------------------------------------------------

CheckEmitterCRC:
	ldi	Reg1,high(64+(4*256))		; Get total Table
	ldi	Reg0,low(64+(4*256))		;

	lds	Reg2,Key
	cpi	Reg2,0xAB
	brne	CheckEmitterCRC_
	lds	Reg2,Key+1
	cpi	Reg2,0xBA
	brne	CheckEmitterCRC_

	ldi	Reg1,high(64+(4*256)+2+32+32+64)	; Get total ExtendedTable
	ldi	Reg0,low(64+(4*256)+2+32+32+64)	;

CheckEmitterCRC_:
EmitterTableCRC:
	ldi	yh,high(EmitterType)
	ldi	yl,low(EmitterType)

	mov	Reg4,FF			; Init Checksum
	mov	Reg3,FF			;

CheckEmitterCRCLoop:
	ld	Reg2,y+
	sub	Reg3,Reg2
	sbc	Reg4,Zero
	sbiw	Reg1:Reg0,1
	cp	Reg0,Zero
	cpc	Reg1,Zero
	brne	CheckEmitterCRCLoop

	ld	Reg2,y+			; Get CRC
	ld	Reg1,y			;

	cp	Reg1,Reg3
	cpc	Reg2,Reg4
	breq	End_CheckEmitterCRC
	inc	Reg0

End_CheckEmitterCRC:
	ret
	
;* ------------------------------------------------------------------------
;* Interrupt Routines
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  Function  :TimerE0 - LowLevel
;*  Purpose   :TimerE0 overflow Interrupt. Called every 1ms, 575us or 1575us,
;*	   or 5us for UNIO Communication
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerE0:
	push	Reg0
	in	Reg0,CPU_SREG
	push	Reg0

	lds	Reg0,TCE0_PER
	cpi	Reg0,low(299)
	brne	TimerE0_

	rjmp	TimerE0_UNIO

TimerE0_:
;* ------------------------------------------------------------------------
;*  Start Reply Timer:
;* ------------------------------------------------------------------------

	lds	Reg0,ReplyTimeout
	tst	Reg0
	breq	End_ReplyTimeout

	dec	Reg0
	sts	ReplyTimeout,Reg0
	breq	SendReply_
	
	cpi	Reg0,1
	brne	End_ReplyTimeout

	sbrc	F_InputPLC,InputPLC
	rjmp	End_ReplyTimeout

	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_DMX_DE)
	sts	IOExp_OutReg1,Reg0

	rjmp	End_ReplyTimeout

SendReply_:
	sts	DataCount,Zero		; Reset DataCount

	ldi	Reg0,Preambles		; Send Preamble Characters
	sbrs	F_InputPLC,InputPLC		; Only when input is SIG60
	clr	Reg0
	sts	PreambleCount,Reg0		;

	lds	Reg0,USARTD0_CTRLA		; Enable USARTD0 Data Register Empty LowLevel interrupt
	ori	Reg0,USART_DREINTLVL0_bm	;
	sts	USARTD0_CTRLA,Reg0		;
End_ReplyTimeout:

;* ------------------------------------------------------------------------
;*  Discover Reply Delay Countdown Timer:
;* ------------------------------------------------------------------------

	lds	Reg0,DiscoverReplyDelay
	tst	Reg0
	breq	End_SendDiscoverReply

	dec	Reg0
	sts	DiscoverReplyDelay,Reg0
	brne	End_SendDiscoverReply

	ldi	Reg0,low(29999)		; 29999= Counter value for 1ms
	sts	TCE0_PER,Reg0		; Write LowByte to PERL Register
	ldi	Reg0,high(29999)		;
	sts	TCE0_PER+1,Reg0		; Write HighByte to PERH Register

	sbr	F_IZIReply,(1<<IZIReply)	; Set flag: IZIReply

	sbrc	F_InputPLC,InputPLC		; If SIG60, immedeately start replying
	rjmp	TXenable_			;

	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_DMX_DE)
	sts	IOExp_OutReg1,Reg0

	ldi	Reg0,Reply_TimeoutDiscover485	; Set ReplyTimeout
	sts	ReplyTimeout,Reg0		;

	rjmp	End_SendDiscoverReply

TXenable_:
	ldi	Reg0,Preambles		; Send Preamble Characters
	sts	PreambleCount,Reg0		;

	sts	DataCount,Zero		; Reset DataCount

	lds	Reg0,USARTD0_CTRLA		; Enable USARTD0 Data Register Empty LowLevel interrupt
	ori	Reg0,USART_DREINTLVL0_bm	;
	sts	USARTD0_CTRLA,Reg0		;
End_SendDiscoverReply:

;* ------------------------------------------------------------------------
;*  Do TimerIRQ every 10ms:
;* ------------------------------------------------------------------------

	lds	Reg0,TimerIRQCount
	inc	Reg0
	sts	TimerIRQCount,Reg0

	cpi	Reg0,10
	breq	TimerE0_10ms
	rjmp	End_TimerE0

TimerE0_10ms:
	sts	TimerIRQCount,Zero
	sbr	F_TimerIRQ,(1<<TimerIRQ)

;* ------------------------------------------------------------------------
;*  Do rest of timer every 20ms:
;* ------------------------------------------------------------------------

	lds	Reg0,Count20ms
	inc	Reg0
	sts	Count20ms,Reg0

	sbrs	Reg0,0
	rjmp	End_TimerE0

;* ------------------------------------------------------------------------
;*  LED BlinkTimer:
;* ------------------------------------------------------------------------

	lds	Reg0,BlinkTimer
	inc	Reg0
	sts	BlinkTimer,Reg0

;* ------------------------------------------------------------------------
;*  Switch Timeout:
;* ------------------------------------------------------------------------

	lds	Reg0,SwitchTimeout
	cpse	Reg0,Zero
	dec	Reg0
	sts	SwitchTimeout,Reg0

;* ------------------------------------------------------------------------
;*  Check Switch:
;* ------------------------------------------------------------------------

#ifndef TestPin
	lds	Reg0,PortIN_Switch
	sbrc	Reg0,Pin_Switch
	rjmp	SwitchOpen

SwitchClosed:
	sbrc	F_SwitchDebounce,SwitchDebounce
	sbr	F_SwitchPushed,(1<<SwitchPushed)
	sbr	F_SwitchDebounce,(1<<SwitchDebounce)

	rjmp	End_CheckSwitch

SwitchOpen:
	sbrs	F_SwitchDebounce,SwitchDebounce
	cbr	F_SwitchPushed,(1<<SwitchPushed)
	cbr	F_SwitchDebounce,(1<<SwitchDebounce)
End_CheckSwitch:
#else
	cbr	F_SwitchPushed,(1<<SwitchPushed)
	cbr	F_SwitchDebounce,(1<<SwitchDebounce)
#endif
	rjmp	END_TimerE0

;* ------------------------------------------------------------------------

TimerE0_UNIO:
	push	Reg1

	lds	Reg1,UNIOtimer
	inc	Reg1
	sts	UNIOtimer,Reg1

	lds	Reg0,UNIObitWrite
	cpse	Reg0,Zero
	rjmp	TimerE0_UNIOwrite

	sbrs	F_UNIOReadbit,UNIOReadbit
	rjmp	END_TimerE0_UNIO

TimerE0_UNIOread:
	sbrc	Reg1,0
	rjmp	END_TimerE0_UNIO

	lds	Reg0,UNIOwait
	tst	Reg0
	breq	TimerE0_UNIOread_

	sts	UNIOwait,Zero
	rjmp	END_TimerE0_UNIO

TimerE0_UNIOread_:
	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE Pin High
	sts	PortDIRCLR_EE_IO,Reg0		;

	lds	Reg0,UNIObitRead
	sbrc	F_SecBit,SecBit
	swap	Reg0
	
	sbrc	F_SecBit,SecBit
	cbr	F_UNIOReadbit,(1<<UNIOReadbit)

	sbr	F_SecBit,(1<<SecBit)
		
	lds	Reg1,PortIN_EE_IO
	sbrc	Reg1,Pin_EE_IO
	ori	Reg0,0x0F
	sts	UNIObitRead,Reg0
	
	rjmp	END_TimerE0_UNIO

TimerE0_UNIOwrite:
	sbrs	Reg1,0
	rjmp	END_TimerE0_UNIO

	sbrc	F_SecBit,SecBit
	swap	Reg0

	sbrc	F_SecBit,SecBit
	sts	UNIObitWrite,Zero

	sbr	F_SecBit,(1<<SecBit)

	cpi	Reg0,0xF0
	breq	TimerE0_UNIObitHigh

TimerE0_UNIObitLow:
	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE Pin Low
	sts	PortDIRSET_EE_IO,Reg0		;

	rjmp	END_TimerE0_UNIO

TimerE0_UNIObitHigh:
	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE Pin High
	sts	PortDIRCLR_EE_IO,Reg0		;

END_TimerE0_UNIO:
	pop	Reg1

;* ------------------------------------------------------------------------

END_TimerE0:
	pop	Reg0
	out	CPU_SREG,Reg0
	pop	Reg0
	reti

;* ------------------------------------------------------------------------
;*  Function  :USART_RX - MidLevel
;*  Purpose   :Receive USART data interrupt
;*  Arguments :-
;*  Uses      :xh:xl
;*  Returns   :-
;* ------------------------------------------------------------------------

USART_RX:
	push	Reg0
	in	Reg0,CPU_SREG
	push	Reg0

	sbrs	F_IZILink,IZILink		; If set, IZI-Link mode
	rjmp	USART_DMX

USART_IZILink:
;* ------------------------------------------------------------------------
;*  IZI-Link Protocol Interpreter:
;* ------------------------------------------------------------------------

	push	Reg1
	push	Reg2

	lds	Reg0,USARTD0_DATA		; Read received data
	lds	Reg2,DataCount

	lds	Reg1,DiscoverReplyDelay
	tst	Reg1
	brne	USART_IZI_CheckStartReply

	lds	Reg1,ReplyTimeout
	tst	Reg1	
	breq	USART_IZI_CheckCommandPending
	
USART_IZI_CheckStartReply:
	cpi	Reg0,ReplyStart		; Check for Other device StartOfReply ('@' or 0x00)
	breq	USART_IZI_StopDiscover		;
	cpi	Reg0,Preamble		;
	brne	USART_IZI_CheckStart		;

USART_IZI_StopDiscover:
	sts	DiscoverReplyDelay,Zero
	sts	ReplyTimeout,Zero
	cbr	F_IZIReply,(1<<IZIReply)	; Clear Flag: IZIReply

	sts	TCE0_CNT,Zero		; Reset TimerE0 Counter  
	sts	TCE0_CNT+1,Zero		; 

	ldi	Reg0,low(29999)		; 29999= Counter value for 1ms
	sts	TCE0_PER,Reg0		; Write LowByte to PERL Register
	ldi	Reg0,high(29999)		;
	sts	TCE0_PER+1,Reg0		; Write HighByte to PERH Register

	rjmp	USART_IZI_Done

USART_IZI_CheckCommandPending:
	sbrc	F_IZICommand,IZICommand
	rjmp	USART_IZI_Done	

	sbrc	F_IZIReply,IZIReply
	rjmp	USART_IZI_Done

USART_IZI_CheckStart:
	cpi	Reg0,DataStart		; Check for Data StartOfFrame
	breq	USART_IZI_StartData

	cpi	Reg0,DMXStart		; Check for DMX StartOfFrame
	breq	USART_IZI_StartData

	cpi	Reg0,CommandStart		; Check for Command StartOfFrame
	breq	USART_IZI_StartData

	sbrs	F_ValidStart,ValidStart
	rjmp	USART_IZI_Done	

	lds	Reg1,FrameSize
	inc	Reg1
	cp	Reg2,Reg1
	breq	USART_IZI_ReceiveStop

	rjmp	USART_IZI_ReceiveData

USART_IZI_StartData:
	sts	StartByte,Reg0		; Store StartByte
	sbr	F_ValidStart,(1<<ValidStart)	; Set flag: ValidStart

	sts	Checksum,FF			; Reset Checksum
	sts	FrameSize,FF		; Initial FrameSize to max

	ldi	Reg0,1
	sts	DataCount,Reg0	

	cbr	F_SecByte,(1<<SecByte)		; Clear flag: SecByte

	ldi	xh,high(RXBuffer)		; Set pointer for received data
	ldi	xl,low(RXBuffer)		;

	rjmp	USART_IZI_End

USART_IZI_ReceiveStop:
	cpi	Reg0,EndOfFrame
	brne	USART_IZI_Error_

USART_IZI_ReceiveStop_:
	lds	Reg0,StartByte
	cpi	Reg0,DMXStart
	breq	USART_IZI_CopyIZIDMX
	cpi	Reg0,CommandStart
	breq	USART_IZI_CopyCommand
	
USART_IZI_CopyLEDData:
	ldi	xh,high(RXBuffer+2)		; Set pointer for received data
	ldi	xl,low(RXBuffer+2)		;

	lds	Reg0,DMXaddressH		; Bit 7 of DMXadd_H indicates device was once programmed
	sbrs	Reg0,7			;
	rjmp	USART_IZI_CopyLEDData_		; Don't check Assiociated Driver if device never programmed

	lds	Reg0,DriverID3		; Check if Assiociated Driver ok
	ld	Reg1,x+			;
	cp	Reg0,Reg1			;
	lds	Reg0,DriverID2		;
	ld	Reg1,x+			;
	cpc	Reg0,Reg1			;
	lds	Reg0,DriverID1		;
	ld	Reg1,x+			;
	cpc	Reg0,Reg1			;
	lds	Reg0,DriverID0		;
	ld	Reg1,x			;
	cpc	Reg0,Reg1			;
	breq	USART_IZI_CopyLEDData_		;
USART_IZI_Error_:
	rjmp	USART_IZI_Error		;

USART_IZI_CopyLEDData_:
	sbr	F_CopyIZIdata,(1<<CopyIZIdata)	; Set Flag: CopyIZIdata
	ldi	Reg0,IZIData_Timeout
	rjmp	USART_IZI_SequenceCount

USART_IZI_CopyIZIDMX:
	sbr	F_DecodeIZIDMXdata,(1<<DecodeIZIDMXdata); Set Flag: DecodeIZIDMXdata
	ldi	Reg0,Data_Timeout
	rjmp	USART_IZI_SequenceCount

USART_IZI_CopyCommand:
	sbr	F_IZICommand,(1<<IZICommand)	; Set Flag: CopyIZIcommand
	ldi	Reg0,Data_Timeout

USART_IZI_SequenceCount:
	sts	DataTimeout,Reg0

	lds	Reg2,RXBuffer		; Get SequenceID
	lds	Reg0,SequenceCount_
	lds	Reg1,LastSequenceID
	sts	LastSequenceID,Reg2

	cp	Reg1,Reg2			; Check RollOver
	breq	End_SequenceCheck		; Ignore Retries
	brcc	ResetSequenceCount

	inc	Reg0
	sts	SequenceCount_,Reg0
	rjmp	End_SequenceCheck

ResetSequenceCount:
	lds	Reg1,SequenceCount1
	cpi	Reg1,0xFE
	brcs	ResetSequenceCount_

	dec	Reg1
	sts	SequenceCount1,Reg1

ResetSequenceCount_:
	sts	SequenceCount_,Zero
	sts	SequenceCount0,Reg0

End_SequenceCheck:
	rjmp	USART_IZI_Done

USART_IZI_ReceiveData:
	sbrc	F_SecByte,SecByte		; 
	rjmp	USART_IZI_Receive2ndByte	;

USART_IZI_Receive1stByte:
	sts	FirstByte,Reg0
	sbr	F_SecByte,(1<<SecByte)		; Set flag: SecByte
	
	rjmp	USART_IZI_End

USART_IZI_Receive2ndByte:
	lds	Reg1,FirstByte
	cbr	F_SecByte,(1<<SecByte)		; Clear flag: SecByte

USART_IZI_ASCII2Bin:
	subi	Reg1,0x30			; 0x30= '0'
	brcs	USART_IZI_Error_

	cpi	Reg1,10
	brcs	USART_IZI_MSB_Ok

	subi	Reg1,7
	cpi	Reg1,10
	brcs	USART_IZI_Error_ 

	cpi	Reg1,16
	brcc	USART_IZI_Error_ 
USART_IZI_MSB_Ok:

	swap	Reg1
	subi	Reg0,0x30			; 0x30= '0'
	brcs	USART_IZI_Error_

	cpi	Reg0,10
	brcs	LSB_Ok

	subi	Reg0,7
	cpi	Reg0,10
	brcs	USART_IZI_Error_

;	cpi	Reg0,16
;	brcc	USART_IZI_Error_

LSB_Ok:
	add	Reg0,Reg1

	lds	Reg1,FrameSize
	cp	Reg1,Reg2
	breq	USART_IZI_ReceiveChecksum

	inc	Reg2			; Increment DataCount
	sts	DataCount,Reg2		;

	cpi	xl,low(RXBuffer+RXBufferSize)
	brne	USART_IZI_StoreData
	cpi	xh,high(RXBuffer+RXBufferSize)
	breq	USART_IZI_Error

USART_IZI_StoreData:
	st	x+,Reg0			; Store Data

	lds	Reg1,Checksum		; Subtract data from Checksum
	sub	Reg1,Reg0			;
	sts	Checksum,Reg1		;

	lds	Reg1,StartByte
	cpi	Reg1,DMXStart
	breq	USART_IZI_SetDMXFramesize
	cpi	Reg1,CommandStart
	breq	USART_IZI_SetCommandFramesize

USART_IZI_CheckDataFramesize:
	ldi	Reg1,3			; 2nd byte is Channel/DMXfail (DataCount was allready incremented)
	cp	Reg1,Reg2
	brne	USART_IZI_End
	lsr	Reg0
	lsr	Reg0
	brne	USART_IZI_SetDataFramesize

	ldi	Reg0,64

USART_IZI_SetDataFramesize:
	subi	Reg0,(256-7)
	sts	FrameSize,Reg0		; Store Updated FrameSize
	rjmp	USART_IZI_End

USART_IZI_SetDMXFramesize:
	cpi	Reg2,3			; 2nd byte is Length frame (DataCount was allready incremented)
	brne	USART_IZI_End

	subi	Reg0,(256-2)
	sts	FrameSize,Reg0		; Store Updated FrameSize
	rjmp	USART_IZI_End

USART_IZI_SetCommandFramesize:
	cpi	Reg2,9			; 8th byte is nr. of arguments (DataCount was allready incremented)
	brne	USART_IZI_End

	subi	Reg0,(256-9)		; Framesize with 0 arguments is 9 bytes (incl. Checksum)
	sts	FrameSize,Reg0		; Store Updated FrameSize
	rjmp	USART_IZI_End

USART_IZI_ReceiveChecksum:
	inc	Reg2			; Increment DataCount
	sts	DataCount,Reg2		;

	lds	Reg1,Checksum
	cp	Reg0,Reg1
	breq	USART_IZI_End

USART_IZI_Error:
USART_IZI_Done:
	cbr	F_ValidStart,(1<<ValidStart)	; Clear flag: ValidStart
	sts	StartByte,FF		; Clear StartByte

USART_IZI_End:
	pop	Reg2
	pop	Reg1
	pop	Reg0
	out	CPU_SREG,Reg0
	pop	Reg0
	reti

USART_DMX:
;* ------------------------------------------------------------------------
;*  DMX Interpreter:
;* ------------------------------------------------------------------------

	lds	Reg0,USARTD0_STATUS		; Read Status Register

	sbrc	F_ValidStart,ValidStart		; If set, DMX-StartByte is received
	rjmp	USART_DMX_Get_Data

	sbrc	F_DMX_BreakMark,DMX_BreakMark	; If set, Break & Mark time are received
	rjmp	USART_DMX_Check_StartByte

	sbrs	Reg0,USART_RXB8_bp		; Check bit-9, Stop routine if bit-9 = set
	rjmp	USART_DMX_BreakMark1		; 

	lds	Reg0,USARTD0_DATA		; Ignore received data from RS485		
	rjmp	USART_DMX_Stop		; 

USART_DMX_BreakMark1:
	lds	Reg0,USARTD0_DATA		; Read received data from RS485
	tst	Reg0			; Check data
	brne	USART_DMX_Stop		; If not zero then stop

	cbr	F_ValidStart,(1<<ValidStart)	; Clear flag: ValidStart
	sbr	F_DMX_BreakMark,(1<<DMX_BreakMark)	; Set Flag:DMX_BreakMark: Received break & marktime
	rjmp	USART_DMXEnd

USART_DMX_BreakMark2:
	lds	Reg0,USARTD0_DATA		; Ignore received data from RS485

	sbrc	F_ValidStart,ValidStart
	sbr	F_CopyDMXchannels,(1<<CopyDMXchannels); Set Flag: CopyDMXchannels

	cbr	F_ValidStart,(1<<ValidStart)	; Clear flag: ValidStart
	sbr	F_DMX_BreakMark,(1<<DMX_BreakMark)	; Set Flag:DMX_BreakMark: Received break & marktime

	rjmp	USART_DMXEnd

;* ------------------------------------------------------------------------
;*  DMX_Check_StartByte:
;* ------------------------------------------------------------------------

USART_DMX_Check_StartByte:	
	sbrs	Reg0,USART_RXB8_bp		; Check bit-9
	rjmp	USART_DMX_BreakMark2		; Restart routine if bit-9 = cleared

	lds	Reg0,USARTD0_DATA		; Read received data from RS485
	tst	Reg0			; Check StartByte
	brne	USART_DMX_Error		; If StartByte = 0, then data is LED data

USART_DMX_Start_Data:
	ldi	xh,high(DMXBuffer)		; Set pointer to buffer start
	ldi	xl,low(DMXBuffer)

	sbr	F_ValidStart,(1<<ValidStart)	; Set Flag:ValidStart: ready to receive data
	rjmp	USART_DMXEnd

;* ------------------------------------------------------------------------
;*  Get DMX data:
;* ------------------------------------------------------------------------

USART_DMX_Get_Data:
	sbrs	Reg0,USART_RXB8_bp		; Check bit-9
	rjmp	USART_DMX_BreakMark2		; Restart routine if bit-9 = cleared

USART_DMX_Store_Data:
	lds	Reg0,USARTD0_DATA		; Read received data from RS485
	st	x+,Reg0			; Store DMX Data and increment pointer

	cpi	xl,low(DMXBuffer+512)		; All data received?
	brne	USART_DMXEnd		;
	cpi	xh,high(DMXBuffer+512)		;
	brne	USART_DMXEnd		;

	sbr	F_CopyDMXchannels,(1<<CopyDMXchannels); Set Flag: CopyDMXchannels

USART_DMX_Error:	
USART_DMX_Stop:
	cbr	F_DMXflags,(1<<DMX_BreakMark)|(1<<ValidStart); Clear flags

USART_DMXEnd:
	pop	Reg0
	out	CPU_SREG,Reg0
	pop	Reg0

	reti

;* ------------------------------------------------------------------------
;*  Function  :USART_TX - LowLevel
;*  Purpose   :Send data to USART
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

USART_TX:
	push	Reg0
	in	Reg0,CPU_SREG
	push	Reg0
	push	Reg1
	push	Reg2
	push	yh
	push	yl

	lds	yh,TX_yh
	lds	yl,TX_yl

	lds	Reg2,DataCount
	tst	Reg2
	breq	Send_Start

	lds	Reg1,FrameSize
	inc	Reg1
	cpse	Reg2,Reg1
	rjmp	Send_Data

Send_Stop:
	cbr	F_IZIReply,(1<<IZIReply)	; Clear flag: IZIReply
	ldi	Reg1,EndOfFrame		; Send Stop Character

	lds	Reg0,USARTD0_CTRLA		; Disable USARTD0 Data Register Empty interrupt
	andi	Reg0,~(USART_DREINTLVL1_bm|USART_DREINTLVL0_bm)
	sts	USARTD0_CTRLA,Reg0		;

	rjmp	Send_Byte
	
Send_Data:
	sbrc	F_SecByte,SecByte		; 
	rjmp	Send_2ndByte		;

Send_1stByte:
	lds	Reg0,Checksum		; Get Checksum

	dec	Reg1			; Check if Checksum is to be sent
	cpse	Reg1,Reg2			;
	ld	Reg0,y+			; Otherwise, read data from memory

	lds	Reg1,Checksum		; Subtract from checksum
	sub	Reg1,Reg0			;
	sts	Checksum,Reg1		;

Bin2ASCII:
	mov	Reg1,Reg0
	andi	Reg1,0xF0
	sub	Reg0,Reg1

	swap	Reg1
	subi	Reg1,(256-48)		; 48='0'

	cpi	Reg1,58			; 57='9'
	brcs	High_OK
	subi	Reg1,(256-7)
High_OK:

	subi	Reg0,(256-48)		; 48='0'
	cpi	Reg0,58			; 57='9'
	brcs	Low_OK
	subi	Reg0,(256-7)
Low_OK:

	sts	SecondByte,Reg0		; Save 2nd Byte
	sbr	F_SecByte,(1<<SecByte)		; Set flag: SecByte
	
	rjmp	Send_Byte

Send_2ndByte:
	inc	Reg2			; Increment DataCount
	sts	DataCount,Reg2		;

	lds	Reg1,SecondByte
	cbr	F_SecByte,(1<<SecByte)		; Clear flag: SecByte

	rjmp	Send_Byte

Send_Start:
	lds	Reg0,PreambleCount
	tst	Reg0
	brne	Send_Preamble

	sts	Checksum,FF			; Reset Checksum

	inc	Reg2			; Increment DataCount
	sts	DataCount,Reg2		;

	cbr	F_SecByte,(1<<SecByte)		; Clear flag: SecByte

	ldi	yh,high(ReplyBuffer)		; Set pointer to buffer start
	ldi	yl,low(ReplyBuffer)		;

	lds	Reg0,ReplyBuffer+7		; Get nr of argument bytes
	ldi	Reg1,9			; Framesize with 0 arguments is 9 bytes (incl. Checksum)
	add	Reg0,Reg1			; Reg0=Framesize
	sts	FrameSize,Reg0		;

	ldi	Reg1,ReplyStart		; Send Reply Start Character (@)
	rjmp	Send_Byte			;

Send_Preamble:
	dec	Reg0
	sts	PreambleCount,Reg0
	ldi	Reg1,Preamble		; Send Preamble Character

Send_Byte:
	ldi	Reg0,USART_TXCIF_bm
	sts	USARTD0_STATUS,Reg0		; Clear TXCIF
	sts	USARTD0_DATA,Reg1		; Send data

End_IZILink_TX:
	sts	TX_yh,yh
	sts	TX_yl,yl

	pop	yl
	pop	yh
	pop	Reg2
	pop	Reg1
	pop	Reg0
	out	CPU_SREG,Reg0
	pop	Reg0

	reti

;* ------------------------------------------------------------------------
;*  Function  :ADC_RDY - LowLevel
;*  Purpose   :Read ADC value
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

ADC_RDY:
	push	Reg0
	in	Reg0,CPU_SREG
	push	Reg0

	lds	Reg0,ADCprescaler
	dec	Reg0
	breq	ADC_RDY_

	sts	ADCprescaler,Reg0

	lds	Reg0,ADCA_CTRLA		; Start next conversion
	ori	Reg0,ADC_CH0START_bm		;
	sts	ADCA_CTRLA,Reg0		;

	pop	Reg0
	out	CPU_SREG,Reg0
	pop	Reg0
	reti

ADC_RDY_:
	ldi	Reg0,ADC_Prescaler		; Reset Prescaler
	sts	ADCprescaler,Reg0		;

	push	Reg1
	push	Reg2
	push	R0
	push	R1

	lds	R0,ADCA_CH0_RES		; Get Conversion Result LowByte
	lds	R1,ADCA_CH0_RES+1		; Get Conversion Result HighByte

	cp	R1,FF
	breq	ADC_Ok

	ldi	Reg0,0xF0
	and	R0,Reg0

	lds	Reg0,ADC_OffsetL
	sub	R0,Reg0
	lds	Reg0,ADC_OffsetH
	sbc	R1,Reg0
	brcc	ADC_Ok

	clr	R0
	clr	R1
ADC_Ok:

	lds	Reg0,ADCA_CH0_MUXCTRL		; Get ADC Mux
	andi	Reg0,0x78			; Isolate channel bits [6..3]

	cpi	Reg0,(ADC_Vin<<3)
	brne	ADC_Next1

	lds	Reg2,ADC_VinH
	lds	Reg1,ADC_VinL
	lds	Reg0,ADC_Vin0

	rcall	CalculateAvg16

	sts	ADC_VinH,Reg2
	sts	ADC_VinL,Reg1
	sts	ADC_Vin0,Reg0

	ldi	Reg0,(ADC_LedNTC<<3)		; Set ADC Mux to LED NTC
	sts	ADCA_CH0_MUXCTRL,Reg0		;
	rjmp	End_ADC

ADC_Next1:
	cpi	Reg0,(ADC_LedNTC<<3)
	brne	ADC_Next2

	lds	Reg2,ADC_LedTempH
	lds	Reg1,ADC_LedTempL
	lds	Reg0,ADC_LedTemp0

	rcall	CalculateAvg16

	sts	ADC_LedTempH,Reg2
	sts	ADC_LedTempL,Reg1
	sts	ADC_LedTemp0,Reg0

	ldi	Reg0,(ADC_IntNTC1<<3)		; Set ADC Mux to Internal NTC1
	sts	ADCA_CH0_MUXCTRL,Reg0		;
	rjmp	End_ADC

ADC_Next2:
	cpi	Reg0,(ADC_IntNTC1<<3)
	brne	ADC_Next3

	lds	Reg2,ADC_IntNTC1TempH
	lds	Reg1,ADC_IntNTC1TempL
	lds	Reg0,ADC_IntNTC1Temp0

	rcall	CalculateAvg16

	sts	ADC_IntNTC1TempH,Reg2
	sts	ADC_IntNTC1TempL,Reg1
	sts	ADC_IntNTC1Temp0,Reg0

	ldi	Reg0,(ADC_IntNTC2<<3)		; Set ADC Mux to Internal NTC2
	sts	ADCA_CH0_MUXCTRL,Reg0		;
	rjmp	End_ADC

ADC_Next3:
	cpi	Reg0,(ADC_IntNTC2<<3)
	brne	ADC_Next4

	lds	Reg2,ADC_IntNTC2TempH
	lds	Reg1,ADC_IntNTC2TempL
	lds	Reg0,ADC_IntNTC2Temp0

	rcall	CalculateAvg16

	sts	ADC_IntNTC2TempH,Reg2
	sts	ADC_IntNTC2TempL,Reg1
	sts	ADC_IntNTC2Temp0,Reg0

	ldi	Reg0,(ADC_Vch1<<3)		; Set ADC Mux to ADC_Vch1
	sts	ADCA_CH0_MUXCTRL,Reg0		;
	rjmp	End_ADC

ADC_Next4:
	cpi	Reg0,(ADC_Vch1<<3)
	brne	ADC_Next5

	sts	ADC_Vch1RawH,R1
	sts	ADC_Vch1RawL,R0

	lds	Reg2,ADC_Vch1H
	lds	Reg1,ADC_Vch1L
	lds	Reg0,ADC_Vch10

	rcall	CalculateAvg16

	sts	ADC_Vch1H,Reg2
	sts	ADC_Vch1L,Reg1
	sts	ADC_Vch10,Reg0

	ldi	Reg0,(ADC_Vch2<<3)		; Set ADC Mux to ADC_Vch2
	sts	ADCA_CH0_MUXCTRL,Reg0		;
	rjmp	End_ADC

ADC_Next5:
	cpi	Reg0,(ADC_Vch2<<3)
	brne	ADC_Next6

	sts	ADC_Vch2RawH,R1
	sts	ADC_Vch2RawL,R0

	lds	Reg2,ADC_Vch2H
	lds	Reg1,ADC_Vch2L
	lds	Reg0,ADC_Vch20

	rcall	CalculateAvg16

	sts	ADC_Vch2H,Reg2
	sts	ADC_Vch2L,Reg1
	sts	ADC_Vch20,Reg0

	ldi	Reg0,(ADC_Vch3<<3)		; Set ADC Mux to ADC_Vch3
	sts	ADCA_CH0_MUXCTRL,Reg0		;
	rjmp	End_ADC

ADC_Next6:
	cpi	Reg0,(ADC_Vch3<<3)
	brne	ADC_Next7

	sts	ADC_Vch3RawH,R1
	sts	ADC_Vch3RawL,R0

	lds	Reg2,ADC_Vch3H
	lds	Reg1,ADC_Vch3L
	lds	Reg0,ADC_Vch30

	rcall	CalculateAvg16

	sts	ADC_Vch3H,Reg2
	sts	ADC_Vch3L,Reg1
	sts	ADC_Vch30,Reg0

	ldi	Reg0,(ADC_Vch4<<3)		; Set ADC Mux to ADC_Vch4
	sts	ADCA_CH0_MUXCTRL,Reg0		;
	rjmp	End_ADC

ADC_Next7:
	cpi	Reg0,(ADC_Vch4<<3)
	brne	ADC_Next8

	sts	ADC_Vch4RawH,R1
	sts	ADC_Vch4RawL,R0

	lds	Reg2,ADC_Vch4H
	lds	Reg1,ADC_Vch4L
	lds	Reg0,ADC_Vch40

	rcall	CalculateAvg16

	sts	ADC_Vch4H,Reg2
	sts	ADC_Vch4L,Reg1
	sts	ADC_Vch40,Reg0

	sbr	F_ADCok,(1<<ADCok)		; Set Flag: ADCok, All channels have been read.

ADC_Next8:
	ldi	Reg0,(ADC_Vin<<3)		; Set ADC Mux to ADC_Vch2
	sts	ADCA_CH0_MUXCTRL,Reg0		;

End_ADC:
	lds	Reg0,ADCA_CTRLA		; Start next conversion
	ori	Reg0,ADC_CH0START_bm		;
	sts	ADCA_CTRLA,Reg0		;

	pop	R1
	pop	R0
	pop	Reg2
	pop	Reg1
	pop	Reg0
	out	CPU_SREG,Reg0
	pop	Reg0

	reti

;* ------------------------------------------------------------------------
;*  Function  :CalculateAvg8
;*  Purpose   :Calculate 8bit Average of 256 samples
;*  Arguments :Reg0:R0= running average, R1= new data
;*  Uses      :-
;*  Returns   :Reg0:R0= running average
;* ------------------------------------------------------------------------

CalculateAvg8:
	sub	R0,Reg0			;
	sbc	Reg0,Zero			;

	add	R0,R1			;
	adc	Reg0,Zero			;

	sbrc	F_ADCok,ADCok		;
	ret

	mov	Reg0,R1			;
	clr	R0

	ret

;* ------------------------------------------------------------------------
;*  Function  :CalculateAvg16
;*  Purpose   :Calculate 16bit Average of 256 samples
;*  Arguments :Reg2:Reg1:Reg0= running average, R1:R0= new data
;*  Uses      :-
;*  Returns   :Reg2:Reg1:Reg0= running average
;* ------------------------------------------------------------------------

CalculateAvg16:
	sub	Reg0,Reg1
	sbc	Reg1,Reg2
	sbc	Reg2,Zero

	add	Reg0,R0
	adc	Reg1,R1
	adc	Reg2,Zero

	sbrc	F_ADCok,ADCok
	ret

	mov	Reg2,R1
	mov	Reg1,R0
	clr	Reg0

	ret

;* ------------------------------------------------------------------------
;*  Function  :TimerD0_CCA - MidLevel
;*  Purpose   :Ch1 PWM Output Timers
;*  Arguments :-
;*  Uses      :TmpRegM1, TmpRegM2
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerD0_CCA:
	lds	TmpRegM1,PIN_PWM1En_Clr
	sts	PortCLR_PWM1_EN,TmpRegM1

	sbrc	F_PWMLock,PWMLock
	reti

	in	TmpSRegM,CPU_SREG
	push	yh
	push	yl

;* ------------------------------------------------------------------------
;*  Set Buck Capacitors:
;* ------------------------------------------------------------------------

	lds	TmpRegM1,PWM1_CapsOff		; Switch Off selected Buck Timer Caps
	sts	PortCLR_Caps1,TmpRegM1		;
	lds	TmpRegM1,PWM1_CapsOn		; Switch On selected Buck Timer Caps
	sts	PortSET_Caps1,TmpRegM1		;

;* ------------------------------------------------------------------------
;*  PWM for Capacitor Switching:
;* ------------------------------------------------------------------------

	lds	yl,PWM1_Count		; Increment PWM_Counter
	inc	yl			;
	brne	PWM1_CountOk
	inc	yl
PWM1_CountOk:
	sts	PWM1_Count,yl		; Store Counter

PWM1_Freq:
	andi	yl,0x0F
	brne	PWM1_SetPWM

	sbrc	F_EnableLF1,EnableLF1
	rjmp	PWM1_FreqLow

	sbrc	F_EnableMF1,EnableMF1
	rjmp	PWM1_FreqMid

PWM1_FreqHigh:
	sts	PWM1_CompML,Zero		; Set ML Compare Value 0

	lds	TmpRegM1,PWM1_CompHM		; Decrement HM Compare Value until 0
	dec	TmpRegM1			;
	cpse	TmpRegM1,FF			;
	sts	PWM1_CompHM,TmpRegM1		;

	rjmp	PWM1_SetPWM

PWM1_FreqMid:
	lds	TmpRegM1,PWM1_CompML		; Decrement ML Compare Value until 0
	dec	TmpRegM1			;
	cpse	TmpRegM1,FF			;
	sts	PWM1_CompML,TmpRegM1		;

	lds	TmpRegM1,PWM1_CompHM		; Increment HM Compare Value until 255
	inc	TmpRegM1			;
	breq	PWM1_SetPWM			;
	sts	PWM1_CompHM,TmpRegM1		;

	rjmp	PWM1_SetPWM

PWM1_FreqLow:
	sts	PWM1_CompHM,FF		; Set HM Compare Value 255

	lds	TmpRegM1,PWM1_CompML		; Increment ML Compare Value until 255
	inc	TmpRegM1			;
	breq	PWM1_SetPWM			;
	sts	PWM1_CompML,TmpRegM1		;

;* ------------------------------------------------------------------------
;*  Set PWM:
;* ------------------------------------------------------------------------
PWM1_SetPWM:
	lds	yh,Ch1_yh
	lds	yl,Ch1_yl

;* ------------------------------------------------------------------------
;*  Set PWM Period:
;* ------------------------------------------------------------------------

	ld	TmpRegM1,y+			; Set Period Register
	ld	TmpRegM2,y+			;
	sts	TCD0_PERBUF,TmpRegM1		;
	sts	TCD0_PERBUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------
;*  Set En_PWM:
;* ------------------------------------------------------------------------

	ld	TmpRegM1,y+			; Set CCB Register
	ld	TmpRegM2,y+			;
	sts	TCD0_CCBBUF,TmpRegM1		;
	sts	TCD0_CCBBUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------
;*  Set Buck Capacitors for next Cycle & PWM Registers:
;* ------------------------------------------------------------------------

	sbrs	F_EnableHFim1,EnableHFim1	; Go to HF Immediately
	rjmp	PWM1

	sts	PWM1_CompML,Zero		; Set ML Compare Value 0
	sts	PWM1_CompHM,Zero		; Set HM Compare Value 0
	rjmp	PWM1_HF

PWM1:
	lds	TmpRegM1,PWM1_Count
	lds	TmpRegM2,PWM1_CompHM
	cp	TmpRegM2,TmpRegM1
	brcs	PWM1_HF

PWM1_MF:
	lds	TmpRegM2,PWM1_CompML
	cp	TmpRegM2,TmpRegM1
	brcc	PWM1_LF

	lds	TmpRegM1,PWM1_FreqCapsOffMF	; Get Buck Timer Caps Pins On and Off
	sts	PWM1_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM1_FreqCapsOnMF	;
	sts	PWM1_CapsOn,TmpRegM1		;

	adiw	yh:yl,2			; Get PWM Compare
	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;
	adiw	yh:yl,2			;

	rjmp	End_SetPWM1

PWM1_LF:
	lds	TmpRegM1,PWM1_FreqCapsOffLF	; Get Buck Timer Caps Pins On and Off
	sts	PWM1_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM1_FreqCapsOnLF	;
	sts	PWM1_CapsOn,TmpRegM1		;

	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;
	adiw	yh:yl,4			;

	rjmp	End_SetPWM1

PWM1_HF:
	lds	TmpRegM1,PWM1_FreqCapsOffHF	; Get Buck Timer Caps Pins On and Off
	sts	PWM1_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM1_FreqCapsOnHF	;
	sts	PWM1_CapsOn,TmpRegM1		;

	adiw	yh:yl,4			; Get PWM Compare
	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;

End_SetPWM1:
	sts	TCD0_CCABUF,TmpRegM1		;
	sts	TCD0_CCABUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------

	lds	TmpRegM1,Ch1_CC		; Set Compare Channels
	sts	TCD0_CTRLB,TmpRegM1		;

	sts	Ch1_yh,yh
	sts	Ch1_yl,yl

	cpi	yl,low(Ch1_PWM_Table+(16*10))
	ldi	yl,high(Ch1_PWM_Table+(16*10))
	cpc	yh,yl
	brcs	PWM1_TableOk

	ldi	yh,high(Ch1_PWM_Table)
	ldi	yl,low(Ch1_PWM_Table)
	sts	Ch1_yh,yh
	sts	Ch1_yl,yl
PWM1_TableOk:

	pop	yl
	pop	yh
	out	CPU_SREG,TmpSRegM

	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerC1_CCA - MidLevel
;*  Purpose   :Ch2 PWM Output Timers
;*  Arguments :-
;*  Uses      :TmpRegM1, TmpRegM2
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerC1_CCA:
	lds	TmpRegM1,PIN_PWM2En_Clr
	sbrs	F_PCB_V03,PCB_V03
	sts	PortCLR_PWM2_ENa,TmpRegM1
	sbrc	F_PCB_V03,PCB_V03
	sts	PortCLR_PWM2_ENb,TmpRegM1

	sbrc	F_PWMLock,PWMLock
	reti

	in	TmpSRegM,CPU_SREG
	push	yh
	push	yl

;* ------------------------------------------------------------------------
;*  Set Buck Capacitors:
;* ------------------------------------------------------------------------

	lds	TmpRegM1,PWM2_CapsOff		; Switch Off selected Buck Timer Caps
	sts	PortCLR_Caps2,TmpRegM1		;
	lds	TmpRegM1,PWM2_CapsOn		; Switch On selected Buck Timer Caps
	sts	PortSET_Caps2,TmpRegM1		;

;* ------------------------------------------------------------------------
;*  PWM for Capacitor Switching:
;* ------------------------------------------------------------------------

	lds	yl,PWM2_Count		; Increment PWM_Counter
	inc	yl			;
	brne	PWM2_CountOk
	inc	yl
PWM2_CountOk:
	sts	PWM2_Count,yl		; Store Counter

PWM2_Freq:
	andi	yl,0x0F
	brne	PWM2_SetPWM

	sbrc	F_EnableLF2,EnableLF2
	rjmp	PWM2_FreqLow

	sbrc	F_EnableMF2,EnableMF2
	rjmp	PWM2_FreqMid

PWM2_FreqHigh:
	sts	PWM2_CompML,Zero		; Set ML Compare Value 0

	lds	TmpRegM1,PWM2_CompHM		; Decrement HM Compare Value until 0
	dec	TmpRegM1			;
	cpse	TmpRegM1,FF			;
	sts	PWM2_CompHM,TmpRegM1		;

	rjmp	PWM2_SetPWM

PWM2_FreqMid:
	lds	TmpRegM1,PWM2_CompML		; Decrement ML Compare Value until 0
	dec	TmpRegM1			;
	cpse	TmpRegM1,FF			;
	sts	PWM2_CompML,TmpRegM1		;

	lds	TmpRegM1,PWM2_CompHM		; Increment HM Compare Value until 255
	inc	TmpRegM1			;
	breq	PWM2_SetPWM			;
	sts	PWM2_CompHM,TmpRegM1		;

	rjmp	PWM2_SetPWM

PWM2_FreqLow:
	sts	PWM2_CompHM,FF		; Set HM Compare Value 255

	lds	TmpRegM1,PWM2_CompML		; Increment ML Compare Value until 255
	inc	TmpRegM1			;
	breq	PWM2_SetPWM			;
	sts	PWM2_CompML,TmpRegM1		;

;* ------------------------------------------------------------------------
;*  Set PWM:
;* ------------------------------------------------------------------------
PWM2_SetPWM:
	lds	yh,Ch2_yh
	lds	yl,Ch2_yl

;* ------------------------------------------------------------------------
;*  Set PWM Period:
;* ------------------------------------------------------------------------

	ld	TmpRegM1,y+			; Set Period Register
	ld	TmpRegM2,y+			;
	sts	TCC1_PERBUF,TmpRegM1		;
	sts	TCC1_PERBUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------
;*  Set En_PWM:
;* ------------------------------------------------------------------------

	ld	TmpRegM1,y+			; Set CCB Register
	ld	TmpRegM2,y+			;
	sts	TCC1_CCBBUF,TmpRegM1		;
	sts	TCC1_CCBBUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------
;*  Set Buck Capacitors for next Cycle & PWM Registers:
;* ------------------------------------------------------------------------

	sbrs	F_EnableHFim2,EnableHFim2	; Go to HF Immediately
	rjmp	PWM2

	sts	PWM2_CompML,Zero		; Set ML Compare Value 0
	sts	PWM2_CompHM,Zero		; Set HM Compare Value 0
	rjmp	PWM2_HF

PWM2:
	lds	TmpRegM1,PWM2_Count
	lds	TmpRegM2,PWM2_CompHM
	cp	TmpRegM2,TmpRegM1
	brcs	PWM2_HF

PWM2_MF:
	lds	TmpRegM2,PWM2_CompML
	cp	TmpRegM2,TmpRegM1
	brcc	PWM2_LF

	lds	TmpRegM1,PWM2_FreqCapsOffMF	; Get Buck Timer Caps Pins On and Off
	sts	PWM2_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM2_FreqCapsOnMF	;
	sts	PWM2_CapsOn,TmpRegM1		;

	adiw	yh:yl,2			; Get PWM Compare
	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;
	adiw	yh:yl,2			;

	rjmp	End_SetPWM2

PWM2_LF:
	lds	TmpRegM1,PWM2_FreqCapsOffLF	; Get Buck Timer Caps Pins On and Off
	sts	PWM2_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM2_FreqCapsOnLF	;
	sts	PWM2_CapsOn,TmpRegM1		;

	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;
	adiw	yh:yl,4			;

	rjmp	End_SetPWM2

PWM2_HF:
	lds	TmpRegM1,PWM2_FreqCapsOffHF	; Get Buck Timer Caps Pins On and Off
	sts	PWM2_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM2_FreqCapsOnHF	;
	sts	PWM2_CapsOn,TmpRegM1		;

	adiw	yh:yl,4			; Get PWM Compare
	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;

End_SetPWM2:
	sts	TCC1_CCABUF,TmpRegM1		;
	sts	TCC1_CCABUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------

	lds	TmpRegM1,Ch2_CC		; Set Compare Channels
	sts	TCC1_CTRLB,TmpRegM1		;

	sts	Ch2_yh,yh
	sts	Ch2_yl,yl

	cpi	yl,low(Ch2_PWM_Table+(16*10))
	ldi	yl,high(Ch2_PWM_Table+(16*10))
	cpc	yh,yl
	brcs	PWM2_TableOk

	ldi	yh,high(Ch2_PWM_Table)
	ldi	yl,low(Ch2_PWM_Table)
	sts	Ch2_yh,yh
	sts	Ch2_yl,yl
PWM2_TableOk:

	pop	yl
	pop	yh
	out	CPU_SREG,TmpSRegM

	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerD1_CCA - MidLevel
;*  Purpose   :Ch3 PWM Output Timers
;*  Arguments :-
;*  Uses      :TmpRegM1, TmpRegM2
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerD1_CCA:
	lds	TmpRegM1,PIN_PWM3En_Clr
	sts	PortCLR_PWM3_EN,TmpRegM1

	sbrc	F_PWMLock,PWMLock
	reti

	in	TmpSRegM,CPU_SREG
	push	yh
	push	yl
			
;* ------------------------------------------------------------------------
;*  Set Buck Capacitors:
;* ------------------------------------------------------------------------

	lds	TmpRegM1,PWM3_CapsOff		; Switch Off selected Buck Timer Caps
	sts	PortCLR_Caps3,TmpRegM1		;
	lds	TmpRegM1,PWM3_CapsOn		; Switch On selected Buck Timer Caps
	sts	PortSET_Caps3,TmpRegM1		;

;* ------------------------------------------------------------------------
;*  PWM for Capacitor Switching:
;* ------------------------------------------------------------------------

	lds	yl,PWM3_Count		; Increment PWM_Counter
	inc	yl
	brne	PWM3_CountOk
	inc	yl
PWM3_CountOk:
	sts	PWM3_Count,yl		; Store Counter

PWM3_Freq:
	andi	yl,0x0F
	brne	PWM3_SetPWM

	sbrc	F_EnableLF3,EnableLF3
	rjmp	PWM3_FreqLow

	sbrc	F_EnableMF3,EnableMF3
	rjmp	PWM3_FreqMid

PWM3_FreqHigh:
	sts	PWM3_CompML,Zero		; Set ML Compare Value 0

	lds	TmpRegM1,PWM3_CompHM		; Decrement HM Compare Value until 0
	dec	TmpRegM1			;
	cpse	TmpRegM1,FF			;
	sts	PWM3_CompHM,TmpRegM1		;

	rjmp	PWM3_SetPWM

PWM3_FreqMid:
	lds	TmpRegM1,PWM3_CompML		; Decrement ML Compare Value until 0
	dec	TmpRegM1			;
	cpse	TmpRegM1,FF			;
	sts	PWM3_CompML,TmpRegM1		;

	lds	TmpRegM1,PWM3_CompHM		; Increment HM Compare Value until 255
	inc	TmpRegM1			;
	breq	PWM3_SetPWM			;
	sts	PWM3_CompHM,TmpRegM1		;
	
	rjmp	PWM3_SetPWM

PWM3_FreqLow:
	sts	PWM3_CompHM,FF		; Set HM Compare Value 255

	lds	TmpRegM1,PWM3_CompML		; Increment ML Compare Value until 255
	inc	TmpRegM1			;
	breq	PWM3_SetPWM			;
	sts	PWM3_CompML,TmpRegM1		;

;* ------------------------------------------------------------------------
;*  Set PWM:
;* ------------------------------------------------------------------------
PWM3_SetPWM:
	lds	yh,Ch3_yh
	lds	yl,Ch3_yl

;* ------------------------------------------------------------------------
;*  Set PWM Period:
;* ------------------------------------------------------------------------

	ld	TmpRegM1,y+			; Set Period Register
	ld	TmpRegM2,y+			;
	sts	TCD1_PERBUF,TmpRegM1		;
	sts	TCD1_PERBUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------
;*  Set En_PWM:
;* ------------------------------------------------------------------------

	ld	TmpRegM1,y+			; Set CCB Register
	ld	TmpRegM2,y+			;
	sts	TCD1_CCBBUF,TmpRegM1		;
	sts	TCD1_CCBBUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------
;*  Set Buck Capacitors for next Cycle & PWM Registers:
;* ------------------------------------------------------------------------

	sbrs	F_EnableHFim3,EnableHFim3	; Go to HF Immediately
	rjmp	PWM3

	sts	PWM3_CompML,Zero		; Set ML Compare Value 0
	sts	PWM3_CompHM,Zero		; Set HM Compare Value 0
	rjmp	PWM3_HF

PWM3:
	lds	TmpRegM1,PWM3_Count
	lds	TmpRegM2,PWM3_CompHM
	cp	TmpRegM2,TmpRegM1
	brcs	PWM3_HF

PWM3_MF:
	lds	TmpRegM2,PWM3_CompML
	cp	TmpRegM2,TmpRegM1
	brcc	PWM3_LF

	lds	TmpRegM1,PWM3_FreqCapsOffMF	; Get Buck Timer Caps Pins On and Off
	sts	PWM3_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM3_FreqCapsOnMF	;
	sts	PWM3_CapsOn,TmpRegM1		;

	adiw	yh:yl,2			; Get PWM Compare
	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;
	adiw	yh:yl,2			;

	rjmp	End_SetPWM3

PWM3_LF:
	lds	TmpRegM1,PWM3_FreqCapsOffLF	; Get Buck Timer Caps Pins On and Off
	sts	PWM3_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM3_FreqCapsOnLF	;
	sts	PWM3_CapsOn,TmpRegM1		;

	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;
	adiw	yh:yl,4			;

	rjmp	End_SetPWM3

PWM3_HF:
	lds	TmpRegM1,PWM3_FreqCapsOffHF	; Get Buck Timer Caps Pins On and Off
	sts	PWM3_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM3_FreqCapsOnHF	;
	sts	PWM3_CapsOn,TmpRegM1		;

	adiw	yh:yl,4			;
	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;

End_SetPWM3:
	sts	TCD1_CCABUF,TmpRegM1		;
	sts	TCD1_CCABUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------

	lds	TmpRegM1,Ch3_CC		; Set Compare Channels
	sts	TCD1_CTRLB,TmpRegM1		;

	sts	Ch3_yh,yh
	sts	Ch3_yl,yl

	cpi	yl,low(Ch3_PWM_Table+(16*10))
	ldi	yl,high(Ch3_PWM_Table+(16*10))
	cpc	yh,yl
	brcs	PWM3_TableOk

	ldi	yh,high(Ch3_PWM_Table)
	ldi	yl,low(Ch3_PWM_Table)
	sts	Ch3_yh,yh
	sts	Ch3_yl,yl
PWM3_TableOk:

	pop	yl
	pop	yh
	out	CPU_SREG,TmpSRegM

	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerC0_CCA - MidLevel
;*  Purpose   :Ch4 PWM Output Timers
;*  Arguments :-
;*  Uses      :TmpRegM1, TmpRegM2
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerC0_CCA:
	lds	TmpRegM1,PIN_PWM4En_Clr
	sbrs	F_PCB_V03,PCB_V03
	sts	PortCLR_PWM4_ENa,TmpRegM1
	sbrc	F_PCB_V03,PCB_V03
	sts	PortCLR_PWM4_ENb,TmpRegM1

	sbrc	F_PWMLock,PWMLock
	reti

	in	TmpSRegM,CPU_SREG
	push	yh
	push	yl

;* ------------------------------------------------------------------------
;*  Set Buck Capacitors:
;* ------------------------------------------------------------------------

	lds	TmpRegM1,PWM4_CapsOff		; Switch Off selected Buck Timer Caps
	lds	TmpRegM2,PWM4_CapsOn		; Switch On selected Buck Timer Caps

	sbrc	F_PCB_V03,PCB_V03		;
	rjmp	Ch4_SetCapsb		;
Ch4_SetCapsa:
	sts	PortCLR_Caps4a,TmpRegM1		;
	sts	PortSET_Caps4a,TmpRegM2		;
	rjmp	Ch4_EndSetCaps

Ch4_SetCapsb:
	sts	PortCLR_Caps4b,TmpRegM1		;
	sts	PortSET_Caps4b,TmpRegM2		;
Ch4_EndSetCaps:

;* ------------------------------------------------------------------------
;*  PWM for Capacitor Switching:
;* ------------------------------------------------------------------------

	lds	yl,PWM4_Count		; Increment PWM_Counter
	inc	yl			;
	brne	PWM4_CountOk
	inc	yl
PWM4_CountOk:
	sts	PWM4_Count,yl		; Store Counter

PWM4_Freq:
	andi	yl,0x0F
	brne	PWM4_SetPWM

	sbrc	F_EnableLF4,EnableLF4
	rjmp	PWM4_FreqLow

	sbrc	F_EnableMF4,EnableMF4
	rjmp	PWM4_FreqMid

PWM4_FreqHigh:
	sts	PWM4_CompML,Zero		; Set ML Compare Value 0

	lds	TmpRegM1,PWM4_CompHM		; Decrement HM Compare Value until 0
	dec	TmpRegM1			;
	cpse	TmpRegM1,FF			;
	sts	PWM4_CompHM,TmpRegM1		;

	rjmp	PWM4_SetPWM

PWM4_FreqMid:
	lds	TmpRegM1,PWM4_CompML		; Decrement ML Compare Value until 0
	dec	TmpRegM1			;
	cpse	TmpRegM1,FF			;
	sts	PWM4_CompML,TmpRegM1		;

	lds	TmpRegM1,PWM4_CompHM		; Increment HM Compare Value until 255
	inc	TmpRegM1			;
	breq	PWM4_SetPWM			;
	sts	PWM4_CompHM,TmpRegM1		;

	rjmp	PWM4_SetPWM

PWM4_FreqLow:
	sts	PWM4_CompHM,FF		; Set HM Compare Value 255

	lds	TmpRegM1,PWM4_CompML		; Increment ML Compare Value until 255
	inc	TmpRegM1			;
	breq	PWM4_SetPWM			;
	sts	PWM4_CompML,TmpRegM1		;

;* ------------------------------------------------------------------------
;*  Set PWM:
;* ------------------------------------------------------------------------
PWM4_SetPWM:
	lds	yh,Ch4_yh
	lds	yl,Ch4_yl

;* ------------------------------------------------------------------------
;*  Set PWM Period:
;* ------------------------------------------------------------------------

	ld	TmpRegM1,y+			; Set Period Register
	ld	TmpRegM2,y+			;
	sts	TCC0_PERBUF,TmpRegM1		;
	sts	TCC0_PERBUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------
;*  Set En_PWM:
;* ------------------------------------------------------------------------

	ld	TmpRegM1,y+			; Set CCB Register
	ld	TmpRegM2,y+			;
	sts	TCC0_CCBBUF,TmpRegM1		;
	sts	TCC0_CCBBUF+1,TmpRegM2		;
	
;* ------------------------------------------------------------------------
;*  Set Buck Capacitors for next Cycle & PWM Registers:
;* ------------------------------------------------------------------------

	sbrs	F_EnableHFim4,EnableHFim4	; Go to HF Immediately
	rjmp	PWM4

	sts	PWM4_CompML,Zero		; Set ML Compare Value 0
	sts	PWM4_CompHM,Zero		; Set HM Compare Value 0
	rjmp	PWM4_HF

PWM4:
	lds	TmpRegM1,PWM4_Count
	lds	TmpRegM2,PWM4_CompHM
	cp	TmpRegM2,TmpRegM1
	brcs	PWM4_HF

PWM4_MF:
	lds	TmpRegM2,PWM4_CompML
	cp	TmpRegM2,TmpRegM1
	brcc	PWM4_LF

	lds	TmpRegM1,PWM4_FreqCapsOffMF	; Get Buck Timer Caps Pins On and Off
	sts	PWM4_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM4_FreqCapsOnMF	;
	sts	PWM4_CapsOn,TmpRegM1		;

	adiw	yh:yl,2			; Get PWM Compare
	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;
	adiw	yh:yl,2			;

	rjmp	End_SetPWM4

PWM4_LF:
	lds	TmpRegM1,PWM4_FreqCapsOffLF	; Get Buck Timer Caps Pins On and Off
	sts	PWM4_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM4_FreqCapsOnLF	;
	sts	PWM4_CapsOn,TmpRegM1		;

	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;
	adiw	yh:yl,4			;

	rjmp	End_SetPWM4

PWM4_HF:
	lds	TmpRegM1,PWM4_FreqCapsOffHF	; Get Buck Timer Caps Pins On and Off
	sts	PWM4_CapsOff,TmpRegM1		; Set Buck Timer Caps for next Cycle
	lds	TmpRegM1,PWM4_FreqCapsOnHF	;
	sts	PWM4_CapsOn,TmpRegM1		;

	adiw	yh:yl,4			; Get PWM Compare
	ld	TmpRegM1,y+			;
	ld	TmpRegM2,y+			;

End_SetPWM4:
	sts	TCC0_CCABUF,TmpRegM1		;
	sts	TCC0_CCABUF+1,TmpRegM2		;

;* ------------------------------------------------------------------------

	lds	TmpRegM1,Ch4_CC		; Set Compare Channels
	sts	TCC0_CTRLB,TmpRegM1		;

	sts	Ch4_yh,yh
	sts	Ch4_yl,yl

	cpi	yl,low(Ch4_PWM_Table+(16*10))
	ldi	yl,high(Ch4_PWM_Table+(16*10))
	cpc	yh,yl
	brcs	PWM4_TableOk

	ldi	yh,high(Ch4_PWM_Table)
	ldi	yl,low(Ch4_PWM_Table)
	sts	Ch4_yh,yh
	sts	Ch4_yl,yl
PWM4_TableOk:

	pop	yl
	pop	yh
	out	CPU_SREG,TmpSRegM

	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerD0_CCB - HighLevel
;*  Purpose   :Enable Current Driver for Ch1
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerD0_CCB:
	lds	TmpRegH,PIN_PWM1En_Set
	sts	PortSET_PWM1_EN,TmpRegH
	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerC1_CCB - HighLevel
;*  Purpose   :Enable Current Driver for Ch2
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerC1_CCB:
	lds	TmpRegH,PIN_PWM2En_Set
	sbrs	F_PCB_V03,PCB_V03
	sts	PortSET_PWM2_ENa,TmpRegH
	sbrc	F_PCB_V03,PCB_V03
	sts	PortSET_PWM2_ENb,TmpRegH

	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerD1_CCB - HighLevel
;*  Purpose   :Enable Current Driver for Ch3
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerD1_CCB:
	lds	TmpRegH,PIN_PWM3En_Set
	sts	PortSET_PWM3_EN,TmpRegH
	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerC0_CCB - HighLevel
;*  Purpose   :Enable Current Driver for Ch4
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

TimerC0_CCB:
	lds	TmpRegH,PIN_PWM4En_Set
	sbrs	F_PCB_V03,PCB_V03
	sts	PortSET_PWM4_ENa,TmpRegH
	sbrc	F_PCB_V03,PCB_V03
	sts	PortSET_PWM4_ENb,TmpRegH

	reti

;* ------------------------------------------------------------------------
;*  Function  :No_Int
;*  Purpose   :Do nothing interrupt
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

No_Int:	
	reti

;* ------------------------------------------------------------------------
;*  END OF PROGRAM
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  Lookup Tables:
;* ------------------------------------------------------------------------

BuckCapPinsa:	; MoodspotIII <21010603, Pins On HF, MF, LF, Pins Off HF, MF, LF
	.db	0,(1<<Pin_FRQ1_0a),(1<<Pin_FRQ1_1a)|(1<<Pin_FRQ1_0a),(1<<Pin_FRQ1_1a)|(1<<Pin_FRQ1_0a),(1<<Pin_FRQ1_1a),0
	.db	0,(1<<Pin_FRQ2_0),(1<<Pin_FRQ2_1)|(1<<Pin_FRQ2_0),(1<<Pin_FRQ2_1)|(1<<Pin_FRQ2_0),(1<<Pin_FRQ2_1),0
	.db	0,(1<<Pin_FRQ3_0),(1<<Pin_FRQ3_1)|(1<<Pin_FRQ3_0),(1<<Pin_FRQ3_1)|(1<<Pin_FRQ3_0),(1<<Pin_FRQ3_1),0
	.db	0,(1<<Pin_FRQ4_0a),(1<<Pin_FRQ4_1a)|(1<<Pin_FRQ4_0a),(1<<Pin_FRQ4_1a)|(1<<Pin_FRQ4_0a),(1<<Pin_FRQ4_1a),0

BuckCapPinsb:	; MoodspotIII >=21010603, Pins On HF, MF, LF, Pins Off HF, MF, LF
	.db	0,(1<<Pin_FRQ1_0b),(1<<Pin_FRQ1_1b)|(1<<Pin_FRQ1_0b),(1<<Pin_FRQ1_1b)|(1<<Pin_FRQ1_0b),(1<<Pin_FRQ1_1b),0
	.db	0,(1<<Pin_FRQ2_0),(1<<Pin_FRQ2_1)|(1<<Pin_FRQ2_0),(1<<Pin_FRQ2_1)|(1<<Pin_FRQ2_0),(1<<Pin_FRQ2_1),0
	.db	0,(1<<Pin_FRQ3_0),(1<<Pin_FRQ3_1)|(1<<Pin_FRQ3_0),(1<<Pin_FRQ3_1)|(1<<Pin_FRQ3_0),(1<<Pin_FRQ3_1),0
	.db	0,(1<<Pin_FRQ4_0b),(1<<Pin_FRQ4_1b)|(1<<Pin_FRQ4_0b),(1<<Pin_FRQ4_1b)|(1<<Pin_FRQ4_0b),(1<<Pin_FRQ4_1b),0

DimCurve:
	.db	0,	0,	0,	8,	0,	24,	0,	53,	0,	92,	0,	137,	0,	188,	0,	245,	1,	51,	1,	118,	1,	189,	2,	7,	2,	86,	2,	168,	2,	254,	3,	87
	.db	3,	180,	4,	19,	4,	118,	4,	220,	5,	68,	5,	175,	6,	29,	6,	142,	7,	1,	7,	119,	7,	239,	8,	106,	8,	230,	9,	102,	9,	231,	10,	107
	.db	10,	241,	11,	122,	12,	4,	12,	145,	13,	31,	13,	176,	14,	67,	14,	215,	15,	110,	16,	7,	16,	161,	17,	61,	17,	220,	18,	124,	19,	30,	19,	194
	.db	20,	103,	21,	15,	21,	184,	22,	99,	23,	15,	23,	189,	24,	109,	25,	31,	25,	210,	26,	135,	27,	61,	27,	246,	28,	175,	29,	107,	30,	39,	30,	230
	.db	31,	166,	32,	103,	33,	42,	33,	239,	34,	181,	35,	124,	36,	69,	37,	16,	37,	220,	38,	169,	39,	120,	40,	72,	41,	25,	41,	236,	42,	193,	43,	150
	.db	44,	110,	45,	70,	46,	32,	46,	251,	47,	216,	48,	182,	49,	149,	50,	117,	51,	87,	52,	58,	53,	31,	54,	4,	54,	235,	55,	212,	56,	189,	57,	168
	.db	58,	148,	59,	129,	60,	112,	61,	95,	62,	80,	63,	67,	64,	54,	65,	43,	66,	32,	67,	24,	68,	16,	69,	9,	70,	4,	70,	255,	71,	252,	72,	250
	.db	73,	250,	74,	250,	75,	252,	76,	254,	78,	2,	79,	7,	80,	13,	81,	20,	82,	29,	83,	38,	84,	49,	85,	60,	86,	73,	87,	87,	88,	102,	89,	118
	.db	90,	135,	91,	153,	92,	172,	93,	193,	94,	214,	95,	236,	97,	4,	98,	28,	99,	54,	100,	81,	101,	108,	102,	137,	103,	167,	104,	198,	105,	229,	107,	6
	.db	108,	40,	109,	75,	110,	111,	111,	148,	112,	185,	113,	224,	115,	8,	116,	49,	117,	91,	118,	134,	119,	178,	120,	223,	122,	12,	123,	59,	124,	107,	125,	156
	.db	126,	205,	128,	0,	129,	52,	130,	104,	131,	158,	132,	212,	134,	12,	135,	68,	136,	125,	137,	183,	138,	243,	140,	47,	141,	108,	142,	170,	143,	233,	145,	40
	.db	146,	105,	147,	171,	148,	237,	150,	49,	151,	117,	152,	187,	154,	1,	155,	72,	156,	144,	157,	217,	159,	35,	160,	109,	161,	185,	163,	5,	164,	83,	165,	161
	.db	166,	240,	168,	64,	169,	145,	170,	227,	172,	53,	173,	137,	174,	221,	176,	51,	177,	137,	178,	224,	180,	55,	181,	144,	182,	234,	184,	68,	185,	159,	186,	251
	.db	188,	88,	189,	182,	191,	21,	192,	116,	193,	212,	195,	53,	196,	151,	197,	250,	199,	94,	200,	194,	202,	39,	203,	142,	204,	244,	206,	92,	207,	197,	209,	46
	.db	210,	152,	212,	3,	213,	111,	214,	220,	216,	73,	217,	183,	219,	38,	220,	150,	222,	7,	223,	120,	224,	234,	226,	94,	227,	209,	229,	70,	230,	187,	232,	50
	.db	233,	169,	235,	32,	236,	153,	238,	18,	239,	140,	241,	7,	242,	131,	243,	255,	245,	124,	246,	250,	248,	121,	249,	249,	251,	121,	252,	250,	254,	124,	255,	255
	.db	255,	255																														

Temp_Table:					; MoodspotIII, Rtop= 27k																
	.db	255,	255,	255,	255,	242,	226,	213,	203,	195,	188,	182,	176,	171,	167,	163,	159
	.db	156,	153,	150,	147,	145,	142,	140,	138,	136,	134,	132,	130,	128,	127,	125,	124
	.db	122,	121,	120,	118,	117,	116,	115,	114,	113,	112,	111,	110,	109,	108,	107,	106
	.db	105,	104,	103,	103,	102,	101,	100,	100,	99,	98,	97,	97,	96,	95,	95,	94
	.db	94,	93,	92,	92,	91,	91,	90,	89,	89,	88,	88,	87,	87,	86,	86,	85
	.db	85,	84,	84,	84,	83,	83,	82,	82,	81,	81,	81,	80,	80,	79,	79,	79
	.db	78,	78,	77,	77,	77,	76,	76,	76,	75,	75,	75,	74,	74,	74,	73,	73
	.db	73,	72,	72,	72,	71,	71,	71,	70,	70,	70,	70,	69,	69,	69,	68,	68
	.db	68,	68,	67,	67,	67,	67,	66,	66,	66,	65,	65,	65,	65,	64,	64,	64
	.db	64,	63,	63,	63,	63,	63,	62,	62,	62,	62,	61,	61,	61,	61,	61,	60
	.db	60,	60,	60,	59,	59,	59,	59,	59,	58,	58,	58,	58,	58,	57,	57,	57
	.db	57,	57,	56,	56,	56,	56,	56,	56,	55,	55,	55,	55,	55,	54,	54,	54
	.db	54,	54,	54,	53,	53,	53,	53,	53,	53,	52,	52,	52,	52,	52,	52,	51
	.db	51,	51,	51,	51,	51,	50,	50,	50,	50,	50,	50,	49,	49,	49,	49,	49
	.db	49,	49,	48,	48,	48,	48,	48,	48,	48,	47,	47,	47,	47,	47,	47,	47
	.db	46,	46,	46,	46,	46,	46,	46,	45,	45,	45,	45,	45,	45,	45,	45,	44
	.db	44,	44,	44,	44,	44,	44,	43,	43,	43,	43,	43,	43,	43,	43,	42,	42
	.db	42,	42,	42,	42,	42,	42,	42,	41,	41,	41,	41,	41,	41,	41,	41,	40
	.db	40,	40,	40,	40,	40,	40,	40,	40,	39,	39,	39,	39,	39,	39,	39,	39
	.db	39,	38,	38,	38,	38,	38,	38,	38,	38,	38,	37,	37,	37,	37,	37,	37
	.db	37,	37,	37,	37,	36,	36,	36,	36,	36,	36,	36,	36,	36,	36,	35,	35
	.db	35,	35,	35,	35,	35,	35,	35,	35,	34,	34,	34,	34,	34,	34,	34,	34
	.db	34,	34,	33,	33,	33,	33,	33,	33,	33,	33,	33,	33,	33,	32,	32,	32
	.db	32,	32,	32,	32,	32,	32,	32,	32,	31,	31,	31,	31,	31,	31,	31,	31
	.db	31,	31,	31,	31,	30,	30,	30,	30,	30,	30,	30,	30,	30,	30,	30,	29
	.db	29,	29,	29,	29,	29,	29,	29,	29,	29,	29,	29,	29,	28,	28,	28,	28
	.db	28,	28,	28,	28,	28,	28,	28,	28,	27,	27,	27,	27,	27,	27,	27,	27
	.db	27,	27,	27,	27,	27,	26,	26,	26,	26,	26,	26,	26,	26,	26,	26,	26
	.db	26,	26,	25,	25,	25,	25,	25,	25,	25,	25,	25,	25,	25,	25,	25,	24
	.db	24,	24,	24,	24,	24,	24,	24,	24,	24,	24,	24,	24,	24,	23,	23,	23
	.db	23,	23,	23,	23,	23,	23,	23,	23,	23,	23,	23,	22,	22,	22,	22,	22
	.db	22,	22,	22,	22,	22,	22,	22,	22,	22,	21,	21,	21,	21,	21,	21,	0


ADCTempTable:				; MoodspotIII, Rtop= 27k												
	.db	93,	16		;	55
	.db	90,	96		;	56
	.db	87,	192		;	57
	.db	85,	48		;	58
	.db	82,	192		;	59
	.db	80,	96		;	60
	.db	78,	16		;	61
	.db	75,	208		;	62
	.db	73,	176		;	63
	.db	71,	144		;	64
	.db	69,	144		;	65
	.db	67,	160		;	66
	.db	65,	176		;	67
	.db	63,	224		;	68
	.db	62,	16		;	69
	.db	60,	80		;	70
	.db	58,	176		;	71
	.db	57,	16		;	72
	.db	55,	128		;	73
	.db	53,	240		;	74
	.db	52,	128		;	75
	.db	51,	16		;	76
	.db	49,	176		;	77
	.db	48,	80		;	78
	.db	47,	0		;	79
	.db	45,	192		;	80
	.db	44,	144		;	81
	.db	43,	96		;	82
	.db	42,	48		;	83
	.db	41,	32		;	84
	.db	40,	0		;	85
	.db	39,	0		;	86
	.db	37,	240		;	87
	.db	37,	0		;	88
	.db	36,	0		;	89
	.db	35,	32		;	90
	.db	34,	48		;	91
	.db	33,	80		;	92
	.db	32,	128		;	93
	.db	31,	176		;	94
	.db	30,	224		;	95
	.db	30,	32		;	96
	.db	29,	96		;	97
	.db	28,	160		;	98
	.db	27,	240		;	99
	.db	27,	64		;	100
	.db	26,	144		;	101
	.db	25,	240		;	102
	.db	25,	80		;	103
	.db	24,	176		;	104
	.db	24,	16		;	105
	.db	23,	128		;	106
	.db	22,	240		;	107
	.db	22,	96		;	108
	.db	21,	224		;	109
	.db	21,	96		;	110
	.db	20,	224		;	111
	.db	20,	96		;	112
	.db	19,	224		;	113
	.db	19,	112		;	114
	.db	19,	0		;	115
	.db	18,	144		;	116
	.db	18,	32		;	117
	.db	17,	192		;	118
	.db	17,	80		;	119
	.db	16,	240		;	120

LFMFHF_Table:	; MoodspotIII, 150uH, 27k, 220pF/220pF/680pF, 0E27; Start at DAC=50			
	.db	172,	218
	.db	171,	218
	.db	170,	218
	.db	169,	218
	.db	168,	218
	.db	167,	218
	.db	166,	218
	.db	165,	218
	.db	164,	218
	.db	164,	218
	.db	163,	218
	.db	162,	218
	.db	161,	218
	.db	161,	218
	.db	160,	218
	.db	160,	218
	.db	160,	218
	.db	162,	218
	.db	164,	218
	.db	165,	218
	.db	167,	218
	.db	169,	218
	.db	170,	218
	.db	171,	218
	.db	173,	218
	.db	174,	218
	.db	175,	218
	.db	177,	218
	.db	178,	218
	.db	179,	218
	.db	180,	218
	.db	181,	218
	.db	182,	218
	.db	183,	218
	.db	185,	218
	.db	185,	218
	.db	186,	218
	.db	187,	218
	.db	188,	218
	.db	189,	218
	.db	190,	218
	.db	191,	218
	.db	192,	218
	.db	193,	218
	.db	193,	218
	.db	194,	218
	.db	195,	218
	.db	196,	218
	.db	196,	218
	.db	197,	218
	.db	198,	218
	.db	198,	218
	.db	199,	218
	.db	200,	218
	.db	200,	218
	.db	201,	218
	.db	201,	218
	.db	202,	218
	.db	203,	218
	.db	203,	218
	.db	204,	218
	.db	204,	218
	.db	205,	218
	.db	205,	218
	.db	206,	218
	.db	206,	218
	.db	207,	218
	.db	207,	218
	.db	208,	218
	.db	208,	218
	.db	209,	218
	.db	209,	218
	.db	209,	218
	.db	210,	218
	.db	210,	218
	.db	211,	218
	.db	211,	218
	.db	211,	218
	.db	212,	218
	.db	212,	218
	.db	213,	218
	.db	213,	218
	.db	213,	218
	.db	214,	218
	.db	214,	218
	.db	214,	218
	.db	215,	218
	.db	215,	218
	.db	215,	218
	.db	216,	218
	.db	216,	218
	.db	216,	218
	.db	217,	218
	.db	217,	218
	.db	217,	218
	.db	218,	218
	.db	218,	218
	.db	218,	218
	.db	218,	218
	.db	219,	218
	.db	219,	218
	.db	219,	218
	.db	219,	218
	.db	220,	218
	.db	220,	218
	.db	220,	218
	.db	220,	218
	.db	221,	218
	.db	221,	218
	.db	221,	218
	.db	221,	218
	.db	222,	218
	.db	222,	218
	.db	222,	218
	.db	222,	218
	.db	223,	218
	.db	223,	218
	.db	223,	218
	.db	223,	218
	.db	223,	218
	.db	224,	218
	.db	224,	218
	.db	224,	218
	.db	224,	218
	.db	224,	218
	.db	225,	218
	.db	225,	218
	.db	225,	218
	.db	225,	218
	.db	225,	218
	.db	226,	218
	.db	226,	218
	.db	226,	218
	.db	226,	218
	.db	226,	218
	.db	226,	218
	.db	227,	218
	.db	227,	218
	.db	227,	218
	.db	227,	218
	.db	227,	218
	.db	227,	218
	.db	228,	218
	.db	228,	218
	.db	228,	218
	.db	228,	218
	.db	228,	218
	.db	228,	218
	.db	229,	218
	.db	229,	218
	.db	229,	218
	.db	229,	218
	.db	229,	218
	.db	229,	218
	.db	229,	218
	.db	230,	218
	.db	230,	218
	.db	230,	218
	.db	230,	218
	.db	230,	218
	.db	230,	218
	.db	230,	218
	.db	230,	218
	.db	231,	218
	.db	231,	218
	.db	231,	218
	.db	231,	218
	.db	231,	218
	.db	231,	218
	.db	231,	218
	.db	231,	218
	.db	232,	218
	.db	232,	218
	.db	232,	218
	.db	232,	218
	.db	232,	218
	.db	232,	218
	.db	232,	218
	.db	232,	218
	.db	232,	218
	.db	233,	218
	.db	233,	218
	.db	233,	218
	.db	233,	218
	.db	233,	218
	.db	233,	218
	.db	233,	218
	.db	233,	218
	.db	233,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	234,	218
	.db	235,	218
	.db	235,	218
	.db	235,	218
	.db	235,	218
	.db	235,	218
	.db	235,	218
	.db	235,	218

CFHF_Table:		; MoodspotIII, 150uH, 27k, 220pF															
	.db	0,	0,	0,	0,	0,	0,	0,	1,	2,	3,	4,	5,	6,	7,	8,	9
	.db	10,	11,	12,	13,	14,	15,	16,	17,	18,	19,	20,	21,	22,	23,	24,	25
	.db	26,	27,	28,	29,	30,	31,	32,	33,	34,	35,	36,	38,	39,	40,	41,	42
	.db	43,	44,	45,	46,	47,	48,	49,	50,	51,	52,	53,	54,	55,	56,	57,	58
	.db	59,	60,	61,	62,	63,	64,	65,	66,	67,	68,	69,	70,	71,	72,	73,	74
	.db	75,	76,	78,	79,	80,	81,	82,	83,	84,	85,	86,	87,	88,	89,	90,	91
	.db	92,	93,	94,	95,	96,	97,	98,	99,	100,	101,	102,	103,	104,	105,	106,	107
	.db	108,	109,	110,	111,	112,	113,	114,	115,	116,	118,	119,	120,	121,	122,	123,	124
	.db	125,	126,	127,	128,	129,	130,	131,	132,	133,	134,	135,	136,	137,	138,	139,	140
	.db	141,	142,	143,	144,	145,	146,	147,	148,	149,	150,	151,	152,	153,	154,	155,	157
	.db	158,	159,	160,	161,	162,	163,	164,	165,	166,	167,	168,	169,	170,	171,	172,	173
	.db	174,	175,	176,	177,	178,	179,	180,	181,	182,	183,	184,	185,	186,	187,	188,	189
	.db	190,	191,	192,	193,	194,	195,	197,	198,	199,	200,	201,	202,	203,	204,	205,	206
	.db	207,	208,	209,	210,	211,	212,	213,	214,	215,	216,	217,	218,	219,	220,	221,	222
	.db	223,	224,	225,	226,	227,	228,	229,	230,	231,	232,	233,	234,	235,	237,	238,	239
	.db	240,	241,	242,	243,	244,	245,	246,	247,	248,	249,	250,	251,	252,	253,	254,	255

CFMF_Table:		; MoodspotIII, 150uH, 27k, 220pF+220pF																
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	1,	2
	.db	3,	4,	5,	6,	8,	9,	10,	11,	12,	13,	14,	15,	16,	17,	18,	19
	.db	20,	21,	22,	23,	24,	25,	26,	28,	29,	30,	31,	32,	33,	34,	35,	36
	.db	37,	38,	39,	40,	41,	42,	43,	44,	45,	46,	48,	49,	50,	51,	52,	53
	.db	54,	55,	56,	57,	58,	59,	60,	61,	62,	63,	64,	65,	66,	68,	69,	70
	.db	71,	72,	73,	74,	75,	76,	77,	78,	79,	80,	81,	82,	83,	84,	85,	86
	.db	88,	89,	90,	91,	92,	93,	94,	95,	96,	97,	98,	99,	100,	101,	102,	103
	.db	104,	105,	106,	108,	109,	110,	111,	112,	113,	114,	115,	116,	117,	118,	119,	120
	.db	121,	122,	123,	124,	125,	126,	128,	129,	130,	131,	132,	133,	134,	135,	136,	137
	.db	138,	139,	140,	141,	142,	143,	144,	145,	147,	148,	149,	150,	151,	152,	153,	154
	.db	155,	156,	157,	158,	159,	160,	161,	162,	163,	164,	165,	167,	168,	169,	170,	171
	.db	172,	173,	174,	175,	176,	177,	178,	179,	180,	181,	182,	183,	184,	185,	187,	188
	.db	189,	190,	191,	192,	193,	194,	195,	196,	197,	198,	199,	200,	201,	202,	203,	204
	.db	205,	207,	208,	209,	210,	211,	212,	213,	214,	215,	216,	217,	218,	219,	220,	221
	.db	222,	223,	224,	225,	227,	228,	229,	230,	231,	232,	233,	234,	235,	236,	237,	238
	.db	239,	240,	241,	242,	243,	244,	245,	247,	248,	249,	250,	251,	252,	253,	254,	255

CFLF_Table:		; MoodspotIII, 150uH, 27k, 220pF+220pF+680pF																
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	1,	3,	4,	5,	6,	7,	8,	9,	11,	12,	13,	14,	15,	16
	.db	18,	19,	20,	21,	22,	23,	24,	26,	27,	28,	29,	30,	31,	32,	34,	35
	.db	36,	37,	38,	39,	40,	42,	43,	44,	45,	46,	47,	48,	50,	51,	52,	53
	.db	54,	55,	56,	58,	59,	60,	61,	62,	63,	65,	66,	67,	68,	69,	70,	71
	.db	73,	74,	75,	76,	77,	78,	79,	81,	82,	83,	84,	85,	86,	87,	89,	90
	.db	91,	92,	93,	94,	95,	97,	98,	99,	100,	101,	102,	104,	105,	106,	107,	108
	.db	109,	110,	112,	113,	114,	115,	116,	117,	118,	120,	121,	122,	123,	124,	125,	126
	.db	128,	129,	130,	131,	132,	133,	134,	136,	137,	138,	139,	140,	141,	142,	144,	145
	.db	146,	147,	148,	149,	151,	152,	153,	154,	155,	156,	157,	159,	160,	161,	162,	163
	.db	164,	165,	167,	168,	169,	170,	171,	172,	173,	175,	176,	177,	178,	179,	180,	181
	.db	183,	184,	185,	186,	187,	188,	189,	191,	192,	193,	194,	195,	196,	198,	199,	200
	.db	201,	202,	203,	204,	206,	207,	208,	209,	210,	211,	212,	214,	215,	216,	217,	218
	.db	219,	220,	222,	223,	224,	225,	226,	227,	228,	230,	231,	232,	233,	234,	235,	237
	.db	238,	239,	240,	241,	242,	243,	245,	246,	247,	248,	249,	250,	251,	253,	254,	255

Random_Table:
	.db	0xdd, 0xcf, 0x29, 0xe0, 0xc3, 0x33, 0xf5, 0xb0, 0x49, 0xef, 0xcf, 0x9f, 0xd1, 0x41, 0xe8, 0x4d 
	.db	0x94, 0xb0, 0x25, 0x04, 0x70, 0x92, 0xa4, 0xe0, 0xb8, 0x8a, 0xb6, 0x54, 0xfd, 0x84, 0x8f, 0x6d 
	.db	0xb9, 0xf6, 0x9e, 0x38, 0x6d, 0xa8, 0x47, 0xee, 0x87, 0xa1, 0x1a, 0x20, 0x97, 0x28, 0x2f, 0x83 
	.db	0x72, 0x41, 0xdf, 0xb5, 0xe1, 0xde, 0x46, 0xb6, 0x53, 0x1f, 0xce, 0x14, 0x74, 0xaa, 0x68, 0x45 
	.db	0xc1, 0xe1, 0x49, 0x00, 0x61, 0x77, 0xc5, 0x26, 0xe3, 0x37, 0xc6, 0x47, 0x58, 0xe5, 0xcb, 0x38 
	.db	0xe9, 0xda, 0x28, 0xc4, 0x87, 0x24, 0x1c, 0x7c, 0x9e, 0x49, 0xc7, 0xf6, 0xd9, 0x88, 0xbe, 0x44 

Efficiency_Table:																																		
	.db	0,	2,	3,	5,	6,	7,	8,	9,	10,	11,	12,	13,	14,	15,	16,	17
	.db	18,	19,	20,	21,	22,	23,	24,	25,	26,	27,	28,	29,	30,	31,	32,	33
	.db	34,	35,	36,	37,	38,	39,	40,	41,	42,	43,	44,	45,	46,	47,	48,	49
	.db	50,	51,	52,	53,	54,	55,	56,	57,	58,	59,	60,	61,	62,	63,	64,	65
	.db	66,	67,	68,	69,	70,	71,	72,	73,	74,	75,	76,	77,	78,	79,	80,	81
	.db	82,	83,	84,	85,	86,	87,	88,	89,	90,	91,	92,	93,	94,	95,	96,	97
	.db	98,	99,	100,	101,	102,	103,	104,	105,	106,	107,	108,	109,	110,	111,	112,	113
	.db	114,	115,	116,	117,	118,	119,	120,	121,	122,	123,	124,	125,	126,	127,	128,	129
	.db	130,	131,	132,	133,	134,	135,	136,	137,	138,	139,	140,	141,	142,	143,	144,	145
	.db	146,	147,	148,	149,	150,	151,	152,	153,	154,	155,	156,	157,	158,	159,	160,	161
	.db	162,	163,	164,	165,	166,	167,	168,	169,	170,	171,	172,	173,	174,	175,	176,	177
	.db	178,	179,	180,	181,	182,	183,	184,	185,	186,	187,	188,	189,	190,	191,	192,	193
	.db	194,	195,	196,	197,	198,	199,	200,	201,	202,	203,	204,	205,	206,	207,	208,	209
	.db	210,	211,	212,	213,	214,	215,	216,	217,	218,	219,	220,	221,	222,	223,	224,	225
	.db	226,	227,	228,	229,	230,	231,	232,	233,	234,	235,	236,	237,	238,	239,	240,	241
	.db	242,	243,	244,	245,	246,	247,	248,	249,	250,	251,	252,	253,	254,	255,	255,	255
	.db	255

;* ------------------------------------------------------------------------

#ifdef WRGBtable_V0_1_0		; World Forum Den Haag versie 25W

EmitterTable:
	.db	0,1,0,high(550),low(550),78,25,255		; Type, EmitterRev, TableRev, MaxCurrentTW, MaxTemp, MaxPower, TWsensitivity
	.db	184,255,102,255			; RGBW Sensitivity, Ch1,2,3,4
	.db	53,47,60,71				; Risetime (ns) Ch1,2,3,4 @I= 50mA
	.db	high(50),low(50),high(75),low(75)		; TestMode Level Ch1, Ch2
	.db	high(1500),low(1500),high(125),low(125)	; TestMode Level Ch3, Ch4
	.db	14,11,11,31				; Typical Minimum Forward Voltage Ch1, Ch2, Ch3, Ch4 @100mA
	.db	17,12,12,38				; Typical Maximum Forward Voltage Ch1, Ch2, Ch3, Ch4 @Imax (590mA)
	.db	122,170				; 3000K Point, 4000K Point

	.db	146,198				; Ch1/Red Temp. Corr. = Vf*RTjc*2^4, ((White@120C/Red@120C)-1)/Trisemax*2^14
	.db	0,36				; Ch2/Green Temp. Corr. = Vf*RTjc*2^4, ((White@120C/Green@120C)-1)/Trisemax*2^14
	.db	0,27				; Ch3/Blue Temp. Corr. = Vf*RTjc*2^4, -((White@120C/Blue@120C)-1)/Trisemax*2^14 (bit0= negative)

	.db	high(789),low(789)			; MaxCurrentRGBW

	.db	high(1400),low(1400)			; Color Table start (K)
	.db	high(6500),low(6500)			; Color Table end (K)

	.db	0,0,0,0,0,0,0,0			; 18 of total 64 Bytes Reserved
	.db	0,0,0,0,0,0,0,0			;
	.db	0,0				;

RedTable:																	
	.db	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180
	.db	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180
	.db	180,	178,	176,	174,	171,	169,	167,	165,	162,	160,	158,	156,	153,	151,	149,	147
	.db	144,	139,	134,	130,	125,	120,	115,	110,	105,	100,	95,	90,	85,	80,	75,	70
	.db	65,	63,	62,	60,	58,	56,	55,	53,	51,	50,	48,	46,	44,	43,	41,	39
	.db	37,	36,	35,	33,	32,	30,	29,	28,	26,	25,	23,	22,	21,	19,	18,	16
	.db	15,	14,	13,	12,	11,	10,	9,	8,	8,	7,	6,	5,	4,	3,	2,	1
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
																	
GreenTable:																	
	.db	56,	57,	57,	57,	57,	58,	58,	58,	59,	59,	59,	59,	60,	60,	60,	60
	.db	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61
	.db	61,	60,	59,	58,	58,	57,	56,	55,	55,	54,	53,	52,	52,	51,	50,	49
	.db	49,	47,	45,	43,	41,	39,	37,	35,	33,	32,	30,	28,	26,	24,	22,	20
	.db	18,	19,	19,	19,	20,	20,	20,	20,	21,	21,	21,	21,	22,	22,	22,	22
	.db	23,	23,	24,	24,	25,	26,	26,	27,	27,	28,	28,	29,	30,	30,	31,	31
	.db	32,	33,	34,	35,	36,	37,	38,	39,	41,	42,	43,	44,	45,	46,	47,	48
	.db	49,	51,	53,	55,	57,	59,	60,	62,	64,	66,	68,	70,	72,	73,	75,	77
	.db	79,	81,	83,	84,	86,	88,	90,	92,	94,	95,	97,	99,	101,	103,	104,	106
	.db	108,	110,	112,	113,	115,	117,	118,	120,	122,	123,	125,	127,	129,	130,	132,	134
	.db	135,	137,	138,	139,	141,	142,	144,	145,	146,	148,	149,	150,	152,	153,	155,	156
	.db	157,	158,	160,	161,	162,	163,	164,	165,	166,	167,	168,	169,	171,	172,	173,	174
	.db	175,	176,	177,	178,	179,	181,	182,	183,	184,	185,	186,	187,	188,	189,	190,	192
	.db	193,	194,	195,	196,	197,	198,	199,	200,	201,	202,	203,	204,	205,	206,	207,	208
	.db	209,	209,	210,	211,	212,	213,	214,	215,	216,	217,	218,	218,	219,	220,	221,	222
	.db	223,	224,	225,	226,	227,	228,	229,	230,	231,	232,	233,	234,	236,	237,	238,	239
																	
BlueTable:																	
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	1,	1,	1,	1,	1,	1,	1,	2,	2,	2,	2,	2
	.db	2,	3,	3,	3,	4,	4,	5,	5,	5,	6,	6,	6,	7,	7,	8,	8
	.db	8,	9,	9,	10,	10,	11,	11,	12,	12,	13,	13,	14,	14,	15,	15,	16
	.db	16,	17,	18,	19,	20,	20,	21,	22,	23,	24,	24,	25,	26,	27,	28,	28
	.db	29,	30,	31,	32,	33,	34,	35,	36,	37,	38,	39,	40,	41,	42,	43,	44
	.db	45,	46,	47,	47,	48,	49,	50,	51,	51,	52,	53,	54,	55,	55,	56,	57
	.db	58,	59,	60,	61,	62,	63,	64,	65,	66,	67,	68,	69,	70,	71,	72,	73
	.db	74,	75,	76,	77,	78,	79,	80,	82,	83,	84,	85,	86,	87,	88,	90,	91
	.db	92,	93,	94,	95,	95,	96,	97,	98,	99,	100,	101,	102,	103,	103,	104,	105
	.db	106,	107,	108,	109,	110,	111,	112,	113,	114,	115,	116,	117,	119,	120,	121,	122
	.db	123,	124,	125,	126,	127,	127,	128,	129,	130,	131,	132,	133,	134,	135,	136,	137
	.db	138,	139,	141,	142,	143,	144,	146,	147,	148,	149,	150,	152,	153,	154,	155,	157
																	
WhiteTable:																	
	.db	0,	1,	2,	3,	4,	4,	5,	6,	7,	8,	9,	10,	11,	11,	12,	13
	.db	14,	16,	18,	20,	22,	24,	26,	28,	30,	32,	34,	36,	38,	40,	42,	45
	.db	47,	49,	52,	55,	58,	61,	64,	67,	70,	72,	75,	78,	81,	84,	87,	90
	.db	92,	97,	101,	105,	109,	113,	117,	121,	125,	129,	133,	137,	142,	146,	150,	154
	.db	158,	160,	162,	163,	165,	167,	169,	171,	172,	174,	176,	178,	180,	182,	183,	185
	.db	187,	189,	190,	192,	194,	195,	197,	199,	200,	202,	203,	205,	207,	208,	210,	212
	.db	213,	215,	216,	217,	218,	219,	221,	222,	223,	224,	225,	227,	228,	229,	230,	231
	.db	233,	233,	233,	234,	234,	235,	235,	236,	236,	237,	237,	237,	238,	238,	239,	239
	.db	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240
	.db	240,	239,	239,	238,	237,	237,	236,	236,	235,	234,	234,	233,	233,	232,	231,	231
	.db	230,	229,	228,	227,	227,	226,	225,	224,	223,	222,	221,	220,	219,	218,	218,	217
	.db	216,	215,	214,	213,	213,	212,	211,	210,	210,	209,	208,	207,	207,	206,	205,	204
	.db	204,	203,	202,	202,	201,	200,	200,	199,	198,	198,	197,	196,	195,	195,	194,	193
	.db	193,	192,	192,	191,	190,	190,	189,	189,	188,	187,	187,	186,	186,	185,	184,	184
	.db	183,	183,	182,	181,	181,	180,	180,	179,	179,	178,	177,	177,	176,	176,	175,	175
	.db	174,	173,	173,	172,	172,	171,	171,	170,	170,	169,	169,	168,	168,	167,	167,	166
#endif

#ifdef WRGBtable_V27_1_0		; Versie 35W
EmitterTable:
	.db	MoodspotIII,1,0,high(789),low(789),78,35,255	; Type, EmitterRev, TableRev, MaxCurrentTW, MaxTemp, MaxPower, TWsensitivity
	.db	184,255,102,255			; RGBW Sensitivity, Ch1,2,3,4
	.db	53,47,60,71				; Risetime (ns) Ch1,2,3,4 @I= 50mA
	.db	high(50),low(50),high(75),low(75)		; TestMode Level Ch1, Ch2
	.db	high(1500),low(1500),high(125),low(125)	; TestMode Level Ch3, Ch4
	.db	14,11,11,31				; Typical Minimum Forward Voltage Ch1, Ch2, Ch3, Ch4 @100mA
	.db	17,12,12,38				; Typical Maximum Forward Voltage Ch1, Ch2, Ch3, Ch4 @Imax (590mA)
	.db	122,170				; 3000K Point, 4000K Point

	.db	146,198				; Ch1/Red Temp. Corr. = Vf*RTjc*2^4, ((White@120C/Red@120C)-1)/Trisemax*2^14
	.db	0,36				; Ch2/Green Temp. Corr. = Vf*RTjc*2^4, ((White@120C/Green@120C)-1)/Trisemax*2^14
	.db	0,27				; Ch3/Blue Temp. Corr. = Vf*RTjc*2^4, -((White@120C/Blue@120C)-1)/Trisemax*2^14 (bit0= negative)

	.db	high(789),low(789)			; MaxCurrentRGBW

	.db	high(1400),low(1400)			; Color Table start (K)
	.db	high(6500),low(6500)			; Color Table end (K)

	.db	0,0,0,0,0,0,0,0			; 18 of total 64 Bytes Reserved
	.db	0,0,0,0,0,0,0,0			;
	.db	0,0				;

RedTable:																	
	.db	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180
	.db	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180
	.db	180,	178,	176,	174,	171,	169,	167,	165,	162,	160,	158,	156,	153,	151,	149,	147
	.db	144,	139,	134,	130,	125,	120,	115,	110,	105,	100,	95,	90,	85,	80,	75,	70
	.db	65,	63,	62,	60,	58,	56,	55,	53,	51,	50,	48,	46,	44,	43,	41,	39
	.db	37,	36,	35,	33,	32,	30,	29,	28,	26,	25,	23,	22,	21,	19,	18,	16
	.db	15,	14,	13,	12,	11,	10,	9,	8,	8,	7,	6,	5,	4,	3,	2,	1
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
																	
GreenTable:																	
	.db	56,	57,	57,	57,	57,	58,	58,	58,	59,	59,	59,	59,	60,	60,	60,	60
	.db	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61
	.db	61,	60,	59,	58,	58,	57,	56,	55,	55,	54,	53,	52,	52,	51,	50,	49
	.db	49,	47,	45,	43,	41,	39,	37,	35,	33,	32,	30,	28,	26,	24,	22,	20
	.db	18,	19,	19,	19,	20,	20,	20,	20,	21,	21,	21,	21,	22,	22,	22,	22
	.db	23,	23,	24,	24,	25,	26,	26,	27,	27,	28,	28,	29,	30,	30,	31,	31
	.db	32,	33,	34,	35,	36,	37,	38,	39,	41,	42,	43,	44,	45,	46,	47,	48
	.db	49,	51,	53,	55,	57,	59,	60,	62,	64,	66,	68,	70,	72,	73,	75,	77
	.db	79,	81,	83,	84,	86,	88,	90,	92,	94,	95,	97,	99,	101,	103,	104,	106
	.db	108,	110,	112,	113,	115,	117,	118,	120,	122,	123,	125,	127,	129,	130,	132,	134
	.db	135,	137,	138,	139,	141,	142,	144,	145,	146,	148,	149,	150,	152,	153,	155,	156
	.db	157,	158,	160,	161,	162,	163,	164,	165,	166,	167,	168,	169,	171,	172,	173,	174
	.db	175,	176,	177,	178,	179,	181,	182,	183,	184,	185,	186,	187,	188,	189,	190,	192
	.db	193,	194,	195,	196,	197,	198,	199,	200,	201,	202,	203,	204,	205,	206,	207,	208
	.db	209,	209,	210,	211,	212,	213,	214,	215,	216,	217,	218,	218,	219,	220,	221,	222
	.db	223,	224,	225,	226,	227,	228,	229,	230,	231,	232,	233,	234,	236,	237,	238,	239
																	
BlueTable:																	
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	1,	1,	1,	1,	1,	1,	1,	2,	2,	2,	2,	2
	.db	2,	3,	3,	3,	4,	4,	5,	5,	5,	6,	6,	6,	7,	7,	8,	8
	.db	8,	9,	9,	10,	10,	11,	11,	12,	12,	13,	13,	14,	14,	15,	15,	16
	.db	16,	17,	18,	19,	20,	20,	21,	22,	23,	24,	24,	25,	26,	27,	28,	28
	.db	29,	30,	31,	32,	33,	34,	35,	36,	37,	38,	39,	40,	41,	42,	43,	44
	.db	45,	46,	47,	47,	48,	49,	50,	51,	51,	52,	53,	54,	55,	55,	56,	57
	.db	58,	59,	60,	61,	62,	63,	64,	65,	66,	67,	68,	69,	70,	71,	72,	73
	.db	74,	75,	76,	77,	78,	79,	80,	82,	83,	84,	85,	86,	87,	88,	90,	91
	.db	92,	93,	94,	95,	95,	96,	97,	98,	99,	100,	101,	102,	103,	103,	104,	105
	.db	106,	107,	108,	109,	110,	111,	112,	113,	114,	115,	116,	117,	119,	120,	121,	122
	.db	123,	124,	125,	126,	127,	127,	128,	129,	130,	131,	132,	133,	134,	135,	136,	137
	.db	138,	139,	141,	142,	143,	144,	146,	147,	148,	149,	150,	152,	153,	154,	155,	157
																	
WhiteTable:																	
	.db	0,	1,	2,	3,	4,	4,	5,	6,	7,	8,	9,	10,	11,	11,	12,	13
	.db	14,	16,	18,	20,	22,	24,	26,	28,	30,	32,	34,	36,	38,	40,	42,	45
	.db	47,	49,	52,	55,	58,	61,	64,	67,	70,	72,	75,	78,	81,	84,	87,	90
	.db	92,	97,	101,	105,	109,	113,	117,	121,	125,	129,	133,	137,	142,	146,	150,	154
	.db	158,	160,	162,	163,	165,	167,	169,	171,	172,	174,	176,	178,	180,	182,	183,	185
	.db	187,	189,	190,	192,	194,	195,	197,	199,	200,	202,	203,	205,	207,	208,	210,	212
	.db	213,	215,	216,	217,	218,	219,	221,	222,	223,	224,	225,	227,	228,	229,	230,	231
	.db	233,	233,	233,	234,	234,	235,	235,	236,	236,	237,	237,	237,	238,	238,	239,	239
	.db	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240,	240
	.db	240,	239,	239,	238,	237,	237,	236,	236,	235,	234,	234,	233,	233,	232,	231,	231
	.db	230,	229,	228,	227,	227,	226,	225,	224,	223,	222,	221,	220,	219,	218,	218,	217
	.db	216,	215,	214,	213,	213,	212,	211,	210,	210,	209,	208,	207,	207,	206,	205,	204
	.db	204,	203,	202,	202,	201,	200,	200,	199,	198,	198,	197,	196,	195,	195,	194,	193
	.db	193,	192,	192,	191,	190,	190,	189,	189,	188,	187,	187,	186,	186,	185,	184,	184
	.db	183,	183,	182,	181,	181,	180,	180,	179,	179,	178,	177,	177,	176,	176,	175,	175
	.db	174,	173,	173,	172,	172,	171,	171,	170,	170,	169,	169,	168,	168,	167,	167,	166
#endif

#ifdef WRGBtable_V27_1_1		; Versie 37W
EmitterTable:
	.db	MoodspotIII,1,1,high(789),low(789),78,37,255	; Type, EmitterRev, TableRev, MaxCurrentTW, MaxTemp, MaxPower, TWsensitivity
	.db	184,255,102,255			; RGBW Sensitivity, Ch1,2,3,4
	.db	53,47,60,71				; Risetime (ns) Ch1,2,3,4 @I= 50mA
	.db	high(50),low(50),high(75),low(75)		; TestMode Level Ch1, Ch2
	.db	high(1500),low(1500),high(125),low(125)	; TestMode Level Ch3, Ch4
	.db	14,11,11,31				; Typical Minimum Forward Voltage Ch1, Ch2, Ch3, Ch4 @100mA
	.db	17,12,12,38				; Typical Maximum Forward Voltage Ch1, Ch2, Ch3, Ch4 @Imax (590mA)
	.db	122,170				; 3000K Point, 4000K Point

	.db	146,198				; Ch1/Red Temp. Corr. = Vf*RTjc*2^4, ((White@120C/Red@120C)-1)/Trisemax*2^14
	.db	0,36				; Ch2/Green Temp. Corr. = Vf*RTjc*2^4, ((White@120C/Green@120C)-1)/Trisemax*2^14
	.db	0,27				; Ch3/Blue Temp. Corr. = Vf*RTjc*2^4, -((White@120C/Blue@120C)-1)/Trisemax*2^14 (bit0= negative)

	.db	high(789),low(789)			; MaxCurrentRGBW

	.db	high(1400),low(1400)			; Color Table start (K)
	.db	high(6500),low(6500)			; Color Table end (K)

	.db	0,0,0,0,0,0,0,0			; 18 of total 64 Bytes Reserved
	.db	0,0,0,0,0,0,0,0			;
	.db	0,0				;

RedTable:																	
	.db	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180
	.db	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180,	180
	.db	180,	178,	176,	174,	171,	169,	167,	165,	162,	160,	158,	156,	153,	151,	149,	147
	.db	144,	140,	135,	130,	125,	120,	115,	111,	106,	101,	96,	91,	87,	82,	77,	72
	.db	67,	66,	64,	62,	60,	59,	57,	55,	53,	52,	50,	48,	46,	45,	43,	41
	.db	39,	38,	36,	35,	33,	32,	30,	29,	28,	26,	25,	23,	22,	20,	19,	17
	.db	16,	15,	14,	13,	12,	11,	10,	9,	8,	7,	6,	5,	4,	3,	2,	1
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
																	
GreenTable:																	
	.db	56,	57,	57,	57,	57,	58,	58,	58,	59,	59,	59,	59,	60,	60,	60,	60
	.db	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61,	61
	.db	61,	60,	59,	58,	58,	57,	56,	55,	55,	54,	53,	52,	52,	51,	50,	49
	.db	49,	47,	45,	43,	41,	39,	37,	36,	34,	32,	30,	28,	26,	25,	23,	21
	.db	19,	19,	20,	20,	20,	21,	21,	21,	21,	22,	22,	22,	23,	23,	23,	24
	.db	24,	24,	25,	26,	26,	27,	27,	28,	29,	29,	30,	30,	31,	32,	32,	33
	.db	33,	35,	36,	37,	38,	39,	41,	42,	43,	44,	45,	46,	48,	49,	50,	51
	.db	52,	54,	56,	58,	60,	62,	64,	66,	68,	70,	72,	74,	76,	78,	80,	82
	.db	84,	86,	88,	90,	92,	94,	96,	98,	100,	102,	103,	105,	107,	109,	111,	113
	.db	115,	117,	119,	121,	123,	125,	127,	129,	131,	132,	134,	136,	138,	140,	142,	144
	.db	146,	147,	149,	150,	152,	153,	155,	156,	158,	159,	161,	162,	164,	165,	167,	168
	.db	170,	171,	172,	173,	175,	176,	177,	178,	179,	181,	182,	183,	184,	185,	187,	188
	.db	189,	190,	191,	192,	194,	195,	196,	197,	198,	199,	201,	202,	203,	204,	205,	206
	.db	207,	208,	209,	211,	212,	213,	214,	215,	216,	217,	218,	219,	220,	221,	222,	223
	.db	224,	225,	226,	227,	227,	228,	229,	230,	231,	232,	233,	234,	235,	236,	237,	238
	.db	239,	240,	241,	242,	243,	244,	245,	246,	247,	248,	249,	250,	251,	252,	253,	254
																	
BlueTable:																	
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	1,	1,	1,	1,	1,	1,	1,	2,	2,	2,	2,	2
	.db	2,	3,	3,	4,	4,	4,	5,	5,	6,	6,	6,	7,	7,	8,	8,	8
	.db	9,	9,	10,	10,	11,	12,	12,	13,	13,	14,	14,	15,	15,	16,	16,	17
	.db	17,	18,	19,	20,	21,	22,	23,	23,	24,	25,	26,	27,	28,	28,	29,	30
	.db	31,	32,	33,	34,	35,	36,	37,	38,	40,	41,	42,	43,	44,	45,	46,	47
	.db	48,	49,	50,	51,	52,	52,	53,	54,	55,	56,	57,	58,	59,	60,	60,	61
	.db	62,	63,	64,	65,	67,	68,	69,	70,	71,	72,	73,	74,	75,	76,	77,	78
	.db	79,	81,	82,	83,	84,	86,	87,	88,	89,	91,	92,	93,	94,	96,	97,	98
	.db	99,	100,	101,	102,	103,	104,	105,	106,	107,	108,	109,	110,	110,	111,	112,	113
	.db	114,	115,	116,	117,	119,	120,	121,	122,	123,	124,	125,	126,	127,	128,	129,	130
	.db	132,	133,	134,	135,	136,	137,	138,	139,	140,	141,	142,	143,	144,	145,	146,	147
	.db	148,	149,	151,	152,	153,	154,	156,	157,	158,	159,	161,	162,	163,	164,	166,	167
																	
WhiteTable:																	
	.db	0,	1,	2,	3,	4,	4,	5,	6,	7,	8,	9,	10,	11,	11,	12,	13
	.db	14,	16,	18,	20,	22,	24,	26,	28,	30,	32,	34,	36,	38,	40,	42,	45
	.db	47,	49,	52,	55,	58,	61,	64,	67,	70,	72,	75,	78,	81,	84,	87,	90
	.db	92,	97,	101,	106,	110,	115,	119,	123,	128,	132,	137,	141,	146,	150,	154,	159
	.db	163,	165,	167,	169,	171,	174,	176,	178,	180,	182,	184,	186,	188,	190,	192,	194
	.db	196,	198,	200,	202,	203,	205,	207,	209,	210,	212,	214,	216,	217,	219,	221,	223
	.db	224,	226,	227,	229,	230,	232,	233,	234,	236,	237,	239,	240,	242,	243,	244,	246
	.db	247,	248,	248,	249,	249,	250,	250,	251,	251,	252,	252,	253,	253,	254,	254,	255
	.db	255,	255,	255,	255,	255,	255,	255,	255,	255,	255,	255,	255,	255,	255,	255,	255
	.db	255,	255,	254,	254,	253,	253,	253,	252,	252,	251,	251,	250,	250,	249,	249,	249
	.db	248,	247,	246,	245,	244,	243,	242,	241,	240,	240,	239,	238,	237,	236,	235,	234
	.db	233,	232,	231,	230,	230,	229,	228,	227,	226,	226,	225,	224,	223,	222,	222,	221
	.db	220,	219,	218,	218,	217,	216,	215,	215,	214,	213,	212,	211,	211,	210,	209,	208
	.db	207,	207,	206,	205,	205,	204,	203,	203,	202,	201,	201,	200,	199,	199,	198,	197
	.db	196,	196,	195,	195,	194,	193,	193,	192,	191,	191,	190,	190,	189,	188,	188,	187
	.db	186,	186,	185,	185,	184,	183,	183,	182,	181,	181,	180,	179,	179,	178,	177,	177
#endif

#ifndef TableFromFlash
WD3000_EmitterTable:
	.db	MoodSpotIII_WD3000,1,0,high(0),low(0),78,35,0	; Type, EmitterRev, TableRev, MaxCurrentTW, MaxTemp, MaxPower, TWsensitivity
	.db	0,0,0,0				; RGBW Sensitivity, Ch1,2,3,4
	.db	0,0,0,0				; Risetime (ns) Ch1,2,3,4 @I= 50mA
	.db	high(250),low(250),high(0),low(0)		; TestMode Level Ch1, Ch2
	.db	high(0),low(0),high(0),low(0)		; TestMode Level Ch3, Ch4
	.db	29,0,0,0				; Typical Minimum Forward Voltage Ch1, Ch2, Ch3, Ch4 @100mA
	.db	34,0,0,0				; Typical Maximum Forward Voltage Ch1, Ch2, Ch3, Ch4 @Imax
	.db	0,0				; 3000K Point, 4000K Point

	.db	0,0				; Ch1/Red Temp. Corr. = Vf*RTjc*2^4, ((White@120C/Red@120C)-1)/Trisemax*2^14
	.db	0,0				; Ch2/Green Temp. Corr. = Vf*RTjc*2^4, ((White@120C/Green@120C)-1)/Trisemax*2^14
	.db	0,0				; Ch3/Blue Temp. Corr. = Vf*RTjc*2^4, -((White@120C/Blue@120C)-1)/Trisemax*2^14 (bit0= negative)

	.db	high(950),low(950)			; MaxCurrentRGBW 

	.db	high(0),low(0)			; Color Table start (K)
	.db	high(0),low(0)			; Color Table end (K)

	.db	1,1				; Default in M1, Identify on Output1 in RGBW modes

	.db	0,0,0,0,0,0,0,0			; 16 of total 64 Bytes Reserved
	.db	0,0,0,0,0,0,0,0			;

WD3000_TableCh1:																	
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
																	
WD3000_TableCh2:																	
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
																	
WD3000_TableCh3:																	
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
																	
WD3000_TableCh4:																	
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0
	.db	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0,	0

WD3000_Extended:
	.db	0xAB,0xBA				; Extended Table Key

WD3000_MonitorTable:
	.db	1,21,19,22,23,4,3,13			; MonitorType RefID's
	.db	12,8,0,0,0,0,0,0			;
	.db	0,0,0,0,0,0,0,0			;
	.db	0,0,0,0,0,0,0,0			;

WD3000_ConfigTable:
	.db	26,0,0,0,0,0,0,0			; ConfigType RefID's
	.db	0,0,0,0,0,0,0,0			;
	.db	0,0,0,0,0,0,0,0			;
	.db	0,0,0,0,0,0,0,0			;

WD3000_ModeTable:						
	.db	0x02,((1-1)<<4|(1-1)),0x00,((1<<ModeParallel)|(1<<ModeNoTempComp)); M1: ModeType2 (M2), 1Channel/1Output, ParallelMode, No TempComp
	.db	0,0,0,0				; No other Modes
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;
	.db	0,0,0,0				;

;* ------------------------------------------------------------------------

; Volgende Tabellen....



;* ------------------------------------------------------------------------
#endif


.ORG 0x3FFF
CRC:	.db	0xFF,0xFF
#endif

#ifdef Bootloader
;* ------------------------------------------------------------------------
;*  BootLoader Start:
;*  Bootloader Version V4.3
;*
;*  IZI-Link Bootloader Revision:
.equ	BTL_Major=4
.equ	BTL_Minor=3
;*  IZI-Link Protocol Revision:
.equ	B_Protocol_Major=1
.equ	B_Protocol_Minor=0
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;* V1.0	First production version
;* V1.1	Devicetype hardcoded
;*	Reply Frame has preamble of 10 start characters
;* V1.2	Clear TXC0 before enabling USART Transmitter
;* V1.3	2 bittime wait before switching SIG60 from RX to TX
;*	Preamble of 10 start characters removed
;*	SIG60 Reset signal delayed
;*	DiscoverReplyDelay=0 bug fixed
;*	Timer0 suspended when replying
;* V1.5	WDR count bug fixed
;*	Random discover improved
;*	Reply to unkown command
;*	No automatic Application erase
;*	Application validation is done 10 times (WDR count)
;*	Lockbaudrate when jumping to Bootloader
;* V1.6	25 preamble characters before frame start
;*	UART not in X2 mode
;* V1.7	Devicetype was erased. Bug solved
;* V1.8	Devicetype Temporarily hardcoded
;*	UARTS in Fractional Baudrate
;*	UART & Timer Registers reset when JumpToApp
;* V1.9	Devicetype from pin C0
;*	All Used peripheral registers initialised and reset to default
;* V1.10	10ms wait in RS485 read/write handler
;* V1.11	JumpFromApp bug solved
;* V1.12	DMX_DE moved to Pin E3
;*	TXD0/1 combined
;*	LED red inverted for sensing old/new HW versions
;* V1.13	RS485 TX->TX waittime from 10ms to 1ms
;*	Clock init (Hires bug fixed)
;* V1.14	WaitNVMbusy before NVM command
;* V2.0	WriteFlashPageSecure Command added
;* V2.1	TXCIF bug solved, 1ms wait removed
;* V2.2	Disable Interrupts before Flash Erase
;*	TimerIRQ in MainLoop
;* V2.3	2ms delay for reply to Command
;*	RS485 DE high 1ms before reply start
;*	1BitTime delay after TXC
;* V2.4	Stop Discover Improved
;*	No 1ms RS485 DE high delay in SIG60 mode
;* V2.7	Stop DiscoverReply bug solved
;*	DiscoverReplyDelay changed
;*	Discover bug solved	
;* V2.8	Another Discover bug solved
;* V2.9	Random Seed bug solved
;* V2.10	Allways clear SRAM
;* V2.11	Clear SRAM bug solved
;* V2.13	Random Generator and Discover Replydelay changed
;*	Lockbaud Timeout from Application
;* V3.0	Command_WriteProductionData added -> Version to V3.0
;*	Do not erase FLASH when StartAddress==StopAddress -> Version to V3.0
;*	Send Protocol Version in VersionStateRequest Command
;* V3.1	Write Extern Production data to 0x0600 rather than 0x000, and lock upper 1/4 part
;* V3.2	UNIO data low before Standby Pulse
;* V4.0	Device Identity from Emitter
;* V4.1	Table from Flash possible. WD3000 Variant defined
;* V4.2	Max 4 Variants fixed ID's 29,30,31,32
;* V4.3	RS485 communication bug solved
;* ------------------------------------------------------------------------

;* ------------------------------------------------------------------------
;*  Equates:
;* ------------------------------------------------------------------------

.equ	B_Preambles=25
.equ	B_LED_Timeout=25		; 25= 0.5sec Timeout
.equ	B_Reply_Timeout=1		; 1ms Reply Timeout

.CSEG

.ORG 0x4000	jmp 	B_Reset	; RESET		Reset Vector
.ORG 0x4002	jmp 	B_No_Int	; OSCF_INT		Crystal oscillator failure interrupt vector (NMI)

.ORG 0x4004	jmp	B_No_Int	; PORTC_INT		Port C Interrupt vector0
.ORG 0x4006	jmp	B_No_Int	; PORTC_INT		Port C Interrupt vector1

.ORG 0x4008	jmp	B_No_Int	; PORTR_INT		Port R Interrupt vector0
.ORG 0x400A	jmp	B_No_Int	; PORTR_INT		Port R Interrupt vector1

.ORG 0x400C	jmp	B_No_Int	; DMA_CH0		DMA Controller Channel0 Interrupt vector
.ORG 0x400E	jmp	B_No_Int	; DMA_CH1		DMA Controller Channel1 Interrupt vector
.ORG 0x4010	jmp	B_No_Int	; DMA_CH2		DMA Controller Channel2 Interrupt vector
.ORG 0x4012	jmp	B_No_Int	; DMA_CH3		DMA Controller Channel3 Interrupt vector

.ORG 0x4014	jmp	B_No_Int	; RTC_OVF		Real time counter Overflow interrupt vector
.ORG 0x4016	jmp	B_No_Int	; RTC_COMP		Real time counter Compare Match interrupt vector

.ORG 0x4018	jmp	B_No_Int	; TWIC_SLAVE	Two-wire interface on Port C Slave interrupt
.ORG 0x401A	jmp	B_No_Int	; TWIC_MASTER	Two-wire interface on Port C Master interrupt

.ORG 0x401C	jmp	B_No_Int	; TCC0_OVF		Timer/counter 0 on port C Overflow interrupt
.ORG 0x401E	jmp	B_No_Int	; TCC0_ERR		Timer/counter 0 on port C Error interrupt
.ORG 0x4020	jmp	B_No_Int	; TCC0_CCA		Timer/counter 0 on port C Compare A interrupt
.ORG 0x4022	jmp	B_No_Int	; TCC0_CCB		Timer/counter 0 on port C Compare B interrupt
.ORG 0x4024	jmp	B_No_Int	; TCC0_CCC		Timer/counter 0 on port C Compare C interrupt
.ORG 0x4026	jmp	B_No_Int	; TCC0_CCD		Timer/counter 0 on port C Compare D interrupt

.ORG 0x4028	jmp	B_TimerC1	; TCC1_OVF		Timer/counter 1 on port C Overflow interrupt
.ORG 0x402A	jmp	B_No_Int	; TCC1_ERR		Timer/counter 1 on port C Error interrupt
.ORG 0x402C	jmp	B_No_Int	; TCC1_CCA		Timer/counter 1 on port C Compare A interrupt
.ORG 0x402E	jmp	B_No_Int	; TCC1_CCB		Timer/counter 1 on port C Compare B interrupt

.ORG 0x4030	jmp	B_No_Int	; SPIC_INT		SPI on port C interrupt vector

.ORG 0x4032	jmp	B_No_Int	; USARTC0_RXC	USART0 on port C Recieve Complete interrupt
.ORG 0x4034	jmp	B_No_Int	; USARTC0_DRE	USART0 on port C Data Register Empty interrupt
.ORG 0x4036	jmp	B_No_Int	; USARTC0_TXC	USART0 on port C Transmit Complete interrupt

.ORG 0x4038	jmp	B_No_Int	; USARTC1_RXC	USART1 on port C Recieve Complete interrupt
.ORG 0x403A	jmp	B_No_Int	; USARTC1_DRE	USART1 on port C Data Register Empty interrupt
.ORG 0x403C	jmp	B_No_Int	; USARTC1_TXC	USART1 on port C Transmit Complete interrupt

.ORG 0x403E	jmp	B_No_Int	; AES_INT		AES interrupt vector

.ORG 0x4040	jmp	B_No_Int	; NVM_EE		Non-Volatile Memory EEPROM interrupt
.ORG 0x4042	jmp	B_No_Int	; NVM_SPM		Non-Volatile Memory SPM interrupt

.ORG 0x4044	jmp	B_No_Int	; PORTB_INT		Port B Interrupt vector0
.ORG 0x4046	jmp	B_No_Int	; PORTB_INT		Port B Interrupt vector1

.ORG 0x4056	jmp	B_No_Int	; PORTE_INT		Port E Interrupt vector0
.ORG 0x4058	jmp	B_No_Int	; PORTE_INT		Port E Interrupt vector1

.ORG 0x405A	jmp	B_No_Int	; TWIE_SLAVE	Two-wire interface on Port E Slave interrupt
.ORG 0x405C	jmp	B_No_Int	; TWIE_MASTER	Two-wire interface on Port E Master interrupt

.ORG 0x405E	jmp	B_TimerE0	; TCE0_OVF		Timer/counter 0 on port E Overflow interrupt
.ORG 0x4060	jmp	B_No_Int	; TCE0_ERR		Timer/counter 0 on port E Error interrupt
.ORG 0x4062	jmp	B_No_Int	; TCE0_CCA		Timer/counter 0 on port E Compare A interrupt
.ORG 0x4064	jmp	B_No_Int	; TCE0_CCB		Timer/counter 0 on port E Compare B interrupt
.ORG 0x4066	jmp	B_No_Int	; TCE0_CCC		Timer/counter 0 on port E Compare C interrupt
.ORG 0x4068	jmp	B_No_Int	; TCE0_CCD		Timer/counter 0 on port E Compare D interrupt

.ORG 0x406A	jmp	B_No_Int	; TCE1_OVF		Timer/counter 1 on port E Overflow interrupt
.ORG 0x406C	jmp	B_No_Int	; TCE1_ERR		Timer/counter 1 on port E Error interrupt
.ORG 0x406E	jmp	B_No_Int	; TCE1_CCA		Timer/counter 1 on port E Compare A interrupt
.ORG 0x4070	jmp	B_No_Int	; TCE1_CCB		Timer/counter 1 on port E Compare B interrupt

.ORG 0x4074	jmp	B_No_Int	; USARTE0_RXC	USART0 on port E Recieve Complete interrupt
.ORG 0x4076	jmp	B_No_Int	; USARTE0_DRE	USART0 on port E Data Register Empty interrupt
.ORG 0x4078	jmp	B_No_Int	; USARTE0_TXC	USART0 on port E Transmit Complete interrupt

.ORG 0x4080	jmp	B_No_Int	; PORTD_INT		Port D Interrupt vector0
.ORG 0x4082	jmp	B_No_Int	; PORTD_INT		Port D Interrupt vector1

.ORG 0x4084	jmp	B_No_Int	; PORTA_INT		Port A Interrupt vector0
.ORG 0x4086	jmp	B_No_Int	; PORTA_INT		Port A Interrupt vector1

.ORG 0x4088	jmp	B_No_Int	; ACA_COMP0		Analog comparator0 on Port A interrupt
.ORG 0x408A	jmp	B_No_Int	; ACA_COMP2		Analog comparator2 on Port A interrupt
.ORG 0x408C	jmp	B_No_Int	; ACA_WINDOW	Analog comparator on Port A Window interrup

.ORG 0x408E	jmp	B_No_Int	; ADCA_CH0		Analog-to-Digital Converter on Port A Channel 0 Interrupt Vector
.ORG 0x4090	jmp	B_No_Int	; ADCA_CH1		Analog-to-Digital Converter on Port A Channel 1 Interrupt Vector
.ORG 0x4092	jmp	B_No_Int	; ADCA_CH2		Analog-to-Digital Converter on Port A Channel 2 Interrupt Vector
.ORG 0x4094	jmp	B_No_Int	; ADCA_CH3		Analog-to-Digital Converter on Port A Channel 3 Interrupt Vector

.ORG 0x409A	jmp	B_No_Int	; TCD0_OVF		Timer/counter 0 on port D Overflow interrupt
.ORG 0x409C	jmp	B_No_Int	; TCD0_ERR		Timer/counter 0 on port D Error interrupt
.ORG 0x409E	jmp	B_No_Int	; TCD0_CCA		Timer/counter 0 on port D Compare A interrupt
.ORG 0x40A0	jmp	B_No_Int	; TCD0_CCB		Timer/counter 0 on port D Compare B interrupt
.ORG 0x40A2	jmp	B_No_Int	; TCD0_CCC		Timer/counter 0 on port D Compare C interrupt
.ORG 0x40A4	jmp	B_No_Int	; TCD0_CCD		Timer/counter 0 on port D Compare D interrupt

.ORG 0x40A6	jmp	B_No_Int	; TCD1_OVF		Timer/counter 1 on port D Overflow interrupt
.ORG 0x40A8	jmp	B_No_Int	; TCD1_ERR		Timer/counter 1 on port D Error interrupt
.ORG 0x40AA	jmp	B_No_Int	; TCD1_CCA		Timer/counter 1 on port D Compare A interrupt
.ORG 0x40AC	jmp	B_No_Int	; TCD1_CCB		Timer/counter 1 on port D Compare B interrupt

.ORG 0x40AE	jmp	B_No_Int	; SPID_INT		SPI on port D interrupt vector

.ORG 0x40B0	jmp	B_USART_RX	; USARTD0_RXC	USART0 on port D Recieve Complete interrupt
.ORG 0x40B2	jmp	B_USART_TX	; USARTD0_DRE	USART0 on port D Data Register Empty interrupt
.ORG 0x40B4	jmp	B_No_Int	; USARTD0_TXC	USART0 on port D Transmit Complete interrupt

.ORG 0x40B6	jmp	B_No_Int	; USARTD1_RXC	USART1 on port D Recieve Complete interrupt
.ORG 0x40B8	jmp	B_No_Int	; USARTD1_DRE	USART1 on port D Data Register Empty interrupt
.ORG 0x40BA	jmp	B_No_Int	; USARTD1_TXC	USART1 on port D Transmit Complete interrupt

.ORG 0x40FA	jmp	B_No_Int	; USB_BUSEVENT	USB SOF, Suspend, Resume, BusReset, CRC, Underflow, Overflow & Stall Error Interrupts
.ORG 0x40FC	jmp	B_No_Int	; USB_TRNCOMPL	USB Transaction Complete Interrupt

B_Reset:
	rjmp	B_BootReset			; Reset jumps to here
BTLVersion:	.db	BTL_Major,BTL_Minor		; Bootloader Version Major, Minor

.ORG 0x4100
;* ------------------------------------------------------------------------
;*  Start Boot from Application
;* ------------------------------------------------------------------------
B_BootFromApplication:				; Application jumps to here (0x2100)

;* ------------------------------------------------------------------------
;*  Erase Flash
;* ------------------------------------------------------------------------

	clr	Zero
	rcall	B_EraseFlash

;* ------------------------------------------------------------------------
;*  Set Lockbaud Timeout to 10sec
;* ------------------------------------------------------------------------

	lds	Reg0,LockbaudTimeout		; Timeout from Application
	rcall	B_SetLockbaudTimeout
	
;* ------------------------------------------------------------------------
;*  Clear SRAM from 0x.... to SRAM_END
;* ------------------------------------------------------------------------

	ldi	zh,high(LockbaudTimeout+1)	; Start at ..
	ldi	zl,low(LockbaudTimeout+1)	;

	rjmp	B_Clear_SRAM_Loop

B_StartBootLoader:
	ldi	zh,high(WDRChecksum+1)		; Start at ..
	ldi	zl,low(WDRChecksum+1)		;

B_Clear_SRAM_Loop:	
	st	z+,Zero

	cpi	zl,low(SRAM_END)
	brne	B_Clear_SRAM_Loop
	cpi	zh,high(SRAM_END)
	brne	B_Clear_SRAM_Loop

;* ------------------------------------------------------------------------
;*  Move Interrupt Vectors to Boot Space:
;* ------------------------------------------------------------------------

	lds	Reg0,PMIC_CTRL		; Move interrupt vectors to Boot Space
	ori	Reg0,PMIC_IVSEL_bm		;
	ldi	Reg1,CCP_IOREG_gc		; Write signature to CCP
	out	CPU_CCP,Reg1		;
	sts	PMIC_CTRL,Reg0		; Set IVSEL

;* ------------------------------------------------------------------------
;*  Clear Registers
;* ------------------------------------------------------------------------

	andi	Flags1,(1<<InputPLC)		; Clear all flags except InputPLC
	clr	Flags2
	clr	Flags3
	clr	Flags4
	clr	Flags5
	clr	Flags6
	clr	Flags7
	clr	FF
	dec	FF

;* ------------------------------------------------------------------------
;*  Initialise IO ports:
;* ------------------------------------------------------------------------

	sts	PORTA_PIN0CTRL,Zero		;
	sts	PORTA_PIN1CTRL,Zero		;
	sts	PORTA_PIN2CTRL,Zero		;
	sts	PORTA_PIN3CTRL,Zero		;
	sts	PORTA_PIN4CTRL,Zero		;
	sts	PORTA_PIN5CTRL,Zero		;
	sts	PORTA_PIN6CTRL,Zero		;
	sts	PORTA_PIN7CTRL,Zero		;

	sts	PORTA_OUT,Zero		; Set pin-settings port A
	ldi	Reg0,0x03			;
	sts	PORTA_DIR,Reg0		;

	sts	PORTB_PIN0CTRL,Zero		; 
	sts	PORTB_PIN1CTRL,Zero		;
	sts	PORTB_PIN2CTRL,Zero		;
	sts	PORTB_PIN3CTRL,Zero		;

	sts	PORTB_OUT,Zero		; Set pin-settings port B
	ldi	Reg0,0x0C			;
	sts	PORTB_DIR,Reg0		;

	sts	PORTC_PIN0CTRL,Zero		;
	sts	PORTC_PIN1CTRL,Zero		;
	sts	PORTC_PIN2CTRL,Zero		;
	sts	PORTC_PIN3CTRL,Zero		;
	sts	PORTC_PIN4CTRL,Zero		;
	sts	PORTC_PIN5CTRL,Zero		;
	sts	PORTC_PIN6CTRL,Zero		;
	sts	PORTC_PIN7CTRL,Zero		;

	ldi 	Reg0,0x11			; Set pin-settings port C
	sts	PORTC_OUT,Reg0		;
	ldi	Reg0,0xFF			;
	sts	PORTC_DIR,Reg0		;

	sts	PORTD_PIN0CTRL,Zero		;
	sts	PORTD_PIN1CTRL,Zero		;
	sts	PORTD_PIN2CTRL,Zero		;
	sts	PORTD_PIN3CTRL,Zero		;
	sts	PORTD_PIN4CTRL,Zero		;
	sts	PORTD_PIN5CTRL,Zero		;
	sts	PORTD_PIN6CTRL,Zero		;
	sts	PORTD_PIN7CTRL,Zero		;

	ldi	Reg0,0x19			; Set pin-settings port D
	sts	PORTD_OUT,Reg0		;
	ldi	Reg0,0xFB			;
	sts	PORTD_DIR,Reg0		;

	sts	PORTE_PIN0CTRL,Zero		;
	sts	PORTE_PIN1CTRL,Zero		;
	sts	PORTE_PIN2CTRL,Zero		;
	sts	PORTE_PIN3CTRL,Zero		;

	sts	PORTE_OUT,Zero		; Set pin-settings port E
	ldi	Reg0,0x0C			;
	sts	PORTE_DIR,Reg0		;

	sts	PORTR_PIN0CTRL,Zero		;
	sts	PORTR_PIN1CTRL,Zero		;
	
	sts	PORTR_OUT,Zero		; Set pin-settings port R
	ldi	Reg0,0x01			;
	sts	PORTR_DIR,Reg0		;

;* ------------------------------------------------------------------------
;*  Init_IOExpander
;* ------------------------------------------------------------------------

	ldi	Reg0,145			; Set I2C Clock frequency to 100kHz 
	sts	TWIE_MASTER_BAUD,Reg0		;

	ldi	Reg0,TWI_MASTER_ENABLE_bm	; Enable TWI Master mode
	sts	TWIE_MASTER_CTRLA,Reg0		;

	ldi	Reg0,4			; All Writes are 4 bytes (Slave Address, Command, Data0, Data1)
	sts	TWIWrite,Reg0		;

	sts	TWIRead,Zero		; Read 0 Bytes

	ldi	Reg1,(1<<Pin_LedRed)|(1<<Pin_LedGreen)|(1<<Pin_HDC); Init Output Register1 for IO Expander
	sbrc	F_InputPLC,InputPLC		;
	ori	Reg1,(1<<Pin_PLC485)		;
	sts	IOExp_OutReg1,Reg1		;
	sts	IOExp_OutReg1_,Reg1		;

	ldi	xh,high(TWI_WriteBuffer)
	ldi	xl,low(TWI_WriteBuffer)
	ldi	Reg0,IOExp_Out0		; Set Command Byte to write Output Register Pair
	st	x+,Reg0			;
	st	x+,Zero
	st	x,Reg1
	
	sbiw	xh:xl,2
	rcall	B_TWI_EXE

	ldi	xh,high(TWI_WriteBuffer)
	ldi	xl,low(TWI_WriteBuffer)
	ldi	Reg0,IOExp_PolInv0		; Set Command Byte to write PolarityInversion Register Pair
	st	x+,Reg0			;
	st	x+,Zero			; No Input Inversions
	st	x,Zero			;

	sbiw	xh:xl,2
	rcall	B_TWI_EXE

	ldi	xh,high(TWI_WriteBuffer)
	ldi	xl,low(TWI_WriteBuffer)
	ldi	Reg0,IOExp_Config0		; Set Command Byte to write Configuration Register Pair
	st	x+,Reg0			;
	st	x+,FF			; Port0 all Inputs
	st	x,Zero			; Port1 all Outputs

	sbiw	xh:xl,2
	rcall	B_TWI_EXE

	ldi	Reg0,2			; Write 2 bytes (incl. Slave Address)
	sts	TWIWrite,Reg0		;

	ldi	Reg0,1			; Read 1 bytes
	sts	TWIRead,Reg0		;

	ldi	xh,high(TWI_WriteBuffer)	; Set Command Byte
	ldi	xl,low(TWI_WriteBuffer)		;
	ldi	Reg0,IOExp_In0		;
	st	x,Reg0			;

	ldi	yh,high(IOExp_InReg0)		; Set Read Pointer
	ldi	yl,low(IOExp_InReg0)		;

	rcall	B_TWI_EXE

;* ------------------------------------------------------------------------
;*  Start SIG60
;* ------------------------------------------------------------------------

	ldi	Reg0,1			; Wait 1ms
	rcall	B_Wait1ms			;

	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_PLCrst)
	sts	IOExp_OutReg1,Reg0
	rcall	B_IOExpander_Write

	ldi	Reg0,8			; Wait 8ms
	rcall	B_Wait1ms			;

;* ------------------------------------------------------------------------
;*  Init_USART:
;* ------------------------------------------------------------------------

	sts	USARTD0_CTRLA,Zero		; Clear all USARTD0 interrupts

	ldi	Reg0,USART_CHSIZE1_bm|USART_CHSIZE0_bm; USARTD0 in Asynschonous mode
	sts	USARTD0_CTRLC,Reg0		; 8-bit mode, No Parity, 1 Stop bit

	ldi	Reg0,low(1547)		; Set baudrate at 19.200bps
	ldi	Reg1,high(1547)		;
	ori	Reg1,0xC0			; Bscale=-4
	sts	USARTD0_BAUDCTRLA,Reg0		;
	sts	USARTD0_BAUDCTRLB,Reg1		;

	ldi	Reg0,USART_RXEN_bm|USART_TXEN_bm
	sts	USARTD0_CTRLB,Reg0		; Enable USARTD0 Transmitter & Receiver

	ldi	Reg0,USART_RXCINTLVL0_bm	; Enable USART Receive Complete LowLevel interrupt
	sts	USARTD0_CTRLA,Reg0		;

;* ------------------------------------------------------------------------
;*  Init_Timers:
;* ------------------------------------------------------------------------

	sts	HIRESC_CTRLA,Zero		; All Hires Off
	sts	HIRESD_CTRLA,Zero		;
	sts	HIRESE_CTRLA,Zero		;

B_Init_TimerC1:
	sts	TCC1_CTRLA,Zero		;
	sts	TCC1_CTRLB,Zero		;
	sts	TCC1_CTRLC,Zero		;
	sts	TCC1_CTRLD,Zero		;
	sts	TCC1_CTRLE,Zero		;

	ldi	Reg0,(1<<4)|TC0_CMD_gm|TC0_LUPD_bm|TC0_DIR_bm
	sts	TCC1_CTRLFCLR,Reg0

	ldi	Reg0,low(29999)		; 29999= Counter value for 1ms
	sts	TCC1_PER,Reg0		; Write LowByte to PERL Register
	ldi	Reg0,high(29999)		;
	sts	TCC1_PER+1,Reg0		; Write HighByte to PERH Register
	
	sts	TCC1_CNT,Zero		; Reset TimerC1 Counter  
	sts	TCC1_CNT+1,Zero		; 

	sts	TCC1_CCA,Zero
	sts	TCC1_CCB,Zero

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Load Timer/Counter Control RegisterA with CK/1 clock input
	sts	TCC1_CTRLA,Reg0		; and start Timer

	ldi	Reg0,TC1_OVFINTLVL0_bm		; Enable TCC1 LowLevel Overflow Interrupt
	sts	TCC1_INTCTRLA,Reg0		;
	sts	TCC1_INTCTRLB,Zero		;

	ldi	Reg0,TC1_OVFIF_bm		; Clear OVFIF Flag
	sts	TCC1_INTFLAGS,Reg0		;

B_Init_TimerE0:
	sts	TCE0_CTRLA,Zero		;
	sts	TCE0_CTRLB,Zero		;
	sts	TCE0_CTRLC,Zero		;
	sts	TCE0_CTRLD,Zero		;
	sts	TCE0_CTRLE,Zero		;

	ldi	Reg0,(1<<4)|TC1_CMD_gm|TC1_LUPD_bm|TC1_DIR_bm
	sts	TCE0_CTRLFCLR,Reg0

	ldi	Reg0,low(299)		; 299= Counter value for 10us
	sts	TCE0_PER,Reg0		; Write LowByte to PERL Register
	ldi	Reg0,high(299)		;
	sts	TCE0_PER+1,Reg0		; Write HighByte to PERH Register

	sts	TCE0_CNT,Zero		; Reset TimerE0 Counter  
	sts	TCE0_CNT+1,Zero		; 

	sts	TCE0_CCA,Zero
	sts	TCE0_CCB,Zero
	sts	TCE0_CCC,Zero
	sts	TCE0_CCD,Zero

	ldi	Reg0,TC_CLKSEL_DIV1_gc		; Load Timer/Counter Control RegisterA with CK/1 clock input
	sts	TCE0_CTRLA,Reg0		;

	ldi	Reg0,TC0_OVFINTLVL1_bm		; Enable TCE0 MidLevel Overflow Interrupt
	sts	TCE0_INTCTRLA,Reg0		;
	sts	TCE0_INTCTRLB,Zero		;

	ldi	Reg0,TC0_OVFIF_bm		; Clear OVFIF Flag
	sts	TCE0_INTFLAGS,Reg0		;

;* ------------------------------------------------------------------------
;*  Set DeviceType & ID:
;* ------------------------------------------------------------------------

#ifdef TableFromFlash
	ldi	zh,high(2*EmitterTable)
	ldi	zl,low(2*EmitterTable)

	call	B_ReadTableFromFlash

	lds	Reg0,EmitterType
	tst	Reg0
	brne	B_SetDeviceType

	ldi	Reg0,MoodspotIIIwf

#else

	lds	Reg0,PMIC_CTRL		; Enable only MidLevel Interrupts
	andi	Reg0,~(PMIC_LOLVLEN_bm|PMIC_HILVLEN_bm);
	ori	Reg0,PMIC_MEDLVLEN_bm		;
	sts	PMIC_CTRL,Reg0		;
	sei				; Enable Interrupts

	ldi	Reg0,10			; Pre Standby Pulse 10us
	rcall	B_Wait1us			;

	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortDIRCLR_EE_IO,Reg1		; Set EE_IO High
	
	ldi	Reg0,1			; Standby Pulse min 600us
	rcall	B_Wait1ms			;

	sts	EmitterRevision,FF
	sts	TableRevision,FF

	rcall	B_ReadEmitter

	ldi	Reg1,DeviceTypeError
	sts	DeviceType,Reg1	

	rcall	B_CheckEmitterCRC		; If CRC= Ok, Emmitter is present
	tst	Reg0			;
	breq	B_EmitterTableOk		;

	lds	Reg0,IOExp_InReg0		; Get HWVariant
	andi	Reg0,0x0F			;
	breq	B_End_DeviceType		; If zero, no Alternative from Flash is defined

	cpi	Reg0,1			; Variant WD3000
	breq	B_TableWD3000

	cpi	Reg0,2			; Variant xxx
	breq	B_Table_Var2

	cpi	Reg0,3			; Variant xxx
	breq	B_Table_Var3

	cpi	Reg0,4			; Variant xxx
	breq	B_Table_Var4

	rjmp	B_End_DeviceType

B_TableWD3000:
	ldi	Reg0,MoodSpotIII_WD3000
	rjmp	B_SetDeviceType

B_Table_Var2:
	ldi	Reg0,30
	rjmp	B_SetDeviceType

B_Table_Var3:
	ldi	Reg0,31
	rjmp	B_SetDeviceType

B_Table_Var4:
	ldi	Reg0,32
	rjmp	B_SetDeviceType

B_EmitterTableOk:
	lds	Reg0,EmitterType		;
	tst	Reg0			;
	brne	B_SetDeviceType		;

	ldi	Reg0,MoodspotIIIwf		; EmmiterType 0= MoodspotIIIwf (0x1A)
#endif

B_SetDeviceType:
	sts	DeviceType,Reg0	
B_End_DeviceType:

	ldi	Reg0,NVM_EEMAPEN_bm		; Map EEPROM in data memory
	sts	NVM_CTRLB,Reg0		;

	ldi	zh,high(EEPROM_ProductionData)	; Load start EEPROM Address
	ldi	zl,low(EEPROM_ProductionData)	;

	ld	Reg0,z+
	sts	DeviceID0,Reg0
	ld	Reg0,z+
	sts	DeviceID1,Reg0
	ld	Reg0,z+
	sts	DeviceID2,Reg0
	ld	Reg0,z
	ori	Reg0,0x80
	sts	DeviceID3,Reg0

;* ------------------------------------------------------------------------
;*  Start Interrupts:
;* ------------------------------------------------------------------------

	sts	ReplyTimeout,Zero
	sts	DiscoverReplyDelay,Zero

	cli
	lds	Reg0,PMIC_CTRL		; Enable only LowLevel Interrupts
	andi	Reg0,~(PMIC_MEDLVLEN_bm|PMIC_HILVLEN_bm);
	ori	Reg0,PMIC_LOLVLEN_bm		;
	sts	PMIC_CTRL,Reg0		;

	sei				; Enable Interrupts

;* ------------------------------------------------------------------------
;*  Start of Bootloader Main loop:
;* ------------------------------------------------------------------------

B_MainLoop:
	wdr

;* ------------------------------------------------------------------------
;*  RS485 Transceiver Read/Write Signal Handler:
;* ------------------------------------------------------------------------

	lds	Reg0,IOExp_OutReg1

	sbrc	F_InputPLC,InputPLC
	rjmp	B_EndRWHandler
	
	sbrc	F_IZIReply,IZIReply
	rjmp	B_EndRWHandler

	sbrs	Reg0,Pin_DMX_DE
	rjmp	B_EndRWHandler

	lds	Reg1,USARTD0_STATUS		; Check USARTD0 TXCIF
	sbrs	Reg1,USART_TXCIF_bp		;
	rjmp	B_EndRWHandler		;
	
	andi	Reg0,~(1<<Pin_DMX_DE)		; Set RS485 Transceiver for reading
	sts	IOExp_OutReg1,Reg0		;
B_EndRWHandler:

;* ------------------------------------------------------------------------
;*  Update IO-Expander:
;* ------------------------------------------------------------------------

	lds	Reg1,IOExp_OutReg1_
	cpse	Reg0,Reg1
	rcall	B_IOExpander_Write

;* ------------------------------------------------------------------------
;*  Command from IZI-Link Handler:
;* ------------------------------------------------------------------------

	sbrs	F_IZICommand,IZICommand		; IZI Command received?
	rjmp	B_End_CommandHandler		; 

	sbr	F_SendReply,(1<<SendReply)	; Set flag: SendReply
	lds	Reg1,RXBuffer+6		; Get Command

B_Check_TypeID:
	ldi	yh,high(RXBuffer+1)
	ldi	yl,low(RXBuffer+1)

	ld	Reg0,y+			; Get Command code

	cpi	Reg0,GroupcastLevel2		; Check if command is Level2 Groupcast
	breq	B_CheckGroupcastCommand		;

	lds	Reg2,DeviceType		; Check if command is Device Unicast
	cp	Reg2,Reg0			;
	breq	B_CheckUnicastCommand		;

	cpi	Reg0,Broadcast		; Check if command is Broadcast
	breq	B_GetBroadcastCommand		;

	ori	Reg2,0x80			; Check if command is Spot Groupcast
	cp	Reg2,Reg0			;
	brne	B_CommandNotValid_		;

B_CheckGroupcastCommand:
	cpi	Reg1,Command_Discover		; If command is Discover, ignore Driver ID
	breq	B_GetGroupcastCommand		;

	ld	Reg2,y+			; Check for Groupcast
	cp	Reg2,Zero			;
	ld	Reg2,y+			;
	cpc	Reg2,Zero			;
	ld	Reg2,y+			;
	cpc	Reg2,Zero			;
	ld	Reg2,y			;
	cpc	Reg2,Zero			;
	breq	B_GetGroupcastCommand		;
	
	sbiw	yh:yl,3

	ld	Reg2,y+			; Check for Associated Driver
	lds	Reg0,DriverID3		;
	cp	Reg2,Reg0			;
	ld	Reg2,y+			;
	lds	Reg0,DriverID2		;
	cpc	Reg2,Reg0			;
	ld	Reg2,y+			;
	lds	Reg0,DriverID1		;
	cpc	Reg2,Reg0			;
	ld	Reg2,y			;
	lds	Reg0,DriverID0		;
	cpc	Reg2,Reg0			;
	breq	B_GetGroupcastCommand		;

	rjmp	B_CommandNotValid

B_CheckUnicastCommand:
	ld	Reg2,y+			; Check DeviceID Number
	lds	Reg0,DeviceID3		;
	cp	Reg2,Reg0			;
	ld	Reg2,y+			;
	lds	Reg0,DeviceID2		;
	cpc	Reg2,Reg0			;
	ld	Reg2,y+			;
	lds	Reg0,DeviceID1		;
	cpc	Reg2,Reg0			;
	ld	Reg2,y			;
	lds	Reg0,DeviceID0		;
	cpc	Reg2,Reg0			;
	breq	B_GetUnicastCommand		;

B_CommandNotValid_:
	rjmp	B_CommandNotValid

B_GetGroupcastCommand:
B_GetBroadcastCommand:
	cbr	F_SendReply,(1<<SendReply)	; Clear Flag: SendReply

B_GetUnicastCommand:
	lds	Reg0,RXBuffer		; Get Sequence ID of command
	sts	ReplyBuffer,Reg0		; Copy to ReplyBuffer

	ldi	yh,high(ReplyBuffer+6)
	ldi	yl,low(ReplyBuffer+6)

	st	y+,Reg1			; Copy Command to ReplyBuffer

	ldi	Reg0,1			; 1 Argument bytes
	st	y+,Reg0			;

	ldi	Reg0,Ok			; Store 1 argument
	st	y,Reg0			;
	sbiw	yh:yl,1			; Decrease y pointer

;* ------------------------------------------------------------------------
;* Traffic LED Handler:
;* ------------------------------------------------------------------------

	lds	Reg0,IOExp_OutReg1

	cpi	Reg1,Command_WriteFlashPage
	breq	B_CommandWriteFlash
	cpi	Reg1,Command_WriteFlashPageSecure
	brne	B_NoCommandWriteFlash

B_CommandWriteFlash:
	ori	Reg0,(1<<Pin_LedGreen)		; LED Green Off
	ldi	Reg2,(1<<Pin_LedRed)		; LED Red Toggle
	eor	Reg0,Reg2			;

	rjmp	B_EndTrafficLED
	
B_NoCommandWriteFlash:
	ori	Reg0,(1<<Pin_LedRed)		; LED Red Off
	ldi	Reg2,(1<<Pin_LedGreen)		; LED Green Toggle
	eor	Reg0,Reg2			;

	ldi	Reg2,B_LED_Timeout
	sts	LEDTimeout,Reg2

B_EndTrafficLED:
	sts	IOExp_OutReg1,Reg0

;* ------------------------------------------------------------------------
;*  0x00 NULL Command:
;* ------------------------------------------------------------------------
B_Cmd00:
	cpi	Reg1,Command_NULL		; 0x00 = NULL Command
	brne	B_Cmd00End

	st	y,Zero			; 0 Argument bytes

	lds	Reg0,IOExp_OutReg1		; LED Green On
	andi	Reg0,~(1<<Pin_LedGreen)		;
	sts	IOExp_OutReg1,Reg0		;

	ldi	Reg0,B_LED_Timeout
	sts	LEDTimeout,Reg0

	rjmp	B_ReplyCommandFinished
B_Cmd00End:

;* ------------------------------------------------------------------------
;*  0x01 VersionStateRequest Command:
;* ------------------------------------------------------------------------
B_Cmd01:
	cpi	Reg1,Command_VersionStateRequest	; Version & State Request
	brne	B_Cmd01End

	ldi	Reg0,9			; 9 Argument bytes
	st	y+,Reg0			;

	ldi	Reg0,BTL_Major
	st	y+,Reg0
	ldi	Reg0,BTL_Minor
	st	y+,Reg0

	ldi	zl,low(0x0101*2)		; Application Version address
	ldi	zh,high(0x0101*2)		;

	lpm	Reg0,z+
	st	y+,Reg0
	lpm	Reg0,z
	st	y+,Reg0

	lds	Reg0,EmitterRevision		; Emitter Version
	st	y+,Reg0			;
	lds	Reg0,TableRevision		;
	st	y+,Reg0			;

	ldi	Reg0,StateBootloader		; 0x02 = State= Bootloader
	st	y+,Reg0			;

	ldi	Reg0,B_Protocol_Major
	st	y+,Reg0
	ldi	Reg0,B_Protocol_Minor
	st	y+,Reg0

	rjmp	B_ReplyCommandFinished
B_Cmd01End:

;* ------------------------------------------------------------------------
;*  0x02 JumpToBootloader Command:
;* ------------------------------------------------------------------------
B_Cmd02:
	cpi	Reg1,Command_JumpToBootloader	; Jump to Bootloader
	brne	B_Cmd02End

	rcall	B_SendIZIReplyAndWait		; Send and wait for IZI-Reply to be transmitted

B_Do_FWUpdate1:
	lds	zh,RXBuffer+10		; Get Start address
	lds	zl,RXBuffer+11

	lds	yh,RXBuffer+12		; Get Stop address
	lds	yl,RXBuffer+13

	rcall	B_EraseFlash
	sei				; Enable Interrupts

	rjmp	B_CommandFinished
B_Cmd02End:

;* ------------------------------------------------------------------------
;*  0x03 JumpToApplication Command:
;* ------------------------------------------------------------------------
B_Cmd03:
	cpi	Reg1,Command_JumpToApplication	; 0x03 = Jump to Application
	breq	B_Cmd03_
	rjmp	B_Cmd03End

B_Cmd03_:
	rcall	B_CheckAppCRC

	ldi	zh,high(2*0x0100)		; Start of Application Code
	ldi	zl,low(2*0x0100)		;
	lpm	Reg0,z			; Firmware for this Device?
	cpi	Reg0,Device_Type		;
	breq	B_DeviceType_Ok		;
	ldi	Reg1,nOk
B_DeviceType_Ok:

	cpi	Reg1,Ok
	breq	B_JumpToAppl

	sts	ReplyBuffer+8,Reg1		; Copy result of CheckAPPCRC & DeviceType check
	rjmp	B_ReplyCommandFinished

B_JumpToAppl:
	rcall	B_SendIZIReplyAndWait		; Send and wait for IZI-Reply to be transmitted
	
	cli				; Disable Interrupts

	lds	Reg0,PMIC_CTRL		;
	andi	Reg0,~(PMIC_LOLVLEN_bm|PMIC_MEDLVLEN_bm|PMIC_HILVLEN_bm);
	sts	PMIC_CTRL,Reg0		;

	sts	USARTD0_CTRLA,Zero		; Reset USARTD0 Registers
	sts	USARTD0_CTRLB,Zero		;

	sts	TCC1_INTCTRLA,Zero		;
	sts	TCC1_INTCTRLB,Zero		;

	sts	TCE0_INTCTRLA,Zero		;
	sts	TCE0_INTCTRLB,Zero		;

	sts	TWIE_MASTER_BAUD,Zero		; Stop TWI
	sts	TWIE_MASTER_CTRLA,Zero		;

	lds	Reg0,PMIC_CTRL		; Move interrupt vectors to Application Space
	andi	Reg0,~PMIC_IVSEL_bm		;
	ldi	Reg1,CCP_IOREG_gc		; Write signature to CCP
	out	CPU_CCP,Reg1		;
	sts	PMIC_CTRL,Reg0		; Clear IVSEL

	rjmp	B_JumpToApp			; Jump to Application Reset Vector
B_Cmd03End:

;* ------------------------------------------------------------------------
;*  0x04 CheckAppCRC Command:
;* ------------------------------------------------------------------------
B_Cmd04:
	cpi	Reg1,Command_CheckApplicationCRC	; 0x04 = Check Application CRC
	brne	B_Cmd04End

	rcall	B_CheckAppCRC
	sts	ReplyBuffer+8,Reg1		; Copy result of CheckAppCRC

	rjmp	B_ReplyCommandFinished
B_Cmd04End:

;* ------------------------------------------------------------------------
;*  0x07 LockBaudrate Command:
;* ------------------------------------------------------------------------
B_Cmd07:
	cpi	Reg1,Command_LockBaudrate	; LockBaudrate Command
	brne	B_Cmd07End

	lds	Reg0,RXBuffer+8		; Get Argument
	rcall	B_SetLockbaudTimeout
	rjmp	B_ReplyCommandFinished
B_Cmd07End:

;* ------------------------------------------------------------------------
;*  0x08 Discover Command:
;* ------------------------------------------------------------------------
B_Cmd08:
	cpi	Reg1,Command_Discover		; Discover Command
	brne	B_Cmd08End

	lds	Reg0,WithdrawDiscover		; Device in Discover Withdraw?
	cpse	Reg0,Zero
	rjmp	B_CommandNotValid		; No answer in Withdraw mode

	lds	Reg1,RXBuffer+11		; Get DeviceID[7..0]
	lds	Reg0,DeviceID0		;
	cp	Reg1,Reg0
	lds	Reg1,RXBuffer+10		; Get DeviceID[15..8]
	lds	Reg0,DeviceID1		;
	cpc	Reg1,Reg0
	lds	Reg1,RXBuffer+9		; Get DeviceID[23..16]
	lds	Reg0,DeviceID2		;
	cpc	Reg1,Reg0
	lds	Reg1,RXBuffer+8		; Get DeviceID[31..24]
	lds	Reg0,DeviceID3		;
	cpc	Reg1,Reg0
	brcs	B_Disc_NoReply

B_Disc_Reply:
	lds	Reg2,Random
	cpse	Reg2,Zero			; Delay cannot be 0
	dec	Reg2			;
	inc	Reg2			;

	sts	TCC1_CNT,Zero		; Reset TimerC1 Counter  
	sts	TCC1_CNT+1,Zero		; 

	ldi	Reg1,high(17249)		; 17249= Counter value for 575us for IZIlink Mode
	ldi	Reg0,low(17249)		;

	sbrc	F_IZILink,IZILink
	rjmp	B_SetDelay

	ldi	Reg1,high(47250)		; 47250= Counter value for 1575us for RS485 Mode
	ldi	Reg0,low(47250)		;

B_SetDelay:
	sts	TCC1_PER,Reg0		; Write LowByte to PERL Register
	sts	TCC1_PER+1,Reg1		; Write HighByte to PERH Register
	
	sts	DiscoverReplyDelay,Reg2

B_Disc_NoReply:
	rjmp	B_CommandFinished

B_Cmd08End:

;* ------------------------------------------------------------------------
;*  0x09 Withdraw Command:
;* ------------------------------------------------------------------------
B_Cmd09:
	cpi	Reg1,Command_Withdraw		; Withdraw Command
	brne	B_Cmd09End

	lds	Reg0,RXBuffer+8		; Get Argument
	sts	WithdrawDiscover,Reg0

	rjmp	B_ReplyCommandFinished
B_Cmd09End:

;* ------------------------------------------------------------------------
;*  0x80 WriteFlashPage Command:
;* ------------------------------------------------------------------------
B_Cmd80:
	cpi	Reg1,Command_WriteFlashPage	; 0x80 = WriteFlashPage Command
	brne	B_Cmd80End

	lds	zh,RXBuffer+8		; Flash Address in zh:zl
	lds	zl,RXBuffer+9		;

	ldi	yl,low(RXBuffer+10)		; Pointer to first Data Byte
	ldi	yh,high(RXBuffer+10)		;

	rjmp	B_Do_Cmd8081
B_Cmd80End:

;* ------------------------------------------------------------------------
;*  0x81 WriteFlashPageSecure Command:
;* ------------------------------------------------------------------------
B_Cmd81:
	cpi	Reg1,Command_WriteFlashPageSecure	; 0x81 = WriteFlashPageSecure Command
	brne	B_Cmd81End

	ldi	yl,low(RXBuffer)
	ldi	yh,high(RXBuffer)

	ld	Reg2,y+			; Get SequenceID
	ld	Reg3,y			; Get DeviceTypeID

	adiw	yh:yl,6			; Get number of bytes
	ld	Reg4,y+			;
	inc	Reg4			; Increment because loop starts with byte1

	ldi	Reg1,1			; Set Start Index
B_ConvertCodeLoop:
	inc	Reg2			; Calculate SequenceID+Index
	inc	Reg3			; Calculate DeviceTypeID+Index 

	ld	Reg0,y
	sbrs	Reg1,0
	eor	Reg0,Reg2
	sbrc	Reg1,0
	eor	Reg0,Reg3
	st	y+,Reg0

	inc	Reg1
	cpse	Reg1,Reg4			; Convert nr bytes
	rjmp	B_ConvertCodeLoop

	ld	zl,-y			; Flash Address in zh:zl
	ld	zh,-y			;

	ldi	yl,low(RXBuffer+8)		; Pointer to first Data Byte
	ldi	yh,high(RXBuffer+8)		;

	rjmp	B_Do_Cmd8081

B_Cmd81End:
	rjmp	B_Cmd8081End

;* ------------------------------------------------------------------------
;*  0x80/0x81 WriteFlashPage:
;* ------------------------------------------------------------------------
B_Do_Cmd8081:
	cli

	push	yh			; Save DataStart
	push	yl			;

	push	zh			; Save Flash Start Address
	push	zl			;

	rcall	B_WaitNVMbusy

	ldi	Reg0,NVM_CMD_LOAD_FLASH_BUFFER_gc
	sts	NVM_CMD,Reg0

	lds	Reg0,RXBuffer+7		; Get Number of Bytes
	subi	Reg0,2			; 

	sbrc	Reg0,0			; Convert to Words
	inc	Reg0			;
	lsr	Reg0			;

B_CopyCodeLoop:
	ld	r0,y+
	ld	r1,y+
	spm
	adiw	zh:zl,2
	dec	Reg0
	brne	B_CopyCodeLoop

	pop	zl			; Retrieve Flash Start Address
	pop	zh			;

	ldi	Reg2,NVM_CMD_WRITE_APP_PAGE_gc	; Execute page write
	rcall	B_DoSPM

	rcall	B_WaitNVMbusy

	ldi	Reg0,NVM_CMD_NO_OPERATION_gc	; Clear NVM Command
	sts	NVM_CMD,Reg0		;

	pop	yl			; Retrieve DataStart
	pop	yh			;

	ldi	Reg1,nOk

	lds	Reg0,RXBuffer+7		; Get Number of Bytes
	subi	Reg0,2			;
B_VerifyCodeLoop:
	lpm	r0,z+
	ld	r1,y+
	cpse	r0,r1
	rjmp	B_CodeError

	dec	Reg0
	brne	B_VerifyCodeLoop

	ldi	Reg1,Ok

B_CodeError:
	sts	ReplyBuffer+8,Reg1

	sei
	rjmp	B_ReplyCommandFinished
B_Cmd8081End:

;* ------------------------------------------------------------------------
;*  0x82 WriteProductionData Command:
;* ------------------------------------------------------------------------
B_Cmd82:
	cpi	Reg1,Command_WriteProductionData	; WriteProductionData Command
	brne	B_Cmd82End

	rcall	B_WaitNVMbusy

	ldi	yh,high(RXBuffer+7)		; Pointer to nr of arguments
	ldi	yl,low(RXBuffer+7)		;

	ld	Reg1,y+			; Write 16 bytes
	cpi	Reg1,16			;
	breq	B_Cmd82_			;

	ldi	Reg1,nOk
	sts	ReplyBuffer+8,Reg1
	rjmp	B_ReplyCommandFinished

B_Cmd82_:
	rcall	B_SendIZIReplyAndWait		; Send and wait for IZI-Reply to be transmitted

	cli				; Clear Global Interrupt

	ldi	zh,high(EEPROM_ProductionData)
	ldi	zl,low(EEPROM_ProductionData)

	ldi	Reg1,15			;
B_WriteDataLoop:
	ld	Reg0,y+			; Get data
	rcall	B_WriteEEPROMByte		; Store data
	dec	Reg1
	brne	B_WriteDataLoop

	ld	Reg0,y			; Get 16th byte
	rcall	B_WriteEEPROMLastByte		; Write Checksum
	sei

	rjmp	B_CommandFinished
B_Cmd82End:

;* ------------------------------------------------------------------------
;*  End of IZI-Command Switch:
;* ------------------------------------------------------------------------
	ldi	Reg1,UnknownCommand		; Store 1 argument
	sts	ReplyBuffer+8,Reg1		;

B_ReplyCommandFinished:
	rcall	B_SendIZIReply

B_CommandNotValid:
B_CommandFinished:
	cbr	F_IZICommand,(1<<IZICommand)	; Clear flag: IZICommand
B_End_CommandHandler:

;* ------------------------------------------------------------------------
;*  Timer IRQ Handler:
;* ------------------------------------------------------------------------
	sbrs	F_TimerIRQ,TimerIRQ
	rjmp	B_END_TimerIRQ

	cbr	F_TimerIRQ,(1<<TimerIRQ)

B_Do_TimerIRQ:
;* ------------------------------------------------------------------------
;*  Data fail Timeout:
;* ------------------------------------------------------------------------
 
	sbrc	F_DataValid,DataValid
	rjmp	B_DataOK

	lds	Reg0,LockbaudTimeout
	cpse	Reg0,Zero
B_END_DataTest_:
	rjmp	B_END_DataTest

	lds	Reg0,DataTimeout
	tst	Reg0
	breq	B_DataFault

	dec	Reg0
	sts	DataTimeout,Reg0
	brne	B_END_DataTest_

B_DataFault:
	sbr	F_DataFail,(1<<DataFail)	; Set flag: DataFail
	cbr	F_ValidStart,(1<<ValidStart)	; Clear flag: ValidStart

	lds	Reg0,IOExp_OutReg1		;
	andi	Reg0,~(1<<Pin_LedRed)		; LED Red On
	andi	Reg0,~(1<<Pin_DMX_DE)		; Set RS485 Transceiver for reading

	sbrs	F_InputPLC,InputPLC		; Determine data mode
	rjmp	B_RS485fail			;

B_PLCfail:
	cbr	F_InputPLC,(1<<InputPLC)	; Clear flag: InputPLC

	andi	Reg0,~(1<<Pin_PLC485)		; Switch to RS485
	sts	IOExp_OutReg1,Reg0		;

	rjmp	B_ResetTimeout

B_RS485fail:
	sbr	F_InputPLC,(1<<InputPLC)	; Set flag: InputPLC

	ori	Reg0,(1<<Pin_PLC485)		; Switch to SIG60
	sts	IOExp_OutReg1,Reg0		;

	rjmp	B_ResetTimeout

B_DataOK:
	sbrs	F_DataFail,DataFail
	rjmp	B_DataOK_

	cbr	F_DataFail,(1<<DataFail)	; Clear flag: DataFail

	lds	Reg0,IOExp_OutReg1		; LED Red Off
	ori	Reg0,(1<<Pin_LedRed)		;
	sts	IOExp_OutReg1,Reg0		;
B_DataOK_:
	cbr	F_DataValid,(1<<DataValid)	; Clear flag: DataValid

	lds	Reg0,LockbaudTimeout		; Reset Lockbaud Timeout Counter
	rcall	B_SetLockbaudTimeout		;

B_ResetTimeout:
	ldi	Reg0,Data_Timeout		; Reset Timeout Counter
	sts	DataTimeout,Reg0		;
B_END_DataTest:

;* ------------------------------------------------------------------------
;*  Lock Baudrate Timeout:
;* ------------------------------------------------------------------------

	lds	Reg1,LockbaudTimeoutH
	lds	Reg0,LockbaudTimeoutL

	cp	Reg0,Zero
	cpc	Reg1,Zero
	breq	B_END_LockbaudTimeout

	sbiw	Reg1:Reg0,1
	sts	LockbaudTimeoutH,Reg1
	sts	LockbaudTimeoutL,Reg0
	brne	B_END_LockbaudTimeout

	sts	LockbaudTimeout,Zero
B_END_LockbaudTimeout:

;* ------------------------------------------------------------------------
;*  Traffic LED Timeout:
;* ------------------------------------------------------------------------

	lds	Reg0,LEDTimeout
	tst	Reg0
	breq	B_End_LEDTimeout

	dec	Reg0
	sts	LEDTimeout,Reg0
	brne	B_End_LEDTimeout

	lds	Reg0,IOExp_OutReg1		; LED Green Off
	ori	Reg0,(1<<Pin_LedGreen)		;
	sts	IOExp_OutReg1,Reg0		;
B_End_LEDTimeout:

B_END_TimerIRQ:
	lds	Reg0,Random
	lds	Reg1,DeviceID0
	add	Reg0,Reg1
	sts	Random,Reg0

;* ------------------------------------------------------------------------

	rjmp	B_MainLoop

;* ------------------------------------------------------------------------
;*  Program start from RESET:
;* ------------------------------------------------------------------------

B_BootReset:
	wdr
	clr	Zero

; Watchdog is set by fuse bit settings.

	ldi	Reg0,high(RAMEND)		; Set StackPointer
	out	CPU_SPH,Reg0		;
	ldi	Reg0,low(RAMEND)		;
	out	CPU_SPL,Reg0		;

;* ------------------------------------------------------------------------
;*  Set Clock Registers:
;*  External Crystal Oscillator= 4MHz
;*  CLKper4=120MHz, CLKper2=30Mhz, CLKper=30Mhz, CLKcpu=30MHz
;* ------------------------------------------------------------------------

	ldi	Reg0,OSC_FRQRANGE0_bm		; Set Crystal range to 2-9MHz
	sts	OSC_XOSCCTRL,Reg0		;

	ldi	Reg0,CLK_PSBCDIV1_bm		; PrescalerA Div/1, PrescalerB Div/4, PrescalerC Div/1
	ldi	Reg1,CCP_IOREG_gc		; Write signature to CCP
	out	CPU_CCP,Reg1		;
	sts	CLK_PSCTRL,Reg0		;

	lds	Reg0,OSC_CTRL		; Enable External Oscillator
	ori	Reg0,OSC_XOSCEN_bm		;
	sts	OSC_CTRL,Reg0		;

	ldi	Reg0,OSC_PLLSRC1_bm|OSC_PLLSRC0_bm	; Set PLL Source to XOSC
	ori	Reg0,30			; Set PLL Multiplication Factor to 30
	sts	OSC_PLLCTRL,Reg0		;

B_Wait_XOSCRDY:				; Wait for External oscillator to stabilize
	lds	Reg0,OSC_STATUS		;
	sbrs	Reg0,OSC_XOSCRDY_bp		;
	rjmp	B_Wait_XOSCRDY		;

	lds	Reg0,OSC_CTRL		; Enable PLL
	ori	Reg0,OSC_PLLEN_bm		;
	sts	OSC_CTRL,Reg0		;

B_Wait_PLLRDY:				; Wait for PLL to stabilize
	lds	Reg0,OSC_STATUS		;
	sbrs	Reg0,OSC_PLLRDY_bp		;
	rjmp	B_Wait_PLLRDY		;

	ldi	Reg0,CLK_SCLKSEL2_bm		; Set SCLKSEL bitmask for PLL
	ldi	Reg1,CCP_IOREG_gc		; Write signature to CCP
	out	CPU_CCP,Reg1		;
	sts	CLK_CTRL,Reg0		; Set SCLKSEL to PLL


;* ------------------------------------------------------------------------
;*  Check Watchdog reset counter
;* ------------------------------------------------------------------------

B_Check_WDRCount:
	ldi	zh,high(WDRCount1)
	ldi	zl,low(WDRCount1)

	ld	Reg0,z+			; Get WDRCount1
	ld	Reg1,z+			; Get WDRCount2
	ld	Reg2,z			; Get WDRChecksum

	cpse	Reg1,Reg0
	rjmp	B_ReseTrueWDRCount
	
	add	Reg2,Reg0
	add	Reg2,Reg1

	cpi	Reg2,0xFF
	breq	B_IncremenTrueWDRCount

B_ReseTrueWDRCount:
	clr	Reg0
	ser	Reg2

B_IncremenTrueWDRCount:	
	inc	Reg0
	sub	Reg2,Reg0
	sub	Reg2,Reg0

B_StoreWDRCount:
	st	z,Reg2			; Store WDRCount1
	st	-z,Reg0			; Store WDRCount2
	st	-z,Reg0			; Store WDRChecksum
	
;* ------------------------------------------------------------------------
;*  Check Application ok:
;* ------------------------------------------------------------------------

	lds	Reg0,WDRCount1		; Jump to bootloader if 8 Watchdog resets occurred
	sbrc	Reg0,3
	rjmp	B_StartBootLoader

B_WDR_Check_Ok:
	rcall	B_CheckAppCRC		; Check Firmware CRC
	cpse	Reg1,Zero
B_Reset_:
	rjmp	B_Reset

B_CRC_Check_Ok:
	ldi	zh,high(2*0x0100)		; Start of Application Code
	ldi	zl,low(2*0x0100)		;
	lpm	Reg0,z			; Firmware for MoodSpotIII?
	cpi	Reg0,Device_Type		;
	brne	B_Reset_			;

B_JumpToApp:
	jmp	0x0000			; Jump to Application Reset Vector

;* ------------------------------------------------------------------------
;*  Function  :WriteEEPROMByte
;*  Purpose   :Write single byte to EEPROM
;*  Arguments :zh:zl EEPROM Address, Reg0=Data
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

B_WriteEEPROMByte:
	st	z+,Reg0			; Store Byte

	mov	Reg0,zl			; Page Full?
	andi	Reg0,0x1F			;
	cpse	Reg0,Zero			;
	ret				;

	sbiw	zh:zl,0x20			; Move Pointer to Page Start
	rcall	B_EEPROM_WritePage		; 
	adiw	zh:zl,0x20			; Restore Pointer

	ret

;* ------------------------------------------------------------------------
;*  Function  :WriteEEPROMLastByte
;*  Purpose   :Write single byte to EEPROM and Write Page
;*  Arguments :zh:zl EEPROM Address, Reg0=Data
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_WriteEEPROMLastByte:
	st	z,Reg0			; Store Byte

	andi	zl,0xE0			; Write Page
	rcall	B_EEPROM_WritePage		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :EEPROM_WritePage/WaitNVMbusy
;*  Purpose   :-
;*  Arguments :zh:zl= EEPROM Page Start Address
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_EEPROM_WritePage:
	push	zh
	push	zl

	sts	NVM_ADDR2,Zero		; EEPROM start
	sts	NVM_ADDR1,zh		;
	sts	NVM_ADDR0,zl		;

	ldi	zl,NVM_CMD_ERASE_WRITE_EEPROM_PAGE_gc; Issue Erase/Write Command
	sts	NVM_CMD,zl			;

	ldi	zl,NVM_CMDEX_bm
	ldi	zh,CCP_IOREG_gc		; Write signature to CCP
	out	CPU_CCP,zh			;
	sts	NVM_CTRLA,zl

	ldi	zl,NVM_CMD_NO_OPERATION_gc	; Clear NVM Command
	sts	NVM_CMD,zl			;

	pop	zl
	rjmp	B_WaitNVMbusy_

;* ------------------------------------------------------------------------

B_WaitNVMbusy:
	push	zh

B_WaitNVMbusy_:
	lds	zh,NVM_STATUS		; Check for NVM Command complete
	sbrc	zh,NVM_NVMBUSY_bp		;
	rjmp	B_WaitNVMbusy_		;

	pop	zh

	ret

;* ------------------------------------------------------------------------
;*  Function  :CheckEmitterCRC
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :Reg0=0 if CRC Ok
;* ------------------------------------------------------------------------

B_CheckEmitterCRC:
	ldi	yh,high(EmitterType)
	ldi	yl,low(EmitterType)

	ldi	Reg1,high(64+(4*256))		; Get total Table Size
	ldi	Reg0,low(64+(4*256))		;

	lds	Reg2,Key
	cpi	Reg2,0xAB
	brne	B_CheckEmitterCRC_
	lds	Reg2,Key+1
	cpi	Reg2,0xBA
	brne	B_CheckEmitterCRC_

	ldi	Reg1,high(64+(4*256)+2+32+32+64)	; Get total ExtendedTable
	ldi	Reg0,low(64+(4*256)+2+32+32+64)	;

B_CheckEmitterCRC_:
	mov	Reg4,FF			; Init Checksum
	mov	Reg3,FF			;

B_CheckEmitterCRCLoop:
	ld	Reg2,y+
	sub	Reg3,Reg2
	sbc	Reg4,Zero
	sbiw	Reg1:Reg0,1
	brne	B_CheckEmitterCRCLoop

	ld	Reg2,y+			; Get CRC
	ld	Reg1,y			;

	cp	Reg1,Reg3
	cpc	Reg2,Reg4
	breq	B_End_CheckEmitterCRC
	inc	Reg0

B_End_CheckEmitterCRC:
	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIO_SendCommand
;*  Purpose   :-
;*  Arguments :yh:yl= Writebuffer, Reg0= Nr Bytes
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_UNIO_SendCommand:
	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO High
	sts	PortDIRCLR_EE_IO,Reg1		;

	ldi	Reg1,100			; Start Header Setup 10us
B_UNIO_EXEStartHeaderSetup:			;
	dec	Reg1			;
	brne	B_UNIO_EXEStartHeaderSetup	;

	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortDIRSET_EE_IO,Reg1		;

	ldi	Reg1,50			; Start Header Low Pulse 5us
B_UNIO_EXEStartHeaderLow:			;
	dec	Reg1			;
	brne	B_UNIO_EXEStartHeaderLow	;

B_UNIO_WriteDataLoop1:				; Send Reg0 Bytes
	ld	Reg3,z+			; Load data
	rcall	B_UNIO_SendByte		;
	dec	Reg0
	breq	B_UNIO_WriteNoMAK1

B_UNIO_WriteMAK1:
	rcall	B_UNIOwrite1		; Send MAK
	rcall	B_UNIOwait1			; Wait 1 Cycle
	rcall	B_UNIOread			; Read SAK

	rjmp	B_UNIO_WriteDataLoop1		; Loop until all bytes send

B_UNIO_WriteNoMAK1:
	rcall	B_UNIOwrite0		; Send NoMAK
	rcall	B_UNIOwait1			; Wait 1 Cycle
	rcall	B_UNIOread			; Read SAK

	lds	Reg1,UNIOwriteBuffer+2		; Status Write check
	cpi	Reg1,UNIO_C_WRSR		;
	brne	B_End_UNIO_SendCommand		;

	ldi	Reg0,6
	rcall	B_Wait1ms

B_End_UNIO_SendCommand:
	ret

;* ------------------------------------------------------------------------

B_UNIO_SendByte:
	ldi	Reg1,8			; Send 8 bits
B_UNIO_SendByteLoop:
	sbrs	Reg3,7			; Send bit	
	rcall	B_UNIOwrite0		;
	sbrc	Reg3,7			;	
	rcall	B_UNIOwrite1		;

	rol	Reg3
	dec	Reg1
	brne	B_UNIO_SendByteLoop		; Loop until all bits send

	ret

;* ------------------------------------------------------------------------
;*  Function  :ReadTableFromFlash
;*  Purpose   :-
;*  Arguments :zh:zl Address in Flash
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_ReadTableFromFlash:
	ldi	yh,high(EmitterType)
	ldi	yl,low(EmitterType)

	ldi	Reg1,high(64+(4*256)+2+32+32+64+2)		; 64 Settings, 4x256 ColorTable, 2CRC, 32 Monitor, 32 Config, 4*16 Modes, 2 ExtCRC
	ldi	Reg0,low(64+(4*256)+2+32+32+64+2)

B_CopyEmitter:
	lpm	Reg2,z+
	st	y+,Reg2
	sbiw	Reg1:Reg0,1
	brne	B_CopyEmitter

	ret

;* ------------------------------------------------------------------------
;*  Function  :ReadEmitter
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_ReadEmitter:
	ldi	zh,high(EmitterType)		; Set Destination Pointer
	ldi	zl,low(EmitterType)		;

	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortCLR_EE_IO,Reg1		;
	sts	PortDIRSET_EE_IO,Reg1		;

	ldi	Reg0,10			; Pre Standby Pulse 10us
	rcall	B_Wait1us			;

	sts	PortDIRCLR_EE_IO,Reg1		; Set EE_IO High

	ldi	Reg0,1			; Standby Pulse min 600us
	rcall	B_Wait1ms			;

	ldi	yh,high(UNIOwriteBuffer)
	ldi	yl,low(UNIOwriteBuffer)

	ldi	Reg0,UNIO_Start		; Set Start Header
	st	y+,Reg0			;

	ldi	Reg0,UNIO_Slave		; Set Device Address
	st	y+,Reg0			;

	ldi	Reg0,UNIO_C_READ		; Command Read
	st	y+,Reg0			;

	ldi	Reg1,high(EmitterEEPROM_Parameters)	; Set UNIO Start Address
	ldi	Reg0,low(EmitterEEPROM_Parameters)	; 
	st	y+,Reg1			;
	st	y+,Reg0			;

	sbiw	yh:yl,5

	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE_IO Low
	sts	PortDIRSET_EE_IO,Reg0		;

	ldi	Reg1,50			; Start Header Low Pulse 5us
B_UNIO_ReadStartHeaderLow:			;
	dec	Reg1			;
	brne	B_UNIO_ReadStartHeaderLow	;

	ldi	Reg0,5			; Send 5 Bytes
B_UNIO_ReadDataLoop1:
	ld	Reg3,y+			; Load data
	rcall	B_UNIO_SendByte		;
	rcall	B_UNIOwrite1		; Send MAK
	rcall	B_UNIOwait1			; Wait 1 Cycle
	rcall	B_UNIOread			; Read (No)SAK
	dec	Reg0
	brne	B_UNIO_ReadDataLoop1

	ldi	Reg1,high(16+64+(4*256)+2+32+32+64+2); Set Read nr. of Bytes
	ldi	Reg0,low(16+64+(4*256)+2+32+32+64+2);
B_UNIO_ReadDataLoop2:
	rcall	B_UNIO_ReadByte
	st	z+,Reg3			; Store new data
	sbiw	Reg1:Reg0,1
	cp	Reg0,Zero
	cpc	Reg1,Zero
	breq	B_UNIO_ReadNoMAK2

B_UNIO_ReadMAK2:
	rcall	B_UNIOwrite1		; Send MAK
	rcall	B_UNIOwait1			; Wait 1 Cycle
	rcall	B_UNIOread			; Read (No)SAK
	rjmp	B_UNIO_ReadDataLoop2		; Loop until all bytes send

B_UNIO_ReadNoMAK2:
	rcall	B_UNIOwrite0		; Send NoMAK
	rcall	B_UNIOwait1			; Wait 1 Cycle
	rcall	B_UNIOread			; Read (No)SAK

	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE Pin Input for Switch Function
	sts	PortDIRCLR_EE_IO,Reg0		;

	ret

;* ------------------------------------------------------------------------

B_UNIO_ReadByte:
	push	Reg0
	push	Reg1
	ldi	Reg0,8			; Read 8 bits

B_UNIO_ReadByteLoop:
	rcall	B_UNIOread			; Read bit
	rol	Reg3
	lds	Reg1,UNIObitRead
	cpi	Reg1,0x0F
	in	Reg1,CPU_SREG
	bst	Reg1,CPU_Z_bp
	bld	Reg3,0

	dec	Reg0
	brne	B_UNIO_ReadByteLoop		; Loop until all bits read

	pop	Reg1
	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIOwrite1/UNIOwrite0
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_UNIOwrite1:
	push	Reg0
	ldi	Reg0,0x0F			; Send 1
	rjmp	B_UNIOwrite_

B_UNIOwrite0:
	push	Reg0
	ldi	Reg0,0xF0			; Send 0

B_UNIOwrite_:
	cbr	F_SecByte,(1<<SecByte)		;
	sts	UNIObitWrite,Reg0		;

B_UNIOwaitWrite:
	lds	Reg0,UNIObitWrite
	cpse	Reg0,Zero
	rjmp	B_UNIOwaitWrite

	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIOread
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_UNIOread:
	sts	UNIObitRead,Zero
	cbr	F_SecByte,(1<<SecByte)	
	sbr	F_UNIOReadbit,(1<<UNIOReadbit)

B_UNIOread_:
	sbrc	F_UNIOReadbit,UNIOReadbit
	rjmp	B_UNIOread_

	ret

;* ------------------------------------------------------------------------
;*  Function  :UNIOwait1
;*  Purpose   :Wait one bittime when switching from Write to Read
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_UNIOwait1:
	sts	UNIOwait,FF
	ret
	
;* ------------------------------------------------------------------------
;*  Function  :SetLockbaudTimeout
;*  Purpose   :-
;*  Arguments :Reg0= Timeout (sec)
;*  Uses      :Reg1, R1:R0
;*  Returns   :LockbaudTimeoutH:LockbaudTimeoutL
;* ------------------------------------------------------------------------

B_SetLockbaudTimeout:
	sts	LockbaudTimeout,Reg0		;

	ldi	Reg1,50			; Reset Lockbaud Timeout Counters
	mul	Reg0,Reg1			;
	sts	LockbaudTimeoutL,R0		;
	sts	LockbaudTimeoutH,R1		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :Wait1ms
;*  Purpose   :Wait Reg0 milliseconds
;*  Arguments :Reg0
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_Wait1ms:	
	push	Reg1
	push	Reg2
B_Wait1ms_:
	ldi	Reg2,238
B_Wait1ms__:	
	ldi	Reg1,41
B_Wait1ms___:	
	dec	Reg1
	brne	B_Wait1ms___
	dec	Reg2
	brne	B_Wait1ms__
	dec	Reg0
	brne	B_Wait1ms_

	pop	Reg2
	pop	Reg1

	ret

;* ------------------------------------------------------------------------
;*  Function  :Wait1us
;*  Purpose   :Wait Reg0 microseconds
;*  Arguments :Reg0
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_Wait1us:	
	push	Reg1
B_Wait1us_:
	ldi	Reg1,10
B_Wait1us__:
	dec	Reg1
	brne	B_Wait1us__
	dec	Reg0
	brne	B_Wait1us_

	pop	Reg1
	ret

;* ------------------------------------------------------------------------
;*  Function  :EraseFlash
;*  Purpose   :Erase Flash pages from zh:zl to and including yh:yl
;*  Arguments :zh:zl yh:yl
;*  Uses      :Reg0, Reg2
;*  Returns   :-
;* ------------------------------------------------------------------------

B_EraseFlash:
	cp	zl,yl			; Do not erase if Start=Stop
	cpc	zh,yh			;
	breq	B_End_EraseFlash		;

	cli				; Disable Interrupts
	andi	zl,0x80			; Pointer to page start	

B_EraseFlashloop:
	ldi	Reg2,NVM_CMD_ERASE_APP_PAGE_gc	; Application Page erase (0x22)
	rcall	B_DoSPM			;

	ldi	Reg0,PAGESIZE*2		; Advance pointer to next page
	add	zl,Reg0			;
	adc	zh,Zero			;

	cp	yl,zl
	cpc	yh,zh
	brcc	B_EraseFlashloop		;

	ldi	Reg0,NVM_CMD_NO_OPERATION_gc	; Clear NVM Command
	sts	NVM_CMD,Reg0		;

B_End_EraseFlash:
	ret

;* ------------------------------------------------------------------------
;*  Function  :CheckAppCRC
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0,Reg1,Reg2,Reg3
;*  Returns   :Reg1
;* ------------------------------------------------------------------------
B_CheckAppCRC:
#ifdef CRC_Off
	ldi	Reg1,Ok
	ret
#else
	ldi	zl,low(0x0102*2)
	ldi	zh,high(0x0102*2)

	lpm	yh,z+			; CRC address location
	lpm	yl,z			;

	clr	zh			; CRC check start address (0x0000)
	clr	zl			;

	ser	Reg2			; Init 16bit Checksum counter Reg2:Reg0
	ser	Reg0			;
	
	ldi	Reg1,nOk

B_CRCloop:
	lpm	Reg3,z+			; Get byte from flash

	sub	Reg0,Reg3			; Subtract from Checksum counter
	sbc	Reg2,Zero			;

	cp	yl,zl			; Check for Section end (=CRC location)
	cpc	yh,zh			;
	brne	B_CRCloop			;

	lpm	Reg3,z+			; Get CRC highbyte
	cp	Reg3,Reg2
	lpm	Reg3,z			; Get CRC lowbyte
	cpc	Reg3,Reg0
	brne	B_CRC_NotOk

	ldi	Reg1,Ok

B_CRC_NotOk:
	ret
#endif

;* ------------------------------------------------------------------------
;*  Function  :IOExpander_Write
;*  Purpose   :Write Output Register1 of IO Expander
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

B_IOExpander_Write:
	push	Reg0
;	push	xh
;	push	xl	

	ldi	xh,high(TWI_WriteBuffer)	; Set Command Byte
	ldi	xl,low(TWI_WriteBuffer)		;
	ldi	Reg0,IOExp_Out1		;
	st	x+,Reg0			;
	lds	Reg0,IOExp_OutReg1
	sts	IOExp_OutReg1_,Reg0		;
	st	x,Reg0			; Set Data
	sbiw	xh:xl,1			; Restore Write Pointer

	ldi	Reg0,3			; Write 3 bytes (incl. Slave Address)
	sts	TWIWrite,Reg0		;

	sts	TWIRead,Zero		; Read 0 bytes

	rcall	B_TWI_EXE

B_End_IOExpander_Write:
;	pop	xl
;	pop	xh
	pop	Reg0
	ret

;* ------------------------------------------------------------------------
;*  Function  :TWI_Exe
;*  Purpose   :-
;*  Arguments :TWIWrite,TWIRead, xh:xl= Writebuffer yh:yl= Readbuffer
;*  Uses      :-
;*  Returns   :Readbuffer
;* ------------------------------------------------------------------------

B_TWI_Exe:
	push	Reg0
	push	Reg1

	ldi	Reg0,TWI_MASTER_BUSSTATE0_bm	; Force TWI to Idle
	sts	TWIE_MASTER_STATUS,Reg0		;

B_TWI_Wait_READY:				; Wait for STATUS= IDLE
	lds	Reg0,TWIE_MASTER_STATUS		;
	sbrc	Reg0,TWI_MASTER_BUSSTATE1_bp	;
	rjmp	B_TWI_Wait_READY		;
	sbrs	Reg0,TWI_MASTER_BUSSTATE0_bp	;
	rjmp	B_TWI_Wait_READY		;

	ldi	Reg0,Slave_TCA9555		; Load Slave Address into Data Register
	sts	TWIE_MASTER_ADDR,Reg0		; Send START condition and Slave Address

B_TWI_Wait_START:
	lds	Reg0,TWIE_MASTER_STATUS		; Wait for START condition to be transmitted
	sbrs	Reg0,TWI_MASTER_WIF_bp		; 
	rjmp	B_TWI_Wait_START		;

	sbrc	Reg0,TWI_MASTER_ARBLOST_bp
	rjmp	B_TWI_ArbitrationLost

	sbrc	Reg0,TWI_MASTER_BUSERR_bp
	rjmp	B_TWI_BusError

	sbrc	Reg0,TWI_MASTER_RXACK_bp
	rjmp	B_TWI_Error

B_TWI_START_Ok:
	lds	Reg1,TWIWrite		; Get nr of bytes to be transmitted (incl Slave Address)
	dec	Reg1			; Slave Address was allready transmitted

B_TWI_WriteDataLoop:
	ld	Reg0,x+			; Load data into Data Register
	sts	TWIE_MASTER_DATA,Reg0		;

B_TWI_Wait_WrData:
	lds	Reg0,TWIE_MASTER_STATUS		; Wait for data to transmit and
	sbrs	Reg0,TWI_MASTER_WIF_bp		; ACK/NACK to receive
	rjmp	B_TWI_Wait_WrData		;

	sbrc	Reg0,TWI_MASTER_ARBLOST_bp
	rjmp	B_TWI_ArbitrationLost

	sbrc	Reg0,TWI_MASTER_BUSERR_bp
	rjmp	B_TWI_BusError

	sbrc	Reg0,TWI_MASTER_RXACK_bp
	rjmp	B_TWI_Error

	dec	Reg1			; All data transmitted?
	brne	B_TWI_WriteDataLoop		;

	lds	Reg1,TWIRead		; Get nr of bytes to be received
	tst	Reg1
	brne	B_TWI_RX
	
	rjmp	B_TWI_STOP

B_TWI_RX:
	ldi	Reg0,Slave_TCA9555		; Load Slave Address into Data Register
	inc	Reg0			; Set Read bit
	sts	TWIE_MASTER_ADDR,Reg0		; Send Repeated START condition and Slave Address

B_TWI_ReadDataLoop:
B_TWI_Wait_RdData:
	lds	Reg0,TWIE_MASTER_STATUS		; Wait for data to be received
	sbrs	Reg0,TWI_MASTER_RIF_bp		; 
	rjmp	B_TWI_Wait_RdData		;

	lds	Reg0,TWIE_MASTER_DATA		; Read data from Data Register
	st	y+,Reg0			; Store data

	cpi	Reg1,1
	breq	B_TWI_Read_LastByte

	ldi	Reg0,TWI_MASTER_CMD1_bm		; Send ACK & receive next byte
	sts	TWIE_MASTER_CTRLC,Reg0		;

	dec	Reg1			; Decrement counter
	rjmp	B_TWI_ReadDataLoop		;

B_TWI_Read_LastByte:
	ldi	Reg0,TWI_MASTER_ACKACT_bm|TWI_MASTER_CMD1_bm|TWI_MASTER_CMD0_bm; Send NACK & STOP
	sts	TWIE_MASTER_CTRLC,Reg0

	rjmp	B_END_TWI

B_TWI_ArbitrationLost:
B_TWI_BusError:
	sts	TWIE_MASTER_STATUS,Reg0		; Clear Flags
B_TWI_Error:
B_TWI_STOP:
	ldi	Reg0,TWI_MASTER_CMD1_bm|TWI_MASTER_CMD0_bm; Send STOP condition
	sts	TWIE_MASTER_CTRLC,Reg0

B_END_TWI:
	pop	Reg1
	pop	Reg0

	ret

;* ------------------------------------------------------------------------
;*  Function  :USART_RX
;*  Purpose   :BootLoader USART Receive Interrupt
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_USART_RX:
	in	TmpSREGL,CPU_SREG
	push	Reg0
	push	Reg1
	push	Reg2
	push	yh
	push	yl

;* ------------------------------------------------------------------------
;*  IZI-Link Protocol Interpreter:
;* ------------------------------------------------------------------------

	lds	yl,RX_yl
	lds	yh,RX_yh
	
	lds	Reg0,USARTD0_DATA		; Read received data
	lds	Reg2,DataCount

	lds	Reg1,DiscoverReplyDelay
	tst	Reg1
	brne	B_USART_CheckStartReply
	
	lds	Reg1,ReplyTimeout
	tst	Reg1
	breq	B_UART_CheckCommandPending

B_USART_CheckStartReply:
	cpi	Reg0,ReplyStart		; Check for Other device StartOfReply ('@' or 0x00)
	breq	B_Stop_Discover		;
	cpi	Reg0,Preamble		;
	brne	B_USART_CheckStart		;

B_Stop_Discover:
	sts	DiscoverReplyDelay,Zero
	sts	ReplyTimeout,Zero
	cbr	F_IZIReply,(1<<IZIReply)	; Clear Flag: IZIReply

	sts	TCC1_CNT,Zero		; Reset TimerC1 Counter  
	sts	TCC1_CNT+1,Zero		; 

	ldi	Reg0,low(29999)		; 29999= Counter value for 1ms
	sts	TCC1_PER,Reg0		; Write LowByte to PERL Register
	ldi	Reg0,high(29999)		;
	sts	TCC1_PER+1,Reg0		; Write HighByte to PERH Register

	rjmp	B_USART_Done

B_UART_CheckCommandPending:
	sbrc	F_IZICommand,IZICommand
	rjmp	B_USART_Done	

	sbrc	F_IZIReply,IZIReply
	rjmp	B_USART_Done

B_USART_CheckStart:
	cpi	Reg0,DataStart		; Check for Data StartOfFrame
	breq	B_USART_StartData

	cpi	Reg0,CommandStart		; Check for Command StartOfFrame
	breq	B_USART_StartData

	sbrs	F_ValidStart,ValidStart		; 
	rjmp	B_USART_Error	

	lds	Reg1,FrameSize
	inc	Reg1
	cpse	Reg2,Reg1
	rjmp	B_Receive_Data

B_Receive_Stop:
	cpi	Reg0,EndOfFrame
	breq	B_Receive_Stop_
	rjmp	B_USART_Error

B_Receive_Stop_:
	sbr	F_DataValid,(1<<DataValid)	; Set Flag: DataValid

	lds	Reg0,StartByte
	cpi	Reg0,CommandStart
	breq	B_Stop_Command

B_Stop_Data:
	sbr	F_LEDdata,(1<<LEDdata)		; Set Flag: LEDdata
	rjmp	B_USART_Done

B_Stop_Command:
	sbr	F_IZICommand,(1<<IZICommand)	; Set Flag: IZICommand
	rjmp	B_USART_Done

B_USART_StartData:
	sts	FrameSize,FF		; Initial FrameSize to max
	sts	Checksum,FF			; Reset Checksum

	sts	StartByte,Reg0		; Store StartByte
	sbr	F_ValidStart,(1<<ValidStart)	; Set Flag: ValidStart

	ldi	Reg0,1
	sts	DataCount,Reg0	

	cbr	F_SecByte,(1<<SecByte)		; Clear Flag: SecByte

	ldi	yh,high(RXBuffer)		; Set pointer for received data
	ldi	yl,low(RXBuffer)		;

	rjmp	B_USART_End

B_Receive_Data:
	sbrc	F_SecByte,SecByte		; 
	rjmp	B_Receive_2ndByte		;

B_Receive_1stByte:
	sts	FirstByte,Reg0
	sbr	F_SecByte,(1<<SecByte)		; Set Flag: SecByte
	
	rjmp	B_USART_End

B_Receive_2ndByte:
	lds	Reg1,FirstByte
	cbr	F_SecByte,(1<<SecByte)		; Clear Flag: SecByte

B_ASCII2Bin:
	subi	Reg1,0x30			; 0x30= '0'
	brcs	B_USART_Error

	cpi	Reg1,10
	brcs	B_MSB_Ok

	subi	Reg1,7

	cpi	Reg1,10
	brcs	B_USART_Error 

	cpi	Reg1,16
	brcc	B_USART_Error 
B_MSB_Ok:

	swap	Reg1

	subi	Reg0,0x30			; 0x30= '0'
	brcs	B_USART_Error

	cpi	Reg0,10
	brcs	B_LSB_Ok

	subi	Reg0,7

	cpi	Reg0,10
	brcs	B_USART_Error 

	cpi	Reg0,16
	brcc	B_USART_Error 

B_LSB_Ok:
	add	Reg0,Reg1

	lds	Reg1,FrameSize
	cp	Reg1,Reg2
	breq	B_Receive_Checksum

	cpi	yl,low(RXBuffer+RXBufferSize)
	brne	B_USARTRX_StoreData
	cpi	yh,high(RXBuffer+RXBufferSize)
	breq	B_USART_Error

B_USARTRX_StoreData:
	st	y+,Reg0			; Store Data

	inc	Reg2			; Increment DataCount
	sts	DataCount,Reg2		;

	lds	Reg1,Checksum		; Subtract data from Checksum
	sub	Reg1,Reg0			;
	sts	Checksum,Reg1		;

	lds	Reg1,StartByte
	cpi	Reg1,DataStart
	breq	B_USART_End

B_Check_Framesize:
	ldi	Reg1,9			; 8th byte is nr. of arguments. (DataCount was already incremented)
	cp	Reg2,Reg1
	brne	B_USART_End

	subi	Reg0,(256-9)		; Framesize with 0 arguments is 9 bytes (incl. Checksum)
	sts	FrameSize,Reg0		; Store Updated FrameSize

	rjmp	B_USART_End

B_Receive_Checksum:
	inc	Reg2			; Increment DataCount
	sts	DataCount,Reg2		;

	lds	Reg1,Checksum
	cpse	Reg0,Reg1

B_USART_Error:
B_USART_Done:
	cbr	F_ValidStart,(1<<ValidStart)	; Clear flag: ValidStart

B_USART_End:
	sts	RX_yl,yl
	sts	RX_yh,yh

	pop	yl
	pop	yh
	pop	Reg2
	pop	Reg1
	pop	Reg0
	out	CPU_SREG,TmpSRegL

	reti

;* ------------------------------------------------------------------------
;*  Function  :DoSPM
;*  Purpose   :-
;*  Arguments :Reg2: data to NVM_CMD
;*  Uses      :Reg1
;*  Returns   :-
;* ------------------------------------------------------------------------

B_DoSPM:
	rcall	B_WaitNVMbusy
	
	sts	NVM_CMD,Reg2
	ldi	Reg1,CCP_SPM_gc		; Write signature to CCP
	out	CPU_CCP,Reg1		;			
	spm

	ret

;* ------------------------------------------------------------------------
;*  Function  :SendIZIReply
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

B_SendIZIReply:
	sbrs	F_SendReply,SendReply		; Broadcast Command received?
	ret				; No answer for Broadcast Command

B_SendIZIReply_:
	sbr	F_IZIReply,(1<<IZIReply)	; Set flag: IZIReply

	sts	TCC1_CNT,Zero		; Reset Timer Counter
	sts	TCC1_CNT+1,Zero		;

	ldi	Reg0,Reply_TimeoutPLC		; Set ReplyTimeout
	sbrs	F_InputPLC,InputPLC		;
	ldi	Reg0,Reply_Timeout485		;
	sts	ReplyTimeout,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :SendIZIReplyAndWait
;*  Purpose   :-
;*  Arguments :-
;*  Uses      :Reg0
;*  Returns   :-
;* ------------------------------------------------------------------------

B_SendIZIReplyAndWait:
	sbrs	F_SendReply,SendReply		; Broadcast Command received?
	ret

	rcall	B_SendIZIReply_

B_WaitIZIReply_:
	lds	Reg0,IOExp_OutReg1		;
	lds	Reg1,IOExp_OutReg1_
	cpse	Reg0,Reg1
	rcall	B_IOExpander_Write
	
	sbrc	F_IZIReply,IZIReply
	rjmp	B_WaitIZIReply_

B_WaitIZIReplyD0:
	lds	Reg0,USARTD0_STATUS		; Check USARTD0 TXCIF
	sbrs	Reg0,USART_TXCIF_bp		;
	rjmp	B_WaitIZIReplyD0		;	

	sbrc	F_InputPLC,InputPLC
	ret

	ldi	Reg0,52			; Wait 1 BitTime @ 19k2
	rcall	B_Wait1us			;

	lds	Reg0,IOExp_OutReg1		; Set RS485 Transceiver for reading
	andi	Reg0,~(1<<Pin_DMX_DE)		;
	sts	IOExp_OutReg1,Reg0		;

	ret

;* ------------------------------------------------------------------------
;*  Function  :B_USART_TX - LowLevel
;*  Purpose   :Send data to SIG60
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_USART_TX:
	in	TmpSRegL,CPU_SREG
	push	Reg0
	push	Reg1
	push	Reg2
	push	yh
	push	yl

	lds	yh,TX_yh			; Restore pointer
	lds	yl,TX_yl			;

	lds	Reg2,DataCount
	lds	Reg1,FrameSize

	tst	Reg2
	breq	B_Send_Start

	inc	Reg1
	cpse	Reg1,Reg2
	rjmp	B_Send_Data

B_Send_Stop:
	cbr	F_IZIReply,(1<<IZIReply)	; Clear flag: IZIReply
	ldi	Reg1,EndOfFrame		; Send Stop Character

	lds	Reg0,USARTD0_CTRLA		; Disable USARTD0 Data Register Empty interrupt
	andi	Reg0,~(USART_DREINTLVL0_bm|USART_DREINTLVL1_bm)
	sts	USARTD0_CTRLA,Reg0		;

	rjmp	B_Send_Byte

B_Send_Data:
	sbrc	F_SecByte,SecByte		; 
	rjmp	B_Send_2ndByte		;

B_Send_1stByte:
	lds	Reg0,Checksum		; Get Checksum

	dec	Reg1			; Check if Checksum is to be sent
	cpse	Reg1,Reg2			;
	ld	Reg0,y+			; Otherwise, read data from memory

	lds	Reg1,Checksum		; Subtract from checksum
	sub	Reg1,Reg0			;
	sts	Checksum,Reg1		;

B_Bin2ASCII:
	mov	Reg1,Reg0
	andi	Reg1,0xF0
	sub	Reg0,Reg1

	swap	Reg1
	subi	Reg1,(256-48)		; 48='0'

	cpi	Reg1,58			; 57='9'
	brcs	B_High_OK
	subi	Reg1,(256-7)

B_High_OK:
	subi	Reg0,(256-48)		; 48='0'
	cpi	Reg0,58			; 57='9'
	brcs	B_Low_OK
	subi	Reg0,(256-7)
B_Low_OK:

	sts	SecondByte,Reg0		; Save 2nd Byte
	sbr	F_SecByte,(1<<SecByte)		; Set flag: SecByte
	rjmp	B_Send_Byte

B_Send_2ndByte:
	inc	Reg2			; Increment DataCount
	sts	DataCount,Reg2		;
		
	lds	Reg1,SecondByte
	cbr	F_SecByte,(1<<SecByte)		; Clear flag: SecByte

	rjmp	B_Send_Byte

B_Send_Start:
	lds	Reg0,PreambleCount
	tst	Reg0
	brne	B_Send_Preamble

	sts	Checksum,FF			; Init Checksum

	inc	Reg2			; Increment DataCount
	sts	DataCount,Reg2		;

	cbr	F_SecByte,(1<<SecByte)		; Clear flag: SecByte

	ldi	yh,high(ReplyBuffer)		; Set pointer to buffer start
	ldi	yl,low(ReplyBuffer)		;

	lds	Reg0,ReplyBuffer+7		; Get nr of argument bytes
	subi	Reg0,(256-9)		; Framesize with 0 arguments is 9 bytes (incl. Checksum)
	sts	FrameSize,Reg0		;

	ldi	Reg1,ReplyStart		; Send Reply Start Character (@)
	rjmp	B_Send_Byte			;

B_Send_Preamble:
	dec	Reg0
	sts	PreambleCount,Reg0
	ldi	Reg1,Preamble		; Send Preamble Character

B_Send_Byte:
	ldi	Reg0,USART_TXCIF_bm
	sts	USARTD0_STATUS,Reg0		; Clear TXCIF
	sts	USARTD0_DATA,Reg1		; Send data

B_End_IZILink_TX:
	sts	TX_yh,yh			; Save pointer
	sts	TX_yl,yl			;

	pop	yl
	pop	yh
	pop	Reg2
	pop	Reg1
	pop	Reg0
	out	CPU_SREG,TmpSRegL

	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerC1 - LowLevel
;*  Purpose   :TimerC1 overflow Interrupt. Called every 1ms or 1575us
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_TimerC1:
	in	TmpSRegL,CPU_SREG
	push	Reg0

;* ------------------------------------------------------------------------
;*  Start Reply Timer:
;* ------------------------------------------------------------------------

	lds	Reg0,ReplyTimeout
	tst	Reg0
	breq	B_End_ReplyTimeout

	dec	Reg0
	sts	ReplyTimeout,Reg0
	breq	B_SendReply_
	
	cpi	Reg0,1
	brne	B_End_ReplyTimeout

	sbrc	F_InputPLC,InputPLC
	rjmp	B_End_ReplyTimeout

	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_DMX_DE)
	sts	IOExp_OutReg1,Reg0

	rjmp	B_End_ReplyTimeout

B_SendReply_:
	sts	DataCount,Zero		; Reset DataCount

	ldi	Reg0,Preambles		; Send Preamble Characters
	sbrs	F_InputPLC,InputPLC		; Only when input is SIG60
	clr	Reg0
	sts	PreambleCount,Reg0		;

	lds	Reg0,USARTD0_CTRLA		; Enable USARTD0 Data Register Empty LowLevel interrupt
	ori	Reg0,USART_DREINTLVL0_bm	;
	sts	USARTD0_CTRLA,Reg0		;
B_End_ReplyTimeout:

;* ------------------------------------------------------------------------
;*  Discover Reply Delay Countdown Timer:
;* ------------------------------------------------------------------------

	lds	Reg0,DiscoverReplyDelay
	tst	Reg0
	breq	B_End_SendDiscoverReply

	dec	Reg0
	sts	DiscoverReplyDelay,Reg0
	brne	B_End_SendDiscoverReply

	ldi	Reg0,low(29999)		; 29999= Counter value for 1ms
	sts	TCC1_PER,Reg0		; Write LowByte to PERL Register
	ldi	Reg0,high(29999)		;
	sts	TCC1_PER+1,Reg0		; Write HighByte to PERH Register

	sbr	F_IZIReply,(1<<IZIReply)	; Set flag: IZIReply

	sbrc	F_InputPLC,InputPLC		; If SIG60, immedeately start replying
	rjmp	B_TXenable_			;

	lds	Reg0,IOExp_OutReg1
	ori	Reg0,(1<<Pin_DMX_DE)
	sts	IOExp_OutReg1,Reg0

	ldi	Reg0,Reply_TimeoutDiscover485	; Set ReplyTimeout
	sts	ReplyTimeout,Reg0		;

	rjmp	B_End_SendDiscoverReply

B_TXenable_:
	ldi	Reg0,B_Preambles		; Send Preamble Characters
	sts	PreambleCount,Reg0		;

	sts	DataCount,Zero		; Reset DataCount

	lds	Reg0,USARTD0_CTRLA		; Enable USARTD0 Data Register Empty LowLevel interrupt
	ori	Reg0,USART_DREINTLVL0_bm	;
	sts	USARTD0_CTRLA,Reg0		;
B_End_SendDiscoverReply:

;* ------------------------------------------------------------------------
;*  Do rest of timer every 20ms:
;* ------------------------------------------------------------------------

	lds	Reg0,TimerIRQCount
	inc	Reg0
	sts	TimerIRQCount,Reg0

	cpi	Reg0,20
	breq	B_TimerC1_20ms
	rjmp	B_END_TimerC1

B_TimerC1_20ms:
	sts	TimerIRQCount,Zero
	sbr	F_TimerIRQ,(1<<TimerIRQ)

B_END_TimerC1:
	pop	Reg0
	out	CPU_SREG,TmpSRegL

	reti

;* ------------------------------------------------------------------------
;*  Function  :TimerE0 - MidLevel
;*  Purpose   :UNIO Communication
;*  Arguments :-
;*  Uses      :-
;*  Returns   :-
;* ------------------------------------------------------------------------

B_TimerE0:
	in	TmpSRegL,CPU_SREG
	push	Reg0
	push	Reg1

B_TimerE0_UNIO:
	lds	Reg1,UNIOtimer
	inc	Reg1
	sts	UNIOtimer,Reg1

	lds	Reg0,UNIObitWrite
	cpse	Reg0,Zero
	rjmp	B_TimerE0_UNIOwrite

	sbrs	F_UNIOReadbit,UNIOReadbit
	rjmp	B_END_TimerE0

B_TimerE0_UNIOread:
	sbrc	Reg1,0
	rjmp	B_END_TimerE0

	lds	Reg0,UNIOwait
	tst	Reg0
	breq	B_TimerE0_UNIOread_

	sts	UNIOwait,Zero
	rjmp	B_END_TimerE0

B_TimerE0_UNIOread_:
	ldi	Reg0,(1<<Pin_EE_IO)		; Set EE Pin High
	sts	PortDIRCLR_EE_IO,Reg0		;

	lds	Reg0,UNIObitRead
	sbrc	F_SecByte,SecByte
	swap	Reg0
	
	sbrc	F_SecByte,SecByte
	cbr	F_UNIOReadbit,(1<<UNIOReadbit)

	sbr	F_SecByte,(1<<SecByte)
		
	lds	Reg1,PortIN_EE_IO
	sbrc	Reg1,Pin_EE_IO
	ori	Reg0,0x0F
	sts	UNIObitRead,Reg0
	
	rjmp	B_END_TimerE0

B_TimerE0_UNIOwrite:
	sbrs	Reg1,0
	rjmp	B_END_TimerE0

	sbrc	F_SecByte,SecByte
	swap	Reg0

	sbrc	F_SecByte,SecByte
	sts	UNIObitWrite,Zero

	sbr	F_SecByte,(1<<SecByte)
	ldi	Reg1,(1<<Pin_EE_IO)		; Set EE Pin

	cpi	Reg0,0xF0
	breq	B_TimerE0_UNIObitHigh

B_TimerE0_UNIObitLow:
	sts	PortDIRSET_EE_IO,Reg1		; Set EE Pin Low
	rjmp	B_END_TimerE0

B_TimerE0_UNIObitHigh:
	sts	PortDIRCLR_EE_IO,Reg1		; Set EE Pin High

B_END_TimerE0:
	pop	Reg1
	pop	Reg0
	out	CPU_SREG,TmpSRegL

;* ------------------------------------------------------------------------
;*  Do nothing interrupt:
;* ------------------------------------------------------------------------

B_No_Int:	
	reti
#endif

;* ------------------------------------------------------------------------
;*  END OF PROGRAM
;* ------------------------------------------------------------------------

