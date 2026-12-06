# gerado por cobolc
	.data
	.align 2
DATA:
	.byte 48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48
	.byte 48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48
	.byte 48,48,48,48,48,48,48,48,48,48,48,48,48,48,48,48
	.byte 48,48,48,48,48,78,78,78,32,32,32,32,32,32,32,32
	.byte 32,32,32,32,32,32,0
S31:	.byte 83
S33:	.byte 78
S45:	.byte 68,73,71,73,84,69,32,79,32,86,65,76,79,82,32,68,79,32,73,84,69,77,32,49
	.align 2
NC49:	.byte 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
S50:	.byte 86,65,76,79,82,32,68,79,32,73,84,69,77,32,49,32,90,69,82,65,68,79
S52:	.byte 68,73,71,73,84,69,32,79,32,86,65,76,79,82,32,68,79,32,73,84,69,77,32,50
S56:	.byte 86,65,76,79,82,32,68,79,32,73,84,69,77,32,50,32,90,69,82,65,68,79
S58:	.byte 68,73,71,73,84,69,32,79,32,86,65,76,79,82,32,68,79,32,73,84,69,77,32,51
S62:	.byte 86,65,76,79,82,32,68,79,32,73,84,69,77,32,51,32,90,69,82,65,68,79
S67:	.byte 86,65,76,79,82,32,84,79,84,65,76,32,68,65,32,67,79,77,80,82,65,58,32
S69:	.byte 68,69,83,69,74,65,32,68,65,82,32,68,69,83,67,79,78,84,79,32,40,83,41,83,73,77,32,79,85,32,40,78,41,78,65,79
S80:	.byte 68,73,71,73,84,69,32,79,32,86,65,76,79,82,32,68,79,32,68,69,83,67,79,78,84,79
S85:	.byte 42,42,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,42,42
S86:	.byte 90,90,90,46,90,90,90,46,90,90,90,44,90,90
S87:	.byte 42,42,32,86,65,76,79,82,32,68,79,32,73,84,69,77,32,49,46,46,46,46,46,46,46,58,32
S88:	.byte 42,42,32,86,65,76,79,82,32,68,79,32,73,84,69,77,32,50,46,46,46,46,46,46,46,58,32
S89:	.byte 42,42,32,86,65,76,79,82,32,68,79,32,73,84,69,77,32,51,46,46,46,46,46,46,46,58,32
S90:	.byte 42,42,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45,45
S91:	.byte 42,42,32,86,65,76,79,82,32,84,79,84,65,76,32,68,65,32,67,79,77,80,82,65,46,58,32
S92:	.byte 42,42,32,86,65,76,79,82,32,68,79,32,68,69,83,67,79,78,84,79,46,46,46,46,46,58,45
S93:	.byte 42,42,32,86,65,76,79,82,32,84,79,84,65,76,32,70,73,78,65,76,46,46,46,46,46,58,32
S95:	.byte 70,73,77,32,68,69,32,80,82,79,71,82,65,77,65
	.align 2
TN0:	.space 44
TN1:	.space 44
TN2:	.space 44
	.align 2
FCBTAB:	.word 0

	.text
	.globl main
main:
	la $s0, DATA
	la $s0, DATA
P0:
	la $t0, R5
	la $t1, E3
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P2
R5:
F4:
F3:
	la $t0, R10
	la $t1, E11
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P10
R10:
F9:
F8:
	la $t0, R15
	la $t1, E13
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P12
R15:
F14:
F13:
	la $t0, R20
	la $t1, E17
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P16
R20:
F19:
F18:
	la $t0, R25
	la $t1, E19
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P18
R25:
F24:
F23:
X0:
P1:
X1:
E1:
	lw $t2, RT_PSP
	beqz $t2, K26
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E1
	bne $t4, $t5, K26
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K26:
P2:
F27:
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_cmp_alnum
	beqz $v0, F29
	j F28
F28:
	la $t0, R32
	la $t1, E5
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P4
R32:
F30:
	j F27
F29:
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S33
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
F34:
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_cmp_alnum
	beqz $v0, F36
	j F35
F35:
	la $t0, R38
	la $t1, E7
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P6
R38:
F37:
	j F34
F36:
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S33
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
F39:
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_cmp_alnum
	beqz $v0, F41
	j F40
F40:
	la $t0, R43
	la $t1, E9
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P8
R43:
F42:
	j F39
F41:
X2:
P3:
X3:
E3:
	lw $t2, RT_PSP
	beqz $t2, K44
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E3
	bne $t4, $t5, K44
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K44:
P4:
	la $a0, S45
	li $a1, 24
	jal rt_print
	jal rt_print_nl
	addiu $a0, $s0, 9
	li $a1, 7
	li $a2, 1026
	jal rt_accept_num
	addiu $a1, $s0, 9
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	la $a0, TN0
	la $a1, NC49
	jal rt_cmp
	beqz $v0, I46
	j I47
I46:
	la $a0, S50
	li $a1, 22
	jal rt_print
	jal rt_print_nl
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S33
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
	j I48
I47:
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
I48:
X4:
P5:
X5:
E5:
	lw $t2, RT_PSP
	beqz $t2, K51
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E5
	bne $t4, $t5, K51
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K51:
P6:
	la $a0, S52
	li $a1, 24
	jal rt_print
	jal rt_print_nl
	addiu $a0, $s0, 16
	li $a1, 7
	li $a2, 1026
	jal rt_accept_num
	addiu $a1, $s0, 16
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	la $a0, TN0
	la $a1, NC49
	jal rt_cmp
	beqz $v0, I53
	j I54
I53:
	la $a0, S56
	li $a1, 22
	jal rt_print
	jal rt_print_nl
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S33
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
	j I55
I54:
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
I55:
X6:
P7:
X7:
E7:
	lw $t2, RT_PSP
	beqz $t2, K57
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E7
	bne $t4, $t5, K57
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K57:
P8:
	la $a0, S58
	li $a1, 24
	jal rt_print
	jal rt_print_nl
	addiu $a0, $s0, 23
	li $a1, 7
	li $a2, 1026
	jal rt_accept_num
	addiu $a1, $s0, 23
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	la $a0, TN0
	la $a1, NC49
	jal rt_cmp
	beqz $v0, I59
	j I60
I59:
	la $a0, S62
	li $a1, 22
	jal rt_print
	jal rt_print_nl
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S33
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
	j I61
I60:
	addiu $a0, $s0, 54
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
I61:
X8:
P9:
X9:
E9:
	lw $t2, RT_PSP
	beqz $t2, K63
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E9
	bne $t4, $t5, K63
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K63:
P10:
	li $s2, 0
	addiu $a1, $s0, 9
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 37
	la $a0, TN1
	li $a2, 8
	li $a3, 2
	jal rt_load
	la $a0, TN2
	la $a1, TN1
	la $a2, TN0
	jal rt_add
	bnez $s2, Q64
	addiu $a1, $s0, 37
	la $a0, TN2
	li $a2, 8
	li $a3, 2
	jal rt_store
Q64:
	li $s2, 0
	addiu $a1, $s0, 16
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 37
	la $a0, TN1
	li $a2, 8
	li $a3, 2
	jal rt_load
	la $a0, TN2
	la $a1, TN1
	la $a2, TN0
	jal rt_add
	bnez $s2, Q65
	addiu $a1, $s0, 37
	la $a0, TN2
	li $a2, 8
	li $a3, 2
	jal rt_store
Q65:
	li $s2, 0
	addiu $a1, $s0, 23
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 37
	la $a0, TN1
	li $a2, 8
	li $a3, 2
	jal rt_load
	la $a0, TN2
	la $a1, TN1
	la $a2, TN0
	jal rt_add
	bnez $s2, Q66
	addiu $a1, $s0, 37
	la $a0, TN2
	li $a2, 8
	li $a3, 2
	jal rt_store
Q66:
	la $a0, S67
	li $a1, 23
	jal rt_print
	addiu $a0, $s0, 37
	li $a1, 8
	li $a2, 1026
	jal rt_print_num
	jal rt_print_nl
X10:
P11:
X11:
E11:
	lw $t2, RT_PSP
	beqz $t2, K68
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E11
	bne $t4, $t5, K68
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K68:
P12:
	la $a0, S69
	li $a1, 36
	jal rt_print
	jal rt_print_nl
	addiu $a0, $s0, 53
	li $a1, 1
	jal rt_accept_alnum
	addiu $a0, $s0, 53
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_cmp_alnum
	beqz $v0, I70
	j I71
