.data
array:.space 30000	#2500*4*3
space:.asciiz " "
line_feed:.asciiz "\n"
.text
li $v0,5
syscall
move $s0,$v0	#输入行数存入$s0

li $v0,5
syscall
move $s1,$v0	#输入列数存入$s1

la $s2,array	#$s2储存数组基地址
li $s3,0	#index
li $t0,0	#循环变量1
li $t1,0	#循环变量2

for_begin_1:
beq $t0,$s0,print_result
li $t1,0

for_begin_2:
beq $t1,$s1,for_end

li $v0,5
syscall
move $t2,$v0	#$t2储存当前数

beq $t2,$0,continue_for

addi $t3,$t0,1	#储存行数
addi $t4,$t1,1	#储存列数

sll $t5,$s3,2	#count*4
sll $t6,$s3,3	#count*8
add $t5,$t5,$t6	#偏移量count*12
add $t5,$t5,$s2	#当前元素储存地址

sw $t3,0($t5)
sw $t4,4($t5)
sw $t2,8($t5)	#储存行、列、数

addi $s3,$s3,1

continue_for:
addi $t1,$t1,1
j for_begin_2

for_end:
addi $t0,$t0,1
j for_begin_1

print_result:
move $t0,$s3	#$t0储存非零元素个数
beq $t0,$0,exit
subi $t1,$t0,1

print_loop:
sll $t2,$t1,2
sll $t3,$t1,3
add $t3,$t2,$t3	#$t3储存偏移量
add $t5,$s2,$t3	#$t5储存当前元素地址

lw $a0,0($t5)
li $v0,1
syscall	#输出行数
li $v0,4
la $a0,space
syscall	#输出空格
lw $a0,4($t5)
li $v0,1
syscall #输出列数
li $v0,4
la $a0,space
syscall	#输出空格
lw $a0,8($t5)
li $v0,1
syscall #输出元素
li $v0,4
la $a0,line_feed
syscall	#输出换行

subi $t1,$t1,1
bge $t1,$0,print_loop

exit:
li $v0,10
syscall


