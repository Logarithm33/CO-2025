.data
string:.space 80

.macro Input(%i)
li $v0,5
syscall
move %i,$v0
.end_macro

.macro CharInput(%i)
li $v0,12
syscall
move %i,$v0
.end_macro

.text
Input($s0) #s0 save length of string
la $s1,string #s1 save base address
li $t0,0
input_string_loop:
beq $t0,$s0,end_input_loop
sll $t1,$t0,2 #t1 save offset
CharInput($t2) #t2 save current char
add $t1,$t1,$s1
sw $t2,0($t1)
addi $t0,$t0,1
j input_string_loop
end_input_loop:

li $t6,2
div $s0,$t6
mflo $s2 #s2 save limit
li $t0,0
check_loop:
beq $t0,$s2,pass_check_output
sll $t2,$t0,2
add $t2,$t2,$s1	#t2 save first char address

sub $t3,$s0,1
sub $t3,$t3,$t0
sll $t3,$t3,2
add $t3,$t3,$s1 #t3 save second char address

lw $t4,0($t2)
lw $t5,0($t3)
addi $t0,$t0,1
beq $t4,$t5,check_loop
li $a0,0
li $v0,1
syscall
j end
pass_check_output:
li $a0,1
li $v0,1
syscall

end:
li $v0,10
syscall
