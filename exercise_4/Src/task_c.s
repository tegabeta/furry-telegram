.syntax unified
.thumb

.global task_c

.data

#include "definitions2.s"

delay_time: .word 0x1000			@ Delay time (in milliseconds)

.equ ARR_VALUE, 0xffffff			@ Auto Reload Register Value | Delay Time
.equ PRESCALER_VALUE, 0x800			@ Prescaler value (between 0x1-0x10000)
.equ BIT_MASK, 0x0000				@ Bit mask used to clear TIM_SR (rc_w0 bits)

.text

task_c:
	BL timer2_clock_enable			@ Enable TIM2
	BL peripheral_clock_enable		@ Enable peripheral clocks
	BL discovery_board_enable		@ Enable discovery board
	BL enable_button_input			@ Enable button input

	LDR R0, =TIM2					@ Loads the base address for the timer

	MOV R1, #ARR_VALUE 				@ Stores ARR Value in R1
	STR R1, [R0, TIM_ARR] 			@ Stores R1 (ARR) in R0 (TIM2) + TIM_ARR (auto-reload register offset)
									@ ; sets low auto-reload overflow value

	MOV R1, 1 << CEN | 1 << ARPE	@ Store a 1 in bit zero for the CEN flag, and bit & for the ARPE flag
	STR R1, [R0, TIM_CR1] 			@ Store R1 (1) in R0 (TIM2) + TIM_CR1 (control register 1 register offset)
									@ ; enables counter

	MOV R1, #PRESCALER_VALUE 		@ Puts a prescaler in R1
	STR R1, [R0, TIM_PSC] 			@ Store R1 (prescaler) in R0 (TIM2) + TIM_PSC (prescaler register offset)
									@ ; sets the prescaler value
	BL trigger_prescaler

delay_set_up:
	LDR R7, =0b01010101 		@ load a pattern for the set of LEDs (every second one is on)

	LDR R1, =delay_time			@ Load delay (ms) into R1
	LDR R1, [R1]

	LDR R2, =PRESCALER_VALUE	@ Load prescaler value into R2
	MOV R3, #0x8000				@ Load divisor constant into R3


	CMP R3, R2					@ Compare R3 and R2

	BGE greater_div				@ If Prescaler > Constant
	B lesser_div				@ Else

greater_div:
	UDIV R3, R3, R2				@ Store constant / prescaler in R3
	MUL R1, R1, R3				@ Multiply above result by delay time (ms) and store in R1

	MOV R3, #0x10				@ Load divisor constant into R3
	UDIV R1, R1, R3				@ Store adjusted delay time / constant in R1

	B delay_button_check

lesser_div:
	MOV R4, #0x10				@ Load divisor constant into R4
	UDIV R2, R2, R4				@ Store prescaler / constant in R3

	UDIV R3, R3, R2				@ Store constant / new prescaler in R3
	MUL R1, R1, R3				@ Multiply above result by delay time (ms) and store in R1

	MOV R3, #0x100				@ Load divisor constant into R3
	UDIV R1, R1, R3				@ Store adjusted delay time / readjustment constant in R1

	B delay_button_check

delay_button_check:
	LDR R0, =GPIOE 				@ Loads the base address for GPIO Port E
	STRB R7, [R0, #ODR + 1] 	@ Store this to the second byte of R0 (GPIOE) + ODR (bits 8-15)

	LDR R0, =GPIOA				@ Loads the base address for GPIO Port A
	LDRB R3, [R0, IDR]			@ Load the lowest byte from Port A Input Data Register

	ANDS R3, #0x01				@ Look at bit ); check whether button is pressed
	BNE delay_start				@ If pressed, start delay
	B delay_button_check		@ Else, loop

delay_start:
	LDR R0, =TIM2				@ Loads the base address for the timer

	@ reset the counter
	MOV R8, 0x0 				@ Load 0 value into R8
	STR R8, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)


	MOV R8, 1 << CC1E			@ Stores 1 in bit 0 for CC1E flag
	STR R8, [R0, TIM_CCER]		@ Store R2 in address R0 (RCC) + CCER (capture/compare enable register offset)
								@ ; enables capture/compare 1

	LDR R8, =BIT_MASK			@ Loads bit_mask into R8
	STR R8, [R0, TIM_SR]		@ Clears TIM_SR flags by storing reset value bitmask

	@ reset the counter
	MOV R8, 0x00				@ Load 0 value into R8
	STR R8, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)

	EOR R7, 0xFF				@ Invert LED bits
	LDR R0, =GPIOE 				@ Loads the base address for GPIO Port E
	STRB R7, [R0, #ODR + 1] 	@ Store this to the second byte of R0 (GPIOE) + ODR (bits 8-15)

	LDR R0, =TIM2

delay_loop:
	LDR R8, =delay_time
	LDR R8, [R8]

	LDR R8, [R0, TIM_CNT]
	CMP R8, R1

	@LDR R7, [R0, TIM_SR]		@ Check TIM_SR flags @what is this

	CMP R7, R8					@ Compare flags with 0 value in R8

	BGT delay_set_up			@ If TIM_SR flags raised, reset and check for button input
	B delay_loop				@ Else, loop

timer2_clock_enable:
	LDR R0, =RCC			@ Load the base address for the timer
	LDR R1, [R0, APB1ENR] 	@ Load R2 with R0 (RCC) + APB1ENR (peripheral clock control register offset)
	ORR R1, 1 << TIM2EN 	@ Set bitmask with TIM2EN offset, then set R2 = R2 | bitmask

	STR R1, [R0, APB1ENR] 	@ Store R2 in address R0 (RCC) + AHBENR; enables TIM2

	BX LR 					@ return

peripheral_clock_enable:
	LDR R0, =RCC				@ Load R0 with RCC address
	LDR R1, [R0, AHBENR]		@ Load R2 with R0 (RCC) + AHBENR (peripheral clock register offset)

	ORR R1, 1 << GPIOA_ENABLE | 1 << GPIOE_ENABLE
								@ Set bitmask with enable GPIOA clock enable offset, then set R2 = R2 | bitmask

	STR R1, [R0, AHBENR]		@ Store R2 in address R0 (RCC) + AHBENR (peripheral clock offset)
								@ ; enables Port A clock

	BX LR 						@ return

discovery_board_enable:
	LDR R0, =GPIOE 				@ Loads the base address for GPIO Port E
	LDR R1, =0x5555  			@ Loads the binary value of 01 (OUTPUT) for each port in the upper two bytes
					 			@ ; 0x5555 = 01010101 01010101

	STRH R1, [R0, #MODER + 2]   @ Store R1 in address R0 (GPIOE) + MODER (I/O enable)

	BX LR 						@ return from function call

enable_button_input:
	LDR R0, =GPIOA
	LDRB R1, [R0, #MODER]

	AND R1, #0b11111100

	STRB R1, [R0, #MODER]

	BX LR

trigger_prescaler:
	LDR R0, =TIM2				@ Load R0 with TIM2 address
	LDRB R1, [R0, #TIM_EGR]		@ Load R2 with R0 (TIM2) + TIM_EGR (event generation register offset)
	ORR R1, 1 << UG 			@ Set bitmask with enable Update Generation offset, then set R2 = R2 | bitmask

	STRB R1, [R0, #TIM_EGR]		@ Store R2 in address R0 (TIM2) + TIM_EGR (event generation register offset)
								@ ; resets timer 2 clock

	BX LR 						@ return
