.syntax unified
.thumb

.global task_c

.data

#include "exercise_2_defines.s"

string: .asciz "abcdefghijklmnopqrstuvwxyz"

.text

task_c :
	@ Enable GPIOA and GPIOE clocks
	LDR R0, =RCC
	LDR R1, [R0,#AHBENR]		@ Load current value of	GPIOE_ABHENR
	MOV R2, 1 << IOPAEN | 1 << IOPEEN	@ Create mask to enable GPIOA (bit 17) and GPIOE (bit 21)
	ORR R1, R2					@ Apply mask to stored GPIOE_ABHENR value
	STR R1, [R0,#AHBENR]		@ Store masked value into GPIOE_ABHENR

	@ Set PA0 to input mode (00)
	LDR R0, =GPIOA
	LDRB R1, [R0, #MODER]		@ Store current mode configuration
	AND R1, #0b11111100			@ Set user button bits to input mode
	STRB R1, [R0, #MODER]		@ Store in mode register

	@ Set PE8-15 to output mode (01)
	LDR R1, =GPIOE
	LDR R2, =0x5555 			@ Sequence for output mode on all 8 LEDs
	STRH R2, [R1, #MODER + 2] 	@ Store value in high-halfword (pins 8-15)

	@ Load string
	LDR R2,=string

loop :
	LDRB R3, [R2]  				@ Load value pointed to by R2 into R3
	LDRB R4, [R2], #1			@ Load value pointed to by R2 into R4 then increment pointer

	CMP R3, 0x00    			@ Check if null terminator reached
	BEQ done       				@ If null terminator reached, end program

	@ Apply map: Reading CCW from N on the STM, the LEDs represent the ASCII encoding of the character in binary (achieved with left-bitshift with wrapping).
	LSR R4, #6					@ Move MSB to LSB position
	LSL R3, #2					@ Bit-shift left (set MSB to align with North on board)
	ORR R3, R4 					@ Set new LSB to original MSB (or vice versa); achieving wrap around of otherwise lost bit

	STRB R3, [R1, #ODR + 1] 	@ Store char to highbyte of GPIOE_ODR
	BL delay					@ Cycle through too many letters on button press otherwise
	B wait_on_button			@ Wait for button press before loading next char

wait_on_button :
	LDRB R3, [R0, #IDR] 		@ Load lowest byte from GPIOA_IDR
	ANDS R3, #0x01      		@ Bitmask bit 0 of GPIOA_IDR (byte 0 is user button)
	BNE loop       				@ If pressed, first bit non-zero hence continue
	B wait_on_button			@ Otherwise continue waiting on button press

	@ Delay function
delay :
	LDR R4, =#0x5FFFF			@ Set delay value

waiting :
	SUBS R4, 0x01				@ Decrement delay value
	BNE waiting					@ Check if delay complete

	BX LR						@ Return after delay complete

done :
	STRB R3, [R1, #ODR + 1]		@ Clear LEDs before ending
