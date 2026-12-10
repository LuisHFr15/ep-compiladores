# ===== file =====
# FCB: 0 fd, 4 modo (0 fechado,1 input,2 output,3 i-o,4 extend), 8 status, 12 org (1 seq,2 linha,3 indexado),
#      16 tam registro, 20 area do registro, 24 deslocamento da chave, 28 tam da chave, 32 tabela,
#      36 qtd, 40 posicao atual, 44 sujo, 48 livre, 52 nome do arquivo (texto),
#      56 chegou ao fim (proximo READ da 46), 60 nome do SELECT (texto), 64 caminho (256 bytes)
        .data
        .align 2
RT_F1:  .space 8
RT_FNL: .byte 10
RT_DDIR: .space 256
RT_DARG: .space 128
        .align 2
RT_DBP: .word 0
RT_DFILE: .word 0
        .text

# rt_args(a0=argc, a1=argv): o primeiro argumento do MARS (pa) e a pasta dos arquivos de dados ou o proprio arquivo.
# RT_DARG: texto do argumento; RT_DBP: nome base dele (0 se vazio); RT_DFILE: 1 se o argumento abre como arquivo;
# RT_DDIR: pasta onde os nomes relativos do COBOL sao procurados (a pasta passada, ou a pasta do arquivo passado)
rt_args:
        blez $a0, rar_x
        addiu $sp, $sp, -8
        sw   $ra, 0($sp)
        lw   $t0, 0($a1)
        la   $t5, RT_DARG
        move $t6, $t5
        li   $t2, 0
rar_l:
        lbu  $t3, 0($t0)
        beqz $t3, rar_d
        li   $t4, 120
        bge  $t2, $t4, rar_d
        sb   $t3, 0($t5)
        addiu $t5, $t5, 1
        li   $t4, 47
        bne  $t3, $t4, rar_n
        move $t6, $t5
rar_n:
        addiu $t0, $t0, 1
        addiu $t2, $t2, 1
        j    rar_l
rar_d:
        sb   $zero, 0($t5)
        beqz $t2, rar_r
        lbu  $t3, 0($t6)
        beqz $t3, rar_p
        sw   $t6, RT_DBP
rar_p:
        la   $a0, RT_DARG
        li   $a1, 0
        li   $a2, 0
        li   $v0, 13
        syscall
        bltz $v0, rar_nf
        move $a0, $v0
        li   $v0, 16
        syscall
        li   $t0, 1
        sw   $t0, RT_DFILE
        la   $t0, RT_DARG
        la   $t1, RT_DDIR
        lw   $t6, RT_DBP
rar_dd:
        beq  $t0, $t6, rar_dz
        lbu  $t3, 0($t0)
        beqz $t3, rar_dz
        sb   $t3, 0($t1)
        addiu $t0, $t0, 1
        addiu $t1, $t1, 1
        j    rar_dd
rar_dz:
        sb   $zero, 0($t1)
        j    rar_r
rar_nf:
        jal  rt_f_unleak
        la   $t0, RT_DARG
        la   $t1, RT_DDIR
rar_fd:
        lbu  $t3, 0($t0)
        beqz $t3, rar_fe
        sb   $t3, 0($t1)
        addiu $t0, $t0, 1
        addiu $t1, $t1, 1
        j    rar_fd
rar_fe:
        lbu  $t3, -1($t1)
        li   $t4, 47
        beq  $t3, $t4, rar_fz
        sb   $t4, 0($t1)
        addiu $t1, $t1, 1
rar_fz:
        sb   $zero, 0($t1)
rar_r:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 8
rar_x:
        jr   $ra

# rt_f_open(a0=fcb, a1=nome, a2=tam nome, a3=modo)
rt_f_open:
        addiu $sp, $sp, -16
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a3, 8($sp)
        lw   $t0, 4($a0)
        beqz $t0, rfo_ok
        li   $t1, 41
        sw   $t1, 8($a0)
        j    rfo_ret
