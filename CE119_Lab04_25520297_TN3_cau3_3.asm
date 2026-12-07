# CE119 - LAB 04 - TN3, Cau 3.3: chia cho 10 bang phep nhan voi 0xCCCCCCCD
# thuong = (32 bit cao cua x * 0xCCCCCCCD) >> 3
        .data
xs:     .word 0xFFFFFFFF, 25520297, 9
nl:     .asciiz "\n"
        .text
        .globl main
main:
        la    $s0, xs
        li    $s1, 3
cnext:
        lw    $t0, 0($s0)
        li    $t1, 0xCCCCCCCD
        multu $t0, $t1
        mfhi  $t2
        srl   $t2, $t2, 3               # thuong bang phep nhan
        move  $a0, $t2
        li    $v0, 36
        syscall
        li    $a0, 32
        li    $v0, 11
        syscall
        li    $t3, 10
        divu  $t0, $t3                  # doi chieu voi divu
        mflo  $a0
        li    $v0, 36
        syscall
        la    $a0, nl
        li    $v0, 4
        syscall
        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        bne   $s1, $zero, cnext
        li    $v0, 10
        syscall
