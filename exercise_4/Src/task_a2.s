.syntax unified
.thumb

.global task_a2

.data
@ define variables
#include "definitions2.s"
delay_time: .word 0x2000			@ Delay time (in milliseconds)

.equ PRESCALER_VALUE, 0x800		@ Prescaler value (between 0x1-0x10000)

.text
@1. Enable Timer 2 - RCC (0x40021000), AHBENR (0x14), TIM2EN (bit 0) to 1
@2. Enable Peripheral Clock - RCC (0x40021000), AHBENR (0x14), GPIOA_ENABLE/GPIOE_ENABLE (bit 17/21) to 1
@3. Enable Discovery Board - GPIOE (0x48001000), MODER (0x00) to 1010101 01010101
@4. Enable Button Input - GPIOE (0x48001000), MODER (0x00) to 11111100
@5. Enable TIM2 counter - TIM2 (0x40000000), TIM_CR1 (0x00), CEN/ARPE (bit 0/7) to 1
@6. Set prescaler value - TIM2 (0x40000000), TIM_PSC (0x28) to PRESCALER_VALUE
@7. Trigger prescaler - TIM2 (0x40000000), TIM_EGR (0x14), UG (bit 0) to 1
@8. Set-up values for calculations - R1 to delay_time, R2 to PRESCALER_VALUE, R3 to 0x8000
@9. Scale delay time to work for prescaler - R1 to delay_time * 0x800 / PRESCALER_VALUE
@10. Enable LEDs - GPIOE (0x48001000), ODR (0x14) to 01010101
@11. Check for button input - Check GPIOA (0x48000000), IDR (0x10) is 1
@12. Reset the TIM2 counter - TIM2 (0x40000000), TIM_CNT (0x24) to 0x0
@13. Invert LEDS - GPIOE (0x48001000), ODR (0x14) to 0xFF
@14. Pole TIM_CNT -Branch when TIM2 (0x40000000), TIM_CNT (0x24) > R1 (calculated in @9.)
@15. Loop to @8.

task_a2:

	BL timer2_clock_enable			@ Enable TIM2
	BL peripheral_clock_enable		@ Enable peripheral clocks
	BL discovery_board_enable		@ Enable discovery board
	BL enable_button_input			@ Enable button input

	LDR R0, =TIM2					@ Loads the base address for the timer

	//MOV R1, #0x20 				@ Puts a prescaler in R1
	//STR R1, [R0, TIM_ARR] 		@ Store R1 (prescaler) in R0 (TIM2) + TIM_ARR (auto-reload register offset)
									@ ; sets low auto-reload prescaler value

	@ Enables counter
	MOV R1, 1 << CEN				@ store a 1 in bit zero for the CEN flag
	STR R1, [R0, TIM_CR1] 			@ Store R1 (1) in R0 (TIM2) + TIM_CR1 (control register 1 register offset)
									@ ; enables counter

	@ Set the prescaler value
	MOV R1, #PRESCALER_VALUE 		@ Puts a prescaler in R1
	STR R1, [R0, TIM_PSC] 			@ Store R1 (prescaler) in R0 (TIM2) + TIM_PSC (prescaler register offset)
									@ ; sets the prescaler value

	BL trigger_prescaler


delay_set_up:

	@ Store the current light pattern (binary mask) in R7
	LDR R7, =0b01010101 		@ Load a pattern for the set of LEDs (every second one is on)

	@ Load values for arithmetic into registers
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

	@ Reduce prescaler to be less than divisor (division by 10)
	MOV R4, #0x10				@ Load divisor constant into R4
	UDIV R2, R2, R4				@ Store prescaler / constant in R3

	UDIV R3, R3, R2				@ Store constant / new prescaler in R3
	MUL R1, R1, R3				@ Multiply above result by delay time (ms) and store in R1

	@ Increase final result to adjust to prior prescaler reduction (multiplication by 100)
	MOV R3, #0x100				@ Load divisor constant into R3
	UDIV R1, R1, R3				@ Store adjusted delay time / readjustment constant in R1

	B delay_button_check

delay_button_check:

	@ Enable LEDS
	LDR R0, =GPIOE 			@ Loads the base address for GPIO Port E
	STRB R7, [R0, #ODR + 1] @ Store this to the second byte of R0 (GPIOE) + ODR (bits 8-15)

	@ Pole for button press
	LDR R0, =GPIOA			@ Loads the base address for GPIO Port A

	LDRB R3, [R0, IDR]		@ Load the lowest byte from Port A Input Data Register
	ANDS R3, #0x01			@ Look at bit; check whether button is pressed

	BNE delay_start			@ If pressed, start delay

	B delay_button_check	@ Else, loop

delay_start:

	@ Reset the counter
	LDR R0, =TIM2				@ Loads the base address for the timer
	MOV R8, 0x00				@ Load 0 value into R8
	STR R8, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)

	@ Invert LEDs
	LDR R0, =GPIOE  			@ Loads the base address for GPIO Port E
	EOR R7, 0xFF				@ Invert LED bits in R7
	STRB R7, [R0, #ODR + 1] 	@ Store R7 to the second byte of R0 (GPIOE) + ODR (bits 8-15)

delay_loop:

	@ Pole for when TIM_CNT > delay_time (in R1)
	LDR R0, =TIM2  				@ Loads the base address for the timer
	LDR R6, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)

	CMP R6, R1					@ Compare R6 and R1
	BGT delay_set_up			@ If counter above delay_time, reset and check for button input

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

	LDR R0, =GPIOA				@ Load the base address for GPIO Port A
	LDRB R1, [R0, #MODER]		@ Store the lower bite of MODER in R1

	AND R1, #0b11111100			@ Apply binary mask to R1 (clears bit 0/1)

	STRB R1, [R0, #MODER]		@ Store R1 in R0 (GPIOA) + MODER (I/O enable)
								@ ; enables button input

	BX LR


trigger_prescaler:

	LDR R0, =TIM2				@ Load R0 with TIM2 address
	LDRB R1, [R0, #TIM_EGR]		@ Load R2 with R0 (TIM2) + TIM_EGR (event generation register offset)
	ORR R1, 1 << UG 			@ Set bitmask with enable Update Generation offset, then set R2 = R2 | bitmask

	STRB R1, [R0, #TIM_EGR]		@ Store R2 in address R0 (TIM2) + TIM_EGR (event generation register offset)
								@ ; resets timer 2 clock

	BX LR 						@ return