I70:
F73:
	addiu $a0, $s0, 55
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_cmp_alnum
	beqz $v0, F75
	j F74
F74:
	la $t0, R77
	la $t1, E15
	lw $t2, RT_PSP
	li $t4, 8192
	bge $t2, $t4, rt_perf_overflow
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	sw $t0, 0($t3)
	sw $t1, 4($t3)
	addiu $t2, $t2, 8
	sw $t2, RT_PSP
	j P14
R77:
F76:
	j F73
F75:
	li $s2, 0
	addiu $a1, $s0, 37
	la $a0, TN0
	li $a2, 8
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 30
	la $a0, TN1
	li $a2, 7
	li $a3, 2
	jal rt_load
	la $a0, TN2
	la $a1, TN0
	la $a2, TN1
	jal rt_sub
	bnez $s2, Q78
	addiu $a1, $s0, 45
	la $a0, TN2
	li $a2, 8
	li $a3, 2
	jal rt_store
Q78:
	j I72
I71:
	addiu $a1, $s0, 37
	la $a0, TN0
	li $a2, 8
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 45
	la $a0, TN0
	li $a2, 8
	li $a3, 2
	jal rt_store
I72:
X12:
P13:
X13:
E13:
	lw $t2, RT_PSP
	beqz $t2, K79
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E13
	bne $t4, $t5, K79
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K79:
P14:
	la $a0, S80
	li $a1, 26
	jal rt_print
	jal rt_print_nl
	addiu $a0, $s0, 30
	li $a1, 7
	li $a2, 1026
	jal rt_accept_num
	addiu $a1, $s0, 30
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	la $a0, TN0
	la $a1, NC49
	jal rt_cmp
	bgtz $v0, I81
	j I82
I81:
	addiu $a0, $s0, 55
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S31
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
	j I83
I82:
	addiu $a0, $s0, 55
	addiu $sp, $sp, -4
	sw $a0, 0($sp)
	la $a2, S33
	lw $a0, 0($sp)
	addiu $sp, $sp, 4
	li $a1, 1
	li $a3, 1
	jal rt_move_alnum
I83:
X14:
P15:
X15:
E15:
	lw $t2, RT_PSP
	beqz $t2, K84
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E15
	bne $t4, $t5, K84
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K84:
P16:
	la $a0, S85
	li $a1, 38
	jal rt_print
	jal rt_print_nl
	addiu $a1, $s0, 9
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 56
	la $a0, TN0
	la $a2, S86
	li $a3, 65550
	jal rt_edit
	la $a0, S87
	li $a1, 27
	jal rt_print
	addiu $a0, $s0, 56
	li $a1, 14
	jal rt_print
	jal rt_print_nl
	addiu $a1, $s0, 16
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 56
	la $a0, TN0
	la $a2, S86
	li $a3, 65550
	jal rt_edit
	la $a0, S88
	li $a1, 27
	jal rt_print
	addiu $a0, $s0, 56
	li $a1, 14
	jal rt_print
	jal rt_print_nl
	addiu $a1, $s0, 23
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 56
	la $a0, TN0
	la $a2, S86
	li $a3, 65550
	jal rt_edit
	la $a0, S89
	li $a1, 27
	jal rt_print
	addiu $a0, $s0, 56
	li $a1, 14
	jal rt_print
	jal rt_print_nl
	la $a0, S90
	li $a1, 27
	jal rt_print
	jal rt_print_nl
	addiu $a1, $s0, 37
	la $a0, TN0
	li $a2, 8
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 56
	la $a0, TN0
	la $a2, S86
	li $a3, 65550
	jal rt_edit
	la $a0, S91
	li $a1, 27
	jal rt_print
	addiu $a0, $s0, 56
	li $a1, 14
	jal rt_print
	jal rt_print_nl
	addiu $a1, $s0, 30
	la $a0, TN0
	li $a2, 7
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 56
	la $a0, TN0
	la $a2, S86
	li $a3, 65550
	jal rt_edit
	la $a0, S92
	li $a1, 27
	jal rt_print
	addiu $a0, $s0, 56
	li $a1, 14
	jal rt_print
	jal rt_print_nl
	la $a0, S90
	li $a1, 27
	jal rt_print
	jal rt_print_nl
	addiu $a1, $s0, 45
	la $a0, TN0
	li $a2, 8
	li $a3, 2
	jal rt_load
	addiu $a1, $s0, 56
	la $a0, TN0
	la $a2, S86
	li $a3, 65550
	jal rt_edit
	la $a0, S93
	li $a1, 27
	jal rt_print
	addiu $a0, $s0, 56
	li $a1, 14
	jal rt_print
	jal rt_print_nl
	la $a0, S85
	li $a1, 38
	jal rt_print
	jal rt_print_nl
X16:
P17:
X17:
E17:
	lw $t2, RT_PSP
	beqz $t2, K94
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E17
	bne $t4, $t5, K94
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K94:
P18:
	la $a0, S95
	li $a1, 15
	jal rt_print
	jal rt_print_nl
	li $v0, 10
	syscall
X18:
P19:
X19:
E19:
	lw $t2, RT_PSP
	beqz $t2, K96
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E19
	bne $t4, $t5, K96
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K96:
	li $v0, 10
	syscall

# ===== core =====
        .data
        .align 2
RT_INBUF: .space 264
RT_PSTK:  .space 8192
RT_PSP:   .word 0
RT_POV:   .asciiz "libcob: error: stack overflow, possible PERFORM depth exceeded\n"
        .text

# rt_perf_overflow(): PERFORM aninhado alem do limite da pilha
rt_perf_overflow:
        la   $a0, RT_POV
        li   $v0, 4
        syscall
        li   $a0, 1
        li   $v0, 17
        syscall

# rt_print(a0=addr, a1=len)
rt_print:
        move $t0, $a0
        move $t1, $a1
rt_print_l:
        blez $t1, rt_print_e
        lbu  $a0, 0($t0)
        li   $v0, 11
        syscall
        addiu $t0, $t0, 1
        addiu $t1, $t1, -1
        j    rt_print_l
rt_print_e:
        jr   $ra

rt_print_nl:
        li   $a0, 10
        li   $v0, 11
        syscall
        jr   $ra

# rt_print_signed(a0=addr, a1=size): digitos sem overpunch + sinal final
rt_print_signed:
        move $t0, $a0
        move $t1, $a1
        li   $t2, 0
rps_l:
        blez $t1, rps_d
        lbu  $a0, 0($t0)
        li   $t3, 1
        bne  $t1, $t3, rps_p
        li   $t3, 112
        blt  $a0, $t3, rps_p
        addiu $a0, $a0, -64
        li   $t2, 1
rps_p:
        li   $v0, 11
        syscall
        addiu $t0, $t0, 1
        addiu $t1, $t1, -1
        j    rps_l
rps_d:
        li   $a0, 43
        beqz $t2, rps_s
        li   $a0, 45
rps_s:
        li   $v0, 11
        syscall
        jr   $ra

# rt_print_index(a0=addr): '+' e 9 digitos
rt_print_index:
        move $t0, $a0
        li   $a0, 43
        li   $v0, 11
        syscall
        li   $t1, 9
rpi_l:
        blez $t1, rpi_e
        lbu  $a0, 0($t0)
        li   $v0, 11
        syscall
        addiu $t0, $t0, 1
        addiu $t1, $t1, -1
        j    rpi_l
rpi_e:
        jr   $ra

# rt_readline() -> v0 = tamanho da linha em RT_INBUF (sem \n)
rt_readline:
        la   $a0, RT_INBUF
        li   $a1, 256
        li   $v0, 8
        syscall
        la   $t0, RT_INBUF
        li   $v0, 0
rl_l:
        lbu  $t1, 0($t0)
        beqz $t1, rl_e
        li   $t2, 10
        beq  $t1, $t2, rl_e
        li   $t2, 13
        beq  $t1, $t2, rl_e
        addiu $v0, $v0, 1
        addiu $t0, $t0, 1
        j    rl_l
rl_e:
        la   $t0, RT_INBUF
        addu $t0, $t0, $v0
        sb   $zero, 0($t0)
        jr   $ra

# rt_exit()
rt_exit:
        li   $v0, 10
        syscall

# rt_print_num(a0=addr, a1=size, a2=flags: byte0 escala, bit8 sinal, bit10 virgula)
# imprime como o GnuCOBOL: sinal na frente (se houver) e ponto decimal na posicao da escala
rt_print_num:
        move $t0, $a0
        move $t1, $a1
        andi $t2, $a2, 255
        li   $t3, 0
        andi $t4, $a2, 256
        beqz $t4, rpn_ns
        addu $t5, $t0, $t1
        lbu  $t5, -1($t5)
        li   $t6, 112
        blt  $t5, $t6, rpn_sg
        li   $t3, 1
rpn_sg:
        li   $a0, 43
        beqz $t3, rpn_ps
        li   $a0, 45
rpn_ps:
        li   $v0, 11
        syscall
rpn_ns:
        subu $t7, $t1, $t2
        li   $t8, 0
rpn_l:
        bge  $t8, $t1, rpn_e
        beqz $t2, rpn_d
        bne  $t8, $t7, rpn_d
        li   $a0, 46
        andi $t9, $a2, 1024
        beqz $t9, rpn_pd
        li   $a0, 44
rpn_pd:
        li   $v0, 11
        syscall
rpn_d:
        addu $t9, $t0, $t8
        lbu  $a0, 0($t9)
        addiu $t6, $t1, -1
        bne  $t8, $t6, rpn_o
        andi $t5, $a2, 256
        beqz $t5, rpn_o
        li   $t5, 112
        blt  $a0, $t5, rpn_o
        addiu $a0, $a0, -64
rpn_o:
        li   $v0, 11
        syscall
        addiu $t8, $t8, 1
        j    rpn_l
rpn_e:
        jr   $ra

# ===== str =====
        .text

# rt_move_alnum(a0=dst, a1=dlen, a2=src, a3=slen)
rt_move_alnum:
        move $t3, $a1
        ble  $a1, $a3, rma_n
        move $t3, $a3
rma_n:
        sltu $t0, $a0, $a2
        beqz $t0, rma_back
        li   $t0, 0
rma_f:
        bge  $t0, $t3, rma_pad
        addu $t1, $a2, $t0
        lbu  $t2, 0($t1)
        addu $t1, $a0, $t0
        sb   $t2, 0($t1)
        addiu $t0, $t0, 1
        j    rma_f
rma_back:
        move $t0, $t3
rma_b:
        blez $t0, rma_pad
        addiu $t0, $t0, -1
        addu $t1, $a2, $t0
        lbu  $t2, 0($t1)
        addu $t1, $a0, $t0
        sb   $t2, 0($t1)
        j    rma_b
rma_pad:
        move $t0, $t3
        li   $t2, 32
rma_p:
        bge  $t0, $a1, rma_e
        addu $t1, $a0, $t0
        sb   $t2, 0($t1)
        addiu $t0, $t0, 1
        j    rma_p
rma_e:
        jr   $ra

# rt_fill(a0=dst, a1=len, a2=byte)
rt_fill:
        li   $t0, 0
rf_l:
        bge  $t0, $a1, rf_e
        addu $t1, $a0, $t0
        sb   $a2, 0($t1)
        addiu $t0, $t0, 1
        j    rf_l
rf_e:
        jr   $ra

# rt_cmp_alnum(a0=p1, a1=l1, a2=p2, a3=l2) -> v0 = -1/0/1 (menor com espacos)
rt_cmp_alnum:
        li   $t0, 0
        move $t4, $a1
        bge  $a1, $a3, rca_1
        move $t4, $a3
rca_1:
        bge  $t0, $t4, rca_eq
        li   $t5, 32
        li   $t6, 32
        bge  $t0, $a1, rca_2
        addu $t1, $a0, $t0
        lbu  $t5, 0($t1)
rca_2:
        bge  $t0, $a3, rca_3
        addu $t1, $a2, $t0
        lbu  $t6, 0($t1)
rca_3:
        bne  $t5, $t6, rca_d
        addiu $t0, $t0, 1
        j    rca_1
rca_d:
        sltu $t7, $t5, $t6
        li   $v0, 1
        beqz $t7, rca_e
        li   $v0, -1
rca_e:
        jr   $ra
rca_eq:
        li   $v0, 0
        jr   $ra

# rt_cmp_fill(a0=p, a1=len, a2=byte) -> v0 = -1/0/1
rt_cmp_fill:
        li   $t0, 0
rcf_l:
        bge  $t0, $a1, rcf_eq
        addu $t1, $a0, $t0
        lbu  $t5, 0($t1)
        bne  $t5, $a2, rcf_d
        addiu $t0, $t0, 1
        j    rcf_l
rcf_d:
        sltu $t7, $t5, $a2
        li   $v0, 1
        beqz $t7, rcf_e
        li   $v0, -1
rcf_e:
        jr   $ra
rcf_eq:
        li   $v0, 0
        jr   $ra

# rt_upper(a0=dst, a1=src, a2=len)
rt_upper:
        li   $t0, 0
ru_l:
        bge  $t0, $a2, ru_e
        addu $t1, $a1, $t0
        lbu  $t2, 0($t1)
        li   $t3, 97
        blt  $t2, $t3, ru_s
        li   $t3, 122
        bgt  $t2, $t3, ru_s
        addiu $t2, $t2, -32
ru_s:
        addu $t1, $a0, $t0
        sb   $t2, 0($t1)
        addiu $t0, $t0, 1
        j    ru_l
ru_e:
        jr   $ra

# rt_accept_alnum(a0=dst, a1=len)
rt_accept_alnum:
        addiu $sp, $sp, -12
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        jal  rt_readline
        move $a3, $v0
        lw   $a0, 4($sp)
        lw   $a1, 8($sp)
        la   $a2, RT_INBUF
        jal  rt_move_alnum
        lw   $ra, 0($sp)
        addiu $sp, $sp, 12
        jr   $ra

# rt_is_numeric(a0=addr, a1=len) -> v0 = 1 se todos os bytes sao digitos
rt_is_numeric:
        li   $v0, 0
        blez $a1, rin_e
        li   $t0, 0
rin_l:
        bge  $t0, $a1, rin_ok
        addu $t1, $a0, $t0
        lbu  $t2, 0($t1)
        li   $t3, 48
        blt  $t2, $t3, rin_e
        li   $t3, 57
        bgt  $t2, $t3, rin_e
        addiu $t0, $t0, 1
        j    rin_l
rin_ok:
        li   $v0, 1
rin_e:
        jr   $ra

# rt_reverse(a0=dst, a1=src, a2=len)
rt_reverse:
        li   $t0, 0
rrv_l:
        bge  $t0, $a2, rrv_e
        subu $t1, $a2, $t0
        addiu $t1, $t1, -1
        addu $t1, $a1, $t1
        lbu  $t2, 0($t1)
        addu $t1, $a0, $t0
        sb   $t2, 0($t1)
        addiu $t0, $t0, 1
        j    rrv_l
rrv_e:
        jr   $ra

# rt_unstr_next() -> v0 = ponteiro do proximo campo (0 se acabou), v1 = tamanho
# estado em RT_UNS: 0 origem, 4 tamanho, 8 posicao, 12 qtd delimitadores, 16.. (ponteiro, tamanho, todos) x4, 64 campos
        .data
        .align 2
RT_UNS:   .space 68
        .text
rt_unstr_next:
        la   $t9, RT_UNS
        lw   $t0, 8($t9)
        lw   $t1, 4($t9)
        lw   $t2, 0($t9)
        bge  $t0, $t1, rus_none
        move $t3, $t0
rus_i:
        bge  $t3, $t1, rus_end
        lw   $t4, 12($t9)
        li   $t5, 0
rus_d:
        bge  $t5, $t4, rus_n
        mul  $t6, $t5, 12
        addu $t6, $t9, $t6
        lw   $t7, 16($t6)
        lw   $t8, 20($t6)
        addu $a0, $t3, $t8
        bgt  $a0, $t1, rus_nd
        li   $a1, 0
rus_c:
        bge  $a1, $t8, rus_f
        addu $a2, $t2, $t3
        addu $a2, $a2, $a1
        lbu  $a2, 0($a2)
        addu $a3, $t7, $a1
        lbu  $a3, 0($a3)
        bne  $a2, $a3, rus_nd
        addiu $a1, $a1, 1
        j    rus_c
rus_f:
        addu $v0, $t2, $t0
        subu $v1, $t3, $t0
        addu $a0, $t3, $t8
        lw   $a1, 24($t6)
        beqz $a1, rus_s
rus_a:
        addu $a2, $a0, $t8
        bgt  $a2, $t1, rus_s
        li   $a1, 0
rus_ac:
        bge  $a1, $t8, rus_ay
        addu $a2, $t2, $a0
        addu $a2, $a2, $a1
        lbu  $a2, 0($a2)
        addu $a3, $t7, $a1
        lbu  $a3, 0($a3)
        bne  $a2, $a3, rus_s
        addiu $a1, $a1, 1
        j    rus_ac
rus_ay:
        addu $a0, $a0, $t8
        j    rus_a
rus_s:
        sw   $a0, 8($t9)
        lw   $a1, 64($t9)
        addiu $a1, $a1, 1
        sw   $a1, 64($t9)
        jr   $ra
rus_nd:
        addiu $t5, $t5, 1
        j    rus_d
rus_n:
        addiu $t3, $t3, 1
        j    rus_i
rus_end:
        addu $v0, $t2, $t0
        subu $v1, $t1, $t0
        sw   $t1, 8($t9)
        lw   $a1, 64($t9)
        addiu $a1, $a1, 1
        sw   $a1, 64($t9)
        jr   $ra
rus_none:
        li   $v0, 0
        li   $v1, 0
        jr   $ra

# rt_memcpy(a0=destino, a1=origem, a2=tamanho)
rt_memcpy:
        blez $a2, rcy_e
rcy_l:
        lbu  $t0, 0($a1)
        sb   $t0, 0($a0)
        addiu $a0, $a0, 1
        addiu $a1, $a1, 1
        addiu $a2, $a2, -1
        bgtz $a2, rcy_l
rcy_e:
        jr   $ra

# rt_module_missing(a0=mensagem): CALL de modulo inexistente, como o libcob
rt_module_missing:
        li   $v0, 4
        syscall
        li   $a0, 1
        li   $v0, 17
        syscall

# ===== num =====
# Num: byte 0 = sinal (0 +, 1 -), byte 1 = escala, bytes 4..43 = 40 digitos (indice 39 = menos significativo)
        .data
        .align 2
RT_SA:    .space 44
RT_SB:    .space 44
RT_SC:    .space 44
RT_RND:   .space 44
RT_SD:    .space 44
RT_PROD:  .space 320
RT_DVD:   .space 84
RT_DVS:   .space 84
RT_REM:   .space 84
RT_QUO:   .space 84
RT_EDITB: .space 48
        .text

# rt_num_clear(a0=num)
rt_num_clear:
        li   $t0, 0
rnc_l:
        li   $t1, 44
        bge  $t0, $t1, rnc_e
        addu $t2, $a0, $t0
        sw   $zero, 0($t2)
        addiu $t0, $t0, 4
        j    rnc_l
rnc_e:
        jr   $ra

# rt_copy(a0=dst, a1=src)
rt_copy:
        li   $t0, 0
rcp_l:
        li   $t1, 44
        bge  $t0, $t1, rcp_e
        addu $t2, $a1, $t0
        lw   $t3, 0($t2)
        addu $t2, $a0, $t0
        sw   $t3, 0($t2)
        addiu $t0, $t0, 4
        j    rcp_l
rcp_e:
        jr   $ra

# rt_iszero(a0=num) -> v0 = 1 se zero
rt_iszero:
        li   $t0, 0
rz_l:
        li   $t1, 40
        bge  $t0, $t1, rz_y
        addu $t2, $a0, $t0
        lbu  $t3, 4($t2)
        bnez $t3, rz_n
        addiu $t0, $t0, 1
        j    rz_l
rz_y:
        li   $v0, 1
        jr   $ra
rz_n:
        li   $v0, 0
        jr   $ra

# rt_fixzero(a0=num): sinal 0 se valor zero
rt_fixzero:
        addiu $sp, $sp, -8
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        jal  rt_iszero
        lw   $a0, 4($sp)
        beqz $v0, rfz_e
        sb   $zero, 0($a0)
rfz_e:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 8
        jr   $ra

# rt_rescale_up(a0=dst, a1=src, a2=novaescala >= escala de src)
rt_rescale_up:
        lbu  $t0, 0($a1)
        sb   $t0, 0($a0)
        lbu  $t1, 1($a1)
        subu $t1, $a2, $t1
        sb   $a2, 1($a0)
        li   $t2, 0
        li   $t3, 40
rsu_l:
        bge  $t2, $t3, rsu_e
        addu $t4, $t2, $t1
        li   $t5, 0
        bge  $t4, $t3, rsu_s
        addu $t6, $a1, $t4
        lbu  $t5, 4($t6)
rsu_s:
        addu $t6, $a0, $t2
        sb   $t5, 4($t6)
        addiu $t2, $t2, 1
        j    rsu_l
rsu_e:
        jr   $ra

# rt_shift_right(a0=num, a1=n): descarta n digitos menos significativos e reduz a escala
rt_shift_right:
        blez $a1, rsr_e
        lbu  $t0, 1($a0)
        subu $t0, $t0, $a1
        sb   $t0, 1($a0)
        li   $t1, 39
rsr_l:
        bltz $t1, rsr_e
        subu $t2, $t1, $a1
        li   $t3, 0
        bltz $t2, rsr_s
        addu $t4, $a0, $t2
        lbu  $t3, 4($t4)
rsr_s:
        addu $t4, $a0, $t1
        sb   $t3, 4($t4)
        addiu $t1, $t1, -1
        j    rsr_l
rsr_e:
        jr   $ra

# rt_magcmp(a0=a, a1=b) -> v0 = -1/0/1 (apenas digitos)
rt_magcmp:
        li   $t0, 0
rmc_l:
        li   $t1, 40
        bge  $t0, $t1, rmc_eq
        addu $t2, $a0, $t0
        lbu  $t3, 4($t2)
        addu $t2, $a1, $t0
        lbu  $t4, 4($t2)
        bne  $t3, $t4, rmc_d
        addiu $t0, $t0, 1
        j    rmc_l
rmc_d:
        sltu $t5, $t3, $t4
        li   $v0, 1
        beqz $t5, rmc_e
        li   $v0, -1
rmc_e:
        jr   $ra
rmc_eq:
        li   $v0, 0
        jr   $ra

# rt_magadd(a0=dst, a1=a, a2=b)
rt_magadd:
        li   $t0, 39
        li   $t1, 0
rma2_l:
        bltz $t0, rma2_e
        addu $t2, $a1, $t0
        lbu  $t3, 4($t2)
        addu $t2, $a2, $t0
        lbu  $t4, 4($t2)
        addu $t3, $t3, $t4
        addu $t3, $t3, $t1
        li   $t1, 0
        li   $t5, 10
        blt  $t3, $t5, rma2_s
        addiu $t3, $t3, -10
        li   $t1, 1
rma2_s:
        addu $t2, $a0, $t0
        sb   $t3, 4($t2)
        addiu $t0, $t0, -1
        j    rma2_l
rma2_e:
        jr   $ra

# rt_magsub(a0=dst, a1=a, a2=b), a >= b
rt_magsub:
        li   $t0, 39
        li   $t1, 0
rms_l:
        bltz $t0, rms_e
        addu $t2, $a1, $t0
        lbu  $t3, 4($t2)
        addu $t2, $a2, $t0
        lbu  $t4, 4($t2)
        subu $t3, $t3, $t4
        subu $t3, $t3, $t1
        li   $t1, 0
        bgez $t3, rms_s
        addiu $t3, $t3, 10
        li   $t1, 1
rms_s:
        addu $t2, $a0, $t0
        sb   $t3, 4($t2)
        addiu $t0, $t0, -1
        j    rms_l
rms_e:
        jr   $ra

# rt_add(a0=dst, a1=x, a2=y) / rt_sub
rt_add:
        li   $a3, 0
        j    rt_addsub
rt_sub:
        li   $a3, 1
rt_addsub:
        addiu $sp, $sp, -40
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        sw   $a2, 12($sp)
        sw   $a3, 16($sp)
        lbu  $t0, 1($a1)
        lbu  $t1, 1($a2)
        move $t2, $t0
        bge  $t0, $t1, ras_1
        move $t2, $t1
ras_1:
        sw   $t2, 20($sp)
        la   $a0, RT_SA
        move $a2, $t2
        jal  rt_rescale_up
        la   $a0, RT_SB
        lw   $a1, 12($sp)
        lw   $a2, 20($sp)
        jal  rt_rescale_up
        la   $t0, RT_SA
        lbu  $t1, 0($t0)
        sw   $t1, 24($sp)
        la   $t0, RT_SB
        lbu  $t2, 0($t0)
        lw   $a3, 16($sp)
        xor  $t2, $t2, $a3
        sw   $t2, 28($sp)
        bne  $t1, $t2, ras_diff
        lw   $a0, 4($sp)
        la   $a1, RT_SA
        la   $a2, RT_SB
        jal  rt_magadd
        lw   $t1, 24($sp)
        j    ras_fin
