# CE119 - LAB 04 - PHAN MO RONG: chia co dau (div_sw) va doi so co dau (itoa)
# Ho ten: Trinh Quoc Dat   MSSV: 25520297   Lop: VMTN2025

        .data
dtest:  .word 7, 2
        .word -7, 2
        .word 7, -2
        .word -7, -2
        .word 0x80000000, -1
itest:  .word 0x80000000, -7, 0, 2147483647, 25520297
buf:    .space 16
sp1:    .asciiz " "
nl:     .asciiz "\n"

        .text
        .globl main
main:
        # ---- Bang 16: div_sw so voi div ----
        la    $s4, dtest
        li    $s5, 5
mnext:
        lw    $s2, 0($s4)
        lw    $s3, 4($s4)
        move  $a0, $s2
        move  $a1, $s3
        jal   div_sw
        move  $s6, $v0
        move  $s7, $v1
        move  $a0, $s6                  # thuong (thap phan co dau)
        li    $v0, 1
        syscall
        la    $a0, sp1
        li    $v0, 4
        syscall
        move  $a0, $s7                  # so du
        li    $v0, 1
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall
        div   $s2, $s3                  # lenh phan cung
        mflo  $a0
        li    $v0, 1
        syscall
        la    $a0, sp1
        li    $v0, 4
        syscall
        mfhi  $a0
        li    $v0, 1
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall
        addiu $s4, $s4, 8
        addiu $s5, $s5, -1
        bne   $s5, $zero, mnext
        # ---- kiem thu itoa ----
        la    $s4, itest
        li    $s5, 5
inext:
        lw    $a0, 0($s4)
        la    $a1, buf
        jal   itoa
        la    $a0, buf
        li    $v0, 4
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall
        addiu $s4, $s4, 4
        addiu $s5, $s5, -1
        bne   $s5, $zero, inext
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# div_sw: chia co dau: chia hai tri tuyet doi bang divu_sw, thuong am neu hai so
#         trai dau, so du cung dau so bi chia (du = bi chia - thuong x chia)
#   vao : $a0, $a1 (co dau) ; ra: $v0 = thuong, $v1 = so du
#   dung: $s0 (dau thuong), $s1 (dau so du), $t0, $t1 ; goi divu_sw
#----------------------------------------------------------------
div_sw:
        addiu $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)
        srl   $t0, $a0, 31
        srl   $t1, $a1, 31
        xor   $s0, $t0, $t1             # 1 neu thuong am
        move  $s1, $t0                  # 1 neu so du am
        bgez  $a0, dabsA
        subu  $a0, $zero, $a0
dabsA:
        bgez  $a1, dabsB
        subu  $a1, $zero, $a1
dabsB:
        jal   divu_sw
        beq   $s0, $zero, dqok
        subu  $v0, $zero, $v0
dqok:
        beq   $s1, $zero, drok
        subu  $v1, $zero, $v1
drok:
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra

#----------------------------------------------------------------
# itoa: doi so co dau sang chuoi thap phan: neu am thi ghi '-' roi goi utoa
#   vao : $a0 = gia tri co dau, $a1 = dia chi vung dem (>= 12 byte)
#   ra  : $v0 = do dai chuoi (ke ca dau '-')
#   dung: $s0 (1 neu co dau '-') ; goi utoa
#----------------------------------------------------------------
itoa:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        move  $s0, $zero
        bgez  $a0, ipos
        li    $t0, 45                   # '-'
        sb    $t0, 0($a1)
        addiu $a1, $a1, 1
        subu  $a0, $zero, $a0           # |x| (subu: -2^31 van thanh 0x80000000)
        li    $s0, 1
ipos:
        jal   utoa                      # utoa coi 0x80000000 la 2147483648
        addu  $v0, $v0, $s0
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

