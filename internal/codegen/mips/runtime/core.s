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
