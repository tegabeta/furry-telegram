.syntax unified
.thumb

.global task_a2

.data
@ define variables
#include "definitions2.s"
delay_time: .word 0x2000			@ Delay time (in milliseconds)

.equ PRESCALER_VALUE, 0x80		@ Prescaler value (between 0x1-0x10000)

.text
@ define text

task_a2:

	BL timer2_clock_enable			@ Enable TIM2
	BL peripheral_clock_enable		@ Enable peripheral clocks
	BL discovery_board_enable		@ Enable discovery board
	BL enable_button_input			@ Enable button input

	@ start the counter running
	LDR R0, =TIM2					@ Loads the base address for the timer

	//MOV R1, #0x20 				@ Puts a prescaler in R1
	//STR R1, [R0, TIM_ARR] 		@ Store R1 (prescaler) in R0 (TIM2) + TIM_ARR (auto-reload register offset)
									@ ; sets low auto-reload prescaler value

	MOV R1, 1 << CEN				@ store a 1 in bit zero for the CEN flag
	STR R1, [R0, TIM_CR1] 			@ Store R1 (1) in R0 (TIM2) + TIM_CR1 (control register 1 register offset)
									@ ; enables counter

	@ store a value for the prescaler
	LDR R0, =TIM2					@ Loads the base address for the timer
	MOV R1, #PRESCALER_VALUE 		@ Puts a prescaler in R1
	STR R1, [R0, TIM_PSC] 			@ Store R1 (prescaler) in R0 (TIM2) + TIM_PSC (prescaler register offset)
									@ ; sets the prescaler value

	BL trigger_prescaler


delay_set_up:
	@ store the current light pattern (binary mask) in R7
	LDR R7, =0b01010101 		@ load a pattern for the set of LEDs (every second one is on)

	LDR R1, =delay_time			@ Load delay (ms) into R1
	LDR R1, [R1]

	LDR R2, =PRESCALER_VALUE	@ Load prescaler value into R2
	MOV R3, #0x8000				@ Load divisor constant into R3


	CMP R3, R2					@ Compare R3 and R2

	BGE greater_div				@ If Prescaler > Constant
	B lesser_div				@ Else

	//UDIV R3, R3, R2			@ Store constant / prescaler in R3
	//MUL R1, R1, R3			@ Multiply above result by delay time (ms) and store in R1

	//MOV R3, #0x100			@ Load divisor constant into R3
	//UDIV R1, R1, R3			@ Store adjusted delay time / constant in R1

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

	LDR R0, =GPIOE 			@ Loads the base address for GPIO Port E
	STRB R7, [R0, #ODR + 1] @ Store this to the second byte of R0 (GPIOE) + ODR (bits 8-15)

	LDR R0, =GPIOA			@ Loads the base address for GPIO Port A

	LDRB R3, [R0, IDR]		@ Load the lowest byte from Port A Input Data Register
	ANDS R3, #0x01			@ Look at bit ); check whether button is pressed

	BNE delay_start			@ If pressed, start delay

	B delay_button_check	@ Else, loop

delay_start:

	@ reset the counter
	LDR R0, =TIM2				@ Loads the base address for the timer
	MOV R8, 0x00				@ Load 0 value into R8
	STR R8, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)

	LDR R0, =GPIOE  			@ Loads the base address for GPIO Port E
	MOV R3, 0x00				@ Move 0 value into R3
	STRB R3, [R0, #ODR + 1] 	@ Store R3 to the second byte of R0 (GPIOE) + ODR (bits 8-15)

delay_loop:

	LDR R0, =TIM2  				@ Loads the base address for the timer
	LDR R6, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)

	CMP R6, R1					@ Compare R6 and R1
	BGT delay_set_up		@ If counter above delay_time, reset and check for button input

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

@ initialise the discovery board I/O (just outputs: inputs are selected by default)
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


@ I dont think this function is working how I want it to
trigger_prescaler:

	@ Use (TIMx_EGR) instead (to reset the clock)
	LDR R0, =TIM2				@ Load R0 with TIM2 address
	LDRB R1, [R0, #TIM_EGR]		@ Load R2 with R0 (TIM2) + TIM_EGR (event generation register offset)
	ORR R1, 1 << UG 			@ Set bitmask with enable Update Generation offset, then set R2 = R2 | bitmask

	STRB R1, [R0, #TIM_EGR]		@ Store R2 in address R0 (TIM2) + TIM_EGR (event generation register offset)
								@ ; resets timer 2 clock

	BX LR 						@ return

