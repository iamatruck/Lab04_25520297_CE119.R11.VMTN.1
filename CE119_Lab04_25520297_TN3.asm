# CE119 - LAB 04 - TN3: Phep chia phan mem va doi so sang chuoi thap phan
# Ho ten: Trinh Quoc Dat   MSSV: 25520297   Lop: VMTN2025
# N = 25520297, d = 7  ->  1000000000 + d = 1000000007

        .data
divt:   .word 100, 7
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25520297, 10
        .word 12345, 0
vals:   .word 0, 7, 10, 0xFFFFFFFF, 25520297, 1000000007
buf:    .space 16
slash:  .asciiz "/"
nl:     .asciiz "\n"

        .text
        .globl main
main:
        # ---- Buoc 3.2: kiem thu divu_sw so voi divu ----
        la    $s4, divt
        li    $s5, 5
dnext:
        lw    $s2, 0($s4)               # A
        lw    $s3, 4($s4)               # B
        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0                  # thuong
        move  $a1, $v1                  # so du
        jal   print_pair
        divu  $s2, $s3                  # phan cung (B = 0: MARS giu nguyen HI/LO cu)
        mflo  $a0
        mfhi  $a1
        jal   print_pair
        addiu $s4, $s4, 8
        addiu $s5, $s5, -1
        bne   $s5, $zero, dnext

        # ---- Buoc 3.3: kiem thu utoa ----
        la    $s4, vals
        li    $s5, 6
unext:
        lw    $s2, 0($s4)
        move  $a0, $s2
        la    $a1, buf
        jal   utoa
        la    $a0, buf                  # in chuoi do utoa tao
        li    $v0, 4
        syscall
        la    $a0, slash
        li    $v0, 4
        syscall
        move  $a0, $s2                  # in lai bang syscall 36 de doi chieu
        li    $v0, 36
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall
        addiu $s4, $s4, 4
        addiu $s5, $s5, -1
        bne   $s5, $zero, unext
        li    $v0, 10
        syscall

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

#----------------------------------------------------------------
# utoa_hw: nhu utoa, chi thay divu_sw bang divu, mflo, mfhi (de do)
#----------------------------------------------------------------
utoa_hw:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a1
        move  $s1, $a0
        move  $s2, $zero
hloop:
        li    $t2, 10
        divu  $s1, $t2
        mfhi  $t0                       # chu so
        mflo  $s1                       # thuong
        addiu $t0, $t0, 48
        addu  $t1, $s0, $s2
        sb    $t0, 0($t1)
        addiu $s2, $s2, 1
        bne   $s1, $zero, hloop
        addu  $t1, $s0, $s2
        sb    $zero, 0($t1)
        move  $a0, $s0
        move  $a1, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