ras_diff:
        la   $a0, RT_SA
        la   $a1, RT_SB
        jal  rt_magcmp
        beqz $v0, ras_zero
        bltz $v0, ras_neg
        lw   $a0, 4($sp)
        la   $a1, RT_SA
        la   $a2, RT_SB
        jal  rt_magsub
        lw   $t1, 24($sp)
        j    ras_fin
ras_neg:
        lw   $a0, 4($sp)
        la   $a1, RT_SB
        la   $a2, RT_SA
        jal  rt_magsub
        lw   $t1, 28($sp)
        j    ras_fin
ras_zero:
        lw   $a0, 4($sp)
        jal  rt_num_clear
        li   $t1, 0
ras_fin:
        lw   $a0, 4($sp)
        sb   $t1, 0($a0)
        lw   $t2, 20($sp)
        sb   $t2, 1($a0)
        jal  rt_fixzero
        lw   $ra, 0($sp)
        addiu $sp, $sp, 40
        jr   $ra

# rt_neg(a0=dst, a1=src)
rt_neg:
        addiu $sp, $sp, -8
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        jal  rt_copy
        lw   $a0, 4($sp)
        lbu  $t0, 0($a0)
        xori $t0, $t0, 1
        sb   $t0, 0($a0)
        jal  rt_fixzero
        lw   $ra, 0($sp)
        addiu $sp, $sp, 8
        jr   $ra

# rt_mul(a0=dst, a1=x, a2=y)
rt_mul:
        addiu $sp, $sp, -16
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        sw   $a2, 12($sp)
        la   $t0, RT_PROD
        li   $t1, 0
rm_z:
        li   $t2, 320
        bge  $t1, $t2, rm_z2
        addu $t3, $t0, $t1
        sw   $zero, 0($t3)
        addiu $t1, $t1, 4
        j    rm_z
rm_z2:
        li   $t4, 39
rm_i:
        bltz $t4, rm_c
        addu $t5, $a1, $t4
        lbu  $t5, 4($t5)
        beqz $t5, rm_in
        li   $t6, 39
rm_j:
        bltz $t6, rm_in
        addu $t7, $a2, $t6
        lbu  $t7, 4($t7)
        mul  $t7, $t7, $t5
        addu $t8, $t4, $t6
        addiu $t8, $t8, 1
        sll  $t8, $t8, 2
        addu $t8, $t0, $t8
        lw   $t9, 0($t8)
        addu $t9, $t9, $t7
        sw   $t9, 0($t8)
        addiu $t6, $t6, -1
        j    rm_j
rm_in:
        addiu $t4, $t4, -1
        j    rm_i
rm_c:
        li   $t4, 79
        li   $t6, 10
rm_cl:
        blez $t4, rm_w
        sll  $t8, $t4, 2
        addu $t8, $t0, $t8
        lw   $t9, 0($t8)
        div  $t9, $t6
        mflo $t1
        mfhi $t2
        sw   $t2, 0($t8)
        lw   $t3, -4($t8)
        addu $t3, $t3, $t1
        sw   $t3, -4($t8)
        addiu $t4, $t4, -1
        j    rm_cl
rm_w:
        lw   $a0, 4($sp)
        lw   $a1, 8($sp)
        lw   $a2, 12($sp)
        lbu  $t1, 0($a1)
        lbu  $t2, 0($a2)
        xor  $t1, $t1, $t2
        lbu  $t2, 1($a1)
        lbu  $t3, 1($a2)
        addu $t2, $t2, $t3
        sb   $t1, 0($a0)
        sb   $t2, 1($a0)
        li   $t4, 0
rm_wl:
        li   $t5, 40
        bge  $t4, $t5, rm_f
        addiu $t6, $t4, 40
        sll  $t6, $t6, 2
        addu $t6, $t0, $t6
        lw   $t7, 0($t6)
        addu $t8, $a0, $t4
        sb   $t7, 4($t8)
        addiu $t4, $t4, 1
        j    rm_wl
rm_f:
        jal  rt_fixzero
        lw   $ra, 0($sp)
        addiu $sp, $sp, 16
        jr   $ra

# rt_div(a0=dst, a1=x, a2=y, a3=escala do quociente) -> v0 = 1 se divisao por zero
# quociente truncado: dst = trunc(x / y * 10^a3) com escala a3
rt_div:
        addiu $sp, $sp, -64
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        sw   $a2, 12($sp)
        sw   $a3, 16($sp)
        sw   $s1, 24($sp)
        sw   $s2, 28($sp)
        sw   $s3, 32($sp)
        sw   $s4, 36($sp)
        sw   $s5, 40($sp)
        sw   $s6, 44($sp)
        move $a0, $a2
        jal  rt_iszero
        beqz $v0, rd_go
        lw   $a0, 4($sp)
        jal  rt_num_clear
        lw   $a0, 4($sp)
        lw   $a3, 16($sp)
        sb   $a3, 1($a0)
        li   $v0, 1
        j    rd_ret
rd_go:
        lw   $a1, 8($sp)
        lw   $a2, 12($sp)
        lw   $a3, 16($sp)
        lbu  $t0, 1($a1)
        lbu  $t1, 1($a2)
        addu $t2, $t1, $a3
        subu $t2, $t2, $t0
        sw   $t2, 20($sp)
        la   $t3, RT_DVD
        la   $t4, RT_DVS
        li   $t5, 0
rd_zc:
        li   $t6, 84
        bge  $t5, $t6, rd_fill
        addu $t7, $t3, $t5
        sw   $zero, 0($t7)
        addu $t7, $t4, $t5
        sw   $zero, 0($t7)
        la   $t7, RT_REM
        addu $t7, $t7, $t5
        sw   $zero, 0($t7)
        addiu $t5, $t5, 4
        j    rd_zc
rd_fill:
        li   $t5, 0
rd_fl:
        li   $t6, 40
        bge  $t5, $t6, rd_sh
        addu $t7, $a1, $t5
        lbu  $t8, 4($t7)
        addu $t7, $t3, $t5
        addiu $t7, $t7, 40
        sb   $t8, 0($t7)
        addu $t7, $a2, $t5
        lbu  $t8, 4($t7)
        addu $t7, $t4, $t5
        addiu $t7, $t7, 40
        sb   $t8, 0($t7)
        addiu $t5, $t5, 1
        j    rd_fl
rd_sh:
        lw   $t2, 20($sp)
        move $a0, $t3
        bgez $t2, rd_shd
        subu $t2, $zero, $t2
        move $a0, $t4
rd_shd:
        move $a1, $t2
        jal  rd_shl
        la   $s4, RT_DVD
        la   $s3, RT_DVS
        la   $s2, RT_REM
        la   $s5, RT_QUO
        li   $s1, 0
rd_k:
        li   $t1, 80
        bge  $s1, $t1, rd_out
        li   $t1, 0
rd_rs:
        li   $t2, 80
        bge  $t1, $t2, rd_rd
        addu $t7, $s2, $t1
        lbu  $t8, 1($t7)
        sb   $t8, 0($t7)
        addiu $t1, $t1, 1
        j    rd_rs
rd_rd:
        addu $t7, $s4, $s1
        lbu  $t8, 0($t7)
        sb   $t8, 80($s2)
        li   $s6, 0
rd_sub:
        move $a0, $s2
        move $a1, $s3
        jal  rd_cmp81
        bltz $v0, rd_q
        move $a0, $s2
        move $a1, $s3
        jal  rd_sub81
        addiu $s6, $s6, 1
        j    rd_sub
rd_q:
        addu $t7, $s5, $s1
        sb   $s6, 0($t7)
        addiu $s1, $s1, 1
        j    rd_k
rd_out:
        lw   $a0, 4($sp)
        lw   $a1, 8($sp)
        lw   $a2, 12($sp)
        lw   $a3, 16($sp)
        lbu  $t1, 0($a1)
        lbu  $t2, 0($a2)
        xor  $t1, $t1, $t2
        sb   $t1, 0($a0)
        sb   $a3, 1($a0)
        li   $t0, 0
rd_ol:
        li   $t1, 40
        bge  $t0, $t1, rd_of
        addiu $t2, $t0, 40
        addu $t2, $s5, $t2
        lbu  $t3, 0($t2)
        addu $t4, $a0, $t0
        sb   $t3, 4($t4)
        addiu $t0, $t0, 1
        j    rd_ol
