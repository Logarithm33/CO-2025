.data
matrix1:.space 256
matrix2:.space 256
space:.asciiz " "
linefeed: .asciiz "\n"

.macro Input(%in)
li $v0,5
syscall
move %in,$v0
.end_macro

.macro InputMatrix(%address)
li $t0,0
li $t1,0
row_loop:
beq $t0,$s0,end_macro
col_loop:
beq $t1,$s0,new_row
mul $t2,$t0,$s0
add $t2,$t2,$t1
sll $t2,$t2,2	#t2 save offset
add $t2,$t2,%address
Input($t3) #t3 save value
sw $t3,0($t2)
addi $t1,$t1,1
j col_loop
new_row:
li $t1,0
addi $t0,$t0,1
j row_loop
end_macro:
.end_macro

.macro Calculate(%i,%j)

.end_macro

.text
Input($s0) #s0 save n
la $s1,matrix1	#s1 save matrix1 base address
la $s2,matrix2	#s2 save matrix2 base address
InputMatrix($s1)
InputMatrix($s2)

li $t0,0
li $t1,0
calculate_row_loop:
beq $t0,$s0,end
calculate_col_loop:
beq $t1,$s0,new_calculate_row

mul $t2,$t0,$s0
sll $t2,$t2,2
add $t3,$t2,$s1	#t3 save row start value address

sll $t9,$t1,2
add $t4,$s2,$t9  #t4 save col start value address

li $t5,0
li $a0,0
mul_loop:
beq $t5,$s0,end_mul_loop

lw $t6,0($t3)
lw $t7,0($t4)
mul $t6,$t6,$t7
add $a0,$a0,$t6

addi $t5,$t5,1
addi $t3,$t3,4
mul $t8,$s0,4
add $t4,$t4,$t8
j mul_loop
end_mul_loop:
li $v0,1
syscall

li $v0,4
la $a0,space
syscall
addi $t1,$t1,1
j calculate_col_loop
new_calculate_row:
li $t1,0
addi $t0,$t0,1
li $v0,4
la $a0,linefeed
syscall
j calculate_row_loop
end:
li $v0,10
syscall





