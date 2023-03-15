.syntax unified
.thumb

.global task_a2

.data
@ define variables
#include "definitions2.s"
on_time: .word 0x10000
off_time: .word 0x20000

delay_time: .word 0x 		@ Delay time in milliseconds
							@ I think this can replace on_time


.text
@ define text

task_a2:

	BL timer2_clock_enable			@ Enable TIM2
	BL peripheral_clock_enable		@ Enable peripheral clocks
	BL discovery_board_enable		@ Enable discovery board

	@ start the counter running
	LDR R0, =TIM2					@ Loads the base address for the timer

	MOV R1, #0x20 					@ Puts a prescaler in R1
	STR R1, [R0, TIM_ARR] 			@ Store R1 (prescaler) in R0 (TIM2) + TIM_ARR (auto-reload register offset)
									@ ; sets low auto-reload prescaler value


	MOV R1, #0b1 					@ store a 1 in bit zero for the CEN flag
	STR R1, [R0, TIM_CR1] 			@ Store R1 (1) in R0 (TIM2) + TIM_CR1 (control register 1 register offset)
									@ ; enables counter

	@ store a value for the prescaler
	LDR R0, =TIM2					@ Loads the base address for the timer
	MOV R1, #0x80 					@ Puts a prescaler in R1
	STR R1, [R0, TIM_PSC] 			@ Store R1 (prescaler) in R0 (TIM2) + TIM_PSC (prescaler register offset)
									@ ; sets the prescaler value

	BL trigger_prescaler


pwm_loop:

	@ store the current light pattern (binary mask) in R7
	LDR R7, =0b01010101 		@ load a pattern for the set of LEDs (every second one is on)

	LDR R1, =on_time
	LDR R1, [R1]

	LDR R2, =off_time
	LDR R2, [R2]

pwm_start:

	@ reset the counter
	LDR R0, =TIM2				@ Loads the base address for the timer
	LDR R8, =0x00				@
	STR R8, [R0, TIM_CNT]		@ Store 0 value in R0 (TIM2) + TIM_CNT (actual counter location offset)

	LDR R0, =GPIOE  			@ Loads the base address for GPIO Port E
	STRB R7, [R0, #ODR + 1]   	@ Store this to the second byte of R0 (GPIOE) + ODR (bits 8-15)

pwm_loop_inner:

	@ load the current time from the counter
	LDR R0, =TIM2  				@ Loads the base address for the timer
	LDR R6, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)

	CMP R6, R1
	BGT pwm_turned_off

	B pwm_loop_inner

pwm_turned_off:

	LDR R0, =GPIOE  			@ Loads the base address for GPIO Port E
	MOV R3, 0x00				@ Move 0 value into R3
	STRB R3, [R0, #ODR + 1] 	@ Store R3 to the second byte of R0 (GPIOE) + ODR (bits 8-15)

	CMP R6, R2					@ Compare R6 and R2
	BGT pwm_start

	B pwm_loop_inner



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


@ I dont think this function is working how I want it to
trigger_prescaler:

	@ Use (TIMx_EGR) instead (to reset the clock)
	LDR R0, =TIM2				@ Load R0 with TIM2 address
	LDR R1, [R0, TIM_EGR]		@ Load R2 with R0 (TIM2) + TIM_EGR (event generation register offset)
	ORR R1, 1 << UG 			@ Set bitmask with enable Update Generation offset, then set R2 = R2 | bitmask

	STR R1, [R0, TIM_EGR]		@ Store R2 in address R0 (TIM2) + TIM_EGR (event generation register offset)
								@ ; resets timer 2 clock

	LDR R1, [R0, TIM_CR1]
	ORR R1, 0 << DIR

	STR R1, [R0, TIM_CR1]

	@LDR R8, =0x00
	@STR R8, [R0, TIM_CNT] 		@ reset the clock

	BX LR 						@ return