rfo_ok:
        move $t0, $a2
rfo_trim:
        blez $t0, rfo_cp
        addu $t1, $a1, $t0
        lbu  $t1, -1($t1)
        li   $t2, 32
        bne  $t1, $t2, rfo_cp
        addiu $t0, $t0, -1
        j    rfo_trim
rfo_cp:
        li   $t8, 120
        ble  $t0, $t8, rfo_a0
        move $t0, $t8
rfo_a0:
        lbu  $t7, 0($a1)
        li   $t8, 47
        beq  $t7, $t8, rfo_nl
        lw   $t5, RT_DBP
        beqz $t5, rfo_sg
        li   $t4, 0
rfo_mc:
        bge  $t4, $t0, rfo_me
        addu $t6, $a1, $t4
        lbu  $t6, 0($t6)
        addu $t7, $t5, $t4
        lbu  $t7, 0($t7)
        bne  $t6, $t7, rfo_sg
        addiu $t4, $t4, 1
        j    rfo_mc
rfo_me:
        addu $t7, $t5, $t4
        lbu  $t7, 0($t7)
        beqz $t7, rfo_al
rfo_sg:
        lw   $t5, RT_DFILE
        beqz $t5, rfo_nl
        la   $t5, FCBTAB
        lw   $t5, 4($t5)
        bnez $t5, rfo_nl
rfo_al:
        addiu $t3, $a0, 64
        la   $t5, RT_DARG
rfo_ac:
        lbu  $t6, 0($t5)
        sb   $t6, 0($t3)
        addiu $t3, $t3, 1
        beqz $t6, rfo_pd
        addiu $t5, $t5, 1
        j    rfo_ac
rfo_nl:
        addiu $t3, $a0, 64
        la   $t5, RT_DDIR
        lbu  $t6, 0($t5)
        beqz $t6, rfo_pd
        lbu  $t7, 0($a1)
        li   $t8, 47
        beq  $t7, $t8, rfo_pd
rfo_dc:
        lbu  $t6, 0($t5)
        beqz $t6, rfo_pd
        sb   $t6, 0($t3)
        addiu $t5, $t5, 1
        addiu $t3, $t3, 1
        j    rfo_dc
rfo_pd:
        sw   $t3, 52($a0)
        li   $t4, 0
rfo_cl:
        bge  $t4, $t0, rfo_cd
        addu $t5, $a1, $t4
        lbu  $t5, 0($t5)
        addu $t6, $t3, $t4
        sb   $t5, 0($t6)
        addiu $t4, $t4, 1
        j    rfo_cl
rfo_cd:
        addu $t6, $t3, $t4
        sb   $zero, 0($t6)
        li   $a1, 0
        li   $t5, 2
        beq  $a3, $t5, rfo_fo
        li   $t5, 4
        bne  $a3, $t5, rfo_op
        addiu $a0, $a0, 64
        li   $a2, 0
        li   $v0, 13
        syscall
        lw   $a0, 4($sp)
        bltz $v0, rfo_e35
        move $a0, $v0
        li   $v0, 16
        syscall
        lw   $a0, 4($sp)
        lw   $a3, 8($sp)
        li   $a1, 9
        j    rfo_op
rfo_fo:
        li   $a1, 1
rfo_op:
        addiu $a0, $a0, 64
        li   $a2, 0
        li   $v0, 13
        syscall
        lw   $a0, 4($sp)
        lw   $a3, 8($sp)
        bltz $v0, rfo_err
rfo_su:
        sw   $v0, 0($a0)
        sw   $a3, 4($a0)
        sw   $zero, 8($a0)
        sw   $zero, 56($a0)
        lw   $t0, 12($a0)
        li   $t1, 3
        bne  $t0, $t1, rfo_ret
        li   $t2, 2
        beq  $a3, $t2, rfo_idxo
        sw   $zero, 36($a0)
        sw   $zero, 40($a0)
        sw   $zero, 44($a0)
