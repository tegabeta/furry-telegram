.syntax unified
.thumb

.global task_b

.data

.align
string: .asciz " --- AEIQqOUj!wh??:"

.text

task_b:
	LDR R0, =string     @ Load string pointer into R0
	CMP R1, R1				@ Junk line for breakpoint

loop:
	LDRB R1, [R0], #1  	@ Load value pointed to by R0 into R1 then increment pointer

	CMP R1, 0x00    	@ Check if null terminator reached
	BEQ done       		@ If null terminator reached, end program

	BL char_is_alpha  	@ Check char in R1 is alphabetical, EQ=1 if yes
	BNE loop     		@ If not alphabetical, restart loop (next char)

	@ REQ: make each vowel lower case, and each consonant into upper case
	CMP R1,	0x41		@ Check if char is ascii uppercase vowel A
	BEQ decapitalise	@ If case is met, make letter lower case and store

	CMP R1, 0x45		@ Check if char is ascii uppercase vowel E
	BEQ decapitalise	@ If case is met, make letter lower case and store

	CMP R1, 0x49		@ Check if char is ascii uppercase vowel I
	BEQ decapitalise	@ If case is met, make letter lower case and store

	CMP R1, 0x4F		@ Check if char is ascii uppercase vowel O
	BEQ decapitalise	@ If case is met, make letter lower case and store

	CMP R1, 0x55		@ Check if char is ascii uppercase vowel U
	BEQ decapitalise	@ If case is met, make letter lower case and store

	AND R1,0b11011111	@ Set 3rd MSB to 0; set upper-case, this case is only met for consonant
	STRB R1,[R0, #-1]	@ Load char back into array

	B loop				@ Restart loop (next char)


decapitalise:
	ORR R1,0b00100000 	@ Set 3rd MSB to 1; set lower-case
	STRB R1,[R0, #-1]	@ Store lower case letter

	BL loop 			@ Restart loop once letter is capitalised and stored

	CMP R1,R1			@ Exit function and begin next char
	BX LR

char_is_alpha: 			@ Sets EQ=1 if R1 alphabetical
	CMP R1,#96  		@ Check R1 >= a
	BMI check_uppercase @ Case R1 < a -> not lowercase, check if uppercase

	CMP R1,#123 		@ Check R1 <= z
	BPL check_uppercase @ Case R1 > z -> not lowercase, check if uppercase

	CMP R1,R1			@ Passed lowercase checks, set EQ=1 and return
	BX LR

check_uppercase:

	CMP R1,#64  		@ Check R1 >= A
	BMI not_alpha		@ Case R1 < A -> not lowercae or uppcase, set NE=1

	CMP R1,#91  		@ Check R1 <= Z
	BPL not_alpha 		@ Case R1 > Z -> not lowercae or uppcase, set NE=1

	CMP R1,R1			@ Passed uppercase checks, set EQ=1 and return
	BX LR

not_alpha:
	CMP R0,R1			@ Case not alphabetical set NE=1, always sets NE cannot be equal as R0 references R1
  	BX LR

done:
