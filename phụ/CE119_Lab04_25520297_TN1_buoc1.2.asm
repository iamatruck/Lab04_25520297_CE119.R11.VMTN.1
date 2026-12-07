# CE119 - LAB 04 - TN1, Buoc 1.2: addu va add voi hai cap dau
# Chay lan luot: bo dau # truoc dung mot cap lenh "addu" hoac "add" de thu.
        .text
        .globl main
main:
        li    $t0, 0x7FFFFFFF       # cap 1: A
        li    $t1, 0x00000001       #        B
#        addu  $t2, $t0, $t1         # addu cap 1: khong bao loi, $t2 = 0x80000000
       add   $t2, $t0, $t1         # add  cap 1: tran co dau -> MARS bao loi, dung chuong trinh
        li    $t0, 0xFFFFFFFF       # cap 2: A
        li    $t1, 0x00000001       #        B
        addu  $t2, $t0, $t1         # addu cap 2: $t2 = 0x00000000
#       add   $t2, $t0, $t1         # add  cap 2: -1 + 1 = 0, khong tran, $t2 = 0
        li    $v0, 10
        syscall