rfo_ld:
        lw   $t3, 36($a0)
        lw   $t4, 16($a0)
        mul  $t5, $t3, $t4
        lw   $t6, 32($a0)
        addu $a1, $t6, $t5
        lw   $a2, 16($a0)
        lw   $a0, 0($a0)
        li   $v0, 14
        syscall
        lw   $a0, 4($sp)
        lw   $t4, 16($a0)
        bne  $v0, $t4, rfo_ldd
        lw   $t3, 36($a0)
        addiu $t3, $t3, 1
        sw   $t3, 36($a0)
        li   $t5, 256
        blt  $t3, $t5, rfo_ld
        lw   $a1, 20($a0)
        lw   $a2, 16($a0)
        lw   $a0, 0($a0)
        li   $v0, 14
        syscall
        lw   $a0, 4($sp)
        lw   $t4, 16($a0)
        bne  $v0, $t4, rfo_ldd
        li   $t6, 34
        sw   $t6, 8($a0)
rfo_ldd:
        lw   $a0, 0($a0)
        li   $v0, 16
        syscall
        lw   $a0, 4($sp)
        li   $t0, -1
        sw   $t0, 0($a0)
        j    rfo_ret
rfo_idxo:
        sw   $zero, 36($a0)
        sw   $zero, 40($a0)
        li   $t3, 1
        sw   $t3, 44($a0)
        lw   $a0, 0($a0)
        li   $v0, 16
        syscall
        lw   $a0, 4($sp)
        li   $t0, -1
        sw   $t0, 0($a0)
        j    rfo_ret
rfo_err:
        jal  rt_f_unleak
        lw   $a0, 4($sp)
        lw   $a3, 8($sp)
        li   $t0, 35
        li   $t1, 2
        beq  $a3, $t1, rfo_e30
        li   $t1, 4
        bne  $a3, $t1, rfo_es
rfo_e30:
        li   $t0, 30
        j    rfo_es
rfo_e35:
        jal  rt_f_unleak
        lw   $a0, 4($sp)
        li   $t0, 35
rfo_es:
        sw   $t0, 8($a0)
rfo_ret:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 16
        jr   $ra

# rt_f_unleak(): libera o descritor que o MARS deixa preso quando um OPEN falha
# (o primeiro descritor que nenhum arquivo aberto usa); sem isso o nome fica bloqueado
rt_f_unleak:
        li   $t0, 3
rfu_f:
        li   $t1, 32
        bge  $t0, $t1, rfu_e
        la   $t2, FCBTAB
rfu_c:
        lw   $t3, 0($t2)
        beqz $t3, rfu_x
        lw   $t4, 0($t3)
        beq  $t4, $t0, rfu_n
        addiu $t2, $t2, 4
        j    rfu_c
rfu_n:
        addiu $t0, $t0, 1
        j    rfu_f
rfu_x:
        move $a0, $t0
        li   $v0, 16
        syscall
rfu_e:
        jr   $ra

# rt_f_close(a0=fcb)
rt_f_close:
        lw   $t0, 4($a0)
        bnez $t0, rfc_ok
        li   $t1, 42
        sw   $t1, 8($a0)
        jr   $ra
rfc_ok:
        lw   $t0, 12($a0)
        li   $t1, 3
        bne  $t0, $t1, rfc_cl
        lw   $t2, 44($a0)
        beqz $t2, rfc_end
        move $t9, $a0
        addiu $a0, $t9, 64
        li   $a1, 1
        li   $a2, 0
        li   $v0, 13
        syscall
        move $t8, $v0
        bltz $t8, rfc_end2
        move $a0, $t8
        lw   $a1, 32($t9)
        lw   $t3, 36($t9)
        lw   $t4, 16($t9)
        mul  $a2, $t3, $t4
        li   $v0, 15
        syscall
        move $a0, $t8
        li   $v0, 16
        syscall
