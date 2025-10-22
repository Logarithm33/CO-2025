.data
prematrix:.space 400
kernel:.space 400
space:.asciiz" "
linefeed:.asciiz"\n"

.macro Input(%i)
li $v0,5
syscall
move %i,$v0
.end_macro

.macro InputMatrix(%address,%i,%j)
li $t0,0
li $t1,0
inputmatrix_loop:
beq $t0,%i,end_inputmatrix
inputrow_loop:
beq $t1,%j,new_row

li $v0,5
syscall 
move $t2,$v0 #t2 save current number

mul $t3,$t0,%j
add $t3,$t3,$t1
sll $t3,$t3,2
add $t3,$t3,%address
sw $t2,0($t3)

addi $t1,$t1,1
j inputrow_loop
new_row:
li $t1,0
addi $t0,$t0,1
j inputmatrix_loop
end_inputmatrix:
.end_macro

.macro Calculate(%i,%j)
li $t5,0
li $t6,0
li $s6,0 #s6 save ans
multi_loop:
beq $t5,$s2,end_calculate
multirow_loop:
beq $t6,$s3,new_row_multi

mul $t7,$t5,$s1
add $t7,$t7,$t6
sll $t7,$t7,2
add $t7,$t7,%i #t7 save first address

mul $t8,$t5,$s3
add $t8,$t8,$t6
sll $t8,$t8,2
add $t8,$t8,%j #t8 save second address

lw $t7,0($t7)
lw $t8,0($t8)

mul $t9,$t7,$t8
add $s6,$s6,$t9
addi $t6,$t6,1
j multirow_loop
new_row_multi:
li $t6,0
addi $t5,$t5,1
j multi_loop
end_calculate:
li $v0,1
move $a0,$s6
syscall
.end_macro

.text
Input($s0) #s0 save prematrix row
Input($s1) #s1 save prematrix col
Input($s2) #s2 save kernel row
Input($s3) #s3 save kernel col

la $s4,prematrix #s4 save prematrix base address
la $s5,kernel #s5 save kernel base address

InputMatrix($s4,$s0,$s1)
InputMatrix($s5,$s2,$s3)

li $t0,1
add $t0,$t0,$s0
sub $t0,$t0,$s2 #t0 save row of result matrix

li $t1,1
add $t1,$t1,$s1
sub $t1,$t1,$s3 #t1 save col of result matrix

li $t2,0
li $t3,0
output_loop:
beq $t2,$t0,end
outputrow_loop:
beq $t3,$t1,output_newrow

mul $t4,$t2,$s1
add $t4,$t4,$t3
sll $t4,$t4,2
add $t4,$t4,$s4 #t4 save base address of son address
Calculate($t4,$s5)

la $a0,space
li $v0,4
syscall

addi $t3,$t3,1
j outputrow_loop
output_newrow:
la $a0,linefeed
li $v0,4
syscall

li $t3,0
addi $t2,$t2,1
j output_loop
end:
li $v0,10
syscall

