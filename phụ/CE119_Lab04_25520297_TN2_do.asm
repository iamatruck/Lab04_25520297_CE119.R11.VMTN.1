# CE119 - LAB 04 - TN2, Buoc 2.4: chuong trinh do so lenh cua multu_sw
# Cach do: Tools -> Instruction Counter -> Connect to MIPS -> Reset, roi chay.
# Doi hai dong li de do tung truong hop:
#   A = 0xFFFFFFFF, B = 0           -> 299 lenh
#   A = 0xFFFFFFFF, B = 0xFFFFFFFF  -> 427 lenh
#   A = B = 25520297 (N)            -> 345 lenh
        .text
        .globl main
main:
        li    $a0, 0xFFFFFFFF
        li    $a1, 0
        jal   multu_sw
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

