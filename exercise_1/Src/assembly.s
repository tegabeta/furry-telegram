.syntax unified
.thumb

.global assembly_function

.data
@ define variables

.text
@ define code

@ this is the entry function called from the c file
assembly_function :

LDR R0 , =0x1234
LDR R1 , =0x0001

forever_loop :
ADD R0 , R1
B forever_loop
