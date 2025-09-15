.text
li $v0,5
syscall
move $s0,$v0 #input

li $t1,400
div $s0,$t1
mfhi $t0
beq $t0,$0,true_print

li $t1,100
div $s0,$t1
mfhi $t0
beq $t0,$0,false_print

li $t1,4
div $s0,$t1
mfhi $t0
beq $t0,$0,true_print

j false_print

true_print:
li $a0,1
li $v0,1
syscall
li $v0,10
syscall

false_print:
li $a0,0
li $v0,1
syscall
li $v0,10
syscall

