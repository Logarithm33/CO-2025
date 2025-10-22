.data
symbol:.space 28
array:.space 28
space:.asciiz" "
linefeed:.asciiz"\n"

.text
li $v0,5
syscall
move $s0,$v0	#s0 save n

la $s1,symbol	#s1 save symbol base address
la $s2,array	#s2 save array base address
li $s3,0       #s3 save index

jal FullArray
li $v0,10
syscall

FullArray:
li $t0,0
slt $t1,$s3,$s0 
beq $t1,$0,print_loop 

iterate_loop:
beq $t0,$s0,return
sll $t1,$t0,2
add $t1,$t1,$s1	#t1 save symbol[i] address
lw $t2,0($t1)

beq $t2,$0,next_iterate	#t2 save symbol[i]
addi $t0,$t0,1
j iterate_loop
next_iterate:
sll $t3,$s3,2
add $t3,$t3,$s2
addi $t4,$t0,1
sw $t4,0($t3) #t3 save array[index] address
addi $t5,$0,1
sw $t5,0($t1)

addi $sp,$sp,-16
sw $s3,0($sp)	#push index
sw $t0,4($sp)	#push i
sw $t1,8($sp)	#push symbol[i]
sw $ra,12($sp)	#push ra

addi $s3,$s3,1
jal FullArray

lw $ra,12($sp)
lw $t1,8($sp)
lw $t0,4($sp)
lw $s3,0($sp)
addi $sp,$sp,16

sw $0,0($t1)

addi $t0,$t0,1
j iterate_loop

print_loop:
li $t6,0
print_for:
beq $t6,$s0,print_return
sll $t1,$t6,2
add $t1,$t1,$s2
lw $a0,0($t1)
li $v0,1
syscall

li $v0,4
la $a0,space
syscall
addi $t6,$t6,1
j print_for

print_return:
la $a0,linefeed
li $v0,4
syscall
return:
jr $ra