rfc_end2:
        move $a0, $t9
        j    rfc_end
rfc_cl:
        move $t9, $a0
        lw   $a0, 0($t9)
        li   $v0, 16
        syscall
        move $a0, $t9
rfc_end:
        li   $t0, -1
        sw   $t0, 0($a0)
        sw   $zero, 4($a0)
        sw   $zero, 8($a0)
        sw   $zero, 44($a0)
        sw   $zero, 56($a0)
        jr   $ra

# rt_f_read(a0=fcb): leitura sequencial
rt_f_read:
        lw   $t0, 4($a0)
        li   $t1, 1
        beq  $t0, $t1, rfr_m0
        li   $t1, 3
        beq  $t0, $t1, rfr_m0
        li   $t1, 47
        sw   $t1, 8($a0)
        jr   $ra
rfr_m0:
        lw   $t0, 56($a0)
        beqz $t0, rfr_m
        li   $t1, 46
        sw   $t1, 8($a0)
        jr   $ra
rfr_m:
        lw   $t0, 12($a0)
        li   $t1, 2
        beq  $t0, $t1, rfr_line
        li   $t1, 3
        beq  $t0, $t1, rfr_idx
        move $t9, $a0
        lw   $a0, 0($t9)
        lw   $a1, 20($t9)
        lw   $a2, 16($t9)
        li   $v0, 14
        syscall
        move $a0, $t9
        blez $v0, rfr_eof
        lw   $t2, 16($a0)
        bge  $v0, $t2, rfr_ok
        lw   $t3, 20($a0)
        li   $t4, 32
rfr_pf:
        bge  $v0, $t2, rfr_ok
        addu $t5, $t3, $v0
        sb   $t4, 0($t5)
        addiu $v0, $v0, 1
        j    rfr_pf
rfr_eof:
        li   $t1, 10
        sw   $t1, 8($a0)
        li   $t1, 1
        sw   $t1, 56($a0)
        jr   $ra
rfr_ok:
        sw   $zero, 8($a0)
        jr   $ra
rfr_line:
        move $t9, $a0
        li   $t6, 0
        li   $t7, 0
        lw   $t8, 16($t9)
rfr_ll:
        lw   $a0, 0($t9)
        la   $a1, RT_F1
        li   $a2, 1
        li   $v0, 14
        syscall
        blez $v0, rfr_le
        la   $t0, RT_F1
        lbu  $t0, 0($t0)
        li   $t1, 10
        beq  $t0, $t1, rfr_pad
        li   $t1, 13
        beq  $t0, $t1, rfr_ll
        li   $t7, 1
        bge  $t6, $t8, rfr_ll
        lw   $t2, 20($t9)
        addu $t2, $t2, $t6
        sb   $t0, 0($t2)
        addiu $t6, $t6, 1
        j    rfr_ll
rfr_le:
        bnez $t7, rfr_pad
        move $a0, $t9
        j    rfr_eof
rfr_pad:
        lw   $t2, 20($t9)
        li   $t4, 32
rfr_lp:
        bge  $t6, $t8, rfr_ld
        addu $t5, $t2, $t6
        sb   $t4, 0($t5)
        addiu $t6, $t6, 1
        j    rfr_lp
rfr_ld:
        move $a0, $t9
        sw   $zero, 8($a0)
        jr   $ra
rfr_idx:
        lw   $t0, 40($a0)
        lw   $t1, 36($a0)
        blt  $t0, $t1, rfr_ix
        j    rfr_eof
rfr_ix:
        lw   $t2, 16($a0)
        mul  $t3, $t0, $t2
        lw   $t4, 32($a0)
        addu $t4, $t4, $t3
        lw   $t5, 20($a0)
        li   $t6, 0
rfr_ic:
        bge  $t6, $t2, rfr_id
        addu $t7, $t4, $t6
        lbu  $t7, 0($t7)
        addu $t8, $t5, $t6
        sb   $t7, 0($t8)
        addiu $t6, $t6, 1
        j    rfr_ic