rd_of:
        jal  rt_fixzero
        li   $v0, 0
rd_ret:
        lw   $s1, 24($sp)
        lw   $s2, 28($sp)
        lw   $s3, 32($sp)
        lw   $s4, 36($sp)
        lw   $s5, 40($sp)
        lw   $s6, 44($sp)
        lw   $ra, 0($sp)
        addiu $sp, $sp, 64
        jr   $ra

# rd_shl(a0=array de 80 bytes, a1=n): desloca n digitos para a esquerda (multiplica por 10^n)
rd_shl:
        blez $a1, rds_e
        li   $t0, 0
rds_l:
        li   $t1, 80
        bge  $t0, $t1, rds_e
        addu $t2, $t0, $a1
        li   $t3, 0
        bge  $t2, $t1, rds_s
        addu $t4, $a0, $t2
        lbu  $t3, 0($t4)
rds_s:
        addu $t4, $a0, $t0
        sb   $t3, 0($t4)
        addiu $t0, $t0, 1
        j    rds_l
rds_e:
        jr   $ra

# rd_cmp81(a0=R[81 bytes], a1=D[80 bytes alinhados a direita]) -> v0 = -1/0/1
rd_cmp81:
        lbu  $t0, 0($a0)
        bnez $t0, rdc_gt
        li   $t1, 0
rdc_l:
        li   $t2, 80
        bge  $t1, $t2, rdc_eq
        addu $t3, $a0, $t1
        lbu  $t4, 1($t3)
        addu $t3, $a1, $t1
        lbu  $t5, 0($t3)
        bne  $t4, $t5, rdc_d
        addiu $t1, $t1, 1
        j    rdc_l
rdc_d:
        sltu $t6, $t4, $t5
        li   $v0, 1
        beqz $t6, rdc_e
        li   $v0, -1
rdc_e:
        jr   $ra
rdc_gt:
        li   $v0, 1
        jr   $ra
rdc_eq:
        li   $v0, 0
        jr   $ra

# rd_sub81(a0=R[81], a1=D[80]): R -= D
rd_sub81:
        li   $t0, 79
        li   $t1, 0
rds2_l:
        bltz $t0, rds2_h
        addu $t2, $a0, $t0
        lbu  $t3, 1($t2)
        addu $t4, $a1, $t0
        lbu  $t5, 0($t4)
        subu $t3, $t3, $t5
        subu $t3, $t3, $t1
        li   $t1, 0
        bgez $t3, rds2_s
        addiu $t3, $t3, 10
        li   $t1, 1
rds2_s:
        sb   $t3, 1($t2)
        addiu $t0, $t0, -1
        j    rds2_l
rds2_h:
        lbu  $t3, 0($a0)
        subu $t3, $t3, $t1
        sb   $t3, 0($a0)
        jr   $ra

# rt_num_to_int(a0=num) -> v0 = parte inteira com sinal
rt_num_to_int:
        lbu  $t0, 1($a0)
        li   $t1, 39
        subu $t1, $t1, $t0
        li   $v0, 0
        bltz $t1, rni_s
        li   $t2, 0
        li   $t5, 10
rni_l:
        bgt  $t2, $t1, rni_s
        addu $t3, $a0, $t2
        lbu  $t4, 4($t3)
        mul  $v0, $v0, $t5
        addu $v0, $v0, $t4
        addiu $t2, $t2, 1
        j    rni_l
rni_s:
        lbu  $t0, 0($a0)
        beqz $t0, rni_e
        subu $v0, $zero, $v0
rni_e:
        jr   $ra

# rt_num_from_int(a0=num, a1=valor, a2=escala)
rt_num_from_int:
        addiu $sp, $sp, -16
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        sw   $a2, 12($sp)
        jal  rt_num_clear
        lw   $a0, 4($sp)
        lw   $a1, 8($sp)
        lw   $a2, 12($sp)
        sb   $a2, 1($a0)
        bgez $a1, rnf_p
        li   $t0, 1
        sb   $t0, 0($a0)
        subu $a1, $zero, $a1
rnf_p:
        li   $t0, 39
        li   $t1, 10
rnf_l:
        bltz $t0, rnf_e
        beqz $a1, rnf_e
        div  $a1, $t1
        mfhi $t2
        mflo $a1
        addu $t3, $a0, $t0
        sb   $t2, 4($t3)
        addiu $t0, $t0, -1
        j    rnf_l
rnf_e:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 16
        jr   $ra

# rt_pow(a0=dst, a1=base, a2=expoente) -> v0 = 1 se expoente invalido
rt_pow:
        addiu $sp, $sp, -24
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        sw   $a2, 12($sp)
        move $a0, $a2
        jal  rt_num_to_int
        sw   $v0, 16($sp)
        bgez $v0, rp_ok
        lw   $a0, 4($sp)
        jal  rt_num_clear
        li   $v0, 1
        j    rp_ret
rp_ok:
        la   $a0, RT_SC
        li   $a1, 1
        li   $a2, 0
        jal  rt_num_from_int
rp_l:
        lw   $t0, 16($sp)
        blez $t0, rp_d
        addiu $t0, $t0, -1
        sw   $t0, 16($sp)
        la   $a0, RT_SC
        la   $a1, RT_SC
        lw   $a2, 8($sp)
        jal  rt_mul
        la   $a0, RT_SC
        lbu  $t1, 1($a0)
        li   $t2, 18
        ble  $t1, $t2, rp_l
        subu $a1, $t1, $t2
        jal  rt_shift_right
        j    rp_l
rp_d:
        lw   $a0, 4($sp)
        la   $a1, RT_SC
        jal  rt_copy
        li   $v0, 0
rp_ret:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 24
        jr   $ra

# rt_cmp(a0=x, a1=y) -> v0 = -1/0/1
rt_cmp:
        addiu $sp, $sp, -24
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        lbu  $t0, 1($a0)
        lbu  $t1, 1($a1)
        move $t2, $t0
        bge  $t0, $t1, rc_1
        move $t2, $t1
rc_1:
        sw   $t2, 12($sp)
        move $a1, $a0
        la   $a0, RT_SA
        move $a2, $t2
        jal  rt_rescale_up
        la   $a0, RT_SB
        lw   $a1, 8($sp)
        lw   $a2, 12($sp)
        jal  rt_rescale_up
        la   $a0, RT_SA
        jal  rt_fixzero
        la   $a0, RT_SB
        jal  rt_fixzero
        la   $t0, RT_SA
        lbu  $t1, 0($t0)
        la   $t0, RT_SB
        lbu  $t2, 0($t0)
        bne  $t1, $t2, rc_sg
        sw   $t1, 16($sp)
        la   $a0, RT_SA
        la   $a1, RT_SB
        jal  rt_magcmp
        lw   $t1, 16($sp)
        beqz $t1, rc_ret
        subu $v0, $zero, $v0
        j    rc_ret
rc_sg:
        li   $v0, 1
        beqz $t1, rc_ret
        li   $v0, -1
rc_ret:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 24
        jr   $ra

# rt_load(a0=num, a1=addr, a2=size, a3=flags: bit8 sinal, byte0 escala)
rt_load:
        li   $t0, 0
rld_c:
        li   $t1, 44
        bge  $t0, $t1, rld_s
        addu $t2, $a0, $t0
        sw   $zero, 0($t2)
        addiu $t0, $t0, 4
        j    rld_c
rld_s:
        andi $t0, $a3, 255
        sb   $t0, 1($a0)
        li   $t0, 40
        subu $t0, $t0, $a2
        addu $t0, $a0, $t0
        addiu $t0, $t0, 4
        li   $t1, 0
        li   $t6, 0
        li   $t7, 0
rld_l:
        bge  $t1, $a2, rld_n
        addu $t2, $a1, $t1
        lbu  $t3, 0($t2)
        andi $t4, $a3, 256
        beqz $t4, rld_d
        addiu $t5, $a2, -1
        bne  $t1, $t5, rld_d
        li   $t5, 112
        blt  $t3, $t5, rld_d
        addiu $t3, $t3, -64
        li   $t6, 1
rld_d:
        andi $t3, $t3, 15
        li   $t5, 9
        ble  $t3, $t5, rld_w
        li   $t7, 1
rld_w:
        addu $t2, $t0, $t1
        sb   $t3, 0($t2)
        addiu $t1, $t1, 1
        j    rld_l
rld_n:
        sb   $t6, 0($a0)
        beqz $t7, rld_x
        li   $t1, 39
        li   $t2, 0
