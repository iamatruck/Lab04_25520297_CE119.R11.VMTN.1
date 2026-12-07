# CE119 - LAB 04 - TN1: Phep cong, nho (C) va tran (V)
# Ho ten: Trinh Quoc Dat   MSSV: 25520297   Lop: VMTN2025
# Cap P(d), d = 7: A = 0xFFFF0000, B = 0x0000FFFF

        .data
pairs:  .word 0x7FFFFFFF, 0x00000001
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0xFFFF0000, 0x0000FFFF      # P(d)

        .text
        .globl main
main:
        la    $s0, pairs            # con tro vao mang
        li    $s1, 5                # so cap
loop:
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   add_flags
        move  $a0, $v0              # tong
        move  $a1, $v1              # ma co C + 2V
        jal   print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, loop
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# add_flags: tinh tong 32 bit va hai co C (nho), V (tran)
#   vao : $a0 = A, $a1 = B
#   ra  : $v0 = (A + B) mod 2^32 ; $v1 = C + 2V
#   dung: $t0, $t1, $t2 ; thu tuc la, khong re nhanh
#----------------------------------------------------------------
add_flags:
        addu  $v0, $a0, $a1         # tong
        sltu  $t0, $v0, $a0         # C = 1 neu tong < A (khong dau)
        xor   $t1, $a0, $v0         # bit 31 = dau(A) xor dau(tong)
        xor   $t2, $a1, $v0         # bit 31 = dau(B) xor dau(tong)
        and   $t1, $t1, $t2         # bit 31 = 1 neu A, B cung dau, tong khac dau
        srl   $t1, $t1, 31          # V
        sll   $t1, $t1, 1           # 2V
        or    $v1, $t0, $t1         # C + 2V
        jr    $ra                   # tong 9 lenh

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
