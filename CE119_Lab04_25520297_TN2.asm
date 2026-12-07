# CE119 - LAB 04 - TN2: Phep nhan dich-cong 32 x 32 -> 64 bit
# Ho ten: Trinh Quoc Dat   MSSV: 25520297   Lop: VMTN2025
# N = 25520297 = 0x018568A9

        .data
tests:  .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25520297,   25520297        # N x N
        .word -25520297,  25520297        # (-N) x N

        .text
        .globl main
main:
        la    $s4, tests
        li    $s5, 5
next:
        lw    $s2, 0($s4)               # A
        lw    $s3, 4($s4)               # B
        # dong 1: multu_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1                  # nua cao
        move  $a1, $v0                  # nua thap
        jal   print_pair
        # dong 2: multu (phan cung)
        multu $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair
        # dong 3: mult_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair
        # dong 4: mult (phan cung)
        mult  $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair
        li    $a0, 10                   # dong trong ngan cach cac cap
        li    $v0, 11
        syscall
        addiu $s4, $s4, 8
        addiu $s5, $s5, -1
        bne   $s5, $zero, next
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# multu_sw: nhan khong dau 32 x 32 -> 64 bit bang dich-cong, 32 vong
#   vao : $a0 = so bi nhan, $a1 = so nhan
#   ra  : $v0 = 32 bit thap, $v1 = 32 bit cao cua tich
#   dung: $t0 (bi nhan thap), $t1 (bi nhan cao), $t2 (dem vong),
#         $t3, $t4, $t5 ; thu tuc la
#----------------------------------------------------------------
multu_sw:
        move  $t0, $a0                  # so bi nhan 64 bit = ($t1:$t0)
        move  $t1, $zero
        move  $v0, $zero                # tich 64 bit = ($v1:$v0)
        move  $v1, $zero
        li    $t2, 32
mloop:
        andi  $t3, $a1, 1               # bit 0 cua so nhan
        beq   $t3, $zero, mskip
        addu  $v0, $v0, $t0             # tich += so bi nhan (nua thap)
        sltu  $t4, $v0, $t0             # bit nho tu nua thap (nhu co C o TN1)
        addu  $v1, $v1, $t1             # nua cao
        addu  $v1, $v1, $t4             # cong bit nho
mskip:
        srl   $t5, $t0, 31              # bit bi day ra khoi nua thap
        sll   $t0, $t0, 1               # dich trai so bi nhan 64 bit
        sll   $t1, $t1, 1
        or    $t1, $t1, $t5
        srl   $a1, $a1, 1               # dich phai so nhan
        addiu $t2, $t2, -1
        bne   $t2, $zero, mloop
        jr    $ra

#----------------------------------------------------------------
# mult_sw: nhan co dau (bu 2) 32 x 32 -> 64 bit
#   vao : $a0, $a1 (co dau) ; ra: $v0 = thap, $v1 = cao
#   dung: $s0 (co dau cua tich), $t0, $t1 ; goi multu_sw
#----------------------------------------------------------------
mult_sw:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        srl   $t0, $a0, 31
        srl   $t1, $a1, 31
        xor   $s0, $t0, $t1             # 1 neu tich am
        bgez  $a0, absA
        subu  $a0, $zero, $a0           # |A| (subu: khong bao tran)
absA:
        bgez  $a1, absB
        subu  $a1, $zero, $a1           # |B|
absB:
        jal   multu_sw
        beq   $s0, $zero, mdone
        nor   $v1, $v1, $zero           # doi dau tich 64 bit: ~tich + 1
        sltiu $t1, $v0, 1               # 1 neu nua thap = 0 (se co nho sang nua cao)
        subu  $v0, $zero, $v0
        addu  $v1, $v1, $t1
mdone:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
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
