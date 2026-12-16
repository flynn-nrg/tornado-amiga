; Leaves the FPU rounding toward zero
	section code,code
	fmove.l	#$10,fpcr
	rts