rfr_id:
        addiu $t0, $t0, 1
        sw   $t0, 40($a0)
        sw   $zero, 8($a0)
        jr   $ra

# rf_find(a0=fcb) -> v0 = indice do registro com a chave igual a da area do registro, ou -1
rf_find:
        lw   $t0, 36($a0)
        lw   $t1, 16($a0)
        lw   $t2, 32($a0)
        lw   $t3, 20($a0)
        lw   $t4, 24($a0)
        lw   $t5, 28($a0)
        li   $t6, 0
rff_l:
        bge  $t6, $t0, rff_nf
        mul  $t7, $t6, $t1
        addu $t7, $t2, $t7
        addu $t7, $t7, $t4
        addu $t8, $t3, $t4
        li   $t9, 0
rff_c:
        bge  $t9, $t5, rff_f
        addu $v0, $t7, $t9
        lbu  $v0, 0($v0)
        addu $v1, $t8, $t9
        lbu  $v1, 0($v1)
        bne  $v0, $v1, rff_n
        addiu $t9, $t9, 1
        j    rff_c
rff_n:
        addiu $t6, $t6, 1
        j    rff_l
rff_f:
        move $v0, $t6
        jr   $ra
rff_nf:
        li   $v0, -1
        jr   $ra

# rt_f_readkey(a0=fcb)
rt_f_readkey:
        addiu $sp, $sp, -8
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        lw   $t0, 4($a0)
        li   $t1, 1
        beq  $t0, $t1, rfk_m
        li   $t1, 3
        beq  $t0, $t1, rfk_m
        li   $t1, 47
        sw   $t1, 8($a0)
        j    rfk_r
rfk_m:
        jal  rf_find
        lw   $a0, 4($sp)
        bgez $v0, rfk_f
        li   $t1, 23
        sw   $t1, 8($a0)
        j    rfk_r
rfk_f:
        addiu $t0, $v0, 1
        sw   $t0, 40($a0)
        lw   $t2, 16($a0)
        mul  $t3, $v0, $t2
        lw   $t4, 32($a0)
        addu $t4, $t4, $t3
        lw   $t5, 20($a0)
        li   $t6, 0
rfk_c:
        bge  $t6, $t2, rfk_d
        addu $t7, $t4, $t6
        lbu  $t7, 0($t7)
        addu $t8, $t5, $t6
        sb   $t7, 0($t8)
        addiu $t6, $t6, 1
        j    rfk_c
rfk_d:
        sw   $zero, 8($a0)
rfk_r:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 8
        jr   $ra

# rt_f_start(a0=fcb)
rt_f_start:
        addiu $sp, $sp, -8
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        lw   $t0, 4($a0)
        li   $t1, 1
        beq  $t0, $t1, rfs_m
        li   $t1, 3
        beq  $t0, $t1, rfs_m
        li   $t1, 47
        sw   $t1, 8($a0)
        j    rfs_r
rfs_m:
        jal  rf_find
        lw   $a0, 4($sp)
        bgez $v0, rfs_f
        li   $t1, 23
        sw   $t1, 8($a0)
        li   $t1, 1
        sw   $t1, 56($a0)
        j    rfs_r
rfs_f:
        sw   $v0, 40($a0)
        sw   $zero, 8($a0)
        sw   $zero, 56($a0)
rfs_r:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 8
        jr   $ra

# rt_f_write(a0=fcb, a1=registro, a2=tam)
rt_f_write:
        addiu $sp, $sp, -16
        sw   $ra, 0($sp)
        sw   $a0, 4($sp)
        sw   $a1, 8($sp)
        sw   $a2, 12($sp)
        lw   $t0, 4($a0)
        li   $t1, 2
        beq  $t0, $t1, rfw_m
        li   $t1, 3
        beq  $t0, $t1, rfw_m
        li   $t1, 4
        beq  $t0, $t1, rfw_m
        li   $t1, 48
        sw   $t1, 8($a0)
        j    rfw_r
