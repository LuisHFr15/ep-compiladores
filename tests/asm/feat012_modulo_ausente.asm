# gerado por cobolc
	.data
	.align 2
DATA:
	.byte 48,48,48,48,48,48,48,48,48,48,53,0
S1:	.byte 65,78,84,69,83,32,68,65,32,67,72,65,77,65,68,65
N2:	.byte 108,105,98,99,111,98,58,32,101,114,114,111,114,58,32,109,111,100,117,108,101,32,39,78,65,79,69,88,73,83,84,69,39,32,110,111,116,32,102,111,117,110,100,10,0
S3:	.byte 78,65,79,32,67,72,69,71,65,32,65,81,85,73
	.align 2
	.align 2
FCBTAB:	.word 0

	.text
	.globl main
main:
	la $s0, DATA
	la $s0, DATA
P0:
	la $a0, S1
	li $a1, 16
	jal rt_print
	jal rt_print_nl
	la $a0, N2
	jal rt_module_missing
	la $a0, S3
	li $a1, 14
	jal rt_print
	jal rt_print_nl
	li $v0, 10
	syscall
X0:
E0:
	lw $t2, RT_PSP
	beqz $t2, K4
	la $t3, RT_PSTK
	addu $t3, $t3, $t2
	lw $t4, -4($t3)
	la $t5, E0
	bne $t4, $t5, K4
	lw $t4, -8($t3)
	addiu $t2, $t2, -8
	sw $t2, RT_PSP
	jr $t4
K4:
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