rld_nl:
        bltz $t1, rld_x
        addu $t3, $a0, $t1
        lbu  $t4, 4($t3)
        addu $t4, $t4, $t2
        li   $t5, 10
        div  $t4, $t5
        mflo $t2
        mfhi $t4
        sb   $t4, 4($t3)
        addiu $t1, $t1, -1
        j    rld_nl
rld_x:
        jr   $ra

# rt_store(a0=num, a1=addr, a2=size, a3=flags: bit9 nao grava em overflow, bit8 sinal, byte0 escala) -> v0 = overflow
rt_store:
        andi $t9, $a3, 2048
        beqz $t9, rst_nr
        lbu  $t0, 1($a0)
        andi $t1, $a3, 255
        subu $t2, $t0, $t1
        blez $t2, rst_nr
        la   $t8, RT_RND
        li   $t3, 0
rst_cp:
        li   $t4, 44
        bge  $t3, $t4, rst_cd
        addu $t5, $a0, $t3
        lbu  $t6, 0($t5)
        addu $t5, $t8, $t3
        sb   $t6, 0($t5)
        addiu $t3, $t3, 1
        j    rst_cp
rst_cd:
        move $a0, $t8
        li   $t4, 40
        subu $t3, $t4, $t2
        bltz $t3, rst_nr
        addu $t5, $a0, $t3
        lbu  $t6, 4($t5)
        li   $t7, 5
        blt  $t6, $t7, rst_nr
        addiu $t3, $t3, -1
rst_inc:
        bltz $t3, rst_nr
        addu $t5, $a0, $t3
        lbu  $t6, 4($t5)
        addiu $t6, $t6, 1
        li   $t7, 10
        blt  $t6, $t7, rst_stc
        sb   $zero, 4($t5)
        addiu $t3, $t3, -1
        j    rst_inc
rst_stc:
        sb   $t6, 4($t5)
rst_nr:
        lbu  $t0, 1($a0)
        andi $t1, $a3, 255
        subu $t2, $t0, $t1
        addu $t3, $a2, $t2
        bgez $t3, rst_o
        li   $t3, 0
rst_o:
        li   $t4, 0
rst_ol:
        li   $t5, 39
        bgt  $t3, $t5, rst_od
        subu $t6, $t5, $t3
        addu $t6, $a0, $t6
        lbu  $t7, 4($t6)
        beqz $t7, rst_on
        li   $t4, 1
rst_on:
        addiu $t3, $t3, 1
        j    rst_ol
rst_od:
        andi $t5, $a3, 512
        beqz $t5, rst_w
        beqz $t4, rst_w
        move $v0, $t4
        jr   $ra
rst_w:
        li   $t3, 0
        li   $t8, 0
rst_wl:
        bge  $t3, $a2, rst_s
        addu $t5, $t3, $t2
        li   $t6, 0
        bltz $t5, rst_d
        li   $t7, 39
        bgt  $t5, $t7, rst_d
        subu $t7, $t7, $t5
        addu $t7, $a0, $t7
        lbu  $t6, 4($t7)
rst_d:
        beqz $t6, rst_z
        li   $t8, 1
rst_z:
        addiu $t6, $t6, 48
        subu $t7, $a2, $t3
        addiu $t7, $t7, -1
        addu $t7, $a1, $t7
        sb   $t6, 0($t7)
        addiu $t3, $t3, 1
        j    rst_wl
rst_s:
        andi $t5, $a3, 256
        beqz $t5, rst_f
        lbu  $t6, 0($a0)
        beqz $t6, rst_f
        beqz $t8, rst_f
        addiu $t7, $a2, -1
        addu $t7, $a1, $t7
        lbu  $t6, 0($t7)
        addiu $t6, $t6, 64
        sb   $t6, 0($t7)
rst_f:
        move $v0, $t4
        jr   $ra

# rt_accept_num(a0=dst, a1=size, a2=flags: bit10 virgula decimal, bit9 ignorado, bit8 sinal, byte0 escala)
rt_accept_num:
        addiu $sp, $sp, -24
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        sw   $a2, 12($sp)
        jal  rt_readline
        lw   $a1, 8($sp)
        move $t9, $v0
        ble  $t9, $a1, ran_n
        move $t9, $a1
ran_n:
        la   $a0, RT_SC
        la   $a1, RT_INBUF
        move $a2, $t9
        lw   $a3, 12($sp)
        andi $a3, $a3, 1279
        lw   $t0, 8($sp)
        sll  $t0, $t0, 16
        or   $a3, $a3, $t0
        jal  rt_load_alnum
        la   $a0, RT_SC
        lw   $a1, 4($sp)
        lw   $a2, 8($sp)
        lw   $a3, 12($sp)
        andi $a3, $a3, 511
        jal  rt_store
        lw   $ra, 0($sp)
        addiu $sp, $sp, 24
        jr   $ra

# rt_load_alnum(a0=num, a1=texto, a2=tam, a3=flags: bit10 virgula, bits 0-7 escala do destino, bits 16-23 tamanho do destino)
# converte texto em numero como o MOVE alfanumerico -> numerico do GnuCOBOL: ignora espacos, aceita sinal,
# digitos e um separador decimal; caractere invalido antes de preencher o campo zera o resultado
rt_load_alnum:
        li   $t0, 0
rla_c:
        li   $t1, 44
        bge  $t0, $t1, rla_k
        addu $t2, $a0, $t0
        sw   $zero, 0($t2)
        addiu $t0, $t0, 4
        j    rla_c
rla_k:
        li   $t8, 46
        li   $t9, 44
        andi $t0, $a3, 1024
        beqz $t0, rla_i
        li   $t8, 44
        li   $t9, 46
rla_i:
        andi $v1, $a3, 255
        srl  $t0, $a3, 16
        andi $t0, $t0, 255
        bnez $t0, rla_z
        li   $t0, 38
rla_z:
        sb   $v1, 1($a0)
        subu $v0, $t0, $v1
        addu $t7, $a1, $a2
        move $t1, $a1
        li   $t5, 0
rla_sp:
        bge  $t1, $t7, rla_pre
        lbu  $t2, 0($t1)
        li   $t3, 32
        beq  $t2, $t3, rla_spn
        li   $t3, 9
        bne  $t2, $t3, rla_sg
rla_spn:
        addiu $t1, $t1, 1
        j    rla_sp
rla_sg:
        li   $t3, 43
        beq  $t2, $t3, rla_pl
        li   $t3, 45
        bne  $t2, $t3, rla_pre
        li   $t5, 1
rla_pl:
        addiu $t1, $t1, 1
rla_pre:
        li   $t4, 0
        move $t2, $t1
rla_pc:
        bge  $t2, $t7, rla_pd
        lbu  $t3, 0($t2)
        beq  $t3, $t8, rla_pd
        li   $a2, 48
        blt  $t3, $a2, rla_pn
        li   $a2, 57
        bgt  $t3, $a2, rla_pn
        addiu $t4, $t4, 1
rla_pn:
        addiu $t2, $t2, 1
        j    rla_pc
rla_pd:
        ble  $t4, $v0, rla_st
        subu $t2, $t4, $v0
        li   $t6, 0
rla_sk:
        blez $t2, rla_lp
rla_s2:
        lbu  $t3, 0($t1)
        addiu $t1, $t1, 1
        li   $a2, 48
        blt  $t3, $a2, rla_s2
        li   $a2, 57
        bgt  $t3, $a2, rla_s2
        addiu $t2, $t2, -1
        j    rla_sk
rla_st:
        subu $t6, $v0, $t4
rla_lp:
        li   $t2, 0
rla_ml:
        bge  $t1, $t7, rla_fin
        bge  $t6, $t0, rla_fin
        lbu  $t3, 0($t1)
        li   $a2, 48
        blt  $t3, $a2, rla_nd
        li   $a2, 57
        bgt  $t3, $a2, rla_nd
        li   $a3, 40
        subu $a3, $a3, $t0
        addu $a3, $a3, $t6
        addu $a3, $a3, $a0
        addiu $t3, $t3, -48
        sb   $t3, 4($a3)
        addiu $t6, $t6, 1
        addiu $t1, $t1, 1
        j    rla_ml
rla_nd:
        bne  $t3, $t8, rla_ns
        bnez $t2, rla_bad
        li   $t2, 1
        addiu $t1, $t1, 1
        j    rla_ml
rla_ns:
        li   $a2, 32
        beq  $t3, $a2, rla_sk3
        li   $a2, 9
        beq  $t3, $a2, rla_sk3
        beq  $t3, $t9, rla_sk3