#----------------------------------------------------------------
# divu_sw: chia khong dau 32 bit bang giai thuat trong slide, 33 buoc
#   vao : $a0 = so bi chia, $a1 = so chia
#   ra  : $v0 = thuong, $v1 = so du ; so chia = 0 -> $v0 = 0xFFFFFFFF, $v1 = $a0
#   dung: So Du 64 bit = ($t1:$t0), So chia 64 bit = ($t3:$t2),
#         $t4 (so sanh), $t5 (muon), $t6, $t7 (dem buoc) ; thu tuc la
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, dstart
        li    $v0, -1                   # chia cho 0
        move  $v1, $a0
        jr    $ra
dstart:
        move  $t0, $a0                  # So Du: nua thap = so bi chia
        move  $t1, $zero                #        nua cao = 0
        move  $t2, $zero                # So chia: nua cao = so chia
        move  $t3, $a1                  #          nua thap = 0
        move  $v0, $zero                # Thuong = 0
        li    $t7, 33
dloop:
        sltu  $t4, $t1, $t3             # so sanh 64 bit: So Du < So chia ?
        bne   $t4, $zero, dless
        bne   $t1, $t3, dge             # nua cao lon hon -> So chia <= So Du
        sltu  $t4, $t0, $t2             # nua cao bang nhau: so nua thap
        bne   $t4, $zero, dless
dge:
        sltu  $t5, $t0, $t2             # muon cua phep tru nua thap
        subu  $t0, $t0, $t2             # So Du = So Du - So chia (64 bit)
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        sll   $v0, $v0, 1               # dich trai Thuong, bit 0 = 1
        ori   $v0, $v0, 1
        j     dshift
dless:
        sll   $v0, $v0, 1               # dich trai Thuong, bit 0 = 0
dshift:
        srl   $t2, $t2, 1               # dich phai So chia 64 bit
        sll   $t6, $t3, 31
        or    $t2, $t2, $t6
        srl   $t3, $t3, 1
        addiu $t7, $t7, -1
        bne   $t7, $zero, dloop
        move  $v1, $t0                  # So Du (nua cao luon bang 0)
        jr    $ra

#----------------------------------------------------------------
# rev_range: dao nguoc cac byte tu chi so l den r (tinh ca hai dau) - LAB 03
#   vao : $a0 = dia chi, $a1 = l, $a2 = r ; dung: $t0..$t4 ; thu tuc la
#----------------------------------------------------------------
rev_range:
rloop:
        slt   $t0, $a1, $a2
        beq   $t0, $zero, rdone
        addu  $t1, $a0, $a1
        addu  $t2, $a0, $a2
        lb    $t3, 0($t1)
        lb    $t4, 0($t2)
        sb    $t4, 0($t1)
        sb    $t3, 0($t2)
        addiu $a1, $a1, 1
        addiu $a2, $a2, -1
        j     rloop
rdone:
        jr    $ra

#----------------------------------------------------------------
# utoa: doi so khong dau sang chuoi thap phan ket thuc bang byte 0
#   vao : $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
#   ra  : $v0 = so chu so
#   dung: $s0 = dia chi vung dem, $s1 = gia tri con lai, $s2 = so chu so
#         (cat va khoi phuc $ra, $s0-$s2) ; goi divu_sw, rev_range
#----------------------------------------------------------------
utoa:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a1
        move  $s1, $a0
        move  $s2, $zero
uloop:
        move  $a0, $s1
        li    $a1, 10
        jal   divu_sw                   # $v0 = thuong, $v1 = chu so
        addiu $t0, $v1, 48              # doi sang ma ASCII
        addu  $t1, $s0, $s2
        sb    $t0, 0($t1)               # chu so dang duoc ghi nguoc
        move  $s1, $v0
        addiu $s2, $s2, 1
        bne   $s1, $zero, uloop         # do-while: gia tri 0 van cho chuoi "0"
        addu  $t1, $s0, $s2
        sb    $zero, 0($t1)             # ky tu ket thuc
        move  $a0, $s0
        move  $a1, $zero
        addiu $a2, $s2, -1
        jal   rev_range                 # dao chuoi
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra

