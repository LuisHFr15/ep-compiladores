# ===== clock =====
        .data
        .align 3
RT_DBL:   .double 4294967296.0, 86400000.0, 1000.0, 1000000000.0
RT_CLKB:  .space 16
RT_CUM:   .word 0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334
        .text

# rt_clock_put(a0=valor, a1=digitos, a2=destino): escreve o valor com zeros a esquerda
rt_clock_put:
        addu $t0, $a2, $a1
        li   $t1, 10
rkp_l:
        blez $a1, rkp_e
        div  $a0, $t1
        mfhi $t2
        mflo $a0
        addiu $t2, $t2, 48
        addiu $t0, $t0, -1
        sb   $t2, 0($t0)
        addiu $a1, $a1, -1
        j    rkp_l
rkp_e:
        jr   $ra

# rt_clock(a0=tipo) -> v0 = tamanho, texto em RT_CLKB (UTC)
# tipos: 1 DATE (AAMMDD), 2 DATE YYYYMMDD, 3 DAY (AADDD), 4 DAY YYYYDDD, 5 DAY-OF-WEEK, 6 TIME (HHMMSSCC)
rt_clock:
        addiu $sp, $sp, -32
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        li   $v0, 30
        syscall
        mtc1 $a1, $f0
        cvt.d.w $f0, $f0
        la   $t0, RT_DBL
        l.d  $f4, 0($t0)
        mul.d $f0, $f0, $f4
        mtc1 $a0, $f2
        cvt.d.w $f2, $f2
        bgez $a0, rcl_p
        add.d $f2, $f2, $f4
rcl_p:
        add.d $f0, $f0, $f2
        lw   $t3, RT_TZ
        mtc1 $t3, $f14
        cvt.d.w $f14, $f14
        l.d  $f16, 16($t0)
        mul.d $f14, $f14, $f16
        add.d $f0, $f0, $f14
        l.d  $f6, 8($t0)
        div.d $f8, $f0, $f6
        floor.w.d $f10, $f8
        mfc1 $t1, $f10
        mtc1 $t1, $f12
        cvt.d.w $f12, $f12
        mul.d $f12, $f12, $f6
        sub.d $f0, $f0, $f12
        cvt.w.d $f0, $f0
        mfc1 $t2, $f0
        sw   $t1, 8($sp)
        sw   $t2, 12($sp)
        lw   $t3, 4($sp)
        li   $t4, 5
        beq  $t3, $t4, rcl_dow
        li   $t4, 6
        beq  $t3, $t4, rcl_time
        addiu $t5, $t1, 719468
        li   $t6, 146097
        div  $t5, $t6
        mflo $t7
        mfhi $t8
        bgez $t8, rcl_e
        addiu $t7, $t7, -1
        addu $t8, $t8, $t6
rcl_e:
        li   $t0, 1460
        div  $t8, $t0
        mflo $t0
        li   $t1, 36524
        div  $t8, $t1
        mflo $t1
        li   $t2, 146096
        div  $t8, $t2
        mflo $t2
        subu $t9, $t8, $t0
        addu $t9, $t9, $t1
        subu $t9, $t9, $t2
        li   $t0, 365
        div  $t9, $t0
        mflo $t9
        li   $t0, 400
        mul  $t0, $t7, $t0
        addu $t0, $t0, $t9
        li   $t1, 365
        mul  $t1, $t9, $t1
        srl  $t2, $t9, 2
        addu $t1, $t1, $t2
        li   $t2, 100
        div  $t9, $t2
        mflo $t2
        subu $t1, $t1, $t2
        subu $t1, $t8, $t1
        li   $t2, 5
        mul  $t2, $t1, $t2
        addiu $t2, $t2, 2
        li   $t3, 153
        div  $t2, $t3
        mflo $t2
        li   $t3, 153
        mul  $t3, $t2, $t3
        addiu $t3, $t3, 2
        li   $t4, 5
        div  $t3, $t4
        mflo $t3
        subu $t3, $t1, $t3
        addiu $t3, $t3, 1
        li   $t4, 10
        blt  $t2, $t4, rcl_m1
        addiu $t2, $t2, -9
        j    rcl_m2
rcl_m1:
        addiu $t2, $t2, 3
rcl_m2:
        li   $t4, 3
        bge  $t2, $t4, rcl_y
        addiu $t0, $t0, 1
rcl_y:
        sw   $t0, 16($sp)
        sw   $t2, 20($sp)
        sw   $t3, 24($sp)
        la   $a2, RT_CLKB
        lw   $t5, 4($sp)
        li   $t6, 3
        bge  $t5, $t6, rcl_day
        li   $t6, 2
        bne  $t5, $t6, rcl_d6
        lw   $a0, 16($sp)
        li   $a1, 4
        jal  rt_clock_put
        la   $a2, RT_CLKB
        addiu $a2, $a2, 4
        li   $t6, 8
        sw   $t6, 28($sp)
        j    rcl_md
rcl_d6:
        lw   $a0, 16($sp)
        li   $t6, 100
        div  $a0, $t6
        mfhi $a0
        li   $a1, 2
        jal  rt_clock_put
        la   $a2, RT_CLKB
        addiu $a2, $a2, 2
        li   $t6, 6
        sw   $t6, 28($sp)
rcl_md:
        lw   $a0, 20($sp)
        li   $a1, 2
        jal  rt_clock_put
        la   $a2, RT_CLKB
        lw   $t6, 28($sp)
        addiu $a2, $a2, -2
        addu $a2, $a2, $t6
        lw   $a0, 24($sp)
        li   $a1, 2
        jal  rt_clock_put
        lw   $v0, 28($sp)
        j    rcl_ret