rla_bad:
        li   $t3, 0
rla_zl:
        li   $a2, 40
        bge  $t3, $a2, rla_zd
        addu $a3, $a0, $t3
        sb   $zero, 4($a3)
        addiu $t3, $t3, 1
        j    rla_zl
rla_zd:
        li   $t5, 0
        j    rla_fin
rla_sk3:
        addiu $t1, $t1, 1
        j    rla_ml
rla_fin:
        sb   $t5, 0($a0)
        j    rt_fixzero

# rt_get_int(a0=addr, a1=size) -> v0 = valor dos digitos ASCII
rt_get_int:
        li   $v0, 0
        li   $t0, 0
        li   $t5, 10
rgi_l:
        bge  $t0, $a1, rgi_e
        addu $t1, $a0, $t0
        lbu  $t2, 0($t1)
        addiu $t2, $t2, -48
        mul  $v0, $v0, $t5
        addu $v0, $v0, $t2
        addiu $t0, $t0, 1
        j    rgi_l
rgi_e:
        jr   $ra

# rt_put_int(a0=addr, a1=size, a2=valor)
rt_put_int:
        move $t0, $a1
        li   $t5, 10
rpt_l:
        blez $t0, rpt_e
        addiu $t0, $t0, -1
        div  $a2, $t5
        mfhi $t2
        mflo $a2
        addu $t1, $a0, $t0
        addiu $t2, $t2, 48
        sb   $t2, 0($t1)
        j    rpt_l
rpt_e:
        jr   $ra

# ===== edit =====
        .text

# rt_edit(a0=num, a1=dst, a2=mascara, a3=tamanho | (virgula decimal << 16))
rt_edit:
        addiu $sp, $sp, -48
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        sw   $a2, 12($sp)
        sw   $a3, 16($sp)
        li   $t8, 46
        li   $t9, 44
        srl  $t0, $a3, 16
        andi $t0, $t0, 1
        beqz $t0, re_1
        li   $t8, 44
        li   $t9, 46
re_1:
        sw   $t8, 20($sp)
        sw   $t9, 24($sp)
        andi $t0, $a3, 65535
        sw   $t0, 28($sp)
        sw   $zero, 40($sp)
        li   $t1, 0
        li   $t2, 0
        li   $t3, 0
        li   $t4, 0
re_p1:
        bge  $t1, $t0, re_p1d
        addu $t5, $a2, $t1
        lbu  $t5, 0($t5)
        li   $t6, 57
        beq  $t5, $t6, re_dg
        li   $t6, 90
        beq  $t5, $t6, re_dg
        li   $t6, 42
        beq  $t5, $t6, re_dg
        j    re_nd
re_dg:
        li   $t6, 57
        bne  $t5, $t6, re_dg2
        li   $t7, 1
        sw   $t7, 40($sp)
re_dg2:
        bnez $t4, re_df
        addiu $t2, $t2, 1
        j    re_nd
re_df:
        addiu $t3, $t3, 1
re_nd:
        bne  $t5, $t8, re_nx
        li   $t4, 1
re_nx:
        addiu $t1, $t1, 1
        j    re_p1
re_p1d:
        addu $t6, $t2, $t3
        sw   $t6, 32($sp)
        lw   $a0, 4($sp)
        la   $a1, RT_EDITB
        move $a2, $t6
        move $a3, $t3
        jal  rt_store
        lw   $t6, 32($sp)
        li   $t1, 0
        li   $t5, 1
re_az:
        bge  $t1, $t6, re_azd
        la   $t2, RT_EDITB
        addu $t2, $t2, $t1
        lbu  $t3, 0($t2)
        li   $t4, 48
        beq  $t3, $t4, re_azn
        li   $t5, 0
        j    re_azd
re_azn:
        addiu $t1, $t1, 1
        j    re_az
re_azd:
        beqz $t5, re_nzs
        lw   $t6, 40($sp)
        bnez $t6, re_nzs
        lw   $a1, 8($sp)
        lw   $t0, 28($sp)
        li   $t1, 0
        li   $t3, 32
re_bl:
        bge  $t1, $t0, re_ret
        addu $t2, $a1, $t1
        sb   $t3, 0($t2)
        addiu $t1, $t1, 1
        j    re_bl
re_nzs:
        lw   $t0, 4($sp)
        lbu  $t7, 0($t0)
        beqz $t7, re_ng
        li   $t1, 0
        lw   $t6, 32($sp)
re_nz:
        bge  $t1, $t6, re_nz0
        la   $t2, RT_EDITB
        addu $t2, $t2, $t1
        lbu  $t3, 0($t2)
        li   $t4, 48
        bne  $t3, $t4, re_ng
        addiu $t1, $t1, 1
        j    re_nz
re_nz0:
        li   $t7, 0
re_ng:
        sw   $t7, 36($sp)
        li   $t1, 0
        li   $t2, 0
        li   $t3, 0
        lw   $t0, 28($sp)
re_w:
        bge  $t1, $t0, re_done
        lw   $a2, 12($sp)
        addu $t5, $a2, $t1
        lbu  $t5, 0($t5)
        lw   $t8, 20($sp)
        lw   $t9, 24($sp)
        lw   $a1, 8($sp)
        addu $t6, $a1, $t1
        li   $t7, 57
        beq  $t5, $t7, re_9
        li   $t7, 90
        beq  $t5, $t7, re_z
        li   $t7, 42
        beq  $t5, $t7, re_s
        beq  $t5, $t8, re_dp
        beq  $t5, $t9, re_sep
        li   $t7, 45
        beq  $t5, $t7, re_mi
        li   $t7, 43
        beq  $t5, $t7, re_pl
        li   $t7, 67
        beq  $t5, $t7, re_c
        li   $t7, 82
        beq  $t5, $t7, re_r
        li   $t7, 68
        beq  $t5, $t7, re_d
        li   $t7, 66
        beq  $t5, $t7, re_b
        move $t4, $t5
        j    re_out
re_9:
        la   $t4, RT_EDITB
        addu $t4, $t4, $t2
        lbu  $t4, 0($t4)
        addiu $t2, $t2, 1
        li   $t3, 1
        j    re_out
re_z:
        li   $t9, 32
        j    re_sup
re_s:
        li   $t9, 42
re_sup:
        la   $t4, RT_EDITB
        addu $t4, $t4, $t2
        lbu  $t4, 0($t4)
        addiu $t2, $t2, 1
        li   $t7, 48
        beq  $t4, $t7, re_sup2
        li   $t3, 1
re_sup2:
        bnez $t3, re_out
        move $t4, $t9
        j    re_out
re_dp:
        move $t4, $t5
        li   $t3, 1
        j    re_out
re_sep:
        li   $t4, 32
        beqz $t3, re_out
        move $t4, $t5
        j    re_out
re_mi:
        lw   $t7, 36($sp)
        li   $t4, 32
        beqz $t7, re_out
        li   $t4, 45
        j    re_out
re_pl:
        lw   $t7, 36($sp)
        li   $t4, 43
        beqz $t7, re_out
        li   $t4, 45
        j    re_out
re_c:
re_r:
re_d:
        lw   $t7, 36($sp)
        li   $t4, 32
        beqz $t7, re_out
        move $t4, $t5
        j    re_out
re_b:
        li   $t4, 32
        beqz $t1, re_out
        addu $t7, $a2, $t1
        lbu  $t7, -1($t7)
        li   $t8, 68
        bne  $t7, $t8, re_out
        lw   $t7, 36($sp)
        beqz $t7, re_out
        li   $t4, 66
re_out:
        sb   $t4, 0($t6)
        addiu $t1, $t1, 1
        j    re_w
re_done:
        lw   $t0, 16($sp)
        srl  $t1, $t0, 17
        andi $t1, $t1, 1
        beqz $t1, re_ret
        lw   $a1, 8($sp)
        lw   $t2, 28($sp)
        lbu  $t3, 0($a1)
        li   $t4, 32
        beq  $t3, $t4, re_ret
        li   $t5, 1
re_f1:
        bge  $t5, $t2, re_ret
        addu $t6, $a1, $t5
        lbu  $t7, 0($t6)
        bne  $t7, $t4, re_f2
        addiu $t5, $t5, 1
        j    re_f1
re_f2:
        addiu $t5, $t5, -1
        beqz $t5, re_ret
        addu $t6, $a1, $t5
        sb   $t3, 0($t6)
        sb   $t4, 0($a1)
re_ret:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 48
        jr   $ra

