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