rcl_day:
        lw   $t0, 16($sp)
        lw   $t1, 20($sp)
        lw   $t2, 24($sp)
        la   $t3, RT_CUM
        addiu $t4, $t1, -1
        sll  $t4, $t4, 2
        addu $t3, $t3, $t4
        lw   $t3, 0($t3)
        addu $t2, $t2, $t3
        li   $t4, 2
        ble  $t1, $t4, rcl_nl
        li   $t5, 4
        div  $t0, $t5
        mfhi $t5
        bnez $t5, rcl_nl
        li   $t5, 100
        div  $t0, $t5
        mfhi $t5
        bnez $t5, rcl_lp
        li   $t5, 400
        div  $t0, $t5
        mfhi $t5
        bnez $t5, rcl_nl
rcl_lp:
        addiu $t2, $t2, 1
rcl_nl:
        sw   $t2, 24($sp)
        lw   $t5, 4($sp)
        li   $t6, 4
        bne  $t5, $t6, rcl_dy2
        move $a0, $t0
        li   $a1, 4
        la   $a2, RT_CLKB
        jal  rt_clock_put
        la   $a2, RT_CLKB
        addiu $a2, $a2, 4
        li   $t6, 7
        sw   $t6, 28($sp)
        j    rcl_dd
rcl_dy2:
        li   $t6, 100
        div  $t0, $t6
        mfhi $a0
        li   $a1, 2
        la   $a2, RT_CLKB
        jal  rt_clock_put
        la   $a2, RT_CLKB
        addiu $a2, $a2, 2
        li   $t6, 5
        sw   $t6, 28($sp)
rcl_dd:
        lw   $a0, 24($sp)
        li   $a1, 3
        jal  rt_clock_put
        lw   $v0, 28($sp)
        j    rcl_ret
rcl_dow:
        lw   $t1, 8($sp)
        addiu $t1, $t1, 3
        li   $t2, 7
        div  $t1, $t2
        mfhi $t1
        addiu $a0, $t1, 1
        li   $a1, 1
        la   $a2, RT_CLKB
        jal  rt_clock_put
        li   $v0, 1
        j    rcl_ret
rcl_time:
        lw   $t2, 12($sp)
        li   $t3, 1000
        div  $t2, $t3
        mflo $t4
        mfhi $t5
        li   $t6, 10
        div  $t5, $t6
        mflo $t5
        li   $t6, 3600
        div  $t4, $t6
        mflo $t7
        mfhi $t8
        li   $t6, 60
        div  $t8, $t6
        mflo $t9
        mfhi $t8
        sw   $t9, 16($sp)
        sw   $t8, 20($sp)
        sw   $t5, 24($sp)
        move $a0, $t7
        li   $a1, 2
        la   $a2, RT_CLKB
        jal  rt_clock_put
        lw   $a0, 16($sp)
        li   $a1, 2
        la   $a2, RT_CLKB
        addiu $a2, $a2, 2
        jal  rt_clock_put
        lw   $a0, 20($sp)
        li   $a1, 2
        la   $a2, RT_CLKB
        addiu $a2, $a2, 4
        jal  rt_clock_put
        lw   $a0, 24($sp)
        li   $a1, 2
        la   $a2, RT_CLKB
        addiu $a2, $a2, 6
        jal  rt_clock_put
        li   $v0, 8
rcl_ret:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 32
        jr   $ra

# rt_int_of_date(a0=AAAAMMDD) -> v0 = dias desde 31/12/1600 (FUNCTION INTEGER-OF-DATE)
rt_int_of_date:
        li   $t0, 10000
        div  $a0, $t0
        mflo $t1
        mfhi $t2
        li   $t0, 100
        div  $t2, $t0
        mflo $t2
        mfhi $t3
        li   $t4, 2
        bgt  $t2, $t4, rid_a
        addiu $t1, $t1, -1
rid_a:
        li   $t5, 400
        div  $t1, $t5
        mflo $t5
        mfhi $t6
        li   $t7, 365
        mul  $t7, $t6, $t7
        srl  $t8, $t6, 2
        addu $t7, $t7, $t8
        li   $t8, 100
        div  $t6, $t8
        mflo $t8
        subu $t7, $t7, $t8
        bgt  $t2, $t4, rid_b
        addiu $t9, $t2, 9
        j    rid_c
rid_b:
        addiu $t9, $t2, -3
rid_c:
        li   $t0, 153
        mul  $t9, $t9, $t0
        addiu $t9, $t9, 2
        li   $t0, 5
        div  $t9, $t0
        mflo $t9
        addu $t9, $t9, $t3
        addiu $t9, $t9, -1
        addu $t7, $t7, $t9
        li   $t0, 146097
        mul  $t5, $t5, $t0
        addu $v0, $t5, $t7
        addiu $v0, $v0, -719468
        addiu $v0, $v0, 134775
        jr   $ra

# rt_random(a0=num) -> numero em [0,1) com 9 casas (FUNCTION RANDOM)
rt_random:
        addiu $sp, $sp, -8
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        li   $a0, 0
        li   $v0, 43
        syscall
        la   $t0, RT_DBL
        l.d  $f2, 24($t0)
        mul.d $f0, $f0, $f2
        cvt.w.d $f0, $f0
        mfc1 $a1, $f0
        lw   $a0, 4($sp)
        li   $a2, 9
        jal  rt_num_from_int
        lw   $ra, 0($sp)
        addiu $sp, $sp, 8
        jr   $ra
