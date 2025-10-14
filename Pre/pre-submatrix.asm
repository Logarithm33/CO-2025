.data
matrix:.space 64
out_of_bounds:.asciiz"Out of bounds"
space:.asciiz " "
line_feed:.asciiz "\n"

.text
la $s0,matrix  	#s0 save base address of matrix
li $t0,0
for_input_begin:
beq $t0,16,input_end

li $v0,5
syscall
move $t1,$v0	#t1 save current number

sll $t2,$t0,2	#t2 save offset = count * 4
add $t3,$s0,$t2	#t3 save address
sw $t1,0($t3)

add $t0,$t0,1
j for_input_begin

input_end:
li $v0,5
syscall
move $s1,$v0	#s1 save total row

li $v0,5
syscall
move $s2,$v0	#s2 save total column

li $v0,5
syscall
move $s3,$v0	#s3 save initial row

li $v0,5
syscall
move $s4,$v0	#s4 save initial column

add $t1,$s1,$s3
bgt $t1,4,out_of_bounds_output

add $t1,$s2,$s4
bgt $t1,4,out_of_bounds_output

print_submatrix:
li $t0,0
li $t1,0

sll $t2,$s3,2
add $t2,$t2,$s4
sll $t2,$t2,2
add $t2,$s0,$t2 #t2 save initial address

for_print_col:
beq $t0,$s1,end_print
li $t1,0
for_print_row:
beq $t1,$s2,end_print_row

sll $t3,$t0,2
add $t3,$t3,$t1
sll $t3,$t3,2 #t3 save offset base on t2
add $t4,$t2,$t3 #t4 save address
lw $t6,0($t4)

move $a0,$t6
li $v0,1
syscall

la $a0,space
li $v0,4
syscall

addi $t1,$t1,1
j for_print_row
end_print_row:
la $a0,line_feed
li $v0,4
syscall

addi $t0,$t0,1
j for_print_col

end_print:
li $v0,10
syscall

out_of_bounds_output:
li $v0,4
la $a0,out_of_bounds
syscall

li $v0,10
syscall
