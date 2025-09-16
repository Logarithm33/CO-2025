.macro Input(%input)
li $v0,5
syscall
move %input,$v0
.end_macro

.macro GCD(%a,%b,%r)
move %a,%b
move %b,%r
.end_macro

.text
Input($s0)	#s0 save a
Input($s1)	#s1 save b
loop:
div $s0,$s1
mfhi $s2	#s2 save r
GCD($s0,$s1,$s2)
beqz $s1 print
j loop
print:
li $v0,1
move $a0,$s0
syscall
li $v0,10
syscall