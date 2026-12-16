; Uses fp2-fp7 and restores them: fp0 = 2 * fp0
	section code,code
	fmovem.x fp2-fp7,-(sp)
	fmove.x	fp0,fp2
	fmove.x	fp0,fp7
	fadd.x	fp2,fp0
	fmovem.x (sp)+,fp2-fp7
	rts