rfw_m:
        lw   $t0, 12($a0)
        li   $t1, 3
        beq  $t0, $t1, rfw_idx
        li   $t1, 2
        beq  $t0, $t1, rfw_line
        lw   $a0, 0($a0)
        li   $v0, 15
        syscall
        j    rfw_ok
rfw_line:
rfw_tr:
        blez $a2, rfw_lw
        addu $t2, $a1, $a2
        lbu  $t2, -1($t2)
        li   $t3, 32
        bne  $t2, $t3, rfw_lw
        addiu $a2, $a2, -1
        j    rfw_tr
rfw_lw:
        lw   $a0, 0($a0)
        li   $v0, 15
        syscall
        lw   $a0, 4($sp)
        lw   $a0, 0($a0)
        la   $a1, RT_FNL
        li   $a2, 1
        li   $v0, 15
        syscall
        j    rfw_ok
rfw_idx:
        jal  rf_find
        lw   $a0, 4($sp)
        bltz $v0, rfw_ni
        li   $t1, 22
        sw   $t1, 8($a0)
        j    rfw_r
rfw_ni:
        lw   $t0, 36($a0)
        li   $t1, 256
        blt  $t0, $t1, rfw_ad
        li   $t1, 34
        sw   $t1, 8($a0)
        j    rfw_r
rfw_ad:
        lw   $t2, 16($a0)
        mul  $t3, $t0, $t2
        lw   $t4, 32($a0)
        addu $t4, $t4, $t3
        lw   $t5, 20($a0)
        li   $t6, 0
rfw_ic:
        bge  $t6, $t2, rfw_id
        addu $t7, $t5, $t6
        lbu  $t7, 0($t7)
        addu $t8, $t4, $t6
        sb   $t7, 0($t8)
        addiu $t6, $t6, 1
        j    rfw_ic
rfw_id:
        addiu $t0, $t0, 1
        sw   $t0, 36($a0)
        li   $t1, 1
        sw   $t1, 44($a0)
rfw_ok:
        lw   $a0, 4($sp)
        sw   $zero, 8($a0)
rfw_r:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 16
        jr   $ra

# rt_f_check(a0=fcb, a1=menor status tratado, a2=maior status tratado)
# status != 0 fora de [a1,a2]: erro fatal como o GnuCOBOL (arquivo sem FILE STATUS), saida 1
rt_f_check:
        lw   $t0, 8($a0)
        beqz $t0, rfx_ok
        blt  $t0, $a1, rfx_fail
        ble  $t0, $a2, rfx_ok
rfx_fail:
        move $t9, $a0
        la   $a0, RTX_ERR
        li   $v0, 4
        syscall
        la   $t2, RTX_TAB
rfx_s:
        lw   $t3, 0($t2)
        beqz $t3, rfx_d
        beq  $t3, $t0, rfx_f
        addiu $t2, $t2, 8
        j    rfx_s
rfx_f:
        lw   $a0, 4($t2)
        j    rfx_p
rfx_d:
        la   $a0, RTM_30
rfx_p:
        li   $v0, 4
        syscall
        la   $a0, RTX_ST
        li   $v0, 4
        syscall
        lw   $t0, 8($t9)
        li   $t1, 10
        div  $t0, $t1
        mflo $a0
        addiu $a0, $a0, 48
        li   $v0, 11
        syscall
        mfhi $a0
        addiu $a0, $a0, 48
        li   $v0, 11
        syscall
        la   $a0, RTX_FOR
        li   $v0, 4
        syscall
        lw   $a0, 60($t9)
        li   $v0, 4
        syscall
        lw   $t4, 52($t9)
        beqz $t4, rfx_nl
        la   $a0, RTX_QO
        li   $v0, 4
        syscall
        li   $t5, 0
        li   $t6, 0
        move $t7, $t4
