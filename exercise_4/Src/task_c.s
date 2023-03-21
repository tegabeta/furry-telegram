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
@1. Enable Timer 2 - RCC (0x40021000), AHBENR (0x14), TIM2EN (bit 0) to 1
@2. Enable Peripheral Clock - RCC (0x40021000), AHBENR (0x14), GPIOA_ENABLE/GPIOE_ENABLE (bit 17/21) to 1
@3. Enable Discovery Board - GPIOE (0x48001000), MODER (0x00) to 1010101 01010101
@4. Enable Button Input - GPIOE (0x48001000), MODER (0x00) to 11111100
@5. Set low ARR value  - TIM2 (0x40000000), TIM_ARR (0x2C) to ARR_VALUE
@6. Enable TIM2 counter - TIM2 (0x40000000), TIM_CR1 (0x00), CEN/ARPE (bit 0/7) to 1
@7. Set prescaler value - TIM2 (0x40000000), TIM_PSC (0x28) to PRESCALER_VALUE
@8. Trigger prescaler - TIM2 (0x40000000), TIM_EGR (0x14), UG (bit 0) to 1
@9. Set-up values for calculations - R1 to delay_time, R2 to PRESCALER_VALUE, R3 to 0x8000
@10. Scale delay time to work for prescaler - R1 to delay_time * 0x800 / PRESCALER_VALUE
@11. Enable LEDs - GPIOE (0x48001000), ODR (0x14) to 01010101
@12. Check for button input - Check GPIOA (0x48000000), IDR (0x10) is 1
@13. Reset the TIM2 counter - TIM2 (0x40000000), TIM_CNT (0x24) to 0x0
@14. Invert LEDS - GPIOE (0x48001000), ODR (0x14) to 0xFF
@15. Enable CC1 - TIM2 (0x40000000), TIM_CCER (0x20), CC1E (bit 0) to 1
@16. Clear TIM_SR flags - TIM2 (0x40000000), TIM_SR (0x10) to BIT_MASK
@17. Store scaled delay time in TIM_CCR1 - TIM2 (0x40000000), TIM_CCR1 (0x34) to R1 (calculated in @10.)
@18. Pole TIM_SR flags - Branch when TIM2 (0x40000000), TIM_SR (0x10) does not equal 0
@19. Loop to @9.

task_c:
	BL timer2_clock_enable			@ Enable TIM2
	BL peripheral_clock_enable		@ Enable peripheral clocks
	BL discovery_board_enable		@ Enable discovery board
	BL enable_button_input			@ Enable button input

	LDR R0, =TIM2					@ Loads the base address for the timer

	@ Set low auto-reload overflow value
	MOV R1, #ARR_VALUE 				@ Stores ARR Value in R1
	STR R1, [R0, TIM_ARR] 			@ Stores R1 (ARR) in R0 (TIM2) + TIM_ARR (auto-reload register offset)
									@ ; sets low auto-reload overflow value

	@ Enables counter
	MOV R1, 1 << CEN | 1 << ARPE	@ Store a 1 in bit zero for the CEN flag, and bit & for the ARPE flag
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

	LDR R0, =GPIOE 				@ Loads the base address for GPIO Port E
	STRB R7, [R0, #ODR + 1] 	@ Store this to the second byte of R0 (GPIOE) + ODR (bits 8-15)

	LDR R0, =GPIOA				@ Loads the base address for GPIO Port A

	LDRB R3, [R0, IDR]			@ Load the lowest byte from Port A Input Data Register
	ANDS R3, #0x01				@ Look at bit ); check whether button is pressed

	BNE delay_start				@ If pressed, start delay

	B delay_button_check		@ Else, loop

delay_start:
	LDR R0, =TIM2				@ Loads the base address for the timer

	@ Reset the counter
	MOV R8, 0x0 				@ Load 0 value into R8
	STR R8, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)

	@ Invert LED Bits
	LDR R0, =GPIOE 				@ Loads the base address for GPIO Port E
	EOR R7, 0xFF				@ Invert LED bits
	STRB R7, [R0, #ODR + 1] 	@ Store this to the second byte of R0 (GPIOE) + ODR (bits 8-15)

	LDR R0, =TIM2
	@ Enable Capture/Compare 1
	MOV R8, 1 << CC1E			@ Stores 1 in bit 0 for CC1E flag
	STR R8, [R0, TIM_CCER]		@ Store R2 in address R0 (RCC) + CCER (capture/compare enable register offset)
								@ ; enables capture/compare 1

	@ Clear TIM_SR flags
	LDR R8, =BIT_MASK			@ Loads bit_mask into R8
	STR R8, [R0, TIM_SR]		@ Clears TIM_SR flags by storing reset value bitmask

	@ Store scaled delay_time in TIM_CCR1
	STR R1, [R0, TIM_CCR1]		@ Store R1 in address R0 (RCC) + CCR1 (capture/compare register 1 offset)
 								@ ; sets capture/compare 1 value as delay time

	@ Reset the counter (this second reset is useless, and just throws off the accuracy of the delay)
//	MOV R8, 0x00				@ Load 0 value into R8
//	STR R8, [R0, TIM_CNT]		@ Store this to R0 (TIM2) + TIM_CNT (actual counter location offset)
	@ Can be deleted (I [Leon] think)

delay_loop:

	@ Similar method to 4a/4b
//	LDR R8, [R8]
//	LDR R8, =delay_time

//	LDR R8, [R0, TIM_CNT]
//	CMP R8, R1
	@ Can be deleted (I [Leon] think)

	LDR R6, [R0, TIM_SR]		@ Store TIM_SR flags in R6

	CMP R6, R8					@ Compare flags with 0 value in R8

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