rfx_sc:
        lbu  $t8, 0($t7)
        beqz $t8, rfx_sd
        li   $t1, 46
        bne  $t8, $t1, rfx_s1
        li   $t5, 1
rfx_s1:
        li   $t1, 47
        bne  $t8, $t1, rfx_s2
        li   $t6, 1
rfx_s2:
        addiu $t7, $t7, 1
        j    rfx_sc
rfx_sd:
        li   $t3, 0
        beqz $t5, rfx_m0
        bnez $t6, rfx_m0
        li   $t3, 1
rfx_m0:
        addiu $t2, $t9, 64
        lbu  $t0, 0($t2)
        bnez $t0, rfx_h
        move $t2, $t4
rfx_h:
        move $t8, $t3
        beq  $t2, $t4, rfx_h2
        li   $t8, 1
rfx_h2:
        move $t7, $t4
rfx_pl:
        lbu  $a0, 0($t7)
        beqz $a0, rfx_pe
        beqz $t3, rfx_pc
        li   $t1, 46
        bne  $a0, $t1, rfx_pc
        li   $a0, 95
rfx_pc:
        li   $v0, 11
        syscall
        addiu $t7, $t7, 1
        j    rfx_pl
rfx_pe:
        beqz $t8, rfx_q
        la   $a0, RTX_ARW
        li   $v0, 4
        syscall
        move $a0, $t2
        li   $v0, 4
        syscall
        la   $a0, RTX_CP
        j    rfx_cp
rfx_q:
        la   $a0, RTX_QC
rfx_cp:
        li   $v0, 4
        syscall
rfx_nl:
        li   $a0, 10
        li   $v0, 11
        syscall
        jal  rt_f_closeall
        li   $a0, 1
        li   $v0, 17
        syscall
rfx_ok:
        jr   $ra

# rt_f_closeall(): fecha os arquivos abertos (grava as tabelas indexadas)
rt_f_closeall:
        addiu $sp, $sp, -8
        sw   $ra, 0($sp)
        la   $t0, FCBTAB
        sw   $t0, 4($sp)
rfa_l:
        lw   $t0, 4($sp)
        lw   $a0, 0($t0)
        beqz $a0, rfa_e
        addiu $t0, $t0, 4
        sw   $t0, 4($sp)
        lw   $t1, 4($a0)
        beqz $t1, rfa_l
        jal  rt_f_close
        j    rfa_l
rfa_e:
        lw   $ra, 0($sp)
        addiu $sp, $sp, 8
        jr   $ra

        .data
RTX_ERR: .asciiz "libcob: error: "
RTX_ST:  .asciiz " (status = "
RTX_FOR: .asciiz ") for file "
RTX_QO:  .asciiz " ('"
RTX_ARW: .asciiz "' => "
RTX_CP:  .asciiz ")"
RTX_QC:  .asciiz "')"
RTM_10:  .asciiz "end of file"
RTM_21:  .asciiz "key order not ascending"
RTM_22:  .asciiz "record key already exists"
RTM_23:  .asciiz "record key does not exist"
RTM_30:  .asciiz "permanent file error"
RTM_34:  .asciiz "boundary violation"
RTM_35:  .asciiz "file does not exist"
RTM_37:  .asciiz "permission denied"
RTM_41:  .asciiz "file already open"
RTM_42:  .asciiz "file not open"
RTM_46:  .asciiz "READ after unsuccessful READ/START"
RTM_47:  .asciiz "READ/START not allowed, file not open for input"
RTM_48:  .asciiz "WRITE not allowed, file not open for output"
        .align 2
RTX_TAB: .word 10, RTM_10, 21, RTM_21, 22, RTM_22, 23, RTM_23, 30, RTM_30, 34, RTM_34, 35, RTM_35, 37, RTM_37, 41, RTM_41, 42, RTM_42, 46, RTM_46, 47, RTM_47, 48, RTM_48, 0, 0
        .text
